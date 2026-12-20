# TEST-REPORT — Assignment 10: walker-rudy, from brief to export

| | |
|---|---|
| Game-source revision tested | `aedfd87d` (`aedfd87d9817a3d3cac9e664ab82b2d7e727a691`); `git diff --stat 293869eb aedfd87d -- game` is empty, so the game is as at Run 8's refresh |
| Engine | Godot `v4.7.2.stable.official.ed1daf0bf` |
| Renderer | GL Compatibility (OpenGL 4.1 on Metal when windowed; the dummy renderer headless) |
| Operating system | macOS 15.1, Apple M3 |
| Date | 2026-12-20 |
| Export target | Web; templates not installed; **state claimed: source-ready** |

**How this file was made.** Claude Code (Claude Opus 5.5) ran the clean-clone rehearsal and drafted this file on 2026-12-20, at my request. Every number is copied from a log named beside it. Everything marked **HUMAN CHECK** is mine: I played, and the file quotes what I said in chat, in Chinese, with Claude's translation labelled. Claude did not fill in any observation of mine.

**What passing shows, and what it does not.** Every check below passing shows that the build reproduces on this machine and engine version, and that its rules hold for the cases tested. It does not show that the game is fun, that an export runs where I did not run it (there is no export), or that a screen reader can use it.

## Summary

| Check (the assignment's Use It table) | Result | Section |
|---|---|---|
| Clean clone | imports with no error; `git status --short` empty after the import; every suite at its count | [Clean clone](#clean-clone) |
| Teaching package | solution 3/3 on each exercise; starter fails on assertions, 2, 1 and 2 | [Teaching package](#teaching-package) |
| Renderer | GL Compatibility since Assignment 2; no switch, so no suite or look check had to be redone for one | [Renderer](#renderer) |
| The game-AI element | R1–R15, 57 assertions, at 60 fps, three times in Run 1 and once at every gate since; the audit's digest the same on every run | [The scorpion](#the-game-ai-element-the-scorpion) |
| HUMAN CHECK: play against it | played; I judged the wake, the chase and the audit's ledge case fair | [Play against it](#human-check-play-against-it) |
| Persistence | round trip, missing, corrupt, newer and unwritable all pass; the real folder unchanged by tests, verified on macOS; HUMAN CHECK quit, relaunch, confirm done twice | [Persistence](#persistence) |
| The whole game | one full session from launch to the end of Level 6, every layer seen | [The whole game](#the-whole-game) |
| Menu | start, play, pause and quit by keyboard alone; every button's `accessibility_name` equals its text; no screen reader tried | [Menu](#menu) |
| Export | the pack inspected; the release export fails on the missing template, as predicted | [Export](#export) |
| Frame budget | scorpions 0.0042–0.0045 ms each (budget 0.05); effects under 0.01 ms | [PERFORMANCE.md](PERFORMANCE.md) |
| Pitch ledger | 3 delivered, 8 changed, 1 dropped | [README.md](README.md#the-pitch-ledger) |
| Human playtest | my own full session; no other player in this assignment | [Human playtest](#human-playtest) |

## Clean clone

**What was run.** A rehearsal of the assignment's step 5 on the game source the films and the tag will show: `git clone` of this branch into a scratch folder outside the repository, checked out at `aedfd87d`, then `evidence/clean-clone-aedfd87d/rehearsal.sh` in its `fall-2026/shuai-z/assignment-10/`. Its README says exactly what it ran, and `summary.txt` gives one line per run. The final check, on a clean clone of the tag `a10`, is repeated when the tag exists and recorded in my submission note.

**Before any test** (`summary.txt`):
- `godot --version`: `4.7.2.stable.official.ed1daf0bf`.
- 758 files tracked in `assignment-10/`; none under `.godot/`; no `export_credentials.cfg`. The largest is `game/content/giant_wood/art/ENV-GIANT-WOOD-SKY.png`, 2,012,163 bytes, under the 25 MB limit.
- `git status --short` before the import: empty.

**The import.** `godot --headless --path game --import`, then `teach/solution` and `teach/starter`: exit 0 each, with no `ERROR` line (`logs/import_game.log`, 510 lines; `import_solution.log`, `import_starter.log`). **`git status --short` after the import: empty.** Every generated `.uid` and `.import` file is committed, as brief P3 predicted it must be.

**Every test.** In the order `CLAUDE.md` gives, inside the real-folder bracket, each save-touching suite plain and under the scratch `HOME`. Every one exited 0 at its count; the logs are in `evidence/clean-clone-aedfd87d/logs/`.

| Group | Results |
|---|---|
| Earlier layers (Assignments 5–7) | clips 51; states 99; edges 108 at 60 and 66 at 30; pin 20; `checks` 141, "all checks passed"; invulnerable tint 15 at each of 30, 60 and 144; slash sparks 108 checks + summary, and 14; run dust 61 + summary (also realtime, 61), and 14 |
| Assignment 9's pins and rules | input map 4; level flow 5; R1–R15 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6, 3 (57) |
| The audit | exit 0; `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, as on every run since Run 1 |
| The save | levels list 5; read 20; newer 3; write 6; unwritable 3; round trip 1, then 2 in a new process; game best 4; game pause 2; game title 5; game unwritable 2; save guard 4; no progress anywhere 2; user-dir probe 3 (plain and scratch) |
| The menus | input probe 8; title 9 (123 frames); pause 7 (203); end card 9 (1488); pause controls 5 (17) |
| The levels | Level 2 17 (1479 frames); Giant Wood 22 (3882); Level 4 25 (4532); Level 5 18 (4226); Level 6 22 (8029); the block 12 (792) |
| The walk test | 31 checks, 9802 frames, run three times; `COUNTED:` the same each time: level_1 734, level_2 931, giant_wood 1329, level_4 1206, level_5 1214, level_6 3511 ticks |
| Python tools | placeholder self-test PASS; stand-in self-test PASS; stand-in `--check` 11, 15, 20, 16 and 19 `stand-in` rows for Levels 2–6, each exit 0; placeholder `--check` exit 0 for each; `prepare_sfx.py --check` PASS |
| Costs | see [PERFORMANCE.md](PERFORMANCE.md) |

**Error lines.** No log has a `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` or `couldn't resolve track` line. The only `ERROR:` lines are:
- `ERROR: N resources still in use at exit`, beside an ObjectDB leak warning: Godot's shutdown message when a test quits while nodes are still referenced. They come and go between runs (`../assignment-9/TEST-REPORT.md:201`).
- `Progress.record: level_9 is not in the level list`, once in each of `test_save_write`'s two runs: expected, from WR6, which records an id outside the list on purpose.
- The release export's template error ([Export](#export)).

`summary.txt` counts 3 "FAIL-lines" for `test_save_unwritable`: its PASS lines contain "record FAILED"; it passes 3 of 3.

**The short main-scene run** (`logs/quit_after.log`):

```bash
HOME="$PWD/../scratch-home" timeout 120 godot --headless --path game --quit-after 120
```

Exit 0. Its whole output is the version line, `WARNING: 4 ObjectDB instances were leaked at exit` and `ERROR: 2 resources still in use at exit`. No script error.

**The one failure in the rehearsal, and the fix.** The rehearsal script ran the two exports with the plain `HOME`, inside the bracket. `test_real_folder_after` then failed RF3: the real folder had a new, empty `.recovery_mode_lock` (`logs/game_test_real_folder_after_60fps_real.log`, `real_after.txt`). My `progress.json` was unchanged (`99dac845…389402` before and after).
- **Cause, checked:** under a throwaway `HOME`, `--export-pack` (exit 0) left no lock; `--export-release` (exit 1) left one; a later successful run removed it. So a failed release export leaves the lock in the `user://` folder of whatever `HOME` it ran under. No game code or test wrote it.
- **What was done:** Claude removed only that empty file, which its own run had created; the real folder again held exactly what it held before. The exports were rerun under the scratch `HOME` inside a fresh bracket: RF1–RF4 pass before and after (`logs-export-rerun/`).
- **What changed:** the README's export commands now set `HOME` to the scratch folder, and say why. This is a finding about the procedure, not the game: nothing in `game/` changed.

## Teaching package

Assignment 9's checks, in the same clone, at 60 fps (`summary.txt`; `logs/solution_*`, `logs/starter_*`):

| Exercise | `GODOT_PROJECT=teach/solution` | `GODOT_PROJECT=teach/starter` |
|---|---|---|
| `test_e1_emerge.tscn` | exit 0, 3 of 3 | exit 1, `RESULT FAIL: 3 checks, 2 failed` |
| `test_e2_give_up.tscn` | exit 0, 3 of 3 | exit 1, `RESULT FAIL: 3 checks, 1 failed` |
| `test_e3_ledge.tscn` | exit 0, 3 of 3 | exit 1, `RESULT FAIL: 3 checks, 2 failed` |

Every starter failure is an assertion; none of the six logs has an `ERROR:` line. These are Assignment 9's counts (`../assignment-9/TEST-REPORT.md`, "Exercise checks"). `teach/` is unchanged since `a9`.

## Renderer

The game has used `gl_compatibility` on desktop and mobile since Assignment 2 (`game/project.godot:113-114`), and the Web target needs it (brief section 4). **It did not change**, so no earlier suite or look check had to be redone for a switch. Every earlier suite still passes at its count (above). Assignment 6's effects were designed and looked at under this renderer, and particle trails stay off (Compatibility draws none). The earlier layers' look in the final build is my HUMAN CHECK in [The whole game](#the-whole-game).

## The game-AI element: the scorpion

**Its job in the finished game.** Four scorpions guard Level 3's desert half, between the waystone and the circle (brief Revision 14). They are the dunes' stretch moved 7660 px into Level 3, with the same seeds; `test_giant_wood`'s DS1 ties the copy to `dunes.tscn` node for node, DS2 checks that Level 3 is fresh after a fall, and DS3 checks the second sword stand. The dunes' scene stays as the rule tests' stage. The scorpion's code has not changed since Assignment 9.

**The test contract** (brief section 2). The rule tests read only `state`, `ticks_in_state`, positions, `facing`, the give-up counts, Rudy's hearts, gear, mode and position, and `Sfx` counts. They drive Rudy only with key events and print every placement as a `FIXTURE:`. They never call `_decide()`, set `state` or read a private member. `state`'s setter pushes an error.

**Repeated, in the right time mode.** R1–R15 are frame-counted, so they run at `--fixed-fps 60`:
- **Run 1** (`19eab4c1`): three rounds of all fifteen; 57 PASS and 0 FAIL in every round, and every measured value on the PASS lines the same in all three (Run 1's handoff, "The repetitions", in `git show 19eab4c1:fall-2026/shuai-z/assignment-10/HANDOFF.md`).
- **Every gate since**, Runs 2–8 and Levels 2–6, plain and scratch: the same counts.
- **The rehearsal:** once more, at the same counts.

**My audit.** `game/tests/audit_scorpion_after_hit.tscn` (Run 1), for the gap brief P1 named: Assignment 9's spec says what the scorpion does until it touches Rudy, and nothing about what happens next. It measures and asserts nothing; its last line, a SHA-1 over all 33 of its `HIT` and `CASE` lines, has been `3793a39b…` on every run. What it found (Run 1's handoff, "What it measured"):
- **(a) A Rudy who stands still** is hit every 72 ticks: his invulnerability ends and the scorpion is on him again. With no gear, 3 hits and he is down; with the sword, 4.
- **(b) Scorpion D by the gap**, starts every 10 px from 3860 to 4090:
  - 3860–3980: three hits on the ledge, no fall;
  - 3990–4040: the first hit leaves him on the ledge, the second knocks him into the gap;
  - 4050–4090: the first hit knocks him into the gap, a heart for the hit and one for the fall.

Whether (b) is fair was left to me (GDD Q-10). I judged it in play: [below](#human-check-play-against-it).

## HUMAN CHECK: play against it

Played on 2026-12-20, in Level 3's desert half, with F3's debug view on (the yellow 250 px wake circle, the blue 450 px lose circle, the territory). Recorded in `logs/human-check-final/README.md` (not committed). My words, then Claude's translation:

> 和蝎子打的时候，我已经在黄圈和蓝圈里面跑来跑去，超出蓝圈，它就过了一段时间，这个蝎子就缩回地下了。在黄圈外蓝圈里的话，这个蝎子就不会缩到地下去的，判定是合理的，然后整个过程也没有什么 bug。

"Against the scorpion, I ran around inside the yellow and blue circles. Past the blue circle, after a while the scorpion went back under the ground. Outside the yellow circle but inside the blue one, it did not go back under. The rule is reasonable, and nothing went wrong the whole time."

> 站在黄圈外，再一步踏进去。它是在我跨过黄圈的时候会醒过来，然后上面的波纹，我觉得算是一个看得懂的预警。然后第二点的话，它钻的时候，我跑回来的话，它就又不钻了。然后第三点，我觉得公平，就不用改了，没问题。

"Standing outside the yellow circle, then one step in: it wakes as I cross the yellow circle, and I think the ripple above it counts as a warning I can read. For the second point: when it was burrowing and I ran back, it stopped burrowing. For the third point [the audit's case (b)], I think it is fair, so it does not need changing; no problem."

**Claude's note on "it stopped burrowing"**, from the rules, not from my play: BURROWING lasts a fixed 0.4 s, and nothing cuts it short. So what I saw was one of two rules: I came back within 450 px before its give-up time ran out, so it never began to burrow (R7); or it finished, was BURIED, and woke as I came within 250 px (R8, then R2). Which one was not recorded. Either is the rule working.

The assignment's list for a character is "stand at the edge of its sight, hide behind cover, reappear while it searches." The scorpion senses distance, not sight, and the desert has no cover, so the brief mapped it to the wake edge, the 250–450 px band and coming back while it gives up (brief section 1).

## Persistence

**The rules** (brief section 3, S1–S10, written before any code; Run 2a `d8074a21`, Run 2b `24a210e6`): `user://progress.json`; `version` read before any other field; a newer file never overwritten; the whole file validated before live state changes; warn and stay playable; write to `progress.json.tmp`, then rename.

| Case | Checks | Result |
|---|---|---|
| Round trip | RT1 writes Level 1's best as exactly 759 / 60; RT2, in a new process, loads 12.65 and nothing else; RT3, loading changed nothing on disk | PASS |
| Missing | RD1: empty progress, no warning, nothing written | PASS |
| Corrupt | RD2.1–RD2.17: not JSON, not an object, `version` missing, 1.5, "1", 0 or true, a wrong or missing `format`, `levels` missing or not an object, an entry not an object, `best_seconds` missing, 0, −3, a string or 1e999: each loads as corrupt, shows S5's line, leaves progress empty and the file untouched. RD3 (F3): a file valid but for its last entry applies nothing. RD4 (S4): a bad file after a good one changes nothing in memory. WR5: the next save replaces a corrupt file with a valid one. TT1, TT2: the title shows S5's line, and a real completion replaces the file | PASS |
| Newer version | NW1: version 2 is newer, whatever else it holds. NW2 (F2): two completions write nothing, the file byte for byte the same, no `.tmp`. NW3: a version-2 file in version 1's shape is newer too, and a faster time is not written. TT3, TT4, EC6.2: the title's S6 line, and the file unchanged after a real completion | PASS |
| Unwritable | UW1 (S8): a folder that does not exist fails with S7's line, writes nothing and keeps memory. UW2: `.tmp` taken by a folder: S7's line, the file unchanged. UW3: a failed rename removes the written `.tmp`. GU1, GU2, EC6.3, EC6.4: the end card shows S7's line last, and Enter still goes on, in play | PASS |
| What the time measures (S10) | SG1–SG4: a best is exactly the ticks counted ÷ 60; slower writes nothing; faster replaces. PA1, PA2 (F8): 120 frames of pause add nothing. TT2: the title's time does not count | PASS |

**Tests never touch my real save, verified on macOS:**
- **In code (S9):** a run that did not start from the main scene saves nothing unless a test sets a path. GD1–GD4 pass under the scratch `HOME`.
- **The `HOME` override:** `test_user_dir_probe` (H1–H3) shows that with `HOME` set, `OS.get_user_data_dir()` and `user://` both move under `../scratch-home`, and a file written to `user://` lands there. It passes under the scratch `HOME` and fails at once under the plain one, so it cannot pass by accident. Verified on this Mac in Run 2a; Windows (`APPDATA`) is not tested.
- **F1:** every suite also runs under the scratch `HOME`, and NP2 then finds no `progress.json` anywhere under it.
- **The bracket:** `test_real_folder_before` lists the real folder by size and SHA-256 before every save-touching run, and `test_real_folder_after` asserts nothing was created, changed or removed (RF3), leaving out `logs/` and `shader_cache/`, which Godot writes itself.

**RF1 and RF4, re-pinned by brief Revision 4.** My own save appeared in the real folder after I played following Run 3b, and RF1's first wording failed on it. The guarantee is unchanged: RF3, F1 and the code rule still catch any test that writes there.

| Check | Old wording | New wording (Run 4, `67a5aad3`) |
|---|---|---|
| RF1 | the real folder has no `progress.json` and no `progress.json.tmp` | no `progress.json.tmp`; a `progress.json` there is the player's own, listed by size and SHA-256 and never read |
| RF4 | the real folder has no `progress.json` and no `progress.json.tmp` | no `progress.json.tmp`, and `progress.json` exists after exactly when it did before |

My save, SHA-256 `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402`, was the same before and after every bracket from Run 4 on, and in the rehearsal.

**HUMAN CHECK: quit, relaunch, confirm.** Done twice:
- **After Run 3b** (2026-12-14), with the real `HOME`: I played, quit and launched again. "我试玩过了，也检查了一下，没有发现什么问题，可以继续。" ("I played it and checked it, found no problems, go on.") The save was written at 23:42:42, between my two launches at 23:41:17 and 23:43:14 (`logs/human-check-run3/README.md`, not committed).
- **The full session** (2026-12-20), under a fresh `HOME`, `../play-home-final`: two launches, at 01:53:13 and 01:54:45. "然后重启，然后重开本关，回到 title 也都用过了，没有问题。然后最佳时间显示也都是正常的。" ("Relaunching, Restart level and going back to the title I also used, with no problem. The best times showed correctly throughout.") The play save holds all six levels.

## The whole game

**HUMAN CHECK, 2026-12-20.** One full session from launch to the end of Level 6, keyboard only, under `../play-home-final` (`logs/human-check-final/README.md`). My words, then Claude's translation; two words came out wrong in my speech-to-text, and the translation says which it reads:

> 然后我把整个游戏从启动到通关完整的玩了一遍。每一关都没有什么明显的 bug。每一层、每一关都看到了美术效果，然后音效包括背景音乐都是正常的，描边、受激闪烁都是有的，粒子效果也是有的，动画是流畅的。……贺小平的声音也是对的。然后失败后恢复，包括调光芯和整关重来，我也都试过了，都是没问题的。

"I played the whole game once, from launch to the end. No level had an obvious bug. In every layer and every level I saw the art; the sound effects, the background music included, were normal; the outline and the hit flash were there; the particle effects were there; the animation was smooth. … The sound of drinking the health pack [喝血瓶, written 贺小平] was right too. Failure and recovery, including losing every heart [掉光心, written 调光芯] and the whole level starting over, I tried too, with no problem."

**The play save** (Claude read it; 378 bytes): version 1, all six levels completed, best times 37.37 s (Level 1), 55.00 s (Level 2), 122.27 s (Level 3), 33.48 s (Level 4), 26.55 s (Level 5), 69.75 s (Level 6).

**Every earlier layer, and where it was seen:**

| Layer | In this build | Seen |
|---|---|---|
| Generated art and sound (Assignment 2) | Level 1's art, Rudy, the goblin, the music, six sounds; and SFX-HEAL (Revision 22) | in my session: "音效包括背景音乐都是正常的" |
| Blender assets (Assignment 3) and a 3D interaction (Assignment 4) | **not in the game** (brief D5): the props were for the world map my pitch cut, and my Canvas Assignment 4 was the GDD, so no 3D interaction was ever specified | the README says why |
| A GDD | `GDD.md` v3, every feature labelled | `4636f9de`, `aedfd87d` |
| A shader and a material (Assignment 5) | `outline.gdshader` with `outline.tres`; `invulnerable_tint.gdshader` | "描边、受激闪烁都是有的"; `invulnerable_tint_checks` 15 at 30, 60 and 144 |
| Particle effects (Assignment 6) | slash sparks (A), run dust (B) | "粒子效果也是有的"; sparks 108 + 14, dust 61 + 14 |
| Animation wired to actions (Assignment 7) | Rudy's `AnimationPlayer`, 14 clips (the block added) | "动画是流畅的"; clips 51, states 99, edges 108/66 |
| The game-AI technique (Assignment 9) | the scorpions in Level 3 | above |

Section C of my checklist, one level with the sound off, was not done.

## Menu

| What | Evidence |
|---|---|
| Focus on start | TM1: New journey has the focus from Main's first frame. TP1: Resume from the first paused frame. `hud.gd` calls `grab_focus.call_deferred()` |
| Start by keyboard | TM3: ↓ and ↑ move the focus and stop at either end. TM4: Space on New journey starts Level 1, and Rudy does not jump. TM5–TM9: Continue shows only with a completed level and runs the first level with no best |
| Play and pause | TP2–TP4: Esc pauses; the arrows move through Resume, Restart level, Title and Quit; Space on Resume resumes with no jump; Esc again resumes. TP5–TP7: Restart level and Title start everything fresh. PC1–PC5: the pause screen's controls line names every key the game reads |
| Quit | **HUMAN CHECK** after Run 3b, macOS: "我试玩的时候用键盘按了退出，游戏关掉了。" ("When I played, I pressed Quit with the keyboard, and the game closed.") No test activates Quit (brief Revision 2) |
| Accessible names | TM2 and TP1: every button's `accessibility_name` equals its text; every menu line is a `Label` (`game/tests/menu_test.gd:48-57`) |
| A screen reader | not tried; Godot's support is experimental, and testing one is optional |

Key events in tests carry both `keycode` and `physical_keycode`, as a real keyboard's do (brief Revision 3): Run 3a's probe (8 PASS) found that the menus' `ui_*` actions match only `keycode`.

## Export

**The preset.** `game/export_presets.cfg`, committed: one preset, `Web`; `export_filter="all_resources"`; `exclude_filter="tests/*, previews/*"`; `variant/thread_support=false`, so no cross-origin isolation headers would be needed. `.godot/export_credentials.cfg` is not tracked.

**The pack**, under the scratch `HOME` (`evidence/clean-clone-aedfd87d/logs-export-rerun/`):

```bash
HOME="$PWD/../scratch-home" godot --headless --path game --export-pack "Web" ../build/pack/game.zip
```

Exit 0. `game.zip`: 22,475,847 bytes, SHA-256 `189b2295537ac533758065f220b7f62653f2b58e539f0f136e371c4b2b57f336`, 447 entries (`pack_listing.txt`). This is a data pack, not a runnable build, so it is not published.

| Question | What the listing shows |
|---|---|
| Tests shipped? | none: 0 entries under `tests/` |
| Previews shipped? | none under `previews/` |
| Credentials? | none |
| The sounds | 7 `.sample` files: Assignment 2's six and SFX-HEAL. The music ships as `MUS-LOOP.ogg`'s `.oggvorbisstr` |
| The dunes, loaded by path | ship (`content/dunes/dunes.tscn.remap`), because the filter is `all_resources` |
| Scripts | ship compiled, `.gdc` with `.remap` |
| Shaders and material | all three shaders, and the outline material as `.res` |
| **Shipped, not needed** | 13 JSON files: the art manifests `placeholders.json` and `stand_ins.json` of Levels 2–6, Level 1's `art/env.json` and `art/props.json`, and Rudy's `frames/frames.json`. No game script loads them (only comments name them). They are small and harmless, and I left them in rather than add an exclude after the gates |
| Import files | 125 `.import` files, which Godot ships beside imported resources |

**The release export** (`logs-export-rerun/export_release.log`):

```bash
HOME="$PWD/../scratch-home" godot --headless --path game --export-release "Web" ../build/web/index.html
```

Exit 1. No `index.html`; `build/web/` stays empty. The editor's language on this machine is Chinese, so the error is printed in Chinese:

```
ERROR: Cannot export project with preset "Web" due to configuration errors:
在预期路径处未找到导出模板：
…/export_templates/4.7.2.stable/web_nothreads_debug.zip
在预期路径处未找到导出模板：
…/export_templates/4.7.2.stable/web_nothreads_release.zip
ERROR: Project export for preset "Web" failed.
```

"在预期路径处未找到导出模板" means "No export template found at the expected path." This is brief P4's prediction, and it is the evidence for **source-ready, not export-ready**: I did not download the templates (brief D2), so there is no Web build, no package SHA-256, no browser playtest and no frame time in a browser. A macOS build needs templates too.

**Unverified on the Web:** audio before a key press, Quit (hidden there by code, never seen), WebGL 2 particles, and whether a browser takes F1, F3 or F9 first.

## Human playtest

- **Mine:** the full session above, the scorpion above, and a play of each level in its own session as it was built: Levels 2–6, the block and the pause line, each after its final rerun (each level's handoff, "What is unverified"). The heal sound I listened to after Run 8.
- **Other players:** none in this assignment. Assignment 9's classmate tryout is in `../assignment-9/TEST-REPORT.md`, "Tryout".

A scripted route is not a playtest. The walk test's routes, the audit and the films' captures are scripted and are labelled so.

## Revisions driven by an observation

Each started from something I saw while playing, and each became a dated revision of the brief before any code changed:

| Revision | What I saw (my words) | What changed | Checked by |
|---|---|---|---|
| 8, 2026-12-17 | at full hearts the health pack did nothing: "我喝不了，没有办法交互" ("I can't drink it; there's no way to interact") | the pack still gives nothing at full hearts, but shakes and shows "Hearts full", so "not now" is not mistaken for "broken" | HP4–HP6; mutations m7–m12; my replay |
| 17, 2026-12-19 | Level 4's goal showed only at its end: "开头还要加一些提示不然玩家要一直走到最后才知道" ("there should be a hint at its start; otherwise a player learns it only at the end"); and the snow wall should "原地抖2下，然后就没了" ("shake twice where it is, then be gone") | Level 4's goal line; the snow wall's settle | OB1–OB3, AV6, AV7; my replay |
| 18, 2026-12-19 | one archer could only be cut, never stomped: "上面那个哥布林它踩的那个木板挡住了" ("the plank the goblin above stands on is in the way") | Archer D moved out from under yard B2 | AR16, mutations; my replay |

And one in this report's own procedure: the rehearsal's RF3 failure led to the exports running under the scratch `HOME` (above).

## Earlier assertions changed on purpose

None was deleted and no expected value was weakened. Each change was named in a dated revision of the brief before it was made, and each re-pinned test kept its number of checks. The full list, with the reason for each, is in `CLAUDE.md`, "Assertions changed on purpose: done" and the re-pin blocks after it. The old and new wording of each is in the handoff of the commit that made it: Run 4 (`67a5aad3`, D4 and the menus; RF1 and RF4 above), Level 2 (`87f8af90`), Level 3 (`17319a64`, `c9dee6b3`), Level 4 (`c90413de`), the block (`a7994213`), Level 5 (`ec81f74f`), Level 6 (`3b95fb82`) and Run 8 (`5da58145`, the seven sounds).

## Limitations

- **The worktrees' logs were not kept.** Levels 2–6 were built in worktrees, removed on 2026-12-20 to free disk space. Their gate and mutation logs went with them; each commit's `HANDOFF.md` records the real results.
- **The cost scripts load Level 1 and the scorpions' arena only.** No measurement covers Levels 2–6, Voss, the snow wall or the archers. GPU time was not measured ([PERFORMANCE.md](PERFORMANCE.md)).
- **One cost process was spiked** by a 76.8 ms stall and still printed PASS with a negative per-scorpion cost; the script cannot fail on a spike in its control.
- **The pack ships 13 JSON manifests** the game does not read.
- **No Web build** exists, so nothing Web-only is verified.
- **Sound off** (my checklist's section C) and **a screen reader** were not tried.
- **Two of the scorpion's rules** could explain what I saw when I came back while it was burrowing; which one was not recorded.
- **Stand-in art.** 81 of the level images are drawn in code by Claude (README, "What is not in the game"). How they read at game scale rests on my play; no test reads pixels.
- **One player.** Every judgement of fun, fairness and readability in this assignment is mine alone.
