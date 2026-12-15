extends "res://tests/save_game_test.gd"
## The title's warning lines, and what a real completion then writes
## (CHANGE-BRIEF.md S5, S6, S10; F2). Run 2b.
##   ./scripts/run-test.sh test_save_game_title.tscn 60
## TT1 a corrupt file: S5's line on the title; TT2 then Enter and a real
##     completion replace it with a valid file, timed from play, not the title;
## TT3 a newer file: S6's line on the title; TT4 F2: a real completion leaves
##     it byte for byte, with no save line on the card;
## TT5 no file: no warning line on the title.

const V2 := "{\"version\": 2, \"format\": \"walker-rudy.progress.v2\", \"levels\": {\"level_9\": {\"best_seconds\": 3.5}}, \"settings\": {\"music\": 0.5}}"


func _ready() -> void:
	var pc := setup_dir("game-corrupt") + "/progress.json"
	write_fixture(pc, "{\"version\": 1, \"format\": ")
	var st := use_save(pc)
	ticks = 0
	await start_main(LEVEL_1, true)
	await wait(3)
	var lines := title_lines()
	check("TT1", st == Progress.Load.CORRUPT and hud().is_showing_title() and lines.has(CORRUPT_TEXT) and not lines.has(NEWER_TEXT),
			"a corrupt save shows S5's line on the title",
			"loaded %s; title lines %s" % [Progress.Load.keys()[st], str(lines)],
			"S5: one line on the title")
	var title_ticks := ticks
	print("INPUT: Enter on the title")
	await press_once(KEY_ENTER)
	if not await until(func() -> bool: return main.state == Main.State.PLAYING, 10):
		abort("Enter did not start play")
		return
	if not await to_circle(NEAR_PORTAL_1, "Level 1"):
		return
	var t := ticks
	print("COUNTED: %d ticks in play (%d while the title showed); file: %s" % [t, title_ticks, text_of(pc).c_escape()])
	check("TT2", title_ticks == 0 and file_best(pc, "level_1") == t / 60.0 and text_of(pc).begins_with("{") and FORMAT in text_of(pc),
			"after Enter, a real completion replaces the corrupt file, timed from play, not from the title",
			"title ticks %d; file best %s, ticks / 60 = %s" % [title_ticks, str(file_best(pc, "level_1")), str(t / 60.0)],
			"S5: the next save replaces it; S10: the title does not count")

	var pn := setup_dir("game-newer") + "/progress.json"
	write_fixture(pn, V2)
	var before := sha(pn)
	st = use_save(pn)
	ticks = 0
	await fresh_main(LEVEL_1, true)
	await wait(3)
	lines = title_lines()
	check("TT3", st == Progress.Load.NEWER and hud().is_showing_title() and lines.has(NEWER_TEXT) and not lines.has(CORRUPT_TEXT),
			"a newer save shows S6's line on the title",
			"loaded %s; title lines %s" % [Progress.Load.keys()[st], str(lines)],
			"S6: one line on the title")
	print("INPUT: Enter on the title")
	await press_once(KEY_ENTER)
	if not await until(func() -> bool: return main.state == Main.State.PLAYING, 10):
		abort("Enter did not start play")
		return
	if not await to_circle(NEAR_PORTAL_1, "Level 1"):
		return
	if not await wait_for_card():
		return
	var card := card_lines()
	check("TT4", sha(pn) == before and text_of(pn) == V2 and not FileAccess.file_exists(pn + ".tmp") and not card.has(SAVE_FAILED_TEXT),
			"F2: a real completion leaves the newer file byte for byte, and the card has no save line",
			"sha256 %s -> %s; card %s" % [before, sha(pn), str(card)],
			"S6: never overwrite a newer file")

	var pm := setup_dir("game-missing") + "/progress.json"
	st = use_save(pm)
	await fresh_main(LEVEL_1, true)
	await wait(3)
	lines = title_lines()
	check("TT5", st == Progress.Load.MISSING and hud().is_showing_title() and not lines.has(CORRUPT_TEXT) and not lines.has(NEWER_TEXT) and lines.size() == 3,
			"with no save file, the title has no warning line",
			"title lines %s" % str(lines),
			"S3 (1): a missing file means empty progress, with no warning")
	finish()
