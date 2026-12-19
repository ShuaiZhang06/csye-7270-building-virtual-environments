extends "res://tests/save_game_test.gd"
## Best times through the real game (CHANGE-BRIEF.md S7, S10). Run 2b.
##   ./scripts/run-test.sh test_save_game_best.tscn 60
## SG1 a first completion of Level 1 writes exactly the counted ticks / 60,
##     and the end card has no save line;
## SG2 a slower completion writes nothing;
## SG3 a faster one replaces the best;
## SG4 Level 3 saves under its own id, giant_wood, beside Level 1's best.
## Each run starts straight in play (no title), idles a fixed number of
## counted ticks, then a fixture near the circle and D held.
## Revision 14 (CHANGE-BRIEF.md, R14.6) re-pinned SG4: the dunes left the level
## list and their stretch is now Level 3's desert half, so a finished dunes Main
## saves nothing (its scene has no id). SG4 completes Level 3 instead, from
## NEAR_PORTAL_GW on a fresh Giant Wood Main, and expects its best under
## "giant_wood"; Level 1's best must stay, as before. Re-pinned by Claude Code
## (Claude Opus 5.5) in the Revision 14 session.

const LEVEL_3_ID := "giant_wood" ## Level 3's id in the level list (R14.2, J2)


func _ready() -> void:
	var p := setup_dir("game-best") + "/progress.json"
	var st := use_save(p)

	ticks = 0
	await start_main(LEVEL_1, false)
	await until(func() -> bool: return ticks >= 32, 120)
	if not await to_circle(NEAR_PORTAL_1, "Level 1"):
		return
	var t1 := ticks
	var best1: Variant = file_best(p, "level_1")
	print("COUNTED: Level 1, run 1: %d ticks; file: %s" % [t1, text_of(p).c_escape()])
	if not await wait_for_card():
		return
	var lines := card_lines()
	check("SG1", st == Progress.Load.MISSING and best1 == t1 / 60.0 and Progress.best_seconds("level_1") == t1 / 60.0
			and not FileAccess.file_exists(p + ".tmp") and not lines.has(SAVE_FAILED_TEXT),
			"a first completion of Level 1 writes its best as exactly the ticks the test counted / 60, with no save line on the card",
			"%d ticks; file best %s, ticks / 60 = %s; card %s" % [t1, str(best1), str(t1 / 60.0), str(lines)],
			"S10: best_seconds is the ticks in play / 60; S7: the first completion writes")

	var sha1 := sha(p)
	ticks = 0
	await fresh_main(LEVEL_1, false)
	await until(func() -> bool: return ticks >= 92, 200)
	if not await to_circle(NEAR_PORTAL_1, "Level 1"):
		return
	var t2 := ticks
	print("COUNTED: Level 1, run 2: %d ticks" % t2)
	check("SG2", t2 > t1 and sha(p) == sha1 and file_best(p, "level_1") == t1 / 60.0,
			"a slower completion writes nothing",
			"%d ticks > %d; sha256 %s -> %s" % [t2, t1, sha1, sha(p)],
			"S7: only a first completion or a better time is written")

	ticks = 0
	await fresh_main(LEVEL_1, false)
	if not await to_circle(NEAR_PORTAL_1, "Level 1"):
		return
	var t3 := ticks
	var best3: Variant = file_best(p, "level_1")
	print("COUNTED: Level 1, run 3: %d ticks; file: %s" % [t3, text_of(p).c_escape()])
	check("SG3", t3 < t1 and best3 == t3 / 60.0 and Progress.best_seconds("level_1") == t3 / 60.0 and not FileAccess.file_exists(p + ".tmp"),
			"a faster completion replaces the best with exactly its ticks / 60",
			"%d ticks < %d; file best %s, ticks / 60 = %s" % [t3, t1, str(best3), str(t3 / 60.0)],
			"S7: a better time is written")

	ticks = 0
	await fresh_main(GIANT_WOOD, false)
	await until(func() -> bool: return ticks >= 12, 120)
	if not await to_circle(NEAR_PORTAL_GW, "Level 3"):
		return
	var t4 := ticks
	var best4: Variant = file_best(p, LEVEL_3_ID)
	print("COUNTED: Level 3: %d ticks; file: %s" % [t4, text_of(p).c_escape()])
	check("SG4", best4 == t4 / 60.0 and file_best(p, "level_1") == t3 / 60.0,
			"completing Level 3 writes its own best under \"giant_wood\", and Level 1's stays",
			"%d ticks; giant_wood %s, ticks / 60 = %s; level_1 %s" % [t4, str(best4), str(t4 / 60.0), str(file_best(p, "level_1"))],
			"saves are keyed by the level list's ids (S2)")
	finish()
