# HANDOFF — Run 5: the export

Claude Code (Claude Opus 5.5) wrote this at the end of Run 5, on 2026-12-15.

**The task.** `CHANGE-BRIEF.md` section 9, Run 5, "The export": `export_presets.cfg`, the pack listing and the release attempt, as section 4 says.

**The author's words:** "按建议批准" ("approve as recommended"), with three decisions, each following the plan's recommendation:
1. the preset probe, P-A and P-B, in `../scratch-home/run5/preset-probe/` under the scratch `HOME`;
2. the two `ATTRIBUTION.md` files stay out of the pack, with no `include_filter`. They are provenance notes for the author's own generated art, not licence notices, and no build is distributed (D2). The README and `SOURCES.md` will carry them later;
3. a headless run of the game from the pack, under the scratch `HOME`, inside the bracket, after both exports.

Run 4's handoff is in git: `git show 67a5aad3:fall-2026/shuai-z/assignment-10/HANDOFF.md`.

**Nothing was committed.**

**Every test passes**, with Run 4's counts, and no test fails on purpose. The starter's teaching checks fail by design.

## The start of the run

Everything in Run 4's "The final rerun" was rerun before any edit, in its bracket and forms. Every game test exited 0 with Run 4's counts and frame counts. RF0–RF4 passed on the author's `progress.json` (`168 99dac845…389402`). The solution passed 3/3 on each exercise, and the starter failed E1.2 and E1.3, E2.3, and E3.2 and E3.3, each on an assertion. No current log had a forbidden line.

## Files changed

`git status --short` after `godot --headless --path game --import` (exit 0), and again at the end of the run, unchanged:
```
 M .gitignore
?? game/export_presets.cfg
?? logs/
?? sessions/approval-run5.txt
?? sessions/prompt-run5.txt
?? sessions/session-run5-plan-answer.md
?? ../scratch-home/
```
- **`game/export_presets.cfg`**: new, written by hand (below).
- **`.gitignore`**: two lines after `.godot/`:
  ```
  # Export output (brief section 4): the pack and the release attempt write here
  build/
  ```
  `build/` does not appear in `git status`, so the rule works. `.godot/export_credentials.cfg` was already ignored by `.godot/`, and none was written.
- **`HANDOFF.md`**: this file.
- **Outside the repository:** `../scratch-home/run5/`, which holds the probe project and a reference copy of the preset, `export_presets.as-written.cfg`.
- **Logs:** `logs/run5_*.log`, which are untracked like every log.

No game file, test, project setting, input-map entry, shader, wrapper or `teach/` file changed. The `sessions/` files are the author's.

## The preset probe (P-A and P-B)

The probe is a throwaway project, `../scratch-home/run5/preset-probe/`, holding a `project.godot` (a name and `gl_compatibility`), an `export_presets.cfg`, and a one-line `probe.gd` added for the second attempt. Every command ran as `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home godot --headless --path ../scratch-home/run5/preset-probe <arguments>`. The editor under the scratch `HOME` prints in Chinese; that is its editor-language setting, not a fault.

### P-A: does a command-line export write the full preset back? **No.**

**First attempt.** The preset had only `name="Web"` and `platform="Web"`, with an empty `[preset.0.options]`. `--export-pack "Web" probe_pack.zip` gave NONZERO EXIT (`logs/run5_probe_pa_pack.log`):
```
ERROR: Couldn't find the given section "preset.0" and key "export_filter", and no default was given.
ERROR: Couldn't find the given section "preset.0" and key "include_filter", and no default was given.
ERROR: Couldn't find the given section "preset.0" and key "exclude_filter", and no default was given.
ERROR: Cannot get keys from nonexistent section "preset.0.options".
...
ERROR: Must select at least one file to export.
ERROR: 保存 ZIP: 导出项目文件失败。   ("Save ZIP: failed to export the project files.")
ERROR: Project export for preset "Web" failed.
```
The file read back exactly as written.

**Second attempt.** I added `export_filter="all_resources"`, `include_filter=""`, `exclude_filter=""`, one option and `probe.gd`. The export exited 0 (`logs/run5_probe_pa_pack2.log`) and stored `res://probe.gdc`, `res://probe.gd.remap`, `res://.godot/global_script_class_cache.cfg`, `res://.godot/uid_cache.bin` and `res://project.binary`. **The file again read back exactly as written.**

**What P-A shows:**
- 4.7.2's command-line export does not fill in defaults, so it cannot show them;
- `export_filter`, `include_filter` and `exclude_filter` are required keys;
- a relative export path resolves against the project folder: `probe_pack.zip` landed in the probe folder;
- with no `script_export_mode` given, scripts ship as `.gdc` plus `.gd.remap`;
- `.uid` files are not packed.

### P-B: thread support. **The option exists, it is honoured, and it defaults to off.**

I ran three release attempts, `--export-release "Web" probe_web/index.html`. Each gave NONZERO EXIT with a template error, and nothing was downloaded:

| `variant/thread_support` | Templates Godot asked for (log) |
|---|---|
| `false` | `…/4.7.2.stable/web_nothreads_debug.zip` and `…/web_nothreads_release.zip` (`logs/run5_probe_pb_threads_false.log`) |
| `true` | `…/4.7.2.stable/web_debug.zip` and `…/web_release.zip` (`logs/run5_probe_pb_threads_true.log`) |
| absent | `…/web_nothreads_debug.zip` and `…/web_nothreads_release.zip` (`logs/run5_probe_pb_threads_absent.log`) |

The error with `true`, pasted:
```
ERROR: Cannot export project with preset "Web" due to configuration errors:
在预期路径处未找到导出模板：
/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library/Application Support/Godot/export_templates/4.7.2.stable/web_debug.zip
在预期路径处未找到导出模板：
/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library/Application Support/Godot/export_templates/4.7.2.stable/web_release.zip

   at: _fs_changed (editor/editor_node.cpp:1401)
ERROR: Project export for preset "Web" failed.
   at: _fs_changed (editor/editor_node.cpp:1417)
```
(`在预期路径处未找到导出模板` is "No export template found at the expected path", the same line the plain-HOME run prints in English below.)

**Thread support, the finding:**
- 4.7.2's Web preset has `variant/thread_support`. Changing it changes which template the export needs, so the exporter reads it.
- Its default is off: a preset without the key needs the `nothreads` templates.
- The real preset sets it to `false`, and the real release attempt asked for `web_nothreads_*`.
- That is brief section 4's intent: no thread support, so no cross-origin isolation headers are needed. Whether the page then runs without them in a browser is still unverified, because there is no build (D2).
- The strings in the binary (the author's hint) show the names exist. P-B shows which template the exporter asks for. Neither shows how the template itself behaves.

## `game/export_presets.cfg`, in full

SHA-256 `9233b9f77ae17d92b1b341a73c1fc8ed2f26f31cc30d463ca6d025422c13df67`, identical to `../scratch-home/run5/export_presets.as-written.cfg`.
```ini
[preset.0]

name="Web"
platform="Web"
runnable=true
advanced_options=false
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter="tests/*, previews/*"
export_path="../build/web/index.html"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.0.options]

custom_template/debug=""
custom_template/release=""
variant/extensions_support=false
variant/thread_support=false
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
threads/emscripten_pool_size=8
threads/godot_pool_size=4
```

**What each key rests on.** P-A did not write the preset back, so as approved the file is the plan's proposal, unchanged.

| Key | Evidence on 4.7.2 | Default |
|---|---|---|
| `name`, `platform` | the exporter found the preset "Web" on platform Web (every run) | — |
| `export_filter`, `include_filter`, `exclude_filter` | **required**: P-A's first attempt errors without them | none |
| `export_path` | resolves against `game/`, as P-A showed and the real run confirmed | — |
| `exclude_filter="tests/*, previews/*"` | the listing has no `tests/` or `previews/` entry | — |
| `variant/thread_support` | **P-B**: the option is honoured | `false`, by P-B |
| `script_export_mode=2` | **unsure.** Godot accepted the file, and scripts ship as `.gdc`. That matches P-A's output with the key absent, so 2 is either the default or produces the same listing. Whether 4.7.2's default is 2, and whether 2 means "compressed" on 4.7.2, is not shown | unknown |
| `runnable`, `advanced_options`, `dedicated_server`, `custom_features`, `patches`, `encryption_*`, `seed`, `encrypt_pck`, `encrypt_directory` | **unsure.** Godot accepted the file with them and printed no error about them. No run shows they exist on 4.7.2 or what they default to | unknown |
| every other `[preset.0.options]` key | **unsure.** Each name is among the strings in the binary (the author's hint), and no export complained. Whether each is a Web preset option, and its default, is not shown; only `variant/thread_support` was tested | unknown |

No key holds a credential. `encrypt_pck=false` and the empty encryption filters mean no key is needed, and none was written.

## The exports: commands, exit status and full output

Both ran once, in the plain form (the real `HOME`), from this folder, inside the bracket (after `test_real_folder_before`, before `test_real_folder_after`), after `mkdir -p build/web build/pack`. The plain-HOME editor prints in English.

### The pack

`godot --headless --path game --export-pack "Web" ../build/pack/game.zip > logs/run5_export_pack.log 2>&1 && echo exit 0 || echo NONZERO EXIT` → **`exit 0`**

The full output (`logs/run5_export_pack.log`). Terminal colour codes are dropped, and the "Storing File" lines are shortened here; the listing below has every file:
```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] savezip | Started Packing (102 steps)
[   1% ] savezip | Storing File: res://.godot/exported/133200997/export-2aae8734aade29f3c41525855833903b-rudy_animations.res
[   2% ] savezip | Storing File: res://app/levels.gdc
  ... one "Storing File" line per entry of the listing below, 173 in all ...
[  97% ] savezip | Storing File: res://.godot/uid_cache.bin
[  97% ] savezip | Storing File: res://project.binary
[ DONE ] savezip
```
The log has no `ERROR:` or `WARNING:` line.

### The release attempt

`godot --headless --path game --export-release "Web" ../build/web/index.html > logs/run5_export_release.log 2>&1 && echo exit 0 || echo NONZERO EXIT` → **`NONZERO EXIT`**

The exact status number was not captured: the allowed form prints only zero or non-zero, and `$?` was refused.

The full output (`logs/run5_export_release.log`), colour codes dropped:
```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

ERROR: Cannot export project with preset "Web" due to configuration errors:
No export template found at the expected path:
/Users/eric/Library/Application Support/Godot/export_templates/4.7.2.stable/web_nothreads_debug.zip
No export template found at the expected path:
/Users/eric/Library/Application Support/Godot/export_templates/4.7.2.stable/web_nothreads_release.zip

   at: _fs_changed (editor/editor_node.cpp:1401)
ERROR: Project export for preset "Web" failed.
   at: _fs_changed (editor/editor_node.cpp:1417)
```
**The only configuration error is the missing templates.** There is no texture-compression error or any other project-configuration error, so no setting needed a decision. The debug template is listed too, although this was a release export: the exporter checks both.

### Did either export write into `game/`? No.

After each export:
- `git status --short` was unchanged (as above);
- `shasum -a 256 game/export_presets.cfg` stayed `9233b9f7…13df67`, the same as the reference copy;
- `git diff` showed only the `.gitignore` change.

So Godot neither rewrote the preset nor wrote any tracked or untracked file in `game/` outside the ignored `.godot/`.

### What is in `build/` after both exports

`ls -laR build`:
```
build/pack:
-rw-r--r--@ 1 eric  staff  9141466 Dec 15 00:27 game.zip

build/web:
(empty)
```
- `build/pack/game.zip`: 9,141,466 bytes, SHA-256 `ac5c79286e21c21c773709cc00aa5868da8d6681d5b30feebb0589dbf27eb9f5`.
- `build/web/` is empty: the release attempt left no `index.html` and nothing else.
- `build/` is ignored by git.

## The pack's listing

`unzip -l build/pack/game.zip`, in full: **173 files, 9,349,707 bytes uncompressed** (9,141,466 bytes as a zip).
```
Archive:  build/pack/game.zip
  Length      Date    Time    Name
---------  ---------- -----   ----
    12253  00-00-1980 00:00   .godot/exported/133200997/export-2aae8734aade29f3c41525855833903b-rudy_animations.res
      897  00-00-1980 00:00   app/levels.gdc
     7407  00-00-1980 00:00   app/main.gdc
     1838  00-00-1980 00:00   .godot/exported/133200997/export-9ff0e1e250cb8fd3ee3097246a3882c4-main.scn
      747  00-00-1980 00:00   app/system_keys.gdc
      603  00-00-1980 00:00   app/vsync_debug.gdc
     3216  00-00-1980 00:00   .godot/exported/133200997/export-83e7fddd9c68a26aeae98e7dd2c54d8f-dunes.scn
   110244  00-00-1980 00:00   .godot/imported/ENEMY-GOBLIN-SQUASH.png-8f07b171b76187fc2ac93f037886870d.ctex
      208  00-00-1980 00:00   content/goblin/frames/ENEMY-GOBLIN-SQUASH.png.import
    63316  00-00-1980 00:00   .godot/imported/ENEMY-GOBLIN-WALK-A.png-62945c99543bf10962911c1ce261be63.ctex
      207  00-00-1980 00:00   content/goblin/frames/ENEMY-GOBLIN-WALK-A.png.import
    57396  00-00-1980 00:00   .godot/imported/ENEMY-GOBLIN-WALK-B.png-95176b2c119f1b53aeeada785e1872d9.ctex
      207  00-00-1980 00:00   content/goblin/frames/ENEMY-GOBLIN-WALK-B.png.import
     2502  00-00-1980 00:00   content/goblin/goblin.gdc
     1373  00-00-1980 00:00   .godot/exported/133200997/export-5a47cea486986eed821020b181d0c755-goblin.scn
  1981592  00-00-1980 00:00   .godot/imported/endcard.jpg-07f229a61c146a34f02d4e9f50de64be.ctex
      195  00-00-1980 00:00   content/level_1/art/endcard.jpg.import
   171552  00-00-1980 00:00   .godot/imported/ENV-PORTAL.png-56b6603f4384495a50e5d04a5a20c73d.ctex
      198  00-00-1980 00:00   content/level_1/art/ENV-PORTAL.png.import
    37526  00-00-1980 00:00   .godot/imported/ENV-SPIKES.png-5bc44de781326fed3023e7b10df91332.ctex
      198  00-00-1980 00:00   content/level_1/art/ENV-SPIKES.png.import
    58410  00-00-1980 00:00   .godot/imported/ENV-WAYSTONE-LIT.png-43001edfb99429da01263c9ce14330c9.ctex
      205  00-00-1980 00:00   content/level_1/art/ENV-WAYSTONE-LIT.png.import
    53786  00-00-1980 00:00   .godot/imported/ENV-WAYSTONE.png-5a235213d2027e75c758a1a228f55742.ctex
      201  00-00-1980 00:00   content/level_1/art/ENV-WAYSTONE.png.import
     2446  00-00-1980 00:00   content/level_1/art/env.json
   359284  00-00-1980 00:00   .godot/imported/fields.png-15a1e94a9ccb34026d22461878ed5f3b.ctex
      195  00-00-1980 00:00   content/level_1/art/fields.png.import
   354926  00-00-1980 00:00   .godot/imported/ground_cliff_left.png-61b7d0ff0b658298aa40eaa1ed2b86b4.ctex
      206  00-00-1980 00:00   content/level_1/art/ground_cliff_left.png.import
   354480  00-00-1980 00:00   .godot/imported/ground_cliff_right.png-383c4acaa9269785460f286d89c1f34e.ctex
      206  00-00-1980 00:00   content/level_1/art/ground_cliff_right.png.import
   375982  00-00-1980 00:00   .godot/imported/ground_tile.png-6dac96bbbecfbb0bd73e09ef30b21800.ctex
      200  00-00-1980 00:00   content/level_1/art/ground_tile.png.import
    58770  00-00-1980 00:00   .godot/imported/PROP-SWORDSHIELD.png-a5adbf6a0743431a65cf725771c61bf2.ctex
      205  00-00-1980 00:00   content/level_1/art/PROP-SWORDSHIELD.png.import
     4905  00-00-1980 00:00   content/level_1/art/props.json
  1472344  00-00-1980 00:00   .godot/imported/sky_castle.jpg-06d4885de1903aa853c4767640f5a91d.ctex
      199  00-00-1980 00:00   content/level_1/art/sky_castle.jpg.import
     1220  00-00-1980 00:00   content/level_1/backdrop.gdc
     1840  00-00-1980 00:00   content/level_1/ground_segment.gdc
     3334  00-00-1980 00:00   .godot/exported/133200997/export-13dc031cfe9833e5040b06eb547f97ac-level_1.scn
     1195  00-00-1980 00:00   content/level_1/portal.gdc
     1297  00-00-1980 00:00   .godot/exported/133200997/export-26f296691ebb4cf6e59a1e515424a547-portal.scn
      369  00-00-1980 00:00   content/level_1/spikes.gdc
     1366  00-00-1980 00:00   .godot/exported/133200997/export-3e4d9af792ed1d1b67cdf76f49ec4fda-spikes.scn
     1778  00-00-1980 00:00   content/level_1/waystone.gdc
     1955  00-00-1980 00:00   .godot/exported/133200997/export-f83da44ff0ddad1be610ec20f5b1af37-waystone.scn
    66976  00-00-1980 00:00   .godot/imported/CHAR-CELEBRATE.png-85b196b3e171e47ee3c62551f70b7866.ctex
      203  00-00-1980 00:00   content/rudy/frames/CHAR-CELEBRATE.png.import
    59524  00-00-1980 00:00   .godot/imported/CHAR-DEFEAT.png-924228705afa83ee8cf9095492751913.ctex
      200  00-00-1980 00:00   content/rudy/frames/CHAR-DEFEAT.png.import
   101384  00-00-1980 00:00   .godot/imported/CHAR-FALL.png-df9bd10de27deb032bc67c420ee47fd5.ctex
      197  00-00-1980 00:00   content/rudy/frames/CHAR-FALL.png.import
   107334  00-00-1980 00:00   .godot/imported/CHAR-HURT.png-c2dfef242baa94ddabf4169f93875b7d.ctex
      197  00-00-1980 00:00   content/rudy/frames/CHAR-HURT.png.import
    54244  00-00-1980 00:00   .godot/imported/CHAR-IDLE.png-b76da4858132401724196b6224a3a453.ctex
      198  00-00-1980 00:00   content/rudy/frames/CHAR-IDLE.png.import
    62622  00-00-1980 00:00   .godot/imported/CHAR-RESPAWN.png-a53a954910a396ca0839acb8f6a98001.ctex
      201  00-00-1980 00:00   content/rudy/frames/CHAR-RESPAWN.png.import
    69248  00-00-1980 00:00   .godot/imported/CHAR-RISE.png-e33d30767dd4249e53941c5451a9b771.ctex
      198  00-00-1980 00:00   content/rudy/frames/CHAR-RISE.png.import
   100030  00-00-1980 00:00   .godot/imported/CHAR-RUN-A.png-1ff6804d93d0d6f68b64d06dd20f46cf.ctex
      199  00-00-1980 00:00   content/rudy/frames/CHAR-RUN-A.png.import
    75176  00-00-1980 00:00   .godot/imported/CHAR-RUN-B.png-47a9d11cc4980a268cf0cc337e696e5f.ctex
      199  00-00-1980 00:00   content/rudy/frames/CHAR-RUN-B.png.import
    91994  00-00-1980 00:00   .godot/imported/CHAR-SWORD-BLOCK.png-411f65368acd82f23725009320fbe9e4.ctex
      205  00-00-1980 00:00   content/rudy/frames/CHAR-SWORD-BLOCK.png.import
   123206  00-00-1980 00:00   .godot/imported/CHAR-SWORD-FALL.png-081857b812183fc575c8061c5a184912.ctex
      204  00-00-1980 00:00   content/rudy/frames/CHAR-SWORD-FALL.png.import
    71844  00-00-1980 00:00   .godot/imported/CHAR-SWORD-IDLE.png-9de4bc1ebe29973cf780a1ecbc3b7a87.ctex
      204  00-00-1980 00:00   content/rudy/frames/CHAR-SWORD-IDLE.png.import
    91704  00-00-1980 00:00   .godot/imported/CHAR-SWORD-RISE.png-e8fbabed531114f752f67c659bbd71b8.ctex
      204  00-00-1980 00:00   content/rudy/frames/CHAR-SWORD-RISE.png.import
   115212  00-00-1980 00:00   .godot/imported/CHAR-SWORD-RUN-A.png-a270f880e91d9a13955003a26b037945.ctex
      204  00-00-1980 00:00   content/rudy/frames/CHAR-SWORD-RUN-A.png.import
    99368  00-00-1980 00:00   .godot/imported/CHAR-SWORD-RUN-B.png-8a8773e45ac691d7cb9aa699726bcd8b.ctex
      205  00-00-1980 00:00   content/rudy/frames/CHAR-SWORD-RUN-B.png.import
   106502  00-00-1980 00:00   .godot/imported/CHAR-SWORD-SLASH.png-27e85d3515c90cdb7f3e4739f73239ef.ctex
      204  00-00-1980 00:00   content/rudy/frames/CHAR-SWORD-SLASH.png.import
     7389  00-00-1980 00:00   content/rudy/frames/frames.json
    36844  00-00-1980 00:00   .godot/imported/slash_arc.png-48e73ac642f6c50b876f2a4b5370c760.ctex
      197  00-00-1980 00:00   content/rudy/rig/slash_arc.png.import
     8346  00-00-1980 00:00   .godot/imported/slash_blade.png-c2ec9cff9a0b284502ee1659e7eac13f.ctex
      200  00-00-1980 00:00   content/rudy/rig/slash_blade.png.import
    83276  00-00-1980 00:00   .godot/imported/slash_body.png-d25ecabc85d668775667dfcdc2503d94.ctex
      199  00-00-1980 00:00   content/rudy/rig/slash_body.png.import
  1374356  00-00-1980 00:00   .godot/imported/rudy_sheet.png-7a38209388081c84a03e120cc13f53f8.ctex
      198  00-00-1980 00:00   content/rudy/sheet/rudy_sheet.png.import
     6318  00-00-1980 00:00   content/rudy/rudy.gdc
     2721  00-00-1980 00:00   .godot/exported/133200997/export-cc1ffe139c7a2eda26a3c1b0f97b9486-rudy.scn
     1558  00-00-1980 00:00   content/rudy/rudy_look.gdc
     5727  00-00-1980 00:00   content/scorpion/scorpion.gdc
     2360  00-00-1980 00:00   .godot/exported/133200997/export-5aa447386fe14e9f0efb767ee71ea01c-scorpion.scn
     2655  00-00-1980 00:00   content/scorpion/scorpion_debug.gdc
      990  00-00-1980 00:00   content/sword_pickup/flying_gear.gdc
     1048  00-00-1980 00:00   content/sword_pickup/sword_pickup.gdc
     1299  00-00-1980 00:00   .godot/exported/133200997/export-1f856c2e29752523b56d1cace34ba9f3-sword_pickup.scn
     1491  00-00-1980 00:00   effects/effects_driver.gdc
     4254  00-00-1980 00:00   .godot/exported/133200997/export-497f14919da08a34023bacf8980b650d-run_dust.scn
     5248  00-00-1980 00:00   .godot/exported/133200997/export-bcc18953d465dade192f6797f03c278e-slash_sparks.scn
    12956  00-00-1980 00:00   .godot/imported/UI-HEART-EMPTY.png-d2decc73f8906647231cd7092c57f180.ctex
      203  00-00-1980 00:00   ui/art/UI-HEART-EMPTY.png.import
      476  00-00-1980 00:00   .godot/exported/133200997/export-d043c62fed375afb145c530937284c53-hearts_tint.res
    16550  00-00-1980 00:00   .godot/imported/UI-HEART-FULL.png-397c2f058730551e82eadafa491c0d3d.ctex
      202  00-00-1980 00:00   ui/art/UI-HEART-FULL.png.import
     5490  00-00-1980 00:00   .godot/exported/133200997/export-bab6eb13998c1d76cbb0c1fb3e7dc228-hud.scn
     6133  00-00-1980 00:00   systems/save/progress.gdc
      691  00-00-1980 00:00   ui/hearts.gdc
      721  00-00-1980 00:00   .godot/exported/133200997/export-19246414aa9fb561ced4b8dce477acec-default_bus_layout.res
     5204  00-00-1980 00:00   ui/hud.gdc
      302  00-00-1980 00:00   shaders/invulnerable_tint.gdshader
    13700  00-00-1980 00:00   shaders/particles_generated.gdshader
     1806  00-00-1980 00:00   systems/art/outline.gdshader
      496  00-00-1980 00:00   .godot/exported/133200997/export-f3d6ae5895b0d01b4306f790c64c5fc9-outline.res
   681535  00-00-1980 00:00   .godot/imported/MUS-LOOP.ogg-9ff7c51a952b395936872ced07ce59e5.oggvorbisstr
      176  00-00-1980 00:00   systems/audio/music/MUS-LOOP.ogg.import
     4279  00-00-1980 00:00   .godot/imported/SFX-HURT.wav-004b86152146343261fb3ee9b4ae5200.sample
      155  00-00-1980 00:00   systems/audio/sfx/SFX-HURT.wav.import
     6031  00-00-1980 00:00   .godot/imported/SFX-JUMP.wav-4589a9895350ae5aacc841a37cbcaa1c.sample
      155  00-00-1980 00:00   systems/audio/sfx/SFX-JUMP.wav.import
    12055  00-00-1980 00:00   .godot/imported/SFX-PICKUP.wav-911f13e8d5b19d3b6f43b5ce34bb083a.sample
      156  00-00-1980 00:00   systems/audio/sfx/SFX-PICKUP.wav.import
    33031  00-00-1980 00:00   .godot/imported/SFX-PORTAL.wav-ab905e6b166db17fbdfc72206b27b785.sample
      156  00-00-1980 00:00   systems/audio/sfx/SFX-PORTAL.wav.import
     6511  00-00-1980 00:00   .godot/imported/SFX-SLASH.wav-39ce1375daa7dbbdfa8d47baabf6f184.sample
      155  00-00-1980 00:00   systems/audio/sfx/SFX-SLASH.wav.import
     6607  00-00-1980 00:00   .godot/imported/SFX-STOMP.wav-4726badee50a280ace5e3e37b5757552.sample
      156  00-00-1980 00:00   systems/audio/sfx/SFX-STOMP.wav.import
     2205  00-00-1980 00:00   systems/audio/music.gdc
     1695  00-00-1980 00:00   systems/audio/sfx.gdc
      108  00-00-1980 00:00   animations/rudy_animations.tres.remap
       37  00-00-1980 00:00   app/levels.gd.remap
       35  00-00-1980 00:00   app/main.gd.remap
       97  00-00-1980 00:00   app/main.tscn.remap
       42  00-00-1980 00:00   app/system_keys.gd.remap
       42  00-00-1980 00:00   app/vsync_debug.gd.remap
       98  00-00-1980 00:00   content/dunes/dunes.tscn.remap
       48  00-00-1980 00:00   content/goblin/goblin.gd.remap
       99  00-00-1980 00:00   content/goblin/goblin.tscn.remap
       51  00-00-1980 00:00   content/level_1/backdrop.gd.remap
       57  00-00-1980 00:00   content/level_1/ground_segment.gd.remap
      100  00-00-1980 00:00   content/level_1/level_1.tscn.remap
       49  00-00-1980 00:00   content/level_1/portal.gd.remap
       99  00-00-1980 00:00   content/level_1/portal.tscn.remap
       49  00-00-1980 00:00   content/level_1/spikes.gd.remap
       99  00-00-1980 00:00   content/level_1/spikes.tscn.remap
       51  00-00-1980 00:00   content/level_1/waystone.gd.remap
      101  00-00-1980 00:00   content/level_1/waystone.tscn.remap
       44  00-00-1980 00:00   content/rudy/rudy.gd.remap
       97  00-00-1980 00:00   content/rudy/rudy.tscn.remap
       49  00-00-1980 00:00   content/rudy/rudy_look.gd.remap
       52  00-00-1980 00:00   content/scorpion/scorpion.gd.remap
      101  00-00-1980 00:00   content/scorpion/scorpion.tscn.remap
       58  00-00-1980 00:00   content/scorpion/scorpion_debug.gd.remap
       59  00-00-1980 00:00   content/sword_pickup/flying_gear.gd.remap
       60  00-00-1980 00:00   content/sword_pickup/sword_pickup.gd.remap
      105  00-00-1980 00:00   content/sword_pickup/sword_pickup.tscn.remap
       49  00-00-1980 00:00   effects/effects_driver.gd.remap
      101  00-00-1980 00:00   effects/run_dust.tscn.remap
      105  00-00-1980 00:00   effects/slash_sparks.tscn.remap
      104  00-00-1980 00:00   ui/hearts_tint.tres.remap
       96  00-00-1980 00:00   ui/hud.tscn.remap
       48  00-00-1980 00:00   systems/save/progress.gd.remap
       36  00-00-1980 00:00   ui/hearts.gd.remap
      111  00-00-1980 00:00   default_bus_layout.tres.remap
       33  00-00-1980 00:00   ui/hud.gd.remap
      100  00-00-1980 00:00   systems/art/outline.tres.remap
       46  00-00-1980 00:00   systems/audio/music.gd.remap
       44  00-00-1980 00:00   systems/audio/sfx.gd.remap
     2975  00-00-1980 00:00   .godot/global_script_class_cache.cfg
     3348  00-00-1980 00:00   .godot/uid_cache.bin
     9393  00-00-1980 00:00   project.binary
---------                     -------
  9349707                     173 files
```

**How the pack is laid out:**
- each scene and `.tres` is converted to a binary `.scn` or `.res` under `.godot/exported/`, with a `.remap` at its own path;
- each script ships as a `.gdc` with a `.gd.remap`;
- each imported texture and sound ships as its `.import` plus the imported file under `.godot/imported/`;
- the three shaders ship as source;
- `project.godot` ships as `project.binary`.

**The count, by kind:** 22 `.gdc` + 22 `.gd.remap` + 36 `.ctex` + 36 texture `.import` + 7 audio files + 7 audio `.import` + 17 exported `.scn`/`.res` + 17 scene and resource `.remap` + 3 shaders + 3 `.json` + 3 project files = 173.

## The F9 check, item by item

| Item | In the pack | Result |
|---|---|---|
| The main scene, `app/main.tscn` | `app/main.tscn.remap` and `export-…-main.scn` | ships |
| Level 1, `content/level_1/level_1.tscn` | `.remap` and `export-…-level_1.scn` | ships |
| The dunes, `content/dunes/dunes.tscn`, loaded only by path (`main.gd:110`) | `.remap` and `export-…-dunes.scn` | ships, because of `all_resources` |
| Every script the game runs: 22 files, `app/` 4, `content/` 12, `effects/` 1, `systems/` 3, `ui/` 2 | 22 `.gdc` files, each with its `.gd.remap`; I checked each name against the source tree | ships, all 22 |
| The other scenes and resources (Rudy, goblin, scorpion, portal, spikes, waystone, pickup, HUD, both effects, `rudy_animations.tres`, `hearts_tint.tres`, `outline.tres`, `default_bus_layout.tres`) | each as `.remap` plus `.scn` or `.res` | ships |
| The three shaders | `shaders/invulnerable_tint.gdshader`, `shaders/particles_generated.gdshader`, `systems/art/outline.gdshader` | ships |
| The imported textures: 36 PNG and JPG files with a `.import` | 36 `.ctex` files, each with its `.import` | ships, all 36 |
| The music, `MUS-LOOP.ogg` | `.import` and `.oggvorbisstr` | ships |
| The six sound effects in `systems/audio/sfx/` | HURT, JUMP, PICKUP, PORTAL, SLASH and STOMP, each `.import` plus `.sample` | ships, all six |
| `tests/` | no entry | **not shipped**, as required |
| `previews/` | no entry | **not shipped**, as required |
| `content/level_1/art/env.json` (2,446 B), `content/level_1/art/props.json` (4,905 B), `content/rudy/frames/frames.json` (7,389 B) | listed | ship but aren't needed: the game names them only in comments. **Not a problem**: 14,740 bytes in all, with art measurements and no secrets |
| `content/rudy/rig/ATTRIBUTION.md`, `content/rudy/sheet/ATTRIBUTION.md` | not listed | **not shipped, by decision** (the author's decision 2) |
| `.uid` files | not listed | not shipped; `.godot/uid_cache.bin` carries the mapping |

**F9 passes.** Everything that must ship is in the pack, and neither `tests/` nor `previews/` is.

## P4: the prediction beside what happened

| Export | Brief P4 | My prediction (plan) | What happened |
|---|---|---|---|
| `--export-pack` | needs no templates; exits 0; a zip of imported textures and audio, scenes, scripts; `previews/` ships unless excluded, `tests/` doesn't | exit 0, no `ERROR:`; no `tests/` or `previews/`; `.json` ships, `.md` doesn't | **as predicted.** Exit 0 and no `ERROR:` line. A 9,141,466-byte zip of 173 files, with no `tests/` or `previews/`. The `.json` files ship and the `.md` files don't. P4's "unless the filter excludes it" holds: the filter excludes `previews/` |
| `--export-release` | needs the 4.7.2 Web templates; errors naming the missing template; exits non-zero; no runnable `index.html` | exit 1; `Cannot export project with preset "Web" due to configuration errors`, then `No export template found at the expected path` naming `…/4.7.2.stable/web_nothreads_release.zip`; `build/web/` stays empty | **as predicted, with two details.** It exited non-zero; the exact number was not captured. It named both `web_nothreads_debug.zip` and `web_nothreads_release.zip`. `build/web/` is empty |
| Does Godot rewrite `export_presets.cfg`? | — | unsure | **No.** Its SHA-256 is unchanged after both exports, and P-A shows the same in the probe |

## Running the game from the pack (the author's decision 3)

`HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home godot --headless --main-pack build/pack/game.zip --quit-after 300 > logs/run5_main_pack.log 2>&1 && echo exit 0 || echo NONZERO EXIT` → **`exit 0`**

It ran inside the bracket, after both exports, before the other suites. The log, in full:
```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

WARNING: 4 ObjectDB instances were leaked at exit (run with `--verbose` for details).
   at: cleanup (core/object/object.cpp:2536)
ERROR: 2 resources still in use at exit (run with --verbose for details).
   at: clear (core/io/resource.cpp:822)
```
- **Forbidden lines:** a Grep for SCRIPT ERROR, SHADER ERROR, Failed loading resource, couldn't resolve track, Cannot open file, Resource file not found, Parse Error, Error loading resource and Failed to load script finds **none**.
- **The warning and the error** are the same exit-time noise as in every test log. Objects and resources were still alive when the process quit, which the engine reports at shutdown and the wrapper does not match.
- **What the log shows:** the engine started from the pack and exited 0 after the 300 frames asked for, with no load, parse or script error.
- **What it does not show:** that the main scene loaded or which state the game reached. The game prints nothing on its own, and the run read no game state.
- The run read the scratch `user://`, not the real one. NP2, run after it, found no `progress.json` anywhere under the scratch `HOME`.

## The final rerun

**The order:**
1. Write the preset, the reference copy and `.gitignore`, then import once (`godot --headless --path game --import`, exit 0) and run `git status --short` (above).
2. `./scripts/run-test.sh test_real_folder_before.tscn 60`.
3. `mkdir -p build/web build/pack`, then the pack export, then the release attempt, each followed by `git status --short`, `git diff` and `shasum -a 256 game/export_presets.cfg`.
4. `unzip -l build/pack/game.zip`, `ls -laR build`, then the pack run under the scratch `HOME`.
5. Every suite as `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh <test> 60` (realtime for run dust config), as parallel calls. The audit ran in the same batch; round trip write then read ran in one call.
6. `cost_scorpions.gd 60 300`, then `cost_effects.gd 60 300`, each alone, scratch form.
7. Scratch `test_user_dir_probe.gd 60`, then `test_no_progress_anywhere.tscn 60`.
8. Plain `./scripts/run-test.sh test_menu_end_card.tscn 60`, then `./scripts/run-test.sh test_real_folder_after.tscn 60`.
9. Plain `./scripts/run-test.sh test_user_dir_probe.gd 60`.
10. The teaching checks in the plain form: `GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_emerge.tscn 60`, likewise `test_e2_give_up.tscn` and `test_e3_ledge.tscn`, and the same three with `GODOT_PROJECT=teach/starter`.

Every check was rerun; none was skipped.

**Exit status:** every game test exited 0, the three solution checks exited 0, and the three starter checks exited non-zero, as designed.

**Forbidden lines.** A Grep of every current `logs/game_*`, `logs/solution_*`, `logs/starter_*` and `logs/run5_*` log for `SHADER ERROR|SCRIPT ERROR|Failed loading resource|couldn't resolve track|Cannot open file|Resource file not found|Parse Error|Error loading resource|Failed to load script|run-test.sh: FAILED` found **none**.

### The real folder at both ends of the bracket

Both exports and the pack run happened inside the bracket.
```
PASS  RF0 this run sees the real user:// folder  (HOME /Users/eric, user data /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy)
PASS  RF1 the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read  (keys ["progress.json"]; progress.json 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
PASS  RF2 the listing is stored  (/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/real-folder/listing.json)
RESULT PASS: 3 checks, 0 failed
...
PASS  RF0 this run sees the real user:// folder  (HOME /Users/eric, user data /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy)
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (1 files; changes [])
PASS  RF4 the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before  (keys ["progress.json"]; progress.json before 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402, after 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
RESULT PASS: 3 checks, 0 failed
```
RF3 shows the two plain-HOME exports left the player's save folder as it was, outside `logs/` and `shader_cache/`, which the listing leaves out.

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each (above) |
| clips / states / edges 60 / edges 30 / pin | `RESULT PASS`: 51 / 99 (6933 ticks) / 108 (6517 ticks) / 66 (642 ticks) / 20 (953 ticks) |
| `checks.tscn 60 300` | 141 PASS, `all checks passed` |
| invulnerable tint at 30 / 60 / 144 | 15 PASS each, `all checks passed` |
| slash sparks config / state | `PASS  test_slash_sparks_config: 0 failure(s)` / 14 PASS, `all checks passed` |
| run dust config at 60 and realtime | `PASS  test_run_dust_config: 0 failure(s)` each |
| run dust state | 14 PASS, `all checks passed` |
| input map | `RESULT PASS: 4 checks, 0 failed` |
| level flow | `RESULT PASS: 5 checks, 0 failed, 496 frames` |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6, 3: each `RESULT PASS`, frames 125, 89, 110, 808, 136, 395, 777, 518, 412, 652, 241, 1822, 972, 842, 396 (Run 4's) |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193` (unchanged) |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, each `RESULT PASS` |
| round trip write, then read | `RESULT PASS: 1 checks`, then `RESULT PASS: 2 checks` |
| guard | `RESULT PASS: 4 checks, 0 failed` |
| game best / pause / title / unwritable | 4 (386 frames) / 2 (239) / 5 (216) / 2 (176), each `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 (123 frames) / 7 (203 frames), each `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1307 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | `FORM: scratch HOME`, then `FORM: real HOME; this run writes nothing`; `RESULT PASS: 3 checks, 0 failed` each |
| `test_no_progress_anywhere` | `PASS  NP2 no progress.json or progress.json.tmp anywhere in it  (found [])`, `RESULT PASS: 2 checks, 0 failed` |
| `cost_scorpions.gd 60 300` | `PASS  budget: 0.0041 ms per scorpion per frame (at most 0.0044) <= 0.05 ms, at 8 scorpions CHASING, view off` |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0053 ms (ranges apart); effect_b − game_off_running +0.0013 ms (overlap: not told apart); effect_b − game_off +0.0017 ms (overlap) |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL: 3 checks, 2 failed` (E1.2, E1.3) / `1 failed` (E2.3) / `2 failed` (E3.2, E3.3), each on an assertion, as designed |

**Against Run 4:** every count and frame count matches. The cost figures move between runs, as at every gate; the scorpion budget holds with a wide margin.

## `ERROR:` and `WARNING:` lines, and what they mean

- **`ERROR: N resources still in use at exit`**, with `WARNING: N ObjectDB instances were leaked at exit`, in most test logs and in the pack run: exit-time noise, as at every earlier gate. The wrapper does not match it (`CLAUDE.md`, "Tests").
- **`ERROR: Progress.record: level_9 is not in the level list`**, in `test_save_write`: WR6 checks it on purpose.
- **`WARNING: Progress: …`** lines, in the save tests: the save module's `push_warning`s for corrupt, newer and unwritable files, which those tests provoke on purpose (S5–S8).
- **`WARNING: Exponent too high`** (`built_in_strtod`), in `test_save_read`, right after RD2.16's fixture `{"best_seconds": 1e999}`: the JSON parser warning on an out-of-range number, which that check feeds it on purpose. It is in every gate's `test_save_read` log since Run 2a.
- **The export and probe logs:** the template errors above, the expected outcome. P-A's first attempt also shows the required-key errors.

No other `ERROR:` line appears in any current log.

## The state this evidence supports: **source-ready**, not export-ready

**What supports source-ready:**
- a committed-to-be `export_presets.cfg`, with tests and previews excluded and no credentials;
- an inspected `--export-pack` listing that passes F9;
- the game starting from that pack headless with no load error;
- an attempted `--export-release` whose only error is the missing templates, kept word for word;
- every documented check passing.

**Why it is not export-ready:**
- No export templates are installed (`~/Library/Application Support/Godot/export_templates/` is empty, and the release error names the missing `4.7.2.stable/web_nothreads_*.zip`).
- So there is no `index.html`, no `.wasm`, no package SHA-256, and nothing played in a browser (D2).

**Not yet done:** the clean clone of `a10` that brief section 4 lists. It comes after the runs.

## What the next step may rely on

- `game/export_presets.cfg` as above. The command-line export neither needs nor makes changes to it.
- `variant/thread_support` exists on 4.7.2, defaults to off, and is off here. The release needs `web_nothreads_debug.zip` and `web_nothreads_release.zip`.
- The pack command works without templates and ships exactly the 173 files above.
- `build/` is ignored by git.
- Every documented test passes in its bracket with Run 4's counts, and the author's save is unchanged (`99dac845…389402`).
- **`CLAUDE.md`'s "Unconfirmed" item "Thread support"** is answered by P-B. Rewording it is the author's decision; this run did not edit `CLAUDE.md`.
- **Brief section 4** proposed every value the preset uses. This run found nothing wrong in it. It does not name the export filter or script mode; this run used `all_resources` (which is what makes the dunes ship) and mode 2.

## What is unverified

- **Most preset keys.** Every key except the three filters, `export_path`, `name`, `platform` and `variant/thread_support` is unconfirmed on 4.7.2, as the key table says. Godot accepted them without complaint, but no run shows what each does or defaults to. The editor, which normally writes this file, was never opened.
- **`script_export_mode=2`**: whether it is 4.7.2's default, and whether 2 means compressed tokens.
- **The pack run** shows no load error, but not that the main scene loaded, nor anything about play.
- **Anything on the Web** (F10): audio before a key press, Quit hidden by `OS.has_feature("web")`, WebGL 2 particles, `user://` as browser storage, and the page running without cross-origin isolation headers. None can be checked without templates (D2).
- **The release attempt's exact exit status.** It is non-zero; the number was not captured.
- **The cost scripts** ran once each, not in three fresh processes.
