extends "res://tests/save_game_test.gd"
## A failed save on the circle (CHANGE-BRIEF.md S7, S8). Run 2b.
##   ./scripts/run-test.sh test_save_game_unwritable.tscn 60
## The save path's folder does not exist, and the module never makes one, so
## the write fails. GU1 the end card shows S7's line, last; nothing is written
## and progress stays empty; GU2 the game stays playable: Enter on the card
## goes on to Level 2 (D4), in play, without the line. Run 4 (CHANGE-BRIEF.md
## R2.3) re-pinned GU2 from "plays Level 1 again"; the Level 2 session
## (Revision 6, R6.5) re-pinned it from the dunes to Level 2, which now follows
## Level 1 in the list.


func _ready() -> void:
	var root := setup_dir("game-unwritable")
	var p := root + "/no_such_folder/progress.json"
	use_save(p)
	ticks = 0
	await start_main(LEVEL_1, false)
	if not await to_circle(NEAR_PORTAL_1, "Level 1"):
		return
	if not await wait_for_card():
		return
	var lines := card_lines()
	check("GU1", not lines.is_empty() and lines.back() == SAVE_FAILED_TEXT and lines.count(SAVE_FAILED_TEXT) == 1
			and not DirAccess.dir_exists_absolute(root + "/no_such_folder") and not Progress.is_completed("level_1"),
			"when the save fails, the end card's last line is S7's, nothing is written and progress stays empty",
			"card %s; folder made %s; level_1 completed %s" % [str(lines), DirAccess.dir_exists_absolute(root + "/no_such_folder"), Progress.is_completed("level_1")],
			"S7: one line on the end card")
	var id := main.get_instance_id()
	print("INPUT: Enter on the card")
	await press_once(KEY_ENTER)
	if not await follow_reload(id, 30):
		check("GU2", false, "Enter on the card goes on to Level 2", "same Main after 30 frames", "S8: the game stays playable")
		finish()
		return
	var r := rudy()
	check("GU2", main.state == Main.State.PLAYING and r.mode == Rudy.Mode.PLAY and r.hearts == 3 and not hud().is_showing_end_card()
			and level_file() == LEVEL_2,
			"S8: the game stays playable: Enter on the card goes on to Level 2, in play",
			"state %s, Rudy %s, hearts %d, level %s" % [state_name(), mode_name(), r.hearts, level_file()],
			"a failed save changes nothing about play")
	finish()
