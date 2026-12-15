# Run 5 plan: the export

## The start: every test HANDOFF.md lists passes

I ran everything in HANDOFF.md's "The final rerun", in the same order and forms. Nothing failed.

- **Bracket open** (plain `HOME`): RF0–RF2 pass, with `progress.json 168 99dac845…389402`.
- **Earlier layers** (scratch `HOME`): clips 51, states 99, edges 108 at 60 and 66 at 30, pin 20, `checks` 141 PASS with `all checks passed`, tint 15 at each of 30, 60 and 144. Slash sparks config and run dust config (60 and realtime) print `0 failure(s)`; sparks state and dust state have 14 PASS each.
- **Pins and rules:** input map 4, level flow 5 (496 frames). R1–R15 have 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6 and 3 checks, each with Run 4's frame count. The audit's digest is `sha1 3793a39b6d0533e388e9a8d72abb973856f16193`.
- **Save and menus:** levels 5, save read 20, newer 3, write 6, unwritable 3, round trip 1 then 2, guard 4, game best 4, pause 2, title 5, game unwritable 2, probe 8, menu title 9, menu pause 7, end card 9 (1307 frames) under the scratch `HOME` and again under the plain one.
- **Costs:**
  - scorpions: `PASS budget: 0.0042 ms per scorpion per frame (at most 0.0044) <= 0.05 ms`;
  - effects: effect_a +0.0051 ms, effect_b +0.0024 ms over running and +0.0019 ms over off.
- **HOME probe:** passes under the scratch `HOME` and then under the plain one. NP2 finds `[]`.
- **Bracket close:** `RF3 … (1 files; changes [])`, and RF4 shows the same `168 99dac845…` before and after.
- **Teaching checks:** the solution passes 3/3 on each exercise. The starter fails on assertions only: E1.2 and E1.3, E2.3, E3.2 and E3.3.
- **Logs:** no current log has a forbidden line. The only `ERROR:` lines are `N resources still in use at exit` and WR6's deliberate `Progress.record: level_9 is not in the level list`.

## What this run changes, and nothing else

| File | Change |
|---|---|
| `game/export_presets.cfg` | new, written by hand (below) |
| `.gitignore` (this folder) | add `build/` with a one-line comment |
| `HANDOFF.md` | rewritten for Run 5 |
| `../scratch-home/run5/…` | outside the repository: the preset probe (step 1) and a reference copy of the preset as I wrote it, so I can tell whether Godot rewrote it |

No game file, test, project setting, input map, shader, wrapper or `teach/` file changes. `CHANGE-BRIEF.md` and `CLAUDE.md` don't change either.

## Step 1: a preset probe, before the real file

I can't open the editor, and I can't read the Godot binary from this session: `file /opt/homebrew/bin/godot` was refused because it is outside the folder. So Godot itself has to show me the options. All of this runs under the scratch `HOME`, in a throwaway project at `../scratch-home/run5/preset-probe/`. It holds only a `project.godot` (a name and `gl_compatibility`) and an `export_presets.cfg`.

- **P-A, the defaults.** The preset has only `name="Web"` and `platform="Web"`, and its `[preset.0.options]` section is empty. I run `--export-pack "Web" out.zip` and then read the probe's `export_presets.cfg` back.
  - If Godot rewrote it, the rewritten file is 4.7.2's own list of preset keys and Web options with their defaults. That is the evidence for every key in the real file.
  - If Godot did not rewrite it, I say so and the keys stay marked as below.
- **P-B, thread support.** I run `--export-release` in the probe twice, once with `variant/thread_support=true` and once with `=false`. Each run fails on its missing template, and the error names the file it expected.
  - I expect `web_release.zip` with threads on and `web_nothreads_release.zip` with them off. This is from memory of 4.3 and later; I am not sure of it for 4.7.2.
  - If the names differ, the option exists and is honoured.
  - If P-A also lists the key, P-A gives its default.
  - Only the probe's empty template folder under the scratch `HOME` is involved, and nothing is downloaded.
- **If neither tells.** The real file still carries `variant/thread_support=false`, because that is the brief's intent. HANDOFF says thread support is still unconfirmed, and `CLAUDE.md`'s "Unconfirmed" entry stays for you to update.

The real release attempt (step 3) gives a second piece of evidence: the template name in its error shows which variant the real preset asked for.

## `game/export_presets.cfg`: the values I propose

Unless P-A says otherwise, every key is my recollection of the 4.3–4.5 format. **I am not sure any of them is right for 4.7.2.** P-A replaces this list with what 4.7.2 writes, and I keep only my four deliberate choices on top of its defaults: the name, the platform, the export path and the exclude filter.

```ini
[preset.0]
name="Web"
platform="Web"
runnable=true                 ; unsure of the default; it only marks one-click deploy
advanced_options=false        ; 4.3+
dedicated_server=false
custom_features=""
export_filter="all_resources" ; my choice (below); also the default
include_filter=""
exclude_filter="tests/*, previews/*"
export_path="../build/web/index.html"
patches=PackedStringArray()   ; 4.4+, unsure
encryption_include_filters=""
encryption_exclude_filters=""
seed=0                        ; unsure
encrypt_pck=false
encrypt_directory=false
script_export_mode=2          ; my choice (below); I believe 2 is the default

[preset.0.options]
custom_template/debug=""
custom_template/release=""
variant/extensions_support=false
variant/thread_support=false  ; brief section 4; checked in step 1
vram_texture_compression/for_desktop=true
vram_texture_compression/for_mobile=false
html/export_icon=true
html/custom_html_shell=""
html/head_include=""
html/canvas_resize_policy=2
html/focus_canvas_on_start=true
html/experimental_virtual_keyboard=false
progressive_web_app/enabled=false
progressive_web_app/ensure_cross_origin_isolation_headers=true
progressive_web_app/offline_page=""
progressive_web_app/display=1
progressive_web_app/orientation=0
progressive_web_app/icon_144x144=""
progressive_web_app/icon_180x180=""
progressive_web_app/icon_512x512=""
progressive_web_app/background_color=Color(0, 0, 0, 1)
threads/emscripten_pool_size=8   ; unsure whether 4.7.2 has these two
threads/godot_pool_size=4
```

The file has no credentials: the empty encryption key is never written here, and `.godot/export_credentials.cfg` is already ignored through `.godot/`.

**Export filter: `all_resources`.** It ships every resource in the project except what the exclude filter removes, whether or not a scene references it. That is how the dunes ship: `main.gd:110` loads them with `load(level_path)`, and no scene points at them, so a "selected scenes" filter could leave them out. The listing check confirms it: the dunes' scene must be in the pack.

**Exclude filter: `tests/*, previews/*`.**
- No test or preview script has a `class_name`, and no game file names `tests/` or `previews/` (I searched both).
- I am not sure whether 4.7.2 matches the pattern against `tests/…` or `res://tests/…`. The listing decides: any `tests/` or `previews/` entry fails F9, and I stop.

**Script export mode: 2, compressed binary tokens.** I believe this is the editor's default for a new preset, and it is what a release would ship. The listing then shows each script as a `.gdc` file with a `.gd.remap`, so the F9 check maps every `.gd` to its `.gdc`. Neither mode is ever run from the pack in this plan (see the optional check below), so the choice doesn't change what is verified.

## Step 2: the real file, and the order of the run

1. Write the cfg and the `.gitignore` line. Write a reference copy of the cfg to `../scratch-home/run5/export_presets.as-written.cfg`, and record its SHA-256.
2. Import once (`godot --headless --path game --import`), then `git status --short`.
3. Open the bracket with `test_real_folder_before` (plain `HOME`).
4. Run `mkdir -p build/web build/pack`.
5. Run the pack export once, plain `HOME`, saving its full output and exit status: `godot --headless --path game --export-pack "Web" ../build/pack/game.zip`. Then:
   - `git status --short` and `git diff`;
   - `shasum -a 256` and `diff` of `game/export_presets.cfg` against the reference copy, since `git diff` can't show changes to an untracked file;
   - list `game/` for anything new.
6. Run the release attempt once, plain `HOME`, with the same records: `godot --headless --path game --export-release "Web" ../build/web/index.html`, then the same four checks.
7. Read the pack with `unzip -l build/pack/game.zip`, and list `build/`.
8. Run every other suite in HANDOFF's order and forms, including the audit, both cost scripts and the plain-HOME end card.
9. Close the bracket with `test_real_folder_after`. RF3 then shows whether the exports touched the real save folder.
10. Run the plain-HOME probe and the six teaching checks.
11. Grep every current log for forbidden lines and `ERROR:` lines, then write HANDOFF.md.

**One assumption to flag.** As far as I recall, Godot resolves a relative export path against the project folder (`game/`), not the shell's current folder. Then `../build/…` lands in this folder's `build/`. If the files land anywhere else, I stop and report.

## The F9 check: what the listing must show

The pack's contents are predicted from how Godot 4 packs a project. Scenes are expected as `.remap` files pointing to binary `.scn` files under `.godot/exported/`, textures as `.ctex` files under `.godot/imported/`, and `project.godot` as `project.binary`.

**Must ship:**
- the main scene, Level 1 and the dunes' scene;
- the scripts the game runs (18 with a `class_name`, plus `sfx.gd`, `music.gd`, `progress.gd` and `vsync_debug.gd`);
- the scenes and resources they use: `rudy.tscn`, the scorpion, goblin, portal, spikes, waystone and pickup scenes, `hud.tscn`, `rudy_animations.tres`, both effect scenes, `outline.tres`, `hearts_tint.tres` and `default_bus_layout.tres`;
- the three shaders;
- every imported texture (each PNG and JPG has a `.import`);
- `MUS-LOOP.ogg` and the six `SFX-*.wav`.

**Must not ship:** anything under `tests/` or `previews/`.

**Probably ships but isn't needed:** each named, with whether it matters.
- `content/level_1/art/env.json`, `props.json` and `content/rudy/frames/frames.json`. I expect them to ship because Godot 4 treats `.json` as a resource; I am not certain. The game only mentions them in comments. They are small and hold no secrets, so this is **not a problem**.
- The `.uid` files, which I am not sure are packed.

**Probably doesn't ship:** `content/rudy/rig/ATTRIBUTION.md` and `content/rudy/sheet/ATTRIBUTION.md`. They aren't resources, so `all_resources` leaves them out. Nothing breaks, but **the build would ship art without its attribution notes.** That is a decision for you; see the end.

## P4 beside my prediction

| Export | Brief P4 | My prediction |
|---|---|---|
| `--export-pack` | needs no templates; exit 0; a zip of the project's data; `previews/` ships unless excluded, `tests/` doesn't | Exit 0, with progress lines and no `ERROR:` line. The pack-only path never checks for templates. Neither `tests/` nor `previews/` ships, because the filter excludes both. `.json` ships, `.md` doesn't |
| `--export-release` | needs the 4.7.2 Web templates; errors naming the missing template; exits non-zero; leaves no runnable `index.html` | Exit 1. I expect an `ERROR: Cannot export project with preset "Web" due to configuration errors:` line, then `No export template found at the expected path:` naming `…/export_templates/4.7.2.stable/web_nothreads_release.zip`, then a line saying the export failed. `build/web/` stays empty. The wording is from memory |
| Rewrites `export_presets.cfg`? | — | Unsure. If 4.7.2 rewrites it, I report the diff and do not edit it back without asking you |

## Where brief section 4 is incomplete

The brief isn't wrong anywhere I found, but it leaves gaps:
- **The export filter and script mode** are not named. The plan chooses `all_resources` and mode 2. The dunes ship only because of `all_resources`.
- **The ATTRIBUTION notes** would not ship with the build.
- **The export path** is relative, and the brief doesn't say what it is relative to.
- **What a pack proves.** A pack listing shows which files ship, not that they load. Running the game from the pack is the strongest check that needs no templates: `godot --headless --main-pack build/pack/game.zip --quit-after 300`, under the scratch `HOME`, with its log grepped for forbidden lines. I'd recommend it, but it is outside what you asked, so I'll only run it if you say yes.

**The claim this run can support is source-ready, not export-ready.** There are no templates, so no runnable Web build exists, as D2 says.

## Decisions for you before I start

1. Approve the probe in `../scratch-home/run5/`, including its two release attempts with threads on and off under the scratch `HOME`.
2. The ATTRIBUTION files: leave them out of the pack (I recommend this for Run 5 and a note in the README later), or add `include_filter="*.md"` by a dated revision.
3. The optional headless run from the pack: yes or no.