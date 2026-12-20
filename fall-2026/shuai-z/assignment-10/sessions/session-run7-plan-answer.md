## Run 7: the probe passed, here is the plan

**The probe passed: every suite on the copy kept its count, and nothing failed.** So, as Revision 21 says, nothing reads the new Label. Nothing has been edited in this folder, and no git command that writes was run.

### The copy's node matches K2 and K3

The copy's `Paused/Controls` sits in `hud.tscn` just before `Fade`. It matches K2 and K3:
- **Type and parent:** a `Label` under `Paused`, beside `Lines`.
- **Place:** anchors top 1 / right 1 / bottom 1, offsets −150 and −50, `grow_vertical = 0`.
- **Style:** cream text, the dark outline at 10, font size 28.
- **Alignment:** centred both ways.
- **Text:** exactly K3's two rows, joined by one line break.

It does not set `mouse_filter` or `focus_mode`. That is fine, because a Godot 4 Label defaults to mouse-ignore and no focus. PC2 checks the focus mode; I am inferring the mouse filter, not measuring it.

### The probe's results

I imported the copy (exit 0), then ran every game suite under the copy's scratch `HOME`. The real-folder pair, the plain runs and the teaching projects were skipped, as you said.

| Suite | Copy | HANDOFF.md |
|---|---|---|
| clips / states / edges 60 / edges 30 / pin | 51 / 99 / 108 / 66 / 20 | same |
| checks | 141 PASS, "all checks passed" | same |
| invulnerable tint at 30, 60, 144 | 15 each | same |
| slash sparks config / state | 108 + summary / 14 | same |
| run dust config (60 and realtime) / state | 61 + summary each / 14 | same |
| input map / level flow | 4 / 5 (496 frames) | same |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9 (1150 frames), 6 (842), 3 | same |
| audit | digest `3793a39b…` | same |
| levels list; save read / newer / write / unwritable; round trip | 5; 20 / 3 / 6 / 3; 1 then 2 | same |
| game best / pause / title / unwritable | 4 (386) / 2 (239) / 5 (216) / 2 (176) | same |
| probe / menu title / **menu pause** / end card | 8 / 9 (123) / **7 (203)** / 9 (1488) | same |
| walk test, twice | 31 PASS, 9802 frames, `COUNTED` 734, 931, 1329, 1206, 1214, 3511 on both runs | same |
| Level 2 / Giant Wood / Level 4 / Level 5 / Level 6 / block | 17 / 22 / 25 / 18 / 22 (8029) / 12 | same |
| save guard / user-dir probe / no progress anywhere (run last) | 4 / 3 / 2 | same |
| costs | scorpions 0.0045 ms (at most 0.0047); effect A +0.0061 ms; effect B +0.0022 ms | timings only |

- **Exit status:** every run exited 0.
- **Forbidden lines:** no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` in any log.
- **Other `ERROR:` lines:** only the usual ones.
  - "N resources still in use at exit" is exit-time noise.
  - WR6's `Progress.record: level_9 is not in the level list` is expected: WR6 checks it on purpose.

### What PC3 relies on: reasoned, not measured

I could not run a measurement:
- **On the copy:** this session cannot write a file into it.
- **In a throwaway project:** I built one in my scratchpad with your viewport settings and the copy's `Paused` subtree, word for word. Godot was refused there: "This command requires approval".

So these numbers come from the scene and from Revision 21's own measurement (R21.1):
- **The Label's rect.** `Paused` fills the 1920 × 1080 view, so the Label's rect is (0, 930) to (1920, 1030), 100 px high.
- **Does it fit that height?** Two rows at 28 px are about 78 px tall (R21.1 gives 39 px a line), so the Label does not grow.
- **The menu's rect.** By my sums the menu sits at about x 750–1170, y 493–785, with no overlap.
- **Does a headless run lay it out?** Anchor layout runs without drawing. Container sorting is deferred to the end of a frame, so the test waits 2 frames after the pause shows before reading any rect.
- **Row widths** (R21.1, the fallback font at 28 px): 1404 px and 1292 px. The outline at 10 adds about 10 px at most, so the widest row is about 1414 px, against the 1840 px limit.
- **First-run record:** PC3 prints its own measured widths and rects, so the first run records the real values.

## The plan

### 1. The node in `game/ui/hud.tscn`
- Add the probe's `Paused/Controls` node exactly as written: same position in the file (before `Fade`), same properties, same text.
- `hud.gd` does not change. `show_paused()` already shows `Paused`, so the Label shows with it.

### 2. The new test: `game/tests/test_pause_controls.gd` and `.tscn`
It extends `menu_test.gd`, and the `.tscn` is a one-node scene like `test_menu_pause.tscn`. Key events go through the inherited `key()`, `press_once()` and `accept()`, so each carries both `keycode` and `physical_keycode`. `accept()` sends nothing while Quit has the focus.

**Setup**
- Use an empty save under scratch, `setup_dir("pause-controls")`, printed as a fixture.
- Start Main on Level 1 with the title.

**PC1: hidden before the pause**
- Find the node with `get_node_or_null`, so a missing node fails the check instead of raising a script error.
- On the title, check it exists, is a `Label`, and is not visible in the tree.
- Then Enter on New journey (only if it has the focus), wait for play, wait until Rudy is on the floor, and check it is still hidden.

**PC2: shown with the pause**
- Press Esc.
- Wait until the tree is paused and the Label is visible (at most 10 frames), then wait 2 more frames.
- Check:
  - the text equals a `CONTROLS_ROWS` constant written in the test from K3;
  - `focus_mode` is none;
  - the focus is on Resume.

**PC3: it fits**
- Measure each row with the Label's own font (`get_theme_font("font")`), size (`get_theme_font_size("font_size")`) and outline (`get_theme_constant("outline_size")`). A row's width is its measured width plus the outline, and each must be at most 1840 px.
- Check the Label's rect lies inside the visible view.
- Check the Label's rect and the menu's rect both have a non-zero size, so a layout that never ran cannot pass.
- Check the two rects do not overlap.

**PC4: every bound key is named**
- For every action except Godot's built-in `ui_*` ones, read its events with `InputMap.action_get_events()`. Then add F9 by its key code.
  - This also covers an action added later. P2 already pins that there are twelve.
- The key code is `physical_keycode`, or `keycode` when that is 0.
- Look each code up in a name table written in the test from R21.1:

  | Keys | Name |
  |---|---|
  | letters | A, D, W, J, X, K, C, M, N |
  | function keys | F1, F3, F9 |
  | Esc / Space | Esc / Space |
  | Enter and keypad Enter | Enter |
  | arrows | ←, →, ↑ |

- Match whole words only. The text is split on spaces, `/` and `,`, so a single letter cannot match inside another word.
- A key with no name prints `UNNAMED: <action> <OS.get_keycode_string(code)> (<code>)` and fails the check. A name that is not on the line prints `MISSING:` and fails it.

**PC5: hidden again**
- Esc again: check the tree is not paused and the Label is hidden.

**What it saves and how it runs**
- It reaches no teleport circle, so it saves nothing.
- It runs at 60, in the bracket under the scratch `HOME`, and plain after the bracket.
- Expected result: `RESULT PASS: 5 checks`.

### 3. Mutations k1–k6, as you will run them at your gate

| # | Fails | On what |
|---|---|---|
| k1, the Label under `Hud` | PC1, then PC2–PC5 | the node at `Hud/Paused/Controls` is null |
| k2, no "F3 scorpion debug view" | PC2, PC4 | the text differs from K3; `MISSING: toggle_ai_debug F3` |
| k3, font size 40 | PC3 | row 1 is about 1404 × 40 ÷ 28 ≈ 2006 px, over 1840 |
| k4, the Label centred over the menu | PC3 | the two rects overlap |
| k5, Z added to `jump` | PC4 | `UNNAMED: jump Z (90)` |
| k6, `show_paused()` gives the Label focus | PC2 | `focus_mode` is not none, and the focus owner is not Resume |

Each one fails its own check, so no change to a check is needed.

### 4. What must not change
- Everything section 8 lists.
- `hud.gd`, `main.gd`, the input map, the title's controls line (TM2), and `menu_test.gd` and every other existing test.
- The menus' buttons and focus, the end card, the save module, every level, the tools, `export_presets.cfg`, the wrapper, `game/shaders/` and `teach/`.
- `CHANGE-BRIEF.md` and `CLAUDE.md`.

The only changed or new files will be:
- `game/ui/hud.tscn`;
- `test_pause_controls.gd`, `.tscn`, and the `.gd.uid` the import makes;
- `HANDOFF.md`.

### 5. After you approve
1. Make the two changes, then import once and run `git status --short`.
2. Rerun everything `HANDOFF.md` lists, in its bracket and forms:
   - the audit, both cost scripts, both self-tests and the five `--check` commands;
   - the teaching checks, the solution and the starter;
   - `test_pause_controls` plain and under the scratch `HOME`.
3. Write `HANDOFF.md` for Run 7, with a "Stale in `CLAUDE.md`" list.

**Something you need to settle first.** This session has no Edit or Write tool. A shell write is allowed only into my scratchpad, not into this folder. Writing into the copy needed approval this session cannot give. To implement, either enable file edits for the resumed run, or tell me another way you want the two files and `HANDOFF.md` written.