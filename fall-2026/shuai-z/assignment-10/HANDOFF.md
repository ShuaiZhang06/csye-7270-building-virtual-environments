# HANDOFF — Run 6a: the placeholder-art script

Claude Code (Claude Opus 5.5) wrote this at the end of Run 6a, on 2026-12-15.

**The task.** `CHANGE-BRIEF.md` section 9, "The level contract": the placeholder-art script, built as Revision 5, R5.2 says. Run 6b, the level-walk test, is not started.

**The author's words:** "跑 Run 6a" ("run Run 6a"), with R5.2 holding over the plan in three places:
- the self-test refuses an output folder inside `assignment-10/`;
- the name check skips the manifest's own folder;
- the mipmaps step goes into the level session's steps below.

Run 5's handoff is in git: `git show 15a6d3b8:fall-2026/shuai-z/assignment-10/HANDOFF.md`.

**Nothing was committed.**

**Every test passes** with Run 5's counts, and no test fails on purpose. The starter's teaching checks fail by design.

## The start of the run

Everything in Run 5's "The final rerun" except the two exports, which are not part of Run 6, was rerun before any edit, in its bracket and forms:
- every game test exited 0 with Run 5's counts and frame counts;
- RF0–RF4 passed on the author's `progress.json` (`168 99dac845…389402`);
- the solution passed 3/3 on each exercise, and the starter failed 2, 1 and 2, on assertions;
- no current log had a forbidden line.

## Files changed

`git status --short` after `godot --headless --path game --import > logs/run6a_import.log 2>&1` (exit 0):
```
?? logs/
?? sessions/approval-run6a.txt
?? tools/
?? ../scratch-home/
```
- **`tools/make_placeholders.py`**: new, the only file this run added.
  - **Not shipped:** it is outside `game/`.
  - **Writes nothing in `game/`:** the self-test shows it.
  - **Python:** 3, with Pillow 10.4.0, FreeType 2.13.2 and zlib 1.3.1.
- **`HANDOFF.md`**: this file.
- **Outside the repository:** `../scratch-home/placeholder-selftest/`, the self-test's output, which it empties at the start of every run.
- **Logs** (untracked):
  - `logs/run6a_import.log`;
  - `logs/run6a_selftest_2.txt`, the second self-test run.

No game file, test, setting, input-map entry, shader, wrapper, `teach/` file, `CHANGE-BRIEF.md` or `CLAUDE.md` changed. `sessions/approval-run6a.txt` is the author's.

## What the script does, as built

The docstring at the top of `tools/make_placeholders.py` is the reference; this is its summary.
```
python3 tools/make_placeholders.py game/content/<level_id>/art/placeholders.json          # write missing placeholders
python3 tools/make_placeholders.py --check game/content/<level_id>/art/placeholders.json  # write nothing
python3 tools/make_placeholders.py --self-test                                            # only ../scratch-home/placeholder-selftest/
```

### The manifest
It follows R5.2's decision 1. Each asset row:

| Key | Rule |
|---|---|
| `name` | matches `^(ENV\|PROP\|ENEMY\|CHAR)-[A-Z0-9]+(-[A-Z0-9]+)*$`; unique in the manifest. Refused if a file with that stem already exists under `game/content/` outside the manifest's own folder |
| `kind` | `ENV`, `PROP`, `ENEMY` or `CHAR`, equal to the name's prefix |
| `game_size` | two positive numbers, in game px |
| `density` | 1 or 2. Texture size = `game_size` × `density`: whole numbers, 16–4096 px a side |
| `origin` | two whole numbers, in texture px, inside the canvas |
| `shape` | `rect`, `ellipse`, `triangle`, `capsule`, `tile` or `backdrop` |

Every key is required and no other key is allowed, at the top level and in each row.

**Rules R5.2 does not spell out:**
- **Tile width:** a `tile`'s texture width must be a multiple of 32 px, the stripe period, so its stripes repeat without a seam. R5.2's self-test names this case without a number. Level 1's ground tile, 440 px (220 game px), is refused: a session uses 448 (224 game px) or 416 (208).
- **Where a manifest may live:**
  - inside `game/`, only at `game/content/<level>/art/placeholders.json`, with `<level>` the manifest's own `level`;
  - outside `game/`, only outside `assignment-10/` altogether, so the script can never write into `tools/`, `scripts/` or similar.
- **The order of the checks:** the whole manifest is validated before any file is written.
- **The level list:** `level` is checked against the ids that a regex finds in `game/app/levels.gd`. Godot is not run.

### The style
R5.2's decision 3, as drawn:
- **Background:** RGBA, transparent outside the shape. Sprite shapes are drawn 8 px inside the canvas; `tile` and `backdrop` fill it.
- **Fill:** 16 px diagonal stripes, repeating every 32 px, in two greys per kind:

  | Kind | Greys (RGB) |
  |---|---|
  | ENV | 196 and 176 (low contrast) |
  | PROP | 178 and 128 |
  | ENEMY | 150 and 96 |
  | CHAR | 206 and 150 |

- **Border:** 4 px magenta `#FF00FF` along the shape's outline, made by eroding its mask. On `tile` and `backdrop` it runs along the canvas edge, dashed every 16 px with black.
- **Label:** a white box with a 2 px black border holding `PLACEHOLDER` and the asset's name, in Pillow's default font (`ImageFont.load_default(size=…)`, Aileron Regular through FreeType). It uses the largest size from 32 down to 6 that fits.
  - **On `tile` and `backdrop`:** the label repeats every 512 px, and each box stays at least 16 px inside the left and right edges.
  - **Without FreeType** the script stops: the one style needs that font.
- **Origin:** a cross at `origin`, black over white.
- **What I looked at:** the sample's capsule, triangle, tile and backdrop, as images. A first draft let the backdrop's last label run off the right edge; the label is now moved inside the canvas, and the shas below are from after that fix.

### Writing and checking
R5.2's decision 4, as built:
- **How a placeholder is saved:** rendered in memory, saved with `compress_level=9`, `optimize=False` and no `pnginfo`, written, then read back.
- **What it must be, read back:**
  - the PNG signature;
  - only `IHDR`, `IDAT` and `IEND` chunks, in that order, each with a good CRC, and nothing after `IEND`;
  - RGBA at the texture size;
  - the same bytes as the render.
- **A file that differs from its placeholder** is the real image:
  - if it is a PNG in RGBA at the same size, it is reported `replaced, kept` and never written;
  - anything else fails, naming the asset.
- **`--check`** writes nothing. Each file is `placeholder` (the same bytes), `replaced` (a PNG in RGBA at the same size), or FAIL with its name. A missing file fails.
- **What it prints:** the Pillow, FreeType and zlib versions; then each asset's name, kind, shape, texture size, density, status and SHA-256. A failure exits 1.
- **The same bytes for the same manifest** are promised only with the same Pillow, FreeType and zlib.

## The self-test: both runs

**Command:** `python3 -I tools/make_placeholders.py --self-test`, run twice. Both runs exited 0. The full output of the first run (the second is `logs/run6a_selftest_2.txt`):
```
Pillow 10.4.0, FreeType 2.13.2, zlib 1.3.1 (Python's runtime zlib 1.2.13)
PASS  the guard refuses an output folder inside assignment-10/ (tools/): manifest: output folder /Users/eric/csye7270/course-fork/fall-2026/shuai-z/assignment-10/tools is inside assignment-10/ but not a level's art folder
self-test folder (outside assignment-10/): /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/placeholder-selftest
game/ listed before: 467 files, by SHA-256
Pillow 10.4.0, FreeType 2.13.2, zlib 1.3.1 (Python's runtime zlib 1.2.13)
manifest /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/placeholder-selftest/sample/placeholders.json (level level_1): 6 assets
name                         kind   shape         texture  d  status          sha256
CHAR-SAMPLE-HERO             CHAR   capsule     410 x 386  2  written         440a8c91d7c0bf04bfda2ca31688a090a7dcac611f39645bccb3dc4d87299ff0
ENEMY-SAMPLE-BEETLE          ENEMY  ellipse     358 x 282  2  written         2c5f9f99813591a4a6093b0dcda88d7a2c81cab8afec60cd0d5032b885f1dc12
PROP-SAMPLE-STAND            PROP   rect        184 x 186  2  written         d7972a4e2ead1589374ca9f4e80ba80e0dbc74c58478d7c06585a890b1e482e0
ENV-SAMPLE-SPIKES            ENV    triangle    236 x 152  2  written         f6d9b57e145d23d55d2703573e8408b99c94fd7db7513965ca13fa0d53333d62
ENV-SAMPLE-GROUND-TILE       ENV    tile        448 x 676  2  written         54eb8cf985efbf129d49d367cf9de19df9a4b4beca5c824b2ce700113c5cab66
ENV-SAMPLE-SKY               ENV    backdrop  1920 x 1080  1  written         99e6684202aa55f58164707a5a6317f98c28715268594524e86b1800c39ce661
PASS  the sample manifest writes all 6 placeholders, each checked after writing
PASS  two renders in memory of every sample asset are byte for byte the same
PASS  a second run on the same manifest finds every file unchanged, with the same SHA-256
PASS  a second folder from the same manifest gets the same SHA-256 for all 6 files
PASS  damaged manifest: a lowercase name: rejected at row 0, nothing written (row 0 (CHAR-sample-hero): name 'CHAR-sample-hero' does not match ^(ENV|PROP|ENEMY|CHAR)-[A-Z0-9]+(-[A-Z0-9]+)*$)
PASS  damaged manifest: ENEMY- with kind PROP: rejected at row 1, nothing written (row 1 (ENEMY-SAMPLE-BEETLE): kind 'PROP' does not match the name's prefix 'ENEMY')
PASS  damaged manifest: a duplicate name: rejected at row 2, nothing written (row 2 (CHAR-SAMPLE-HERO): name CHAR-SAMPLE-HERO appears twice in the manifest)
PASS  damaged manifest: a game_size that gives a fractional size at density 2: rejected at row 2, nothing written (row 2 (PROP-SAMPLE-STAND): game_size [92.25, 93] x density 2 = 184.5, not a whole number of px)
PASS  damaged manifest: an origin outside the canvas: rejected at row 3, nothing written (row 3 (ENV-SAMPLE-SPIKES): origin [236, 10] lies outside the canvas 236 x 152)
PASS  damaged manifest: an unknown shape: rejected at row 0, nothing written (row 0 (CHAR-SAMPLE-HERO): shape 'star' is not one of ['rect', 'ellipse', 'triangle', 'capsule', 'tile', 'backdrop'])
PASS  damaged manifest: a tile whose width breaks the stripe period: rejected at row 4, nothing written (row 4 (ENV-SAMPLE-GROUND-TILE): tile width 440 px is not a multiple of the stripe period 32 px, so its stripes would show a seam)
PASS  damaged manifest: a missing key: rejected at row 5, nothing written (row 5 (ENV-SAMPLE-SKY): missing keys ['density'], unknown keys [])
PASS  damaged manifest: a level not in the list: rejected at manifest, nothing written (manifest: level 'level_9' is not in game/app/levels.gd's list ['level_1', 'dunes'])
PASS  damaged manifest: a name that already exists under game/content/: rejected at row 3, nothing written (row 3 (ENV-PORTAL): name ENV-PORTAL already exists under game/content/ outside this manifest's folder)
PASS  damaged output: one pixel changed: the placeholder check names PROP-SAMPLE-STAND.png (its bytes differ from the placeholder's render (1 of 34224 pixels differ)); --check says replaced, expected replaced
PASS  damaged output: an added tEXt chunk: the placeholder check names PROP-SAMPLE-STAND.png (has chunks ['tEXt']; only IHDR, IDAT and IEND are allowed; its bytes differ from the placeholder's render); --check says replaced, expected replaced
PASS  damaged output: saved as RGB: the placeholder check names PROP-SAMPLE-STAND.png (is RGB, not RGBA; its bytes differ from the placeholder's render); --check says FAIL, expected FAIL
PASS  damaged output: one pixel short: the placeholder check names PROP-SAMPLE-STAND.png (is 183 x 186, not 184 x 186; its bytes differ from the placeholder's render); --check says FAIL, expected FAIL
PASS  damaged output: a JPEG named .png: the placeholder check names PROP-SAMPLE-STAND.png (is not a PNG (starts with b'\xff\xd8\xff\xe0\x00\x10JF'); is JPEG, not PNG; is RGB, not RGBA); --check says FAIL, expected FAIL
PASS  damaged output: a missing file: the placeholder check names PROP-SAMPLE-STAND.png (does not exist); --check says FAIL, expected FAIL
PASS  a real image of the right size and mode: --check says replaced
PASS  a rerun of the generator reports 'replaced, kept' and leaves it as it was (sha256 40cb2cc1dd58f940ecc02bd5ca23c25b4b849953f5f4b4f98f9df034404815b6)
PASS  game/ listed after: 467 files; changed, added or removed: []
sample SHA-256 (first folder): CHAR-SAMPLE-HERO 440a8c91d7c0bf04bfda2ca31688a090a7dcac611f39645bccb3dc4d87299ff0, ENEMY-SAMPLE-BEETLE 2c5f9f99813591a4a6093b0dcda88d7a2c81cab8afec60cd0d5032b885f1dc12, PROP-SAMPLE-STAND d7972a4e2ead1589374ca9f4e80ba80e0dbc74c58478d7c06585a890b1e482e0, ENV-SAMPLE-SPIKES f6d9b57e145d23d55d2703573e8408b99c94fd7db7513965ca13fa0d53333d62, ENV-SAMPLE-GROUND-TILE 54eb8cf985efbf129d49d367cf9de19df9a4b4beca5c824b2ce700113c5cab66, ENV-SAMPLE-SKY 99e6684202aa55f58164707a5a6317f98c28715268594524e86b1800c39ce661
self-test: PASS
```
- **Across runs:** the second run printed the same 25 PASS lines and the same SHA-256 for all six sample files. Inside each run, a second render, a second run and a second folder also agreed.
- **`--check` on the sample, afterwards:** `python3 tools/make_placeholders.py --check ../scratch-home/placeholder-selftest/sample/placeholders.json` exited 0, with all six `placeholder` and the same shas.
- **Damaged outputs:** two of the six, "one pixel changed" and "an added tEXt chunk", are what a real image could also be (a PNG in RGBA at the right size). So the placeholder check after writing catches them, and `--check` reports them as `replaced`, on purpose. The other four fail both checks.
- **The game listing:** it covers every file under `game/`, `.godot/` included: 467 files, unchanged.

## The final rerun

**The order:**
1. Self-test twice; then the import (exit 0) and `git status --short` (above).
2. `./scripts/run-test.sh test_real_folder_before.tscn 60`.
3. Every suite and the audit as `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh <test> 60`, run as parallel calls; run dust config also at `realtime`; round trip write then read in one call.
4. `cost_scorpions.gd 60 300`, then `cost_effects.gd 60 300`, each alone, scratch form.
5. Scratch `test_user_dir_probe.gd 60` (`FORM: scratch HOME`, `RESULT PASS: 3 checks, 0 failed`), then `test_no_progress_anywhere.tscn 60`.
6. Plain `./scripts/run-test.sh test_menu_end_card.tscn 60`, then `./scripts/run-test.sh test_real_folder_after.tscn 60`.
7. Plain `./scripts/run-test.sh test_user_dir_probe.gd 60`.
8. `GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_emerge.tscn 60`, likewise `test_e2_give_up.tscn` and `test_e3_ledge.tscn`; then the same three with `GODOT_PROJECT=teach/starter`.

**Exit status:** every game test exited 0, the three solution checks exited 0, and the three starter checks exited non-zero, as designed.

**Forbidden lines:** a grep of every current `logs/game_*`, `solution_*` and `starter_*` log, and of `run6a_import.log`, for `SHADER ERROR|SCRIPT ERROR|Failed loading resource|couldn't resolve track|Parse Error|Failed to load script|run-test.sh: FAILED` found **none**.

### The real folder at both ends of the bracket
```
PASS  RF1 the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read  (keys ["progress.json"]; progress.json 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
RESULT PASS: 3 checks, 0 failed
...
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (1 files; changes [])
PASS  RF4 the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before  (keys ["progress.json"]; progress.json before 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402, after 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
RESULT PASS: 3 checks, 0 failed
```

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| clips / states / edges 60 / edges 30 / pin | `RESULT PASS`: 51 / 99 (6933 ticks) / 108 (6517 ticks) / 66 (642 ticks) / 20 (953 ticks) |
| `checks.tscn 60 300` | 141 PASS, `all checks passed` |
| invulnerable tint at 30 / 60 / 144 | 15 PASS each, `all checks passed` |
| slash sparks config / state | `PASS  test_slash_sparks_config: 0 failure(s)` / 14 PASS, `all checks passed` |
| run dust config at 60 and realtime | `PASS  test_run_dust_config: 0 failure(s)` each |
| run dust state | 14 PASS, `all checks passed` |
| input map | `RESULT PASS: 4 checks, 0 failed` |
| level flow | `RESULT PASS: 5 checks, 0 failed, 496 frames` |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6, 3, each `RESULT PASS`; frames 125, 89, 110, 808, 136, 395, 777, 518, 412, 652, 241, 1822, 972, 842, 396 (Run 5's) |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193` (unchanged) |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, each `RESULT PASS` |
| round trip write, then read | `RESULT PASS: 1 checks`, then `RESULT PASS: 2 checks` |
| guard | `RESULT PASS: 4 checks, 0 failed` |
| game best / pause / title / unwritable | 4 (386 frames) / 2 (239) / 5 (216) / 2 (176), each `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 (123 frames) / 7 (203 frames), each `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1307 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | `FORM: scratch HOME`, then `FORM: real HOME; this run writes nothing`; `RESULT PASS: 3 checks, 0 failed` each |
| `test_no_progress_anywhere` | `PASS  NP2 no progress.json or progress.json.tmp anywhere in it  (found [])`, `RESULT PASS: 2 checks, 0 failed` |
| `cost_scorpions.gd 60 300` | `PASS  budget: 0.0043 ms per scorpion per frame (at most 0.0047) <= 0.05 ms, at 8 scorpions CHASING, view off` |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0066 ms (ranges apart); effect_b − game_off_running +0.0014 ms (overlap); effect_b − game_off +0.0006 ms (overlap) |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL: 3 checks, 2 failed` (E1.2, E1.3) / `1 failed` (E2.3) / `2 failed` (E3.2, E3.3), each on an assertion, as designed |

**Against Run 5:** every count and frame count matches. The cost figures move between runs, as at every gate.

## `ERROR:` and `WARNING:` lines, and what they mean

- **`ERROR: N resources still in use at exit`** (N from 2 to 8), with `WARNING: N ObjectDB instances were leaked at exit`: exit-time noise, as at every earlier gate. The wrapper does not match it.
- **`ERROR: Progress.record: level_9 is not in the level list`**, in `test_save_write`: WR6 checks it on purpose.
- **`WARNING: Progress: …`**, in the save tests: the save module's warnings for the corrupt, newer and unwritable fixtures those tests set up (S5–S8).
- **`WARNING: Exponent too high`**, in `test_save_read`: RD2.16's out-of-range number fixture, as at every gate since Run 2a.
- **`logs/run6a_import.log`** has no `ERROR:` line.

No other `ERROR:` line appears in any current log.

## How a level session uses the contract

For a session building one level, `<id>`, in its own worktree (brief D6; R5.4). 6b will add the walk test's steps here.

**The placeholder art (from Run 6a):**
1. **Put the level in the list.** Add `<id>` to `game/app/levels.gd`'s `LIST`, where the brief's order says (R5.4, decision 7). The script refuses a manifest whose `level` is not in the list.
2. **Write the manifest**, `game/content/<id>/art/placeholders.json`:
   ```json
   {"format": "walker-rudy.placeholders", "version": 1, "level": "<id>",
    "assets": [{"name": "ENEMY-BEETLE-WALK-A", "kind": "ENEMY", "game_size": [179, 141],
                "density": 2, "origin": [179, 269], "shape": "ellipse"}]}
   ```
   - **One row per image.** Its `name` is the file name your real image will have.
   - **Size:** start from the nearest Level 1 asset (brief R5.1):

     | Like | Texture px | Density |
     |---|---|---|
     | goblin | 358×282 | 2 |
     | Rudy | 410×386 | 2 |
     | waystone | 212×248 | 2 |
     | portal | 624×196 | 2 |
     | pickup | 184×186 | 2 |
     | spikes | 236×152 | 2 |
     | a full-screen backdrop | 1920 or 2046 × 1080 | 1 |

     `game_size` is texture px ÷ density.
   - **Ground tiles:** a tile's texture width must be a multiple of 32 px, for example 448×676 at density 2, not Level 1's 440.
   - **Another size:** give the one-line reason in your own `HANDOFF.md`, since the manifest takes no extra keys.
   - **`origin`:** the point your `Sprite2D`'s offset is set from: the soles for a character or enemy, the middle for a pickup. Set the offset from it once; it stays right when the real image arrives.
3. **Run the script** from the assignment folder:
   `python3 tools/make_placeholders.py game/content/<id>/art/placeholders.json`. It must exit 0, with every row `written`.
   - Keep its printed table, with the versions and each file's SHA-256, for your `HANDOFF.md`.
   - Running it again is safe: unchanged files stay as they are, and it never overwrites a file that differs from its placeholder.
4. **Import once:** `godot --headless --path game --import`.
5. **Mipmaps** (R5.2, the author's choice). Set `mipmaps/generate=true` in the `.import` file of every placeholder of kind ENEMY, PROP, CHAR, or ENV other than a `backdrop`; leave backdrops false. Then import once more.
   - This matches Level 1's sprites and ground tile; its full-screen pictures leave mipmaps off.
   - Check it with `grep -L "mipmaps/generate=true" game/content/<id>/art/*.png.import`: the list should hold only the backdrops.
6. **Use the PNGs in your scene** by path, as Level 1 uses its art.
7. **What to commit:** the manifest, the PNGs and their `.png.import` files. Then `git status --short` must show nothing else new from the art. The script, `tools/`, is not yours to change; a new shape, kind or rule needs a dated revision of the brief first.

**When the author's real image arrives:**
1. Save it as PNG, RGBA, at exactly the placeholder's texture size, under the same name, over the placeholder. A JPEG must be converted first.
2. Run `python3 tools/make_placeholders.py --check game/content/<id>/art/placeholders.json`. It must exit 0, with that row `replaced`. It fails, naming the asset, on the wrong size, RGB, a JPEG or a missing file.
3. Import once. The `.import` file should stay as it is, uid and mipmaps included; that is unverified until the first replacement, so read `git diff` on it then.
4. Rerunning the generator afterwards reports `replaced, kept` and leaves the image alone.

**The walk test:** Run 6b adds these steps.

## What the next run may rely on

- **The tool:** `tools/make_placeholders.py` as described above, including `--check` and `--self-test`. Its self-test exits 0 and leaves `game/` unchanged (467 files, by SHA-256).
- **The machine:** Pillow 10.4.0, FreeType 2.13.2 and zlib 1.3.1. The script prints them on every run.
- **The sample's SHA-256s** above are what this machine produces. A level session on the same machine gets the same bytes from the same manifest.
- **The game is as Run 5 left it:** every documented test passes in its bracket with Run 5's counts, and the author's save is unchanged (`99dac845…389402`).
- **Run 6b**, the walk test and the two routes, is not started.

## What is unverified

- **Same bytes on another machine:** different Pillow, FreeType or zlib versions may give different bytes. The script only promises the same bytes for the same versions.
- **A real image dropped over a placeholder:** that it keeps its `.import` file and uid. No real image has been made yet.
- **Mipmaps:** whether a sprite looks the same with mipmaps on or off at half scale was not looked at in the game. R5.2 records the setting as the author's choice.
- **How placeholders look in the game:** no level uses them yet. They were only looked at as image files, so how they read behind Rudy at game scale, and in a film, is unchecked.
- **The cost scripts** ran once each, not in three fresh processes.
