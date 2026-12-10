I've rewritten `CLAUDE.md` for this assignment. It's **107 lines**, and no other file was changed. I didn't run Godot. There's no `AGENTS.md`, so the file doesn't start with `@AGENTS.md`.

**What changed from the old CLAUDE.md, and why**

- **Header:** the new line says a scoped session drafted it from `sessions/prompt-1.txt` on 2026-12-10, and that you review it.
- **Log names:** every count now cites the `logs/game_*` files. I took each count from the logs themselves, not from the old file, and they match Assignment 7's: 51 / 99 / 108 / 66 / 20 / 141 / 15 at each of three rates / 108 / 14 / 61 in each of two modes / 14. The old names no longer exist since `3eaded29`.
- **Wrapper:** it now describes `GODOT_PROJECT` (default `game`), the log name built from the project folder's name, and where it fails. Every baseline log ends with an `ERROR: N resources still in use at exit` line, which the wrapper doesn't match. I noted that so nobody mistakes it for a failure.
- **New facts in Project context:**
  - the current input map;
  - Rudy's public methods the scorpion may use (`rudy.gd:83`, `:133`, `:164`);
  - Main's hard-coded `$Level1` (`main.gd:58-64`) and its enemy reset (`:129-130`);
  - the sword's `is Goblin` line (`rudy.gd:253`).
- **Scorpion rule tests and `teach/`:** each is marked as not written yet, cited to brief sections 1, 3, 4.1, 4.4, 5 and 6, with what each check must do. All three pass on the solution. On the starter:
  - E1 fails its wake-and-emerge assertion. Its assertions are copied from section 6.
  - E2 passes its first two assertions and fails the third (still CHASING on the tick the seed predicts).
  - E3 fails because the placeholder probe always reports ground.
- **Cut:** the old file's long clip-by-clip detail and its headless-facts list. Nothing about the clips changes in this assignment, and removing them kept the file under 120 lines.
- **Citations:** the old file cited `evidence/…` paths and a `TUNING.md` that don't exist in this folder. Those facts now point to `../assignment-7/…`.
- **Ownership:** added that `teach/TUTORIAL.md` and brief sections 2, 3, 6, 7 and answer 4 in section 9 are yours, with your Chinese original as the authority. Kept the shaders rule, the clips rule and git being read-only. The wrapper is now pinned at `3eaded29`.
- **One authority:** the old table is condensed, and two planned rows are added. The scorpion's own script alone decides its state, through `_decide()` and `_enter()`. It reaches Rudy only through `mode`, his position, `take_hit()` and `bounce()`.
- **Godot 4 names:** added the names this change will use: `Area2D.monitorable`, the shape query the goblin uses (`goblin.gd:36`, `:58`), and `RandomNumberGenerator.seed`.
- **Out of scope:** rewritten for section 4.3. The only allowed edits are the sword line in `rudy.gd`, Main learning which level to run, the end card's one line, and the two new input actions. Level 1 and its goblins stay untouched.

**Facts I could not confirm (listed in "Unconfirmed")**

1. **Brief line numbers:** the brief cites `main.gd:57-63` for the hard-coded `$Level1`, but the lines are actually 58-64.
2. **Shared keys:** `go_on`'s → and D are both already bound to `move_right` (`project.godot:41-42`). The brief expects this (F10). How to keep `go_on` from firing during play is left to step 2.
3. **Debug keys:** I couldn't confirm that `toggle_debug`'s keycode `4194332` is F1 without running Godot. I found no F3 in the input map or the `.gd` files, and F9 is read in `vsync_debug.gd:15`.
4. **Ground probe:** `PhysicsRayQueryParameters2D` and `intersect_ray()` are Godot 4 names, but I haven't checked them on 4.7.2.
5. **Assignment 7 evidence:** the files cited under `../assignment-7/` exist, and I confirmed the import command at `README.md:24`. I didn't reread every other cited line there.