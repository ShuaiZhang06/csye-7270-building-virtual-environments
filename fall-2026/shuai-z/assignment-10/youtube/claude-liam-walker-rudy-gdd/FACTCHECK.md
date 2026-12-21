# FACTCHECK — Walker Rudy's GDD, Checked Against the Game.

Claude Code (Claude Opus 5.5) wrote this file on 2026-12-20. It lists every factual claim the film makes, beat by beat, with the record it comes from. Paths are relative to this folder: `../../` is `assignment-10/` at `ea2b9a4`, whose `game/`, `teach/` and `scripts/` are unchanged since `5da58145`.

**How it was checked.** Twice.
1. While building: `tools/make_stills.py` and `tools/make_sheet.py` assert each quoted phrase against its file, each tick and distance against the take's log, and cut every GDD excerpt from `../../GDD.md` by line. `./art godot-gdd --check` compares each excerpt with those lines.
2. Before the final render: a separate Claude Code subagent was given the narration, the on-screen text and the record, but not Claude's reasoning, and asked to find every place the film says more than, or something other than, the record. It found 33 (9 wrong, 8 overstated, 2 unsupported, 14 nits). Claude checked each one against the files, every one held, and the film was corrected (`_qc/DEFECTS.md`, rows 13–20). The last column says which claims that changed.

GDD lines are those of `../../GDD.md`, SHA-256 `9d658dcc…31469`.

| Beat | Claim | Source | Changed by the fact-check |
|---|---|---|---|
| B00 | walker-rudy is shuai-z's 2D platformer in Godot 4.7, six levels long | `../../README.md`; GDD line 33 (length); `../../game/project.godot` | "Repo walker-rudy" → "shuai-z's course fork, assignment-10/" (README: one folder per assignment in a fork) |
| B00 | GDD v3 gives every feature one of four labels | GDD line 16 | was "says of every feature what is actually true of it": the film itself finds rows out of date |
| B00 | Claude Code: code, tests, proposals, the GDD draft; shuai-z: decisions, play, judgments, approval | `../../CHANGE-BRIEF.md`, Revision 1, "Who wrote what"; GDD line 14; `../../FRICTIONAL.md` | "proposals" added |
| B01 | not every feature is tested; the four labels | GDD lines 16–22 | — |
| G01 | the labels' definitions; a pass shows the rule in the cases tried, not fun or fairness | GDD lines 20–21, shown verbatim | — |
| G01 | proposed features are nearly all in section 13 | GDD line 22; F-11 is proposed in section 12 (line 344) | was "all in section 13" |
| G01 | the GDD describes the game at `293869eb`; the film shows `ea2b9a4`; `game/`, `teach/`, `scripts/` unchanged since `5da58145` | GDD metadata; `git diff --stat 5da58145 ea2b9a4 -- game teach scripts` is empty | — |
| G02 | the vision sentence; the run, jump, stomp, block and a hit taking gear first are built and tested | GDD Vision and section 4 (M-01–M-05, M-08, M-09) | card was "M-01–M-09", which includes the proposed staff (M-06) and climbing (M-07) |
| G02 | no staff, no villagers; "never ends" is tested (no game over) | GDD section 13; M-11 and P3 "tested" | was "never ends is a feeling" |
| G03 | every attack has a tell; nine checks named in the row test the tells, their timing or their frames | GDD line 57 (MU2, MU9, AR2, AR9, SH2, SH8, VS3, VS9, VS10); MU9, AR9 and SH8 test frames (CHANGE-BRIEF R9.4, R11, R16) | was "the timing of each tell"; the scorpion's tell is tested by its own rule tests (Assignment 9's R3) |
| G03 | whether a player reads them with the sound off is pending | GDD line 78 (PX-02); `../../TEST-REPORT.md` (no muted playtest) | — |
| G04 | three scales, all tested, down to the walk test on all six levels | GDD section 2 (lines 61–69); LW0–LW5; TM6, TM7 and the save tests | was "to a whole level … the first two" |
| G04 | six goals pending; PX-04 moved to section 13 with the staff | GDD lines 77–83 | was "all seven" |
| G04 | shuai-z played every level, no problem recorded, no verdict on a goal, no muted playtest | GDD line 33; `../../evidence/human-checks/final/README.md`; TEST-REPORT | — |
| G05 | M-09: knockback, 0.35 s without control, 1.2 s invulnerable, flashing; with the sword, the sword flies off | GDD line 111 | was "a third of a second" |
| G05 | rudy.gd owns hearts and gear; a hit reaches them only through take_hit() | `../../CLAUDE.md`, "One authority"; `game/content/rudy/rudy.gd` (heal, fall_out, respawn_at, equip_sword also write) | was "take_hit(): the one writer" |
| G05 | checks.tscn tests a hit's effects; test_rudy_pin pins 0.35 s (T9, 21 ticks); invulnerable_tint_checks at 30, 60 and 144 fps | `game/tests/checks.gd`; `game/tests/test_rudy_pin.gd` (`HURT_TICKS := 21`); CLAUDE.md test list | was "the numbers are pinned by checks.tscn"; no check pins (350, 400) px/s, so the film names none |
| G06 | most enemies have a read-only state; the goblins and the beetle are read by `dead` | `game/content/goblin/goblin.gd:30`; CLAUDE.md ("One authority") | was "every enemy" (GDD line 131 says so; reported below) |
| G06 | Voss: 24 health, three phases, 2 a cut, only while he kneels; 16 checks | GDD S-05 (line 125); `test_level_6` VS1–VS16 | — |
| G06 | shuai-z has beaten him in play; how was not recorded; Level 6 in 184.03 s, then 69.75 s | GDD lines 33, 83; `../../evidence/human-checks/final/README.md:91`; TEST-REPORT line 170 | was "beat him once, in about three minutes" |
| G07 | S1–S10 committed in the brief (`799317c2`) before the save code (`d8074a21`); version read first; validate before change; temp file and rename; tests never touch the real save; quit and relaunch by hand | CHANGE-BRIEF section 3; `git log`; GDD section 5 (S-07); TEST-REPORT | — |
| G08 | fresh HOME: the title offers New journey and Quit; Level 1 by the walk test's route; a hit takes the sword; card "Time 13.07 s · Best 13.07 s · New best"; Level 2 15.77 s; relaunch shows Continue, which starts Level 3 | `capture/gdd-01-run.log`, `capture/gdd-02-run.log`; CAPTURE.md | — |
| G09 | S-09 is the Module 14 choice; five states, every transition in `_decide()`; wake 250 px, give up beyond 450; the territory from shuai-z's stacking playtest; tests read `state` and never set it | GDD S-09 (line 129); `../../../assignment-9/CHANGE-BRIEF.md` (Revision 3, R15); `game/content/scorpion/scorpion.gd` | — |
| G10 | wake at 241.7 px (tick 1274); CHASING at 1298; A waits at x 8660; Rudy releases A at 473.7 px; the out count to 76/76; BURROWING at 506.3 px; BURIED at 1630 | `capture/gdd-02-run.log`, asserted by `tools/make_sheet.py` | — |
| G11 | a scorpion's touch costs a hit; the audit (Run 1) measured and asserted nothing; 10–50 px first hit, 60–110 second, 120–240 never | CHANGE-BRIEF line 160; `HANDOFF.md` at `19eab4c1`; GDD line 161; `evidence/audit-run1-what-it-measured.md` | was "a scorpion's hit costs a heart"; the quote's line was given as 436 |
| G11 | "我觉得公平，就不用改了" ("I think it is fair, so it does not need changing") | GDD line 161; FRICTIONAL.md lines 132, 175 | — |
| G12 | with the sword, Rudy lands at x 11714.2 (tick 1467), slides to 11737.6, 22.4 px from the gap, stands from 1472 to 1487; D's hit at 1488 takes the sword and knocks him in; one heart for the fall; back at the waystone | `capture/gdd-03-run.log`, asserted by `tools/make_sheet.py` | was "lands forty-six pixels from the gap and stands still" |
| G13 | six regions, each with one or two new ideas; Levels 2–6 built one after another, each in a session of its own; the walk test crosses all six with no death | GDD line 176 and section 6; LW0–LW5; `git log` | was "one new idea" and "all six built, each in its own session, one at a time" (Level 1 is Assignment 2's; Level 3 took two sessions) |
| G13 | every new image in Levels 2–6 is a stand-in drawn by Claude's code; routes 12–59 s against v2's 2–4 minutes, pending | GDD lines 179, 255 | was "everything past level one is stand-in art" (Rudy, the props and the scorpion are not) |
| G14 | v2's 14 story cards are out of the game; the villagers are not built; whether the story reads without the cards is pending | GDD lines 226, 236–239 | — |
| G15 | Level 1 and Rudy are Assignment 2's generated art; 81 stand-ins in Levels 2–6; the contrast check was promised on each generated layer; none exists for those levels; running it on the stand-ins or judging them by eye is pending; no warning relies on hue alone | GDD lines 253–255, 268 | was "every new layer" and "whether that is enough is pending"; the first card once called the scorpion real art (DEFECTS row 12) |
| G16 | every sound has a visual twin; seven sounds built and tested, the heal the newest; a check plays a route muted and gets the same game tick for tick; no muted playtest | GDD lines 301–315; `game/tests/checks.gd`; TEST-REPORT | — |
| G16 | this film is muted by shuai-z's decision | SOURCES.md, "Sound" (shuai-z's "影片静音" in the main session, 2026-12-20); `../../SOURCES.md` (the ElevenLabs terms) | the record of the decision was added to SOURCES.md |
| G17 | section 13 holds what is not built, all proposed | GDD section 13 | — |
| G17 | F-11 is labelled proposed (lines 344, 354) and line 390 promises PERFORMANCE.md; `ef6fbf88` wrote TEST-REPORT.md and PERFORMANCE.md; the rehearsal at `aedfd87d` passed after one fix; the clean clone of `a10` waits for the tag | GDD lines 344, 354, 390; `git show --stat ef6fbf88`; TEST-REPORT lines 73–76 | was "one row out of date" and "passed" |
| G18 | one Web preset; tests and previews excluded; thread support off; the pack exits 0, 447 entries, none from tests/ or previews/; the release exits 1, "no export template found at the expected path"; no templates (D2) | `evidence/export_presets.cfg`, `export_pack.log`, `pack_listing.txt`, `export_release.log` (copied from `../../evidence/clean-clone-aedfd87d/logs-export-rerun/`); TEST-REPORT lines 199–242 | — |
| G19 | R-01 pending; R-02 resolved for the levels, pending for the scope; R-03 open; Q-10 and Q-11 answered on 2026-12-20 | GDD lines 419–437 | chip was "R-01, R-02 PENDING" |
| L01, L02 | the twelve items word for word; the predictions (`799317c2`); the outcomes; predicted 2/5/5, outcome 3/8/1; the villagers first in the cut order | `../../../assignment-8/pitch/PROJECT-BRIEF.md:123-134` and `:64`; CHANGE-BRIEF section 5; `../../README.md`, "The pitch ledger" (copied to `evidence/readme-pitch-ledger.md`) | the source line names this folder's `evidence/` |
| BVD1 | on the clean-clone rehearsal at `aedfd87d`, every suite exits 0 at its count after one fix (a lock file from a failed release export tripped RF3); the walk test crosses all six levels with no death, three runs, the same COUNTED ticks | TEST-REPORT lines 54, 73–76; `../../evidence/clean-clone-aedfd87d/` | was "on a clean clone of the game shown here" with no fix |
| BVD1 | not proved: fun, tells read muted, stand-in contrast, the boss's fairness, a browser; one person played start to finish; the footage is scripted | TEST-REPORT lines 14, 184, 240–242; GDD line 268; CAPTURE.md | — |
| BVD2 | PA: every pack test passed; at full hearts shuai-z reported "我喝不了，没有办法交互" ("I can't drink it; there is no way to interact"); Revision 8 added the shake and "Hearts full" (`87f8af90`) | FRICTIONAL.md lines 88, 172; CHANGE-BRIEF Revision 8 | the translation follows FRICTIONAL.md (DEFECTS row 11) |
| BVD2 | PF: S1–S10 in `799317c2` before the save code in `d8074a21` | `git log` | — |
| BVD2 | TO: eight scoped runs (`19eab4c1` to `5da58145`), each from the last HANDOFF.md, shuai-z approving each plan and making each commit; Runs 1–6 in the brief's order; one session per level, one at a time (Revision 10, `495c6916`), the main session checking each on a clean copy, the three merges of 19 December just after; Runs 7 and 8 after Level 6 (Revisions 21, 22) | CHANGE-BRIEF section 9 and Revisions 10, 21, 22; `git log`; `9461db11`'s message; FRICTIONAL.md lines 32, 73, 81 | was "in a fixed order, each through shuai-z's gate, then one session per level", and "each checked … before its merge" |
| BVD3 | IJ: shuai-z called the knock fair after playing it (`aedfd87d`) | GDD line 161; FRICTIONAL.md line 175 | — |
| BVD3 | EI: Levels 2 and 3 first, then 4–6 one at a time; the desert folded into Level 3 (`c9dee6b3`); the shield brought back (`a7994213`); one new sound (`5da58145`); every earlier layer rerun at every gate; 2/5/5 became 3/8/1 | CHANGE-BRIEF D6, Revisions 10, 14, 15, 22; FRICTIONAL.md | — |
| BVD3 | shuai-z made the decisions, chose among Claude's proposals, played, judged, approved, generated the heal sound's takes, and wrote the shaders (Assignment 5); Claude Code proposed most values and designs, drafted the revisions and the GDD, wrote the code and tests, made this film | CHANGE-BRIEF Revision 1; GDD lines 14, 289, 326; CLAUDE.md, "Ownership" | was "shuai-z made every decision"; the heal takes and the shaders were missing |
| BHTF | PX-02 "warned in time"; section 11 | GDD lines 78, 295 | — |

## Errors in the committed documents, reported and not fixed

This film edits no file outside its folder. These are for shuai-z to decide:

1. GDD line 344 (F-11) and line 354 call the test report "not written yet"; line 390 says "PERFORMANCE.md will compare". `ef6fbf88` wrote both.
2. GDD line 22 says every proposed feature is in section 13; F-11 is proposed in section 12.
3. GDD line 131 says every enemy has a read-only state; the goblins (Level 1's, grey, pirate) and the beetle have only `dead` (`goblin.gd:30`).
4. GDD line 83 (PX-07) says "I beat him once"; the final session's save shows Level 6 won again, best 69.75 s.
5. FRICTIONAL.md line 174 runs Runs 1–8 together before the level sessions; Runs 7 and 8 came after Level 6.
6. FRICTIONAL.md line 175 says "Also mine: that the stand-ins are good enough to ship", while GDD R-01 and the art table call it pending.
7. README.md ledger item 12 claims "the clean clone of a10", which waits for the tag; and the README's Films row needs this film's title, file and SHA-256.

**Since fixed.** On 2026-12-20, after this film, the main session corrected all seven, in the commit that adds this folder; `../../FRICTIONAL.md`, "The two films", lists them. The README's Films row now names this film.
