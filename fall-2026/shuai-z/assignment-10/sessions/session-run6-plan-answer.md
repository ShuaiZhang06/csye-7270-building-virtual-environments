I've rerun everything and read what the task touches. Nothing is edited yet. Below is the plan for 6a and 6b.

## The start rerun: clean

Every test HANDOFF.md lists ran in its bracket and form: `test_real_folder_before` plain first; every suite, the audit and both cost scripts under the scratch `HOME`; `test_user_dir_probe` and `test_no_progress_anywhere` under it; then plain `test_menu_end_card`, `test_real_folder_after` and `test_user_dir_probe`; then the six teaching checks.

- **Game tests:** every one exited 0 with Run 5's counts and frame counts, read from the logs:
  - clips 51, states 99 (6933 ticks), edges 108 (6517 ticks) and 66 at 30 fps (642), pin 20 (953);
  - checks 141 PASS, `all checks passed`; tint 15 PASS at 30, 60 and 144 fps; sparks config, 0 failures, and state, 14; dust config 0 failures at 60 and realtime, and state, 14;
  - input map 4; level flow 5 (496 frames); R1–R15 3/3/4/7/2/2/3/4/3/2/3/3/9/6/3, with the same frames;
  - levels list 5; save read, newer, write, unwritable 20/3/6/3; round trip 1 then 2; guard 4; game best, pause, title, unwritable 4/2/5/2; probe 8; menus 9/7/9; NP 2.
- **The audit:** `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, unchanged.
- **Your save:** RF1–RF4 pass, and your `progress.json` is unchanged (`168 99dac845…389402`).
- **Costs:**
  - scorpions: `0.0047 ms per scorpion per frame (at most 0.0071) <= 0.05`;
  - effects: A +0.0072 ms and B +0.0020 ms. This run's ranges for effect A overlap, where Run 5's were apart. That is cost noise: the script asserts nothing.
- **Teaching checks:** the solution passes 3/3 on each exercise. The starter fails E1.2 and E1.3, then E2.3, then E3.2 and E3.3, each on an assertion.
- **Forbidden lines:** none in any current top-level log. Two old logs in `logs/gate-run3b/` have them; those were Run 3b's planned failures and are not current.

---

## 6a: the placeholder-art script

**New files:** `tools/make_placeholders.py` only. It is outside `game/`, so it never ships, and it makes no level art in this run.

**Invocation** (docstring as in `pack_rudy_sheet.py`, run from this folder):
```
python3 tools/make_placeholders.py game/content/<level_id>/art/placeholders.json   # write any missing PNGs, print SHA-256s
python3 tools/make_placeholders.py --check game/content/<level_id>/art/placeholders.json
python3 tools/make_placeholders.py --self-test                                       # writes only to ../scratch-home/placeholder-selftest/
```

### The input: one manifest per level
The manifest is `game/content/<level_id>/art/placeholders.json`, in the same folder as the PNGs it makes and next to the level's scene. It is JSON, like `env.json` and `props.json`:
```json
{"format": "walker-rudy.placeholders", "version": 1, "level": "level_2",
 "assets": [
  {"name": "ENEMY-BEETLE-WALK-A", "kind": "ENEMY", "game_size": [179, 141], "density": 2,
   "origin": [179, 269], "shape": "ellipse"},
  {"name": "ENV-ASH-GROUND-TILE", "kind": "ENV", "game_size": [220, 338], "density": 2,
   "origin": [0, 0], "shape": "tile"}]}
```
- **Order:** the rows are drawn in list order.
- **Required keys:** every key is required, and an unknown key fails.
- **`level`** must be in `game/app/levels.gd`'s `LIST`. The script reads that file as text and finds the ids with a regex. It does not run Godot.

### Names
- A name matches `^(ENV|PROP|ENEMY|CHAR)-[A-Z0-9]+(-[A-Z0-9]+)*$`, and its prefix must equal its `kind`.
- The file is `<name>.png` beside the manifest, and that file name is the one your real image will have.
- Names must be unique within the manifest. The script also refuses a name that already exists anywhere under `game/content/`, so it never shadows Level 1's or Rudy's art.
- Real images must then be PNGs too. Level 1's sky was a JPEG, so a backdrop replacement has to be saved as PNG under the placeholder's name.

### Sizes
- **The rule:** texture size = `game_size × density`, and both parts must be whole numbers.
  - density 2 for characters, enemies, props and ground pieces (GDD: "frames stored at twice game size and drawn at half scale");
  - density 1 for full-screen backdrops and cards (`sky_castle` 2046×1080 and `endcard` 1920×1080 are at 1).
- **Choosing a size:** a level session starts from the nearest measured Level 1 asset:

  | Kind of asset | Level 1 asset | Texture px | Density |
  |---|---|---|---|
  | enemy of goblin size | goblin | 358×282 | 2 |
  | waystone, portal, pickup or spikes | the Level 1 piece itself | 212×248, 624×196, 184×186, 236×152 | 2 |
  | Rudy-sized character (a villager) | Rudy's canvas | 410×386 | 2 |
  | ground tile | `ground_tile` | 440×676 (220×338 game px) | 2 |
  | backdrop | sky | 1920 or 2046 wide × 1080 | 1 |

  It may choose another size, with a one-line reason in the manifest's `about`.
- **`origin`** (texture px, inside the canvas) is the point the level's `Sprite2D` offset uses. The session sets the offset once, and it stays right when the real image arrives.
- **Limits:** the script asserts at most 4096 px on each side.

### The one style
The same in every session, with no per-level colours. The level's palette belongs to the real art.

- **Transparency:** RGBA, transparent outside the shape. The shape is drawn 8 px inside the canvas; `tile` and `backdrop` fill the whole canvas.
- **Shapes:** `rect`, `ellipse`, `triangle` (spikes), `capsule` (characters), `tile` and `backdrop`.
- **Fill:** one flat grey per kind, with 45° diagonal stripes of 16 px, in mid grey over light grey. ENV gets low-contrast stripes, so Rudy's outline stays readable against a placeholder backdrop.
- **Border:** a 4 px magenta (`#FF00FF`) border around the shape, the colour everyone reads as "missing texture". It is magenta-and-black dashed on `tile` and `backdrop`.
- **Label:** a white box with a black border, holding two lines: `PLACEHOLDER` and the asset's name, plus a small cross at `origin`. `backdrop` and `tile` repeat the label every 512 px.
- **Font:** Pillow's built-in `ImageFont.load_default(size=…)`. It is embedded in Pillow and needs no network access.
  - **Unverified:** in Pillow 10.4, a scalable default font needs FreeType. My check of that needed an approval it didn't get.
  - **6a's first step** prints `PIL.features.version('freetype2')` and the font's `getname()`.
  - **Fallback:** without FreeType, the script uses the fixed bitmap default font, scaled up by nearest-neighbour, and says so in its output.
- **Seamless tiles:** for `tile`, the stripe period must divide both sides, and the script asserts it.

### Output and determinism
- **How it saves:** `Image.save(path, "PNG", compress_level=9, optimize=False)`, with no `pnginfo`. With nothing passed, Pillow's PNG writer adds no `tIME`, `tEXt` or `pHYs` chunk, as far as I know. This is unverified here, so the output check proves it from the file itself instead of trusting it.
- **What it prints:** after writing, it reads every file back and prints `name, size, density, sha256`.
- **How determinism is shown:** in the self-test (below).
- **Its limit:** the same bytes are promised only for the same Pillow, zlib and FreeType versions, so the script prints all three. A different machine may give different bytes.

### Assertions, in normal use
- **Manifest:**
  - `format` and `version` are as above;
  - every key is present and nothing extra;
  - every name matches its kind, and no name is a duplicate;
  - `level` is in the list;
  - sizes are whole and within limits, and each `origin` is inside its canvas;
  - every `shape` is known.
- **Each output:**
  - the file starts with the PNG signature;
  - its chunks are only `IHDR`, `IDAT` and `IEND`, which the script parses itself;
  - it is RGBA at the expected size;
  - its bytes are identical to a fresh render.
- **Never overwrite real art:** a file that is already there and differs from the placeholder's bytes is reported `replaced, kept` and is never overwritten.
- **`--check`:** each file is either:
  - `placeholder` (identical bytes), or
  - `replaced`: a real image that is a PNG, RGBA, at the same size.

  Anything else, such as the wrong size, RGB, a JPEG, or a missing file, fails with the asset's name and exits 1.

### `--self-test`
It writes only under `../scratch-home/placeholder-selftest/`, and refuses any folder inside the repository. It must show the following.

- **The control passes:** a sample manifest with every shape and kind is rendered twice. The two renders must be byte-identical.
- **Damaged manifests are each rejected, naming the row:**
  - a lowercase name;
  - `ENEMY-` with kind `PROP`;
  - a duplicate name;
  - an odd `game_size` at density 2 that gives a fractional size;
  - an origin outside the canvas;
  - an unknown shape;
  - a tile whose width breaks the stripe period;
  - a missing key;
  - a level not in the list;
  - a name that already exists in `game/content/`.
- **Damaged outputs are each caught:**
  - one pixel changed;
  - an added `tEXt` chunk;
  - the image saved as RGB;
  - the size one pixel short;
  - a JPEG renamed `.png`;
  - a missing file.
- **Replacement rules:**
  - a "real image" of the right size and mode is reported `replaced` by `--check`;
  - a rerun of the generator leaves it untouched, by its SHA-256.
- **Nothing in `game/` changes:** the self-test lists every file under `game/` by SHA-256 before and after, and they must match.

### What a level session then commits
- the manifest;
- the PNGs;
- their `.import` files from one `godot --headless --path game --import`.

`git status --short` must then show nothing else new. The import gives Godot's default import settings. Level 1's `.import` files have `mipmaps/generate=true`, which is not the default; the placeholders do not copy that. When your image replaces a PNG, its `.import` and uid should stay as they are. That is unverified until then.

---

## 6b: the level-walk test

**New files:**
- `game/tests/test_level_walk.tscn` and `test_level_walk.gd`, which extends `save_game_test.gd` for its tick counter, save fixture, `key()` with both codes, `place()` and `check()`;
- `game/tests/level_routes/level_1.json` and `level_routes/dunes.json`;
- the `.uid` files the import creates.

No game file changes.

### The route: data per level, not inferred
`checks.gd`'s `_run_route` decides when to jump by reading the level's internals: `GroundSegment` sizes, `Spikes.WIDTH` and `Goblin.dead`. Every new obstacle (beetles, crumbling ledges, vines, quicksand) would mean a session editing the shared walker, which breaks "never touch one another's files". It also reads members that brief section 2 doesn't list.

**I propose a route file per level id:** `game/tests/level_routes/<id>.json`. It ships nowhere, because `tests/*` is excluded from the pack. The format:
```json
{"level": "dunes", "about": "...", "max_ticks": 1500,
 "steps": [ {"keys": ["D"], "until": {"x_at_least": 3980}, "limit": 600},
            {"keys": ["D", "SPACE"], "until": {"ticks": 3}},
            {"keys": ["D"], "until": {"on_floor": true, "x_at_least": 4300}, "limit": 120},
            {"keys": ["D"], "until": {"complete": true}, "limit": 300} ]}
```
- **Keys:** a step holds exactly its `keys` (presses new ones, releases dropped ones), chosen from A, D, W, SPACE, J, X, LEFT, RIGHT and UP, each sent with both codes. Esc, Enter and the F-keys are not allowed in a route.
- **Conditions:** `x_at_least`, `x_at_most`, `ticks`, `on_floor` and `complete`. The walker reads Rudy's position and `is_on_floor()` and `Main.state`. It never places him after the start.
- **Failures:**
  - a step that misses its `limit` fails, naming the id, the step and Rudy's position;
  - so do a death (`Main.state` DYING) and `max_ticks`.
- **A level with no route file fails, naming its id.** It is never skipped.
- **New conditions:** a session that needs one stops and asks, because the walker is shared.

**Unknown until 6b runs:** whether the dunes' route can pass all four scorpions unhurt. They are deterministic at a fixed 60 fps and fixed seeds, so a fixed route is repeatable. **The test requires no death; hits are printed, not asserted.** If you want "unhurt", say so and I'll pin `hearts == 3` at the circle.

### How the walk goes (one process, timeout 300 s)
**Fixtures, printed:**
- the save path, set with `Progress.use_path()` to `../scratch-home/save-tests/level-walk/progress.json` in an emptied folder;
- `Main.level_path = ""` and `title_shown = false`.

**Checks:**

| ID | Asserts | Expected value from |
|---|---|---|
| LW0 | the list is not empty; every id has a route file | `Levels.LIST` |
| LW1.`<id>` | the listed scene, instantiated, has `StartPoint` (Marker2D), `Bounds/Right` (Node2D), `Enemies` with every child having `reset()`, `Waystone` (Waystone), `Portal` (Portal) and `SwordPickup` (SwordPickup). It runs before the level is played; on a failure that level is not played in Main | `main.gd:95-97, :117-120, :264, :281` |
| LW2.`<id>` | the route reaches COMPLETE with no DYING, within `max_ticks`, from the opening with 3 hearts | route file |
| LW3.`<id>` | the file's `best_seconds` for the id = the test's own ticks / 60; the card's time line is exactly `Time X s · Best X s · New best` with X = `%.2f` of that | S10; Revision 2, F (first completion in an empty save → written) |
| LW4.`<id>` | the card's visible lines are exactly `Level complete`, the time line, then `Press Enter to go on`, or on the last id `Press Enter to return to the title` | Revision 2, F; the list's last entry |
| LW5.`<id>` | Enter (pressed once, after checking the card shows): the reload runs the next id's scene, in PLAYING, with 3 hearts and no title; after the last, TITLE over `level_1.tscn` with New journey focused | D4; `Levels.LIST` order |

- **The chain:** the walk starts on the title, checks that New journey has focus, presses Enter, and walks Level 1. Each Enter on a card then brings the next level, which the walk plays in that reloaded Main. That is the real chain, as a player meets it.
- **After a failed level:** the next level still gets its own verdict. The walk starts a fresh Main on it, in play, printed as a `FIXTURE:`, and that level's LW5 fails as "not reached".
- **Count today:** 1 + 5 × 2 = **11 checks**.
- **What it reads:** `Main.state`, `get_tree().paused`, the HUD's visible labels and the focus owner, the level's scene file, the save file, Rudy's position, hearts and `is_on_floor()`, and `Levels`. It never calls a handler or reads a `_` member.
- **Where it runs:** under the scratch `HOME`, inside the bracket. NP2 does not search `save-tests/`, so it stays valid.

### How a level session adds its level
1. One entry in `levels.gd`'s `LIST` (the level contract).
2. Its own `level_routes/<id>.json`.
3. Its own scene and art folder.

The walk test's code doesn't change, and no other level's route or files are touched. Adding `level_2` between the two also re-checks Level 1's Enter, which now leads to Level 2. LW5 follows the list, so it needs no re-pin. R13, L2 and the other dunes-after-Level-1 rows still do, as brief section 9 says.

### The mutations for your gate, in a copy outside the repository
Each must make the test exit 1, naming the id:
1. the dunes' `Portal` renamed → LW1.dunes;
2. the dunes route's jump step removed → LW2.dunes, with a death in the gap;
3. `_go_on_from_card()` keeping `level_path` (Enter replays the level) → LW5.level_1;
4. `_play_ticks` also counting in COMPLETE → LW3;
5. a third list entry with no route file → LW0, naming it;
6. the two card Enter strings swapped in `_end_card_lines` → LW4.

---

## At the end of each part
1. Import once, then run `git status --short`, and list every new file, `.uid` and `.import`.
2. Rerun everything above in the same bracket and forms, plus the self-test (6a) or the new test (6b).
3. Write HANDOFF.md as Run 5's, with a new section, "How a level session uses the contract", step by step:
   1. add the list entry;
   2. write `placeholders.json` and run the script;
   3. import once and commit the PNGs, `.import` files and manifest;
   4. build the scene with the six nodes;
   5. write the route;
   6. run `test_level_walk.tscn` under the scratch `HOME`, inside the bracket.

   Done means LW0–LW5 pass for every id and every other suite keeps its count.

## What must not change
Everything in brief section 8, plus:
- every game file, every existing test and assertion, and the audit;
- S1–S10, the menus and the end card;
- `export_presets.cfg`, the input map, `scripts/run-test.sh`, `game/shaders/` and `teach/`;
- `CHANGE-BRIEF.md` and `CLAUDE.md`.

If a level can't be walked without changing a game file, I stop and tell you.

## Decisions your dated revision should record
1. The manifest: its path, format and keys, and the four prefixes tied to `kind`. Real images must be PNG, RGBA, at the same size.
2. The size rule (`game_size × density`; density 2 for sprites and tiles, 1 for backdrops) and the table of Level 1 sizes to start from.
3. The one style: the 16 px grey stripes, the 4 px magenta border, the `PLACEHOLDER` and name label, Pillow's default font, and the shapes.
4. Byte-for-byte determinism, promised only for the same Pillow, zlib and FreeType versions. The script never overwrites a file that differs from its placeholder, and `--check` accepts a real replacement.
5. Routes are data: one `game/tests/level_routes/<id>.json` per level, in the step and condition format above. A missing route fails. A new condition kind needs a revision.
6. LW0–LW5 as the definition of "walks any level in the list". **No death required, hits only printed** (or "unhurt", if you choose it). The walk is one chained process starting from the title, with a fresh-Main fallback after a failed level.
7. A level session's whole footprint: one list entry, one route file, its own scene and art folder. Plus the existing re-pin rule for the Level 1 → next-level rows.

**Unverified so far:**
- FreeType and the default font's name in this Pillow (6a's first step);
- that Pillow adds no extra PNG chunk (proven per file by the chunk check);
- whether a dunes route can avoid every hit;
- that replacing a PNG leaves its `.import` unchanged.

Waiting for your approval of 6a before any edit.