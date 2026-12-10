# Session 2, the plan: my decision

The assignment's Step 2 says to plan first, and its prompt says: "After I approve a step, implement only that step". On 2026-12-10 I accepted the plan in `session-2-answer.md` with the two corrections below ("接受并按两处改": accept, and apply the two changes). Claude Code reviewed the answer against `CHANGE-BRIEF.md` and the code, and drafted this record at my request.

## The session

- **Prompt:** `prompt-2.txt`. Its first three paragraphs are the assignment's Step 2 prompt, word for word. Under "Additions for this project" it adds:
  - the scorpion replaces nothing, so name what it touches (Main's level loading, the end card, the input map, the sword), which test pins each, and whether a new pin is needed first, since the assignment says to pin changed behaviour and keep the change and the re-pin apart;
  - the rules are R1-R14 (brief 4.2, 4.4), and tests are scenes because `rudy.gd` names the `Sfx` autoload;
  - settle CLAUDE.md's open item, `go_on` sharing → and D with `move_right`;
  - the cost script the assignment describes (brief 4.5);
  - small steps, each with what its check prints on PASS and on FAIL;
  - the technique in the game only, `teach/` later, and English.
- **Run:** headless `claude -p`, `--permission-mode dontAsk`, tools Read, Glob, Grep and git `status`/`diff`/`log`/`show`; Skill, Edit, Write and NotebookEdit disallowed; `--max-turns 60`. The result event was `success`, `terminal_reason` `completed`, after 21 turns, about 420 s and USD 1.92. One Bash call, a compound `for` loop over the tests, was denied.
- **A surprise.** The allowlist named only git for Bash, yet the session ran `ls`, `cat`, `grep` and `sed`. In `dontAsk` mode Claude Code let these read-only commands through; only the loop was refused. A hash snapshot of every file outside `sessions/` before and after shows nothing changed.
- **Checked.** Claude checked these claims against the code, and all were right:
  - `main.tscn` has `Level1` as Main's first child, ahead of `Rudy` (`main.tscn:15`, `:21`), so a scorpion reads Rudy's position from the end of the previous tick, as the goblin does;
  - the waystone and portal signals are connected in code (`main.gd:74-75`), not in the scene file, so reading them from the loaded level keeps them;
  - a fall is a kill line, `KILL_Y = 1300` (`main.gd:39`), so the stretch's gap needs no hazard node;
  - a `--script` run cannot name a class that uses `Sfx`, and `cost_effects.gd:71-73` loads the game's scenes once the tree is up, which the cost script copies;
  - no earlier test checks the end card's text, or what D and → do on it, and none sets `current_scene`.
- **Not committed.** The raw stream, `session-2.jsonl`, stays on this machine: it holds local paths and session IDs.

## The corrections

1. **Split step 2.** It changed five things at once. Now:
   - **2a:** Main's `level_path`, the empty desert stretch, and the R14 test. Every pin and every earlier test must still pass.
   - **2b:** `go_on`, the end card's line, the two input actions, and the R13 test. The expected pin FAILs are exactly P2, P3, P4, L1 and L2, each saying what changed.
2. **Step 0's probes stay out of `game/`.** As in Assignment 7, they run in a scratch copy of `game/`, and their source, notes and logs go to `evidence/step-0-probe/`. `game/tests/` holds only the game's own tests.

**Noted, not changed.** Part of R1 cannot be reached in play: Rudy wakes a scorpion before he can stomp or cut it while it is buried. The R1 test says so in its output, and R3 and R8 cover being untouchable while it is visible.

## The accepted plan, as corrected

| Step | What |
|---|---|
| 0 | The 14 baseline runs, and six API probes in a scratch copy of `game/` (`current_scene` and reload, a getter-only property, `monitorable` and `intersect_shape`, the ray at a block's edge, the drawing calls, input timing). No game change |
| 1 | The pins: `test_input_map_pin.gd` (P1-P4) and `test_level_flow_pin.tscn` (L1-L5). All pass on the unchanged game |
| 2a | Main's `level_path`, `dunes.tscn` with empty `Enemies`, R14's test. Everything earlier passes |
| 2b | `go_on`, the end card's line, `toggle_ai_debug` and `go_on` in the input map, R13's test. Expected FAILs: P2, P3, P4, L1, L2 |
| 3 | The re-pin: only those five pins' expected values |
| 4a | `scorpion.gd`/`.tscn` with every state, no give-up yet; A-D placed; R1-R5 (no cut), R9 (stomp), R11, and R13/R14's scorpion parts |
| 4b | Give-up, burrow and reset: R6, R7 (three fresh processes), R8, R10 |
| 5 | The sword: one `elif` in `rudy.gd` after `:253-254`, and the cut assertions in R4, R8 and R9 |
| 6 | The debug view on F3 and R12 |
| 7 | The cost script and its arena, three fresh processes |

Each step reruns all 14 baseline runs and every test that exists by then. I approve each step before it starts, and commit it myself.
