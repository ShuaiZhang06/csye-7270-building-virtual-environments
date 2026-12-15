I fixed the count in `game/tests/test_level_walk.gd`, and no other file. Both walk runs give 11 PASS with the same counts as before (Level 1 734, dunes 481). But the case you broke, a good level after a failed one, has not been run again yet. Nothing is committed.

**Why the first tick was missed.** It's the order in which the test helper sets things up:
- `fresh_main()` calls `start_main()` (`scorpion_rule_test.gd:56-63`). That adds Main with a deferred `add_child`, waits for the next `process_frame`, and only then sets `current_scene = main`.
- A fresh Main is PLAYING from `_ready()`. Main counts from its first physics tick in the tree (`main.gd:167-169`).
- Godot runs a frame's physics ticks before its process step. So Main's first tick in play comes while `current_scene` is still the test node.
- The walk test's counter only looked at `current_scene`, so it missed that tick: one short.
- A reload (Enter on a card) sets `current_scene` as it adds the new Main, which is why the chain gave 481 on both sides.
- The order of the two physics callbacks is not the cause. The test node is added to the root before any Main, so its callback runs first in every tick, and both see the same state.

**The fix.** No shared helper and no `_` member is involved:
- The counter now counts every `Main` among the root's children that is ready and PLAYING or DYING, each under its own instance id, not only `current_scene`.
- A new `EARLY:` line follows each `COUNTED:` line. It prints how many counted ticks came before that Main became `current_scene`.
- LW3's expected value and its exact comparison are unchanged.

**The runs** (scratch `HOME`, inside the real-folder bracket):
- `test_real_folder_before` and `test_real_folder_after`: 3 PASS each. Your `progress.json` (`99dac845…389402`) is unchanged.
- Both walk runs: `RESULT PASS: 11 checks, 0 failed, 1514 frames`, with `COUNTED: level_1: 734` and `COUNTED: dunes: 481`. Both `EARLY:` lines show 0, as expected: Level 1 started on the title, and the dunes came by a reload.
- No `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line. The only `ERROR:` and `WARNING:` lines are the usual "resources still in use" and "ObjectDB instances were leaked" at exit.

**Not verified.** While both routes pass, no run reaches a fresh Main, so the fix rests on reading the code. When you rerun your broken-route mutation, the dunes should print `EARLY: dunes: 1`, count 478 to match Main's save, and pass LW3 and LW4. I reran only the walk test and the bracket, not the other suites, since the fix touches only this test.

`HANDOFF.md` has a new section, "The count fix", with the cause, the change and these runs. It also updates the walk test's description, the level-session steps, the "unverified" list, and a note that the earlier "both runs" section is from before the fix.

I stopped here.