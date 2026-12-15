I fixed R13.4. `test_scorpion_r13_go_on.tscn` gives 9 PASS under the scratch HOME. I didn't rerun your mutation, so whether R13.4 now fails on its assertion is for your gate to confirm.

**The fix.** It is only in R13.4 of `game/tests/test_scorpion_r13_go_on.gd`:
- It goes through the level's `Enemies` children itself, instead of calling `scorpions()`.
- An enemy that is not a Scorpion makes the check false. It shows up in the measured text as, for example, "Goblin1 not a scorpion", and nothing else is read from it.
- If the level has no `Enemies` node at all, that also makes the check false, shown as "no Enemies node". This is a small addition beyond what you described, so the check can't crash there either.
- R13.4's message, expected value and every other condition are unchanged. `scorpion_rule_test.gd` and every other file are untouched.

**The run.** `HOME=…/scratch-home ./scripts/run-test.sh test_scorpion_r13_go_on.tscn 60` exited 0:
```
PASS  R13.4 Enter on Level 1's card goes on to the dunes, arriving as go_on does  (level res://content/dunes/dunes.tscn, state PLAYING, title false, Rudy PLAY at (300.0, 840.0), hearts 3, gear NONE; ScorpionA BURIED at 1300, ScorpionB BURIED at 2900, ScorpionC BURIED at 3200, ScorpionD BURIED at 3850)
RESULT PASS: 9 checks, 0 failed, 972 frames
```
Its log has no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line. Nothing else was rerun.

**`HANDOFF.md`.** The R13.4 row describes the fix. The R13 entry in the results now says it passed again after the fix. A new section, "The R13.4 fix, after the author's gate", records your mutation, the crash it caused, the fix and this run's output.

Nothing is committed.