extends "res://tests/menu_test.gd"
## The title menu (CHANGE-BRIEF.md M1-M3, M7, F6, F7; Revision 2, decisions
## A-C). Run 3a.
##   HOME=../scratch-home ./scripts/run-test.sh test_menu_title.tscn 60
## TM1 M1, F7: the game opens on the title over Level 1, Rudy WAITING, and New
##     journey has the focus from Main's first frame;
## TM2 M1, M7, A, B: with no save file, the title shows New journey and Quit,
##     not Continue; its lines are the name, the level and A's controls line;
##     every title button's accessibility_name equals its text;
## TM3 M2, C: ↓ and ↑ move the focus, and it does not wrap; Rudy stays WAITING;
## TM4 M3, F6: Space on New journey starts Level 1 on the same screen, in play,
##     and Rudy does not jump: his y holds for 30 ticks, with no jump sound;
## TM5 M1, B: with only level_1 completed, Continue shows between New journey
##     and Quit, and New journey still has the focus;
## TM6 M3: Continue then runs Level 2, the first level with no best time, in
##     play with no title: 3 hearts, no gear, every enemy and the health pack
##     at its start (level_2_fresh());
## TM7 M3: with every level completed (level_1, level_2, giant_wood, dunes,
##     level_4, level_5, level_6), Continue runs the last level, Level 6, at
##     its start (300, 840), Voss asleep at home and every guard at its start
##     (level_6_fresh());
## TM8 M3: with only giant_wood completed, Continue runs Level 1, in play;
## TM9 B: a save whose only level is not in the list hides Continue.
## The Level 2 session (CHANGE-BRIEF.md Revision 6, R6.5) re-pinned TM6, from
## the dunes to Level 2, and TM7's fixture, whose "every level" now includes
## level_2; TM7's expected value, the dunes, is unchanged.
## The Level 3 session (CHANGE-BRIEF.md Revision 9, R9.5) re-pinned TM7's
## fixture again: its "every level" now includes giant_wood, between level_2
## and dunes. TM7's expected value, the dunes, is unchanged.
## The Level 4 session (CHANGE-BRIEF.md Revision 11, R11.5) re-pinned TM7: its
## fixture's "every level" now includes level_4, after dunes, and Continue runs
## the last level, which is now Level 4, arriving as level_4_fresh() checks.
## Before, it ran the dunes with four BURIED scorpions.
## The Revision 14 session (CHANGE-BRIEF.md Revision 14, R14.6) re-pinned TM8's
## fixture: its only completed level was dunes, which left the list (Level 3
## is one level now), so Continue was hidden (decision B, as TM9 checks). It is
## now giant_wood; the expected value, Level 1, is unchanged. TM7 is unchanged:
## its fixture still holds dunes, now an id outside the list, as the author's
## own save does, and every id in the list has a best time.
## The Level 5 session (CHANGE-BRIEF.md Revision 16, R16.5) re-pinned TM7: its
## fixture's "every level" now includes level_5, after level_4, and Continue
## runs the last level, which is now Level 5, with Rudy at LEVEL_5_START and
## the level as level_5_fresh() checks. Before, it ran Level 4, arriving as
## level_4_fresh() checks.
## The Level 6 session (CHANGE-BRIEF.md Revision 19, R19.5) re-pinned TM7: its
## fixture's "every level" now includes level_6, after level_5, and Continue
## runs the last level, which is now Level 6, with Rudy at LEVEL_6_START and
## the level as level_6_fresh() checks, through a Level 6 branch in
## _continue_to(). Before, it ran Level 5, arriving as level_5_fresh() checks.


func _ready() -> void:
	use_save(setup_dir("menu-title-none") + "/progress.json") # no file there: empty progress (S3)
	# TM1: Main started as the game would, watched from its first frame.
	Main.level_path = ""
	Main.title_shown = false
	main = (load(MAIN_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child.call_deferred(main)
	print("FIXTURE: Main started with the title over Level 1 (level_path \"\", title_shown false)")
	var focus_frame := -1
	var seen: PackedStringArray = []
	for i in 4:
		await get_tree().process_frame
		_frames += 1
		if i == 0:
			get_tree().current_scene = main
		seen.append("%d: ready %s, focus %s" % [i, main.is_node_ready(), focus_text()])
		if focus_frame < 0 and focus_text() == "New journey":
			focus_frame = i
	check("TM1", main.state == Main.State.TITLE and hud().is_showing_title() and mode_name() == "WAITING"
			and level_file() == LEVEL_1 and focus_frame >= 0 and focus_frame <= 1,
			"the game opens on the title over Level 1 with Rudy WAITING, and New journey has the focus from Main's first frame",
			"state %s, level %s, Rudy %s; frames %s" % [state_name(), level_file(), mode_name(), ", ".join(seen)],
			"M1, F7: grab_focus.call_deferred() on the first visible button")

	await wait(2)
	var buttons := shown_buttons(TITLE_MENU)
	var lines := title_lines()
	var mismatches := name_mismatches(TITLE_MENU)
	check("TM2", buttons == ["New journey", "Quit"] and lines == ["Walker Rudy", "Level 1 · Harvest Fields", CONTROLS_LINE]
			and mismatches.is_empty(),
			"with no save file the title shows New journey and Quit, not Continue, under the name, the level and the controls line; every button's accessibility_name is its text",
			"buttons %s; lines %s; mismatched names %s" % [str(buttons), str(lines), str(mismatches)],
			"M1, M7, decisions A and B")

	var after_down := await step(KEY_DOWN)
	var after_down_2 := await step(KEY_DOWN)
	var after_up := await step(KEY_UP)
	var after_up_2 := await step(KEY_UP)
	check("TM3", after_down == "Quit" and after_down_2 == "Quit" and after_up == "New journey" and after_up_2 == "New journey"
			and main.state == Main.State.TITLE and mode_name() == "WAITING",
			"↓ and ↑ move the focus and stop at either end; Rudy stays WAITING on the title",
			"focus after ↓ %s, ↓ %s, ↑ %s, ↑ %s; state %s, Rudy %s" % [after_down, after_down_2, after_up, after_up_2, state_name(), mode_name()],
			"M2, decision C")

	var main_id := main.get_instance_id()
	var jumps := sfx(&"jump")
	if not await accept(KEY_SPACE, "New journey"):
		abort("New journey did not have the focus")
		return
	await until(func() -> bool: return main.state == Main.State.PLAYING, 10)
	await wait(2)
	var y0 := rudy().global_position.y
	var max_dy := 0.0
	for i in 30:
		await wait(1)
		max_dy = maxf(max_dy, absf(rudy().global_position.y - y0))
	check("TM4", main.state == Main.State.PLAYING and mode_name() == "PLAY" and same_main(main_id) and level_file() == LEVEL_1
			and not hud().is_showing_title() and max_dy == 0.0 and sfx(&"jump") == jumps and focus_text() == "(none)",
			"Space on New journey starts Level 1 on the same screen, in play, and Rudy does not jump",
			"state %s, Rudy %s, same Main %s, level %s; y moved at most %.2f px over 30 ticks; jump sounds +%d; focus %s" % [
				state_name(), mode_name(), same_main(main_id), level_file(), max_dy, sfx(&"jump") - jumps, focus_text()],
			"M3, F6: the Button acts on the release, so Space is up when play starts")

	# TM5, TM6: only Level 1 completed.
	save_with("menu-title-level-1", ["level_1"])
	await fresh_main(LEVEL_1, true)
	await wait(2)
	buttons = shown_buttons(TITLE_MENU)
	var focus_first := focus_text()
	check("TM5", buttons == TITLE_BUTTONS and focus_first == "New journey",
			"with Level 1 completed, Continue shows between New journey and Quit, and New journey has the focus",
			"buttons %s; focus %s" % [str(buttons), focus_first],
			"M1, decision B")
	await _continue_to(LEVEL_2, "TM6", "Level 2, the first level with no best time")

	# TM7: every level completed.
	save_with("menu-title-all", ["level_1", "level_2", "giant_wood", "dunes", "level_4", "level_5", "level_6"]) # Revision 19, R19.5
	await fresh_main(LEVEL_1, true)
	await wait(2)
	await _continue_to(LEVEL_6, "TM7", "the last level, Level 6, since every level has a best time") # Revision 19, R19.5

	# TM8: only Level 3 completed (Revision 14, R14.6).
	save_with("menu-title-giant-wood", ["giant_wood"])
	await fresh_main(LEVEL_1, true)
	await wait(2)
	await _continue_to(LEVEL_1, "TM8", "Level 1, the first level with no best time")

	# TM9: a level not in the list.
	save_with("menu-title-unknown", ["level_9"])
	await fresh_main(LEVEL_1, true)
	await wait(2)
	buttons = shown_buttons(TITLE_MENU)
	check("TM9", buttons == ["New journey", "Quit"] and Progress.is_completed("level_9"),
			"a save whose only level is not in the level list hides Continue",
			"Progress has level_9 %s; buttons %s" % [Progress.is_completed("level_9"), str(buttons)],
			"decision B")
	finish()


## ↓ to Continue, Enter, and the level it runs: in play, no title.
func _continue_to(expected_level: String, id: String, what: String) -> void:
	var at := await step(KEY_DOWN)
	var old_id := main.get_instance_id()
	if not await accept(KEY_ENTER, "Continue"):
		check(id, false, "Continue runs %s" % what, "focus %s after ↓" % at, "M1: Continue should be second")
		return
	if not await follow_reload(old_id, 30):
		check(id, false, "Continue runs %s" % what, "no new Main within 30 frames", "M3")
		return
	await wait(2)
	# Read the arrival only on the level it is for, so a wrong level fails the
	# check, named, instead of reading nodes that level does not have.
	var fresh := "(no scorpions on Level 1)"
	if expected_level == DUNES:
		fresh = scorpions_fresh() if level_file() == DUNES else "not the dunes"
	elif expected_level == LEVEL_2:
		fresh = level_2_fresh() if level_file() == LEVEL_2 else "not Level 2"
	elif expected_level == LEVEL_4:
		fresh = level_4_fresh() if level_file() == LEVEL_4 else "not Level 4"
	elif expected_level == LEVEL_5: # Revision 16, R16.5
		fresh = level_5_fresh() if level_file() == LEVEL_5 else "not Level 5"
		fresh += "; Rudy at %s" % rudy().global_position
	elif expected_level == LEVEL_6: # Revision 19, R19.5
		fresh = level_6_fresh() if level_file() == LEVEL_6 else "not Level 6"
		fresh += "; Rudy at %s" % rudy().global_position
	var ok := level_file() == expected_level and main.state == Main.State.PLAYING and mode_name() == "PLAY"
	ok = ok and not hud().is_showing_title() and Main.title_shown and rudy().hearts == 3 and rudy().gear == Rudy.Gear.NONE
	ok = ok and Main.level_path == ("" if expected_level == LEVEL_1 else expected_level)
	if expected_level == DUNES:
		ok = ok and fresh == "all four BURIED at their starts"
	elif expected_level == LEVEL_2:
		ok = ok and fresh == LEVEL_2_FRESH
	elif expected_level == LEVEL_4:
		ok = ok and fresh == LEVEL_4_FRESH
	elif expected_level == LEVEL_5:
		ok = ok and fresh == LEVEL_5_FRESH + "; Rudy at %s" % rudy().global_position \
				and rudy().global_position.distance_to(LEVEL_5_START) <= 1.0
	elif expected_level == LEVEL_6:
		ok = ok and fresh == LEVEL_6_FRESH + "; Rudy at %s" % rudy().global_position \
				and rudy().global_position.distance_to(LEVEL_6_START) <= 1.0
	check(id, ok, "Continue runs %s, in play with no title: 3 hearts, no gear" % what,
			"level %s (level_path \"%s\"), state %s, Rudy %s, title showing %s, hearts %d, gear %s; %s" % [
				level_file(), Main.level_path, state_name(), mode_name(), hud().is_showing_title(), rudy().hearts,
				Rudy.Gear.keys()[rudy().gear], fresh],
			"M3; brief section 1: every scorpion BURIED at its start; Revisions 6, 11, 16 and 19: Levels 2, 4, 5 and 6 arrive fresh")
