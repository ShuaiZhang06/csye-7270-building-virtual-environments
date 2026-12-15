extends "res://tests/save_game_test.gd"
## F8: a pause does not count (CHANGE-BRIEF.md S10, F8). Run 2b.
##   ./scripts/run-test.sh test_save_game_pause.tscn 60
## The same scripted route twice, each saved to a fresh path of its own: in
## play, idle until the test has counted 32 ticks, then a fixture 300 px left
## of Level 1's circle and D held. Run B pauses with Esc after 12 counted
## ticks, holds the pause for 120 frames, and resumes with Esc. PA1 the pause
## held; PA2 both runs write the same best_seconds.

const PAUSE_FRAMES := 120


func _ready() -> void:
	var pa := setup_dir("game-pause-a") + "/progress.json"
	var pb := setup_dir("game-pause-b") + "/progress.json"

	use_save(pa)
	ticks = 0
	await start_main(LEVEL_1, false)
	await until(func() -> bool: return ticks >= 32, 120)
	if not await to_circle(NEAR_PORTAL_1, "Level 1"):
		return
	var ta := ticks
	var best_a: Variant = file_best(pa, "level_1")
	print("COUNTED: run A, no pause: %d ticks; file best %s" % [ta, str(best_a)])

	use_save(pb)
	ticks = 0
	await fresh_main(LEVEL_1, false)
	await until(func() -> bool: return ticks >= 12, 120)
	print("INPUT: Esc after %d counted ticks" % ticks)
	press_once(KEY_ESCAPE)
	await until(func() -> bool: return main.is_paused(), 10)
	var paused := 0
	var ticks_at_pause := ticks
	while main.is_paused() and paused < PAUSE_FRAMES:
		await wait(1)
		paused += 1
	var ticks_after_pause := ticks
	print("INPUT: Esc after %d paused frames" % paused)
	await press_once(KEY_ESCAPE)
	await until(func() -> bool: return not main.is_paused(), 10)
	await until(func() -> bool: return ticks >= 32, 200)
	if not await to_circle(NEAR_PORTAL_1, "Level 1"):
		return
	var tb := ticks
	var best_b: Variant = file_best(pb, "level_1")
	print("COUNTED: run B, with the pause: %d ticks; file best %s" % [tb, str(best_b)])
	check("PA1", paused == PAUSE_FRAMES and ticks_after_pause == ticks_at_pause,
			"run B stayed paused for 120 frames, and no tick of play ran meanwhile",
			"%d paused frames; counted ticks %d before, %d after" % [paused, ticks_at_pause, ticks_after_pause],
			"Esc in play pauses the tree; Main stops with it")
	check("PA2", best_a != null and best_a == best_b and ta == tb,
			"the same route with and without a 120-frame pause writes the same best_seconds",
			"A %s (%d ticks), B %s (%d ticks)" % [str(best_a), ta, str(best_b), tb],
			"S10: a pause does not count, since the tree is paused")
	finish()
