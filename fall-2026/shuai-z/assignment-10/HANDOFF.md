# HANDOFF — Level 2, The Ashen Reach (the first level session)

Claude Code (Claude Opus 5.5) wrote this at the end of the Level 2 session, on 2026-12-15, in the worktree `level-2-945f25`, branch `claude/level-2-945f25`, and brought it up to date on 2026-12-16 after Revision 7's work and on 2026-12-17 after Revision 8's. After the merge, on 2026-12-17, Claude Code in the main session corrected "Committed and merged" and added its check, the main checkout's play command and two notes in "What the next run may rely on". Run 6b's handoff is in git: `git show a9fe6c5c:fall-2026/shuai-z/assignment-10/HANDOFF.md`.

**The task.** Build Level 2, The Ashen Reach, as a level session (brief D6; Revision 5, R5.4), under `CHANGE-BRIEF.md` Revision 6, which this session drafted before any edit and the author accepted: "接受，开始做" ("accept, start").

**Then Revision 7.** The author played Level 2 and found that the grey labelled placeholders gave no feel of play. This session drafted Revision 7, stand-in art drawn in code, with a prototype and a mock screen outside the repository, and the author accepted it on 2026-12-16: "接受，开始做". Under it, the eleven grey placeholders were drawn over with stand-ins that look like the GDD's things, by a new shared driver and a module for Level 2 ("The stand-in art", below). No scene, script or test changed for it.

**Then Revision 8.** The author played Level 2 with the stand-ins on 2026-12-17. They found the code-drawn art good ("我觉得你用代码画的都挺好的，至少这关可能不需要自己来生图了": good enough that this level may not need generated images), and reported a bug: they could not drink the health pack. The session reproduced it in a copy outside the repository: at 2 hearts the pack healed (2 → 3); at 3 hearts it did nothing, as R6.2 and S-02 *GDD* say. Nothing told the player why. The author chose "满血时给提示" ("show a hint at full hearts"). This session drafted Revision 8, and the author accepted it on 2026-12-17: "接受，开始做". At full hearts the pack is still not taken, but a new touch now shakes the flask and shows "Hearts full" above it for 1 s ("Level 2 as built", "`test_level_2` and its mutations").

**Committed and merged.** The author committed this work on the worktree branch as `87f8af90` on 2026-12-17 ("提交吧", "commit it"). The main session checked that commit on a clean copy, and on the author's word fast-forwarded `shuai-z/assignment-10` to it, the same day ("The main session's check and merge", below). Nothing was pushed or tagged. (This paragraph said "Nothing was committed" until the main session corrected it after the merge.)

**Where it stands:**
- Level 2 is in the list, between Level 1 and the dunes, and Level 1's end card leads to it.
- The walk test passes 16 checks, twice, with the same `COUNTED:` lines: Level 1 734, Level 2 931, the dunes 481.
- The new `test_level_2` passes its 17 checks: R6.4's 14 and Revision 8's HP4–HP6. Five of R6.4's six mutations fail their check. The sixth, m1, survives for a reason explained below; a stronger form of it, m1b, fails BT1. Each of Revision 8's six mutations, m7–m12, fails its check.
- Every row of R6.5 is re-pinned, and every other suite keeps its count.
- RF1–RF4 pass, and the author's save is unchanged (`99dac845…389402`).
- **Revision 7:** Level 2's eleven images are now stand-ins drawn in code. `python3 tools/draw_stand_ins.py --check level_2` reports 11 `stand-in`, and its self-test passes. After the drawing and one import, no `.import` file, uid, scene or script under `game/content/level_2/` changed, and every suite kept its count ("The final rerun, after the stand-ins"). A first rerun failed GD4 and NP2 on the author's own play save in the tests' scratch `HOME`. The author agreed to move it ("挪走并重跑", "move it and rerun"); it now sits in `../play-home`, and the second rerun passed everything, with no test changed.
- **Revision 8:** the health pack's full-hearts hint, in `health_pack.gd` and `health_pack.tscn` only. Every suite kept its count, and `test_level_2` went from 14 to 17 ("The final rerun, after Revision 8").
- **The author played it again on 2026-12-17** and found the hint right: "样子是合适的" ("the look is right"); "别的没什么问题了" ("nothing else is wrong").
- **One thing left for the sound work:** the pack's sound is wrong. It plays `pickup`, which is SFX-PICKUP, the GDD's sound for "gear taken: you are armed" (`../assignment-8/pitch/GDD.md:339`), and the GDD's sound table has no heal sound. The author noticed it in play and chose to leave it for later, with the other new sounds (D6: new sound effects only if time remains). See "For the sound work", below.

## The start of the run

Before any edit, every test in Run 6b's handoff was rerun, in its bracket and forms:
- every game test exited 0 with Run 6b's counts;
- the walk test passed 11 checks twice, with Level 1 at 734 and the dunes at 481 both times, and `EARLY` 0;
- RF1–RF4 passed on the author's `progress.json` (`168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402`);
- the solution passed 3/3 on each exercise, and the starter failed 2, 1 and 2, each on an assertion;
- the self-test exited 0.

The outputs are in `logs/level2-start-rerun/`.

The probe (Revision 6, R6.1) then ran every suite on a throwaway copy with a stand-in `level_2`. It found 14 assertions that fail outright, 2 that fail only because an earlier step failed, and WR1, whose fixture would stop testing what it says. Revision 6 lists them all.

## Files changed

`git status --short` after Revision 8's import (`godot --headless --path game --import`, exit 0, no `ERROR:` or `WARNING:` line; its log is `logs/level2-r8-final/import.log`), run from this folder. Revision 7's import (`logs/level-2-stand-ins/07_import.log`) gave the same list without `../play-home/`. Since `game/content/level_2/` is untracked, Revision 8's footprint was checked with `find game -newer CHANGE-BRIEF.md -type f -not -path "*/.godot/*"` right after the import: only `health_pack.gd` and `health_pack.tscn`, and the folder still holds 39 files.
```
 M CHANGE-BRIEF.md
 M HANDOFF.md
 M game/app/levels.gd
 M game/content/rudy/rudy.gd
 M game/tests/checks.gd
 M game/tests/scorpion_rule_test.gd
 M game/tests/test_level_flow_pin.gd
 M game/tests/test_levels_list.gd
 M game/tests/test_menu_end_card.gd
 M game/tests/test_menu_title.gd
 M game/tests/test_save_game_unwritable.gd
 M game/tests/test_save_write.gd
 M game/tests/test_scorpion_r13_go_on.gd
?? game/content/level_2/
?? game/tests/level_routes/level_2.json
?? game/tests/test_level_2.gd
?? game/tests/test_level_2.gd.uid
?? game/tests/test_level_2.tscn
?? logs/
?? tools/draw_stand_ins.py
?? tools/stand_ins/
?? ../play-home/
?? ../scratch-home/
```
`logs/`, `../play-home/` and `../scratch-home/` are untracked here, as in the main checkout, and are not for committing. Every new script has its `.uid`, and every PNG has its `.png.import`, so a fresh clone's import should create nothing outside `.godot/` (P3).

| File | Change |
|---|---|
| `CHANGE-BRIEF.md` | Revision 6 appended, word for word as accepted; then Revisions 7 and 8, each word for word as drafted, with its status line saying it was accepted |
| `game/app/levels.gd` | one list entry: `{"id": "level_2", "path": "res://content/level_2/level_2.tscn"}`, between `level_1` and `dunes` |
| `game/content/rudy/rudy.gd` | X1: `heal() -> bool` after `equip_sword()`, 11 added lines (its comment, the method and a blank line). Nothing else in the file changed |
| `game/content/level_2/` (39 files) | the level: `level_2.tscn`; `ash_ground.gd`; `grey_goblin.gd` and `.tscn`; `beetle.gd` and `.tscn`; `crumbling_ledge.gd` and `.tscn`; `health_pack.gd` and `.tscn` (with the `FullHint` label since Revision 8), with each script's `.uid`; `art/placeholders.json`, 11 PNGs (now the stand-ins) and their `.import` files; `art/stand_ins.json`, the driver's record (Revision 7) |
| `tools/draw_stand_ins.py` | X4 (Revision 7, R7.4): the shared stand-in driver, new |
| `tools/stand_ins/level_2.py` | Level 2's drawings, one `draw_` function per manifest row, new |
| `game/tests/level_routes/level_2.json` | the route |
| `game/tests/test_level_2.tscn`, `.gd`, `.gd.uid` | X2: the 14 checks of R6.4, and HP4–HP6 of Revision 8 (R8.3) |
| `game/tests/scorpion_rule_test.gd` | X3: `LEVEL_2`, `LEVEL_2_START`, `NEAR_PORTAL_2`, plus `LEVEL_2_STARTS`, `LEVEL_2_PACK`, `LEVEL_2_FRESH` and `level_2_fresh()`. These are constants and a reader; no existing line changed |
| the other eight test files | the re-pins of R6.5, below |

Nothing else changed:
- not Main, the HUD, the goblin, the scorpion or the dunes;
- not the save module, the walk test or `tools/make_placeholders.py`;
- not `game/shaders/`, the wrapper or `teach/`.

## Level 2 as built

The layout is R6.2's table, node for node, and no node moved while the route was tuned. A playthrough on the route takes 931 ticks in play, 15.5 s; Level 1's takes 734.

**The things**, each as R6.2 says:
- **The grey goblin** (`grey_goblin.gd`) extends `Goblin` and replaces only `_show_frame()`.
- **The beetle** (`beetle.gd`) extends `Goblin` and replaces `_touch()` (every touch is a hit) and `_show_frame()`. `beetle.tscn` sets `speed = 60.0` and a 96 × 56 box.
- **The crumbling ledge** (`crumbling_ledge.gd`) has states SOLID, TOUCHED, CRACKED and FALLEN, at 36, 24 and 180 ticks. `state` is read-only (its setter pushes an error), and `ticks_in_state` counts ticks since the last change. Its shape is one-way (`CollisionShape2D.one_way_collision`, which a probe confirmed exists on 4.7.2, before it was used). It sees Rudy with a shape query, as the goblin does: a 192 × 12 strip along its top, plus the box itself before it returns.
- **The health pack** (`health_pack.gd`) sits under `Enemies`, so Main's `reset()` loop brings it back after a death. With fewer than 3 hearts it calls `rudy.heal()` and is taken only when that returns true.
- **Its full-hearts hint** (Revision 8, R8.1). At full hearts (`rudy.hearts >= rudy.max_hearts`, read before any `heal()`), a new touch, meaning a touchable Rudy overlapping its circle on this tick but not on the last:
  - shakes `Art` side to side for 18 ticks, a decaying swing of 6 ticks a cycle, at most 4.91 px in practice (6 px allowed), back at x 0 on the 18th;
  - shows `FullHint`, a `Label` child reading `Hearts full`, in the HUD's style (cream text, dark-brown outline 10, size 28), its box 240 × 40 px centred 196 px above the pack's origin, about 90 px above the flask's top, so Rudy's head does not cover it. It rises 24 px, fades over its last 30 ticks, and is hidden exactly 60 ticks after it appeared.
  Staying in the circle does not repeat it; leaving and coming back does. Taking the pack or `reset()` stops both and forgets the last touch. Every count runs in `_physics_process`; the bob stays in `_process` and moves only `Art`'s y.
- **The ground** (`ash_ground.gd`, `@tool`) draws `ENV-ASH-GROUND-TILE` along its width, with the last tile cut, and builds its collision box from `size`.

### The placeholder art (the first step; Revision 7 drew over it)

`python3 -I tools/make_placeholders.py game/content/level_2/art/placeholders.json` exited 0. Its whole output is in `logs/level2_placeholders.txt`:
```
Pillow 10.4.0, FreeType 2.13.2, zlib 1.3.1 (Python's runtime zlib 1.2.13)
manifest game/content/level_2/art/placeholders.json (level level_2): 11 assets
name                         kind   shape         texture  d  status          sha256
ENV-ASHEN-SKY                ENV    backdrop  1920 x 1080  1  written         9987ecd21101ca99b0c5246037c1b2ebfc9c2ae5c9c4100cde688a6140482dff
ENV-ASH-GROUND-TILE          ENV    tile        448 x 676  2  written         1f5f2c9991e98a35a72c8d1ec9264d96d075b5bfe0d0aedc09f283979859859d
ENV-CRUMBLE-LEDGE            ENV    rect        384 x 128  2  written         9ec3a1b534b74aac50df652211ce1c04bba396475d63fbf211ca067d3cbebee4
ENV-CRUMBLE-LEDGE-CRACKED    ENV    rect        384 x 128  2  written         3e90b719ae00e62a49a43328127386f83c6ff9981ce856501a3552b707f91180
ENEMY-GOBLIN-GREY-WALK-A     ENEMY  capsule     358 x 282  2  written         4bde90ca390a7748f11de5365e09efd3c6ec29ce69400679df0cca0ba622d951
ENEMY-GOBLIN-GREY-WALK-B     ENEMY  capsule     358 x 282  2  written         3b6cda0b211d9d9bb9effa5369befcde553e1999fd5df125493c1e26f374295e
ENEMY-GOBLIN-GREY-SQUASH     ENEMY  capsule     358 x 282  2  written         87f54ce96d7b714ade4ad6c2eae4d0305aea1da77a6f3b0bc70b787c7c9aa13a
ENEMY-BEETLE-WALK-A          ENEMY  ellipse     256 x 160  2  written         eb20c67cc0d4d385317f9ddf99befd81b8f442be1c8f2628dbfef18e59776232
ENEMY-BEETLE-WALK-B          ENEMY  ellipse     256 x 160  2  written         f667445851539fbb3202aa5d61489bead87468c23dcf38f7deff67f0fedaefff
ENEMY-BEETLE-DEFEAT          ENEMY  ellipse     256 x 160  2  written         d54b8cd3576e84d2678a8dec37b447b4f1a65c7416ffa998048ef3885a177af2
PROP-HEALTH-PACK             PROP   capsule     184 x 186  2  written         af4588b0289471762b16574f1ea04f7a2c16a5120804efa255243c572edc85cb
```
- **The names, sizes and origins** are R6.2's Art table. Revision 6's draft plan said 12 assets by miscount; the table lists 11.
- **The import.** One import (`logs/level2_import_art1.log`, exit 0). Then `mipmaps/generate=true` was set in every `.png.import` but the sky's, and the project was imported again (`logs/level2_import_art2.log`, exit 0). `grep -L "mipmaps/generate=true" game/content/level_2/art/*.png.import` lists only `ENV-ASHEN-SKY.png.import`.
- **The check.** `python3 -I tools/make_placeholders.py --check game/content/level_2/art/placeholders.json` exited 0, with every row `placeholder` (`logs/level2_placeholders_check.txt`). Since Revision 7 it still exits 0, but says `replaced` for every row, because it cannot tell a stand-in from the author's image (R7.3, decision 11).
- **For the prompts session:** the manifest is the source of truth for every image's name, size, density and origin.

### The route

`game/tests/level_routes/level_2.json`: `max_ticks` 2400, 35 steps, only R5.3's keys and conditions. Its `about`:

> The Ashen Reach, from the opening (x 300) with D held: jump at 950 and land on grey goblin A (1100), a stomp; jump grey goblin B (1900) at 2000 and beetle A (2800) at 2800; take the sword at 3500; jump beetles B (3900) and C (4250) at 3780, twice at once; from 4560 jump the canyon's crumbling ledges A, B and C one after another at once, onto the middle ground; past the waystone, jump at 6760 onto NarrowA and cut beetle D as he lands, then at 7420 onto NarrowB and cut beetle E as he lands; jump at 8080 onto the east rim, and on to the teleport circle at 9000. It leaves the health pack.

How it was tuned, from three tries kept in `logs/level2-walk-tuning/`:

| Try | Route | Result |
|---|---|---|
| 1 | first route | LW2.level_2 failed: Rudy touched grey goblin B after landing behind it, landed on beetle A, and fell after LedgeB, since every landing came at a ledge's right end |
| 2 | jump points moved: 1750 → 2000, 2650 → 2800, 4640 → 4560 | passed, with 2 hits on the narrow ledges |
| 3 | the 6850 jump moved to 6760, plus a 3-tick J cut on landing on NarrowA and on NarrowB | passed, with 0 hits and 3 hearts |

Hits are printed, never asserted (R5.3).

## Gate 1: after the level, before the re-pin

R6.6, step 2. Every suite was run in the bracket (`logs/level2-gate1/`, `status.txt`). The walk test passed 16 checks both times, with identical `COUNTED:` lines, and RF1–RF4 passed.

**What failed, all in R6.5's rows:**

| Suite | Failed |
|---|---|
| `checks.tscn` | 140 PASS, 1 FAIL: the card check at `:430` |
| level flow | L3, L2 |
| R13 | R13.4, R13.6, then a SCRIPT ERROR (below) |
| levels list | LV1, LV4 |
| menu end card, both forms | EC1, then the setup abort before EC4 |
| menu title | TM6, TM7 |
| game unwritable | GU2 |

Each failure names `res://content/level_2/level_2.tscn` where the dunes were expected. Every other suite kept its count.

**One difference from the probe**, which you may judge. In four rows, the failure came with a `SCRIPT ERROR` line, not an assertion alone:

| Row | Error at |
|---|---|
| EC1, TM6, TM7 | `menu_test.gd:100`, in `scorpions_fresh()` |
| R13.9 | `test_scorpion_r13_go_on.gd:167` |

- **The cause:** each read the running level's `Enemies` as scorpions. The real Level 2 has grey goblins, beetles and a pack there, and a cast to `Scorpion` gives null. The probe's stand-in had no enemies, so it never showed this.
- **The effect:** R13.9's error stopped that test, so R13.7 and R13.8 did not run at all. R6.5 describes R13.7 as running and failing on its fixture.
- **Why the work went on:** every row affected is a row of R6.5, and the re-pin removes the cause, as the final rerun shows. Strictly, R6.6 says a row that fails otherwise than its row says stops the work. I judged this one did not need a stop, and record it here instead.

## `test_level_2` and its mutations

`HOME=<scratch> ./scripts/run-test.sh test_level_2.tscn 60` gives `RESULT PASS: 17 checks, 0 failed, 1479 frames` since Revision 8 (it gave 14 checks and 1287 frames before). The full log is in `logs/level2-r8-final/` and `logs/game_test_level_2_60fps.log`. A sample, from Revision 6's run:
```
PASS  BT3 BeetleD crawls 1 px a tick, turns at 7160 and 7488 and never passes them, so it stays on NarrowA  (700 frames: x from 7160.000 to 7488.000, back at 7160 after 7488 true, steps not 1 px [])
PASS  GG1 Rudy falling onto a grey goblin defeats it with one stomp sound, keeps 3 hearts and rises  (dead true, stomp sounds +1, hearts 3, velocity.y -400.0 two ticks later)
PASS  BT1 Rudy falling onto a beetle is hit: a heart, HURT, one hurt sound, no stomp sound; the beetle is not defeated  (hearts 2, HURT, hurt sounds +1, stomp sounds +0, dead false)
LEDGE: landed frame 8; TOUCHED 9, CRACKED 45, FALLEN 69, SOLID 249; Rudy off the floor 70, 10 px below 73
PASS  HP2 at 2 hearts, touching the health pack gives one back, and it is taken  (hearts 2 -> 3, taken true, visible false, pickup sounds +1)
PASS  HP3 after a death, the health pack is back  (taken false, visible true, at (7396.0, 620.0))
```

**Where it differs from R6.4's wording, always the stricter way:**
- **BT3** watches 700 ticks, not 400. The turn back at 7160 first comes at tick 656, so 400 ticks would not see it.
- **CL1** watches 700 ticks, not 300.
- **`health_pack()`** finds the pack by name anywhere in the level, not only under `Enemies`, so mutation m5 fails HP3 instead of breaking the test.

The test header says all three. It reads only R6.4's new row in section 2, widened by R8.2, and every Rudy placement is a `FIXTURE:` line.

**Revision 8's checks** (R8.3), from the run after it:
```
PASS  HP4 at 3 hearts, a touch shakes the flask and shows "Hearts full" for exactly 60 ticks, once, and nothing is taken  (shown after 2 tick(s), text "Hearts full", visible 60 ticks, under the flask for 60 of them; Art x widest 4.91 px, at tick 18 0.00; hearts 3, taken false, visible true, pickup sounds +0)
PASS  HP6 leaving and coming back at full hearts shows the line again  (hearts 3; line hidden before true; shown again after 2 tick(s))
PASS  HP5 at 2 hearts, the touch that takes the health pack never shows the line  (hearts 2 -> 3, taken true, line visible on 0 tick(s))
```
- **"Shown after 2 ticks"** in HP4 and HP6, the limit R8.3 allows. A placement moves Rudy between ticks, and the pack sees him on the next physics query, so this is the same on every run at 60 fps.
- **"Under the flask"** counts ticks with Rudy within 25 px of `PACK_TOUCH`, standing on LedgeD under the flask, where his body is in its circle. It stands for R8.3's "still in the circle for nearly all of them", asserted as at least 50 of the 60. It was 60.
- **HP6's "away"** is (6600, 840) on Ground/Middle, far from the pack, the waystone and every enemy, for 5 ticks.
- **HP5** watches every tick from the placement until 10 ticks after the pack is taken (at most 40).

**Revision 8's mutations** ran the same way as R6.4's, in a fresh copy of `game/` in the scratchpad, under its own scratch `HOME`. The script, each diff and each log are in `logs/level2-r8-mutations/`:

| # | Mutation (R8.3) | Result |
|---|---|---|
| m7 | the line never shows | `FAIL HP4 … (shown after 0 tick(s), … visible 0 ticks …)`; HP6 also fails |
| m8 | "full hearts" read as `hearts >= max_hearts - 1` | `FAIL HP5 … (hearts 2 -> 2, taken false, line visible on 39 tick(s))`; HP2 also fails |
| m9 | the line restarts on every tick of contact | `FAIL HP4 … visible 137 ticks, under the flask for 68 of them; Art x widest 0.00 px …` |
| m10 | the line shows only on the first touch since the level started | `FAIL HP6 … shown again after 0 tick(s)` |
| m11 | the line never hides | `FAIL HP4 … visible 181 ticks …`; HP6 also fails |
| m12 | the flask does not shake | `FAIL HP4 … Art x widest 0.00 px …` |

Each failed only checks that read what it broke. The copy was not run unmutated; `unmutated_test_level_2_60fps.log` in that folder is the repository's own run, 17 PASS, copied there for comparison. The script restored the copy's `health_pack.gd` after the last mutation, and a `diff` with the original showed no difference.

**The mutations.** Each ran in a copy of `game/` in the session's scratchpad, outside the repository, under its own scratch `HOME`, through `GODOT_PROJECT=<copy> ./scripts/run-test.sh test_level_2.tscn 60`. The mutation script and every log are in `logs/level2-mutations/`.

| # | Mutation (R6.4) | Result |
|---|---|---|
| m1 | the beetle keeps the goblin's `_touch()` | **survives: 14 PASS** |
| m1b | the beetle can be stomped: the goblin's rule, measured from the beetle's own 56 px top | `FAIL BT1 … (hearts 3, PLAY, hurt sounds +0, stomp sounds +1, dead true)` |
| m2 | the ledge falls 48 ticks after the touch (`FALL_TICKS` 12) | `FAIL CL2 … FALLEN 57 (+12)` |
| m3 | `heal()` ignores the 3-heart limit | `FAIL HP1 … (hearts 4, taken true, …)` |
| m4 | the grey goblin keeps the goblin's frames | `FAIL GG4 … walking [res://content/goblin/frames/ENEMY-GOBLIN-WALK-A.png, …]` |
| m5 | the pack sits outside `Enemies` | `FAIL HP3 … (taken true, visible false, …)` |
| m6 | the beetle crawls at 100 px/s | `FAIL BT3 … x from 7160.000 to 7488.301, … steps not 1 px [frame 1: 7163.333 -> 7165.000, …]` |

**Why m1 survives.**
- The goblin's `_touch()` counts a stomp only when Rudy's soles, before his last move, were at most `STOMP_MARGIN` (14 px) below `global_position.y - HEIGHT`. `HEIGHT` is the goblin's constant, 118, which the beetle inherits, while the beetle's box is 56 px high.
- So under the goblin's rule, Rudy's soles must cross 48 px above the beetle's box in a single tick: a fall faster than 2880 px/s, from about 650 px up. No fall in Level 2 is that high.
- In play, m1 behaves exactly like the beetle as built. It is an equivalent mutation, and no fixture short of an extreme drop can tell them apart.
- m1b is the fault m1 was meant to stand for, a beetle that can be stomped, and BT1 catches it.
- R6.4 names m1 as written. Whether to amend that line, by a dated revision, to m1b is the author's call.

## The re-pin (R6.5), file by file

None was deleted, and no expected value was weakened. Each file's header now says what Revision 6 changed.

| Where | Was | Now |
|---|---|---|
| `checks.gd:430` (the tap at `:428`) | "Enter on Level 1's end card goes on to the dunes: one restart request, and `Main.level_path` is now the dunes' scene" | the same, with Level 2: `LEVEL_2_SCENE` replaces `DUNES_SCENE` at `:58` |
| L3 (`test_level_flow_pin.gd`) | Enter on Level 1's card goes on to the dunes | goes on to Level 2: a new Main, in play, no title, 3 hearts, no gear |
| L2 | a fresh press of D on Level 1's card goes on to the desert stretch | goes on to Level 2, in play |
| R13.4 (`test_scorpion_r13_go_on.gd`) | to the dunes, at (300, 840), 3 hearts, no gear, four BURIED scorpions | to Level 2, at `LEVEL_2_START`, 3 hearts, no gear, and `level_2_fresh()` |
| R13.6, R13.8 (`_check_arrival`) | → / D starts the stretch at its start | starts Level 2 at `LEVEL_2_START` |
| R13.9 | the stretch reached by `go_on` has four BURIED scorpions | the same expected value, reached after R13.6 by a fixture to `NEAR_PORTAL_2`, D held to the circle, then Enter on Level 2's card; the test aborts, named, if that Enter does not reach the dunes |
| R13.7 | follows | unchanged; it runs in the dunes again |
| LV1 (`test_levels_list.gd`) | `level_1`, `dunes` | `level_1`, `level_2`, `dunes` |
| LV4 | after `""` and Level 1, the dunes; after the dunes, nothing | after `""` and Level 1, Level 2; after Level 2, the dunes; after the dunes, nothing |
| EC1 (`test_menu_end_card.gd`) | Enter on Level 1's card goes on to the dunes, four BURIED scorpions | goes on to Level 2, with `Main.level_path` Level 2's, and `level_2_fresh()` |
| EC4 | follows | unchanged. A new printed fixture before it carries Rudy to `NEAR_PORTAL_2` and Level 2's card, resets `ticks`, and Enter goes on to the dunes |
| EC5 | → on Level 1's card goes on to the dunes | goes on to Level 2 |
| TM6 (`test_menu_title.gd`) | Continue with Level 1 completed runs the dunes, scorpions BURIED | runs Level 2, and `level_2_fresh()` |
| TM7 | fixture `level_1`, `dunes`; expects the dunes | fixture `level_1`, `level_2`, `dunes`; expects the dunes, unchanged |
| GU2 (`test_save_game_unwritable.gd`) | after a failed save, Enter goes on to the dunes | goes on to Level 2 |
| WR1 (`test_save_write.gd`) | fixture id `level_2`, "not in the list" | fixture id `level_9`; expected values unchanged, three entries |

**Two helper details, both in re-pinned files.** Both make a wrong level a named FAIL instead of a SCRIPT ERROR:
- `_continue_to()` in `test_menu_title.gd` reads the dunes' scorpions only when it is on the dunes, and Level 2's arrival only when it is on Level 2.
- R13.4 and EC1 read `level_2_fresh()` only when they are on Level 2.

**`level_2_fresh()`**, in `scorpion_rule_test.gd`, returns `LEVEL_2_FRESH` when all of these hold, and otherwise names what is wrong:
- every name in `LEVEL_2_STARTS` is under `Enemies`, alive and visible, on the ground line, and 0–20 px right of its start;
- the pack is at (7396, 620), not taken and visible;
- `Enemies` holds exactly those 8 nodes.

## The stand-in art (Revision 7)

**The tool** (R7.3, decision 9). Both files are outside `game/`, so they never ship:
- `tools/draw_stand_ins.py`, the shared driver. It imports `tools/make_placeholders.py` from its path for the manifest's validation, the grey render and the PNG writing, and does not change it. It also holds the drawing helpers every level module uses: supersampling at 4×, a dark-brown outline (`#3A2A24`), one flat shadow per part, and blurs and scaling with premultiplied alpha.
- `tools/stand_ins/level_2.py`, Level 2's module. It has one function per manifest row, named `draw_` plus the row's name in lower case with `_` for `-`, so `draw_enemy_beetle_walk_a` for `ENEMY-BEETLE-WALK-A`. Names starting with `_` are its own helpers.

```bash
python3 tools/draw_stand_ins.py level_2            # draws over placeholders and its own stand-ins only
python3 tools/draw_stand_ins.py --check level_2    # writes nothing, draws nothing
python3 -I tools/draw_stand_ins.py --self-test     # writes only under ../scratch-home/stand-in-selftest/; about 60 s
```

**How it decides** (decision 10). Before writing anything, it sorts every row into one of four kinds:

| The file is | Then |
|---|---|
| its grey placeholder, the same bytes `make_placeholders.py` renders | it is drawn |
| the stand-in the driver last wrote, by its SHA-256 in `game/content/level_2/art/stand_ins.json` | it is drawn again |
| any other PNG, RGBA, at the row's size | it is the author's image: `replaced, kept`, never touched |
| missing, or anything else | `FAIL`; nothing is written |

- A damaged record, or a module with a missing or extra `draw_` function, also stops the run with nothing written. So does a drawing that is not RGBA at its row's size.
- A file that is already the current drawing, byte for byte, is recorded again if the record was lost. It is never rewritten.

**The drawing.** `python3 tools/draw_stand_ins.py level_2` exited 0 (`logs/level-2-stand-ins/02_draw.txt`):
```
Pillow 10.4.0, FreeType 2.13.2, zlib 1.3.1 (Python's runtime zlib 1.2.13)
level level_2: 11 rows in game/content/level_2/art
name                             texture  status          sha256
ENV-ASHEN-SKY                1920 x 1080  written         71e9b26acec3ecbda1777ec9dccdc0ce9c8eed3a0af4f6c7bb0c67ab762e2570
ENV-ASH-GROUND-TILE            448 x 676  written         aacfa1143cd5f60819eb6a8255f0676d0ebffec8c98d13964bc684152de0fe2d
ENV-CRUMBLE-LEDGE              384 x 128  written         7d5a1711d4a1e10d81b39a8ed6cc2a5d437dc7c218e172213c3319c8ff9caaac
ENV-CRUMBLE-LEDGE-CRACKED      384 x 128  written         0e813ea904c8d67cab119ea25daf4b518d0632e3df42126dd89902e5556ecec7
ENEMY-GOBLIN-GREY-WALK-A       358 x 282  written         3d58601ac84cb40fc91280eedf18c1bcf0f809a9777718f5c0ab02d64565b439
ENEMY-GOBLIN-GREY-WALK-B       358 x 282  written         fe80841236bff415d60b455d85d6d6b8be640fc143c57971fc7c1918c564868c
ENEMY-GOBLIN-GREY-SQUASH       358 x 282  written         d0da3e64db024a880f65500190ed86f2b197a15a42769f0ba3938d04755fa395
ENEMY-BEETLE-WALK-A            256 x 160  written         f31acf23f7391c170e5c22e1065cf0ad605630d228143f0da12478f40a9d6e76
ENEMY-BEETLE-WALK-B            256 x 160  written         bbb7b8012816b1dd5bbfa7cddb1679195435eac2f71e5db9249a149cc8bccd27
ENEMY-BEETLE-DEFEAT            256 x 160  written         411276bc41d5a75273167f096577ae8db7b102764bb228ea74254959a5da64c3
PROP-HEALTH-PACK               184 x 186  written         fb13091de8052474bce6902fb7a833aa6b62a4b016deb816a9e938e34344b539
counts: 11 written
```
- **The same pixels the author saw.** All 11 images match the prototype samples of the accepted draft, pixel for pixel. The module is the prototype, ported and renamed.
- **The checks.**
  - `--check level_2` gave `counts: 11 stand-in` and exited 0 (`03_check_after.txt`).
  - `make_placeholders.py --check` exited 0 with every row `replaced` (`04_make_placeholders_check.txt`).
  - A second drawing run gave `counts: 11 unchanged` (`05_draw_again.txt`).
- **The record**, `game/content/level_2/art/stand_ins.json`, lists the same 11 SHA-256s and the versions: Pillow 10.4.0, FreeType 2.13.2, zlib 1.3.1, with Python's runtime zlib 1.2.13. It is to be committed with the level.

**The import** (R7.5).
- Before it, every file under `game/content/level_2/` that is not a PNG was listed by SHA-256: 28 files, the 11 `.import` files among them (`06_level2_nonpng_before.txt`). Then `godot --headless --path game --import` ran once, exit 0, with no `ERROR:` or `WARNING:` line (`07_import.log`). The same listing afterwards (`08_level2_nonpng_after.txt`) is identical.
- **No `.import` file, uid, scene or script changed.** The 11 uids are distinct.
- Godot did re-import the new images: each one's `.godot/imported/*.md5` has `source_md5` equal to the new PNG's MD5, for the sky, beetle walk A and the health pack, which were checked.
- **So the first image drawn over a placeholder kept its `.import` file and uid.** `CLAUDE.md` lists this as unconfirmed. The author's own image goes through the same path: a PNG of the same name and size over the old one.

**The self-test** passed, with 18 `PASS` lines and `self-test: PASS`. It was run before the drawing (`00_selftest_before_drawing.txt`) and again in the final rerun:
- two renders of all 11 drawings are byte for byte the same;
- drawn over 11 grey placeholders, `--check` says `stand-in` for each, and the record lists all 11;
- a rerun leaves every file unchanged;
- with the record deleted, a rerun writes no PNG and records all 11 again;
- an older recorded stand-in is redrawn;
- a different RGBA PNG standing for the author's image survives as `replaced, kept`, and `--check` says `replaced`;
- each of these is refused, naming it, with nothing written:
  - a module missing a row's function, or with a function for no row;
  - a drawing of the wrong size, or in RGB;
  - a row with no file;
  - a damaged record;
  - a file that is not a PNG;
- the guard refuses an output folder inside `assignment-10/`;
- `game/` is unchanged by the self-test: 501 files before the drawing, 502 in the final rerun with the record, the same before and after each run.

**The mock frames**, for the author to look at before playing: `logs/level-2-stand-ins/frame_1_start.png`, `frame_2_canyon.png` and `frame_3_detour.png`.
- `mock_frames.py`, beside them, composes them in Pillow. It reads `game/` only and places each sprite at the scene's real position and offset, half scale; the health pack's `Art` sits 60 px above its node.
- They are not screenshots, since no window was opened. They have no outline shader, no animation and no HUD.

## The final rerun, after Revision 8

This rerun came after Revision 8's code, test and import, on 2026-12-17. The bracket opened at 22:46:46 and closed at 22:47:03 (the `.txt` times of `test_real_folder_before` and `_after`). It is the latest; the stand-ins' reruns below stay as history. The outputs, `status.txt`, copies of the game's logs and the script (`run_all.sh`, the same order as below) are in `logs/level2-r8-final/`.

- **Every game test exited 0.** The three solution checks exited 0, the three starter checks exited 1, as designed. Both self-tests and the stand-in check exited 0.
- **Forbidden lines:** a grep of every output and log for `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` and `couldn't resolve track` found **none**.
- **Counts:** every suite gave the same result line as the second rerun after the stand-ins (the table below), frame counts included, except:
  - `test_level_2.tscn`: `RESULT PASS: 17 checks, 0 failed, 1479 frames` (14 and 1287 before Revision 8);
  - the cost scripts' timings, below.
- **The walk test**, both runs: `COUNTED:` Level 1 734, Level 2 931, the dunes 481; `EARLY` 0 for each; 0 hurt sounds and 3 hearts at every circle; `RESULT PASS: 16 checks, 0 failed, 2590 frames`.
- **RF1–RF4** passed; the author's real save was 168 bytes, `99dac845…389402`, at both ends. **GD4** found only `home_probe.txt`, and **NP2** found nothing.
- **`draw_stand_ins.py --check level_2`:** `counts: 11 stand-in`, and the self-test's drawings have the SHA-256s of "The stand-in art".

**The cost scripts.** Both exited 0 and printed their budget line, but the effects script's numbers were noisy in the bracket:
```
PASS  budget: 0.0048 ms per scorpion per frame (at most 0.0063) <= 0.05 ms, at 8 scorpions CHASING, view off
  game_off           - empty              +0.0574 ms  (round-mean ranges overlap: not told apart  WARNING: these should differ; the script may be measuring itself)
  effect_a           - game_off           -0.0071 ms  (round-mean ranges overlap: not told apart)
  effect_b           - game_off_running   +0.0185 ms  (round-mean ranges overlap: not told apart)
```
Single frames reached 32 ms there. Rerun at once, alone, under the same scratch `HOME`, with a load average of 3.24 before and after (outputs `cost_effects_rerun.txt`, `cost_scorpions_rerun.txt`, `cost_rerun_uptime.txt`):
```
  effect_a           - game_off           +0.0066 ms  (round-mean ranges apart)
  effect_b           - game_off_running   +0.0011 ms  (round-mean ranges overlap: not told apart)
  effect_b           - game_off           +0.0021 ms  (round-mean ranges overlap: not told apart)
PASS  budget: 0.0055 ms per scorpion per frame (at most 0.0098) <= 0.05 ms, at 8 scorpions CHASING, view off
```
The rerun's largest frame was 0.17 ms, and effect A is told apart again, close to the baseline's +0.0058 ms. Effect B is not told apart from its control this time (+0.0015 ms at the baseline). Neither script loads Level 2, and Revision 8 changed nothing they run, so I read the bracket's numbers as load on the machine, not a change. The scorpion figure is under its 0.05 ms budget both times, though above the baseline's 0.0043.

**`ERROR:` and `WARNING:` lines:** the same kinds as below, and no others: resources still in use and ObjectDB leaks at exit; `Progress.record: level_9 is not in the level list` (WR6, on purpose); the save fixtures' `WARNING: Progress: …` lines and `Exponent too high`.

## The final rerun, after the stand-ins

These reruns came after Revision 7's drawing and import, on 2026-12-16. They replace Revision 6's final rerun of 2026-12-15, whose outputs stay in `logs/level2-final/`; every suite passed there, at the counts below.
- **The first rerun** (`logs/level2-standin-final/`) failed GD4 and NP2 on the author's play save ("The two failures", below).
- **The second rerun** (`logs/level2-standin-final-2/`), after the save was moved, passed everything. The results below are the second's. Apart from those two checks and the cost scripts' timings, the two reruns gave the same result line for every suite.

**The order**, from this folder, the same in both. The script is `logs/level2-standin-final-2/run_all.sh`. Each step's status is in that folder's `status.txt`, and each output in its `<label>.txt`, with copies of the game's logs:
1. `./scripts/run-test.sh test_real_folder_before.tscn 60` (plain `HOME`).
2. `HOME=/Users/eric/csye7270/course-fork/.claude/worktrees/level-2-945f25/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh test_level_walk.tscn 60 300`, twice; each log copied to `game_test_level_walk_60fps.run1.log` and `.run2.log`.
3. Every other frame-counted suite, the audit and `test_level_2.tscn` in the same scratch form, six at a time. `checks.tscn` and the audit ran with `300`; dust config also ran at `realtime`.
4. Round trip write, then read; `cost_scorpions.gd 60 300`, then `cost_effects.gd 60 300`, each alone.
5. Scratch `test_user_dir_probe.gd 60`, then `test_no_progress_anywhere.tscn 60`.
6. Plain `test_menu_end_card.tscn 60`, `test_real_folder_after.tscn 60`, `test_user_dir_probe.gd 60`.
7. `GODOT_PROJECT=teach/solution` and then `teach/starter`: `test_e1_emerge.tscn`, `test_e2_give_up.tscn`, `test_e3_ledge.tscn`, each at 60.
8. `python3 -I tools/make_placeholders.py --self-test`; then `python3 -I tools/draw_stand_ins.py --self-test` and `python3 tools/draw_stand_ins.py --check level_2`.

**Exit status (second rerun):**
- Every game test exited 0.
- The three solution checks exited 0, and the three starter checks exited 1, as designed.
- Both self-tests and the check exited 0.

**Forbidden lines.** A grep of every output and log in both folders for `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` and `couldn't resolve track` found **none**.

### The two failures: the author's play save in the tests' scratch `HOME`

```
FAIL  GD4 no progress.json or .tmp in the scratch user:// folder  (files ["home_probe.txt", "progress.json"])
FAIL  NP2 no progress.json or progress.json.tmp anywhere in it  (found [".../scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json"])
```

- **The file:** `../scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json`, 171 bytes, modified 2026-12-16 17:41:27. Its contents were not read.
- **Where it came from: the author's play, not a test.** This handoff's "How to play it" gave a command that ran the game with `HOME` set to `../scratch-home`, the same folder the tests use. A game started from its main scene saves on reaching a circle, as it should. Two facts point to the author's play at about 17:40:
  - the same folder's `shader_cache/` has GLES3 shader folders made at 17:39:46, which a headless test run does not compile;
  - the save is from 17:41:27.
- **No test wrote it during the first rerun's bracket**, which opened at 21:48:33. A save goes through `progress.json.tmp` and a rename, which would leave a new modification time. The file's time is four hours earlier, and RF1–RF4 and GD1–GD3 passed.
- **Not caused by Revision 7.** Revision 6's final rerun passed both tests on 2026-12-15, before the author played.
- **What was done, on the author's word "挪走并重跑":** the file was moved, unread, to `../play-home/Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json`, where the play command below finds it. It kept its size, its modification time and its SHA-256 (`6e3f114e…a112e0`). Neither test changed. In the second rerun, whose bracket opened at 21:55:30:
  ```
  PASS  GD4 no progress.json or .tmp in the scratch user:// folder  (files ["home_probe.txt"])
  PASS  NP2 no progress.json or progress.json.tmp anywhere in it  (found [])
  ```
- The play command below now uses `../play-home`, so a later play cannot do this again.

### The real folder at both ends of the bracket
```
PASS  RF1 the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read  (keys ["progress.json"]; progress.json 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
...
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (1 files; changes [])
PASS  RF4 the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before  (keys ["progress.json"]; progress.json before 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402, after 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
```

### The walk test, both runs
```
COUNTED: level_1: 734 ticks in play      (both runs)
COUNTED: level_2: 931 ticks in play      (both runs)
COUNTED: dunes: 481 ticks in play        (both runs)
EARLY: identical in both runs
HITS: 0 hurt sounds and 3 hearts at the circle, every level, both runs
RESULT PASS: 16 checks, 0 failed, 2590 frames   (both runs)
```

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| `test_level_walk.tscn 60 300`, twice | `RESULT PASS: 16 checks, 0 failed, 2590 frames` each |
| `test_level_2.tscn` | `RESULT PASS: 14 checks, 0 failed, 1287 frames` |
| clips / states / edges 60 / edges 30 / pin | `RESULT PASS`: 51 / 99 (6933 ticks) / 108 (6517 ticks) / 66 (642 ticks) / 20 (953 ticks) |
| `checks.tscn 60 300` | 141 PASS, `all checks passed` |
| invulnerable tint at 30 / 60 / 144 | 15 PASS each, `all checks passed` |
| slash sparks config / state | `PASS  test_slash_sparks_config: 0 failure(s)` / 14 PASS |
| run dust config at 60 and realtime / state | `0 failure(s)` each / 14 PASS |
| input map / level flow | 4 / 5 (496 frames), `RESULT PASS` |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9 (1150 frames), 6, 3, each `RESULT PASS` |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, unchanged |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, each `RESULT PASS` |
| round trip write, then read | 1, then 2, `RESULT PASS` |
| `test_save_guard` | `RESULT PASS: 4 checks, 0 failed` (in the first rerun, GD4 failed on the author's play save) |
| game best / pause / title / unwritable | 4 (386 frames) / 2 (239) / 5 (216) / 2 (176), `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 (123 frames) / 7 (203 frames), `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1483 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | 3 PASS each |
| `test_no_progress_anywhere` | `RESULT PASS: 2 checks, 0 failed` (in the first rerun, NP2 failed on the same file) |
| `cost_scorpions.gd 60 300` | `PASS  budget: 0.0043 ms per scorpion per frame (at most 0.0046) <= 0.05 ms, at 8 scorpions CHASING, view off` (first rerun 0.0045) |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0056 ms (ranges apart); effect_b − game_off_running +0.0017 ms (apart); effect_b − game_off +0.0016 ms (overlap). First rerun: +0.0068, +0.0013 and +0.0026 ms |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL`: 2 / 1 / 2 failed, on assertions, as designed |
| `make_placeholders.py --self-test` | `self-test: PASS`, 24 `PASS` lines |
| `draw_stand_ins.py --self-test` | `self-test: PASS`, 18 `PASS` lines; `game/ listed after: 502 files; changed, added or removed: []` |
| `draw_stand_ins.py --check level_2` | `counts: 11 stand-in`, exit 0 |

## `ERROR:` and `WARNING:` lines, and what they mean

From both reruns after the stand-ins (`logs/level2-standin-final/` and `-2/`):
- **`ERROR: N resources still in use at exit`** (N 2 to 7), with ObjectDB leak warnings: exit-time noise, as at every gate. The wrapper does not match it.
- **`ERROR: Progress.record: level_9 is not in the level list`**, in `test_save_write`: WR6 checks it on purpose.
- **`WARNING: Progress: …`** in the save tests, and **`WARNING: Exponent too high`** in `test_save_read`: their fixtures' warnings, as before.
- No other `ERROR:` or `WARNING:` line appears in any output or log there, `test_level_2`'s included. Revision 7's import log, `logs/level-2-stand-ins/07_import.log`, has none.

## How to play it

The author plays the level by hand; this session never opened a window. From this folder (`fall-2026/shuai-z/assignment-10` in the worktree):
```bash
godot --path game
```
- **Continue** on the title runs Level 2: the author's save has Level 1 and the dunes completed, and Level 2 is now the first level in the list without a best time.
- **Finishing Level 2 with the real `HOME`** writes `level_2` into the real `progress.json`. Its SHA-256 then changes from `99dac845…389402`. RF1–RF4 allow that; RF3 compares only within one bracket.

To play without touching the real save, use a `HOME` of its own, `../play-home`, never the tests' `../scratch-home`. Earlier, this section gave `../scratch-home`; a play there saved into the tests' folder and failed GD4 and NP2 ("The two failures", above):
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/.claude/worktrees/level-2-945f25/fall-2026/shuai-z/play-home godot --path game
```
`../play-home` holds the save from the author's earlier play, moved from `../scratch-home` (then 171 bytes, `6e3f114e…a112e0`); the author's later plays there, on 2026-12-17, have saved into it since. So the title shows Continue if a level was completed. New journey runs Level 1, and its card leads to Level 2. Finishing a level saves into `../play-home` only.

**In the main checkout, after the merge** (added by the main session), the same command uses that checkout's own folder, which starts with no save:
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/play-home godot --path game
```

What to look at:
- grey goblins that a stomp defeats;
- beetles that hurt when landed on and die to one cut;
- the canyon's three ledges cracking and falling under Rudy;
- the health pack floating above LedgeD, over NarrowA, which gives a heart only when he has fewer than 3. At 3 hearts, touching it shakes the flask and shows "Hearts full" above it for 1 s (Revision 8). Whether the line's size, height, rise and fade read well is for the author to judge;
- the stand-ins at game scale (R7.2): the ash sky and ground, the grey goblins, the thorn-backed beetles, the ledges cracking with ember lines, the red flask. The mock frames in `logs/level-2-stand-ins/` show where each sits. In the game, the goblins and beetles also have the outline shader.

## How a level session uses the contract

Run 6b's section, still true, with what this session learned and Revision 7's addition. A level session adds only:
- one entry in `game/app/levels.gd`'s list;
- its scene and art under `game/content/<id>/`, with the stand-ins' record `art/stand_ins.json` (R7.4);
- its route, `game/tests/level_routes/<id>.json`;
- its drawing module, `tools/stand_ins/<id>.py` (R7.4).

Anything else needs a dated revision of the brief first, as Revisions 6 and 7 show. `tools/draw_stand_ins.py` is now shared like `tools/make_placeholders.py`: after this session, a change to it needs a dated revision first (R7.4).

**Steps** (Run 6b's handoff gives each in full: `git show a9fe6c5c:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
1. **The list entry.**
2. **The art.** Write the manifest, run the script, import, set mipmaps on everything but backdrops, then import again.
   Then **the stand-ins** (R7.3):
   - write `tools/stand_ins/<id>.py`, one `draw_<name>` function per manifest row, each looking like the GDD and the level's image prompts. Import the shared helpers with `from draw_stand_ins import …`;
   - `python3 tools/draw_stand_ins.py <id>`, then `--check <id>`, which must say `stand-in` for every row;
   - import once, and check with `git diff` that no `.import` file changed. For files git does not track yet, compare SHA-256 listings before and after, as `logs/level-2-stand-ins/06_…` and `08_…` do;
   - compose mock frames at the scene's positions for the author to look at before playing (`logs/level-2-stand-ins/mock_frames.py` is Level 2's).
3. **The scene,** with the six nodes LW1 needs: `StartPoint`, `Bounds/Right`, `Enemies`, `Waystone`, `Portal`, `SwordPickup`. Every child of `Enemies` needs `reset()`.
4. **The route.** Tune it from the `STEP` lines until it reaches the circle with no death.
5. **Every suite in the bracket,** with the walk test twice.

**What Level 2 learned:**
- **Probe before planning.** Run every suite on a throwaway copy with a stand-in level in the list (R6.1). R5.4's list of six assertions was short by eleven.
- **Give the probe's stand-in level at least one enemy that is not a scorpion,** such as a goblin. Level 2's had none, so it hid that four helpers cast every `Enemies` child to `Scorpion` (Gate 1, above).
- **Each worktree has its own scratch folder,** `../scratch-home` beside its `assignment-10/`. The path in Run 6b's commands is the main checkout's.
- **New things can reuse existing classes.** A subclass of `Goblin` is defeated by Rudy's sword with no change to Rudy. Main resets `Enemies`' children after a death, so a pickup that must come back belongs there.
- **Rudy's hearts have one writer.** `heal()` is now the public way to add one; nothing else may set `hearts`.
- **Grey placeholders give no feel of play** (the author, after playing Level 2). Draw the stand-ins before the author's first play (Revision 7).
- **Never give the author a play command under the tests' `../scratch-home`.** A play there saves where GD4 and NP2 look, and fails them. Use `../play-home`.
- **A rule that does nothing needs a sign.** S-02's "does nothing at full health" read as a bug in play (Revision 8). When a level has a thing that sometimes does nothing, show why.
- **The stand-in self-test uses Level 2's module and manifest as its sample.** It renders them into `../scratch-home/stand-in-selftest/` and does not read Level 2's PNGs, so it keeps working after the author's images replace them.

**Level 3 (`giant_wood`), between `level_2` and `dunes`, as section 9 plans.** Predicted, not run: the probe must confirm it. Level 2's card would then lead to Giant Wood, so these would change:
- **R13.9 and EC4's fixture**, which reach the dunes through Level 2's card. Each would need one more card on the way.
- **LV1, LV4, and TM7's "every level" fixture.**

Level 1's card, R13.4, R13.6, R13.8, L2, L3, EC1, EC5, TM6, GU2 and `checks.gd:430` still lead to Level 2 and should not change. The walk test would count 21 checks with four levels.

## The main session's check and merge, 2026-12-17

Claude Code wrote this section in the main session, after the author asked it to look at the commit. Its scripts and logs are outside the repository and are not committed.

**Scope.** All 58 files in `87f8af90` fall under Revisions 6–8:
- `rudy.gd` only gains `heal()`, 11 added lines and none removed (X1);
- the eight re-pinned test files keep their number of checks: `checks.gd` 134, `test_scorpion_r13_go_on.gd` 10, and so on, each the same before and after;
- `scorpion_rule_test.gd` and `levels.gd` only gain lines;
- `tools/draw_stand_ins.py` is X4;
- `tools/make_placeholders.py`, the walk test, Main, the HUD, `game/shaders/` and `teach/` are unchanged.

**A clean copy.** `git archive 87f8af90` of this folder was unpacked into a scratch folder, so no uncommitted file from the worktree could help it, and put in a throwaway git repository to show what an import adds:

| Check | Result |
|---|---|
| Import of `game`, `teach/solution`, `teach/starter` | exit 0 each, no `ERROR`; `git status --short` shows nothing outside `logs/`, before and after every suite |
| The walk test, twice under the copy's scratch `HOME` and once plain | `RESULT PASS: 16 checks, 0 failed, 2590 frames` each; `COUNTED:` 734, 931, 481 each time |
| `test_level_2`, scratch and plain | `RESULT PASS: 17 checks, 0 failed, 1479 frames` each |
| Every other suite in `CLAUDE.md`'s list, in the bracket | the counts of "Every test, with its result"; the audit's digest `3793a39b…` |
| The teaching projects | solution 3 of 3 on each exercise; starter fails 2, 1 and 2, on assertions |
| `make_placeholders.py --self-test`; `draw_stand_ins.py --self-test`; `draw_stand_ins.py --check level_2`; `make_placeholders.py --check` on Level 2's manifest | all exit 0; `counts: 11 stand-in` |
| Forbidden lines | none. The `ERROR:` lines are only "resources still in use at exit" and WR6's `level_9` line |
| Costs | scorpions 0.0044 ms (at most 0.0046); effect A +0.0068 ms, apart from its control |
| The author's real save | unchanged at both ends, `99dac845…389402` |

**The merge.** Asked whether to merge both branches, the author answered "提示词那个分支不用合并了" ("the prompts branch need not be merged"). `shuai-z/assignment-10` was fast-forwarded to `87f8af90`, and one import in the main checkout added no file. The image prompts commit, `17f39aeb` on `claude/xenodochial-jones-9928e8`, stays on its own branch.

## What the next run may rely on

- **Level 2**, as R6.2 lays it out, between Level 1 and the dunes in the list. Its route passes with 0 hits, 931 ticks, on every run.
- **`test_level_2`**: 17 PASS. Five of R6.4's six named mutations fail their check (for m1, see above), and all six of Revision 8's.
- **The walk test**: 16 PASS, with Level 1 734, Level 2 931 and the dunes 481 on both runs.
- **`level_2_fresh()`, `LEVEL_2`, `LEVEL_2_START`, `NEAR_PORTAL_2`** in `scorpion_rule_test.gd`, for any test that reaches Level 2.
- **`Rudy.heal()`**.
- **Every documented test passes** in its bracket (the rerun after Revision 8). Level 2 changed only R13's and the end card's frame counts; Revision 7 changed none, and Revision 8 none but `test_level_2`'s own. The author's real save was unchanged at both ends (`99dac845…389402`).
- **The stand-in driver**, `tools/draw_stand_ins.py`: its three commands, its record, and its self-test (18 PASS). `--check level_2` says `stand-in` for all 11 rows, by the SHA-256s in "The stand-in art".
- **A PNG drawn over a placeholder keeps its `.import` file and uid** (checked once, on Level 2's 11 images).
- **The walk test's fresh-Main count fix is now measured.** In route try 1, Level 2 failed, so the dunes ran on a fresh Main. The log showed `FIXTURE: a fresh Main on dunes …`, `COUNTED: dunes: 478`, `EARLY: dunes: 1` and `PASS LW3.dunes`, matching Main's save (`logs/level2-walk-tuning/walk_try1.txt`). Run 6b listed this as unverified.
- **Stale for the main session to fix in `CLAUDE.md`**, which a level session does not edit. The main session updated `CLAUDE.md` for all of these after the merge (its history line says so):
  - the level list (now three ids);
  - the walk test's count and `COUNTED` lines (16; 734, 931, 481);
  - R13's place in the list;
  - "Unconfirmed: a level between Level 1 and the dunes";
  - the new test (17 checks) and `heal()`;
  - Revision 7: the stand-in driver and its commands in "Project context" and the test list; `tools/draw_stand_ins.py` in "Ownership"; "Out of scope", which still says placeholder art is made by `make_placeholders.py` alone; and "Unconfirmed: Placeholders", whose `.import` and uid item is now checked;
  - the play command: `../play-home`, not `../scratch-home`.
- **For the image prompts session or the main session** (R7.3, decision 11): the prompts file's checking section says `replaced` means a real image. Since the stand-ins, `make_placeholders.py --check` says `replaced` for them too. That section needs a line pointing at `python3 tools/draw_stand_ins.py --check level_2`. The file is on branch `claude/xenodochial-jones-9928e8`, not here. The author decided on 2026-12-17 not to merge that branch, so the line is not added; if the prompts are ever used, `draw_stand_ins.py --check` is the check that tells a stand-in from a real image.

## For the sound work

- **A heal sound.** The GDD's sound table (`../assignment-8/pitch/GDD.md:336-355`) needs a row for it, say SFX-HEAL, and `game/systems/audio/sfx.gd` an entry. Then `health_pack.gd` plays it in place of `Sfx.play(&"pickup")` (one line).
- **That change re-pins tests.** HP1, HP2, HP4 and HP5 count `pickup` sounds (no sound at full hearts; one on taking the pack). Moving the pack to a new sound changes what they must count, so it needs a dated revision of the brief first, like every re-pin.
- **Also designed for Level 2 and not built:** SFX-BEETLE and SFX-CRUMBLE (R6.2).

## What is unverified

- **The hint and the ledges, beyond the author's own play.** The author played Level 2 twice on 2026-12-17, the second time with Revision 8, and found the hint right and nothing else wrong. The tests read only the hint's `visible` and `text` and the flask's x; no window was opened in this session.
- **How the stand-ins look in the game.** No window was opened; the mock frames are Pillow compositions, without the outline shader or animation. The beetles and goblins flip when they walk left (`flip_h`), which the mock frames do not show.
- **The health pack's reach in play** is shown once, outside the suite. Before Revision 8, a diagnostic in a scratch copy jumped from NarrowA under the flask: at 3 hearts the circle was reached on the jump's fifth tick, and at 2 hearts, after BeetleD's hit, the jump took the pack (2 → 3). The author also reached it in play. The suite's HP checks still place Rudy at it.
- **m1**, an equivalent mutation as written (above).
- **The Level 3 predictions** above.
- **The same bytes on another machine,** for both tools, and mipmaps in play: as in Run 6a. A PNG over a placeholder keeping its `.import` and uid is now checked for the stand-ins, but not yet for one of the author's images.
- **The stand-ins' looks against the GDD** are Claude's reading of the GDD and the image prompts (R7.2). The author approved the samples; the author's own images replace them later.
- **The cost scripts** ran once each per rerun, not in three fresh processes. In the rerun after Revision 8 they were noisy under load and were run once more alone ("The final rerun, after Revision 8").
