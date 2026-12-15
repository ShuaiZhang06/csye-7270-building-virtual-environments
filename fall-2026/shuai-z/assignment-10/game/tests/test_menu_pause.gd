extends "res://tests/menu_test.gd"
## The pause menu (CHANGE-BRIEF.md M4, M5, M7, F5-F7; Revision 2, decision C).
## Run 3a.
##   HOME=../scratch-home ./scripts/run-test.sh test_menu_pause.tscn 60
## TP1 M4, F7, M7: Esc in play pauses and shows Resume, Restart level, Title
##     and Quit, with Resume focused from the first paused frame; every pause
##     button's accessibility_name equals its text;
## TP2 M2, C: while paused, ↓ and ↑ move the focus and stop at either end;
##     nothing in the level moves;
## TP3 M4, F6: Space on Resume resumes, and Rudy does not jump: his y holds
##     for 30 ticks, with no jump sound; nothing is left focused;
## TP4 M4: Esc pauses, and Esc again resumes, as before;
## TP5 M5: in the dunes, after a scorpion's hit, Restart level runs the dunes
##     again from the opening, in play: Rudy at the start with 3 hearts and no
##     gear, four BURIED scorpions, the tree not paused;
## TP6 M5, F5: Title from the dunes goes back to the title over Level 1, both
##     static variables reset, New journey focused, the tree not paused;
## TP7 F5: New journey then starts Level 1, in play, on the same screen.


func _ready() -> void:
	use_save(setup_dir("menu-pause") + "/progress.json") # no file there: empty progress (S3)
	await start_main(LEVEL_1, false)
	print("FIXTURE: Main on Level 1, in play (title_shown true)")
	await until(func() -> bool: return rudy().is_on_floor(), 60)
	await wait(5)

	# TP1
	print("INPUT: Esc")
	key(KEY_ESCAPE, true)
	var focus_frame := -1
	var seen: PackedStringArray = []
	for i in 4:
		await wait(1)
		if i == 0:
			key(KEY_ESCAPE, false)
		seen.append("%d: paused %s, focus %s" % [i, get_tree().paused, focus_text()])
		if focus_frame < 0 and get_tree().paused and focus_text() == "Resume":
			focus_frame = i
	var paused_at := -1
	for i in seen.size():
		if seen[i].contains("paused true"):
			paused_at = i
			break
	var buttons := shown_buttons(PAUSE_MENU)
	var mismatches := name_mismatches(PAUSE_MENU)
	var mode := (main.get_node("Hud/Paused") as Node).process_mode
	check("TP1", get_tree().paused and hud().is_showing_paused() and menu_shown(PAUSE_MENU) and buttons == PAUSE_BUTTONS
			and mismatches.is_empty() and paused_at >= 0 and focus_frame >= 0 and focus_frame - paused_at <= 1,
			"Esc in play pauses and shows Resume, Restart level, Title and Quit, Resume focused from the first paused frame; every accessibility_name is its button's text",
			"buttons %s; mismatched names %s; Paused process_mode %d; frames %s" % [str(buttons), str(mismatches), mode, ", ".join(seen)],
			"M4, F7, M7")

	# TP2
	var x0 := rudy().global_position.x
	var walk: PackedStringArray = []
	for code: Key in [KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_UP, KEY_UP, KEY_UP, KEY_UP]:
		walk.append(await step(code))
	check("TP2", walk == PackedStringArray(["Restart level", "Title", "Quit", "Quit", "Title", "Restart level", "Resume", "Resume"])
			and get_tree().paused and rudy().global_position.x == x0,
			"while paused, ↓ and ↑ move the focus through the four buttons and stop at either end; Rudy stays where he was",
			"focus after ↓↓↓↓↑↑↑↑: %s; paused %s; Rudy moved %.2f px" % [", ".join(walk), get_tree().paused, rudy().global_position.x - x0],
			"M2, decision C")

	# TP3
	var jumps := sfx(&"jump")
	if not await accept(KEY_SPACE, "Resume"):
		abort("Resume did not have the focus")
		return
	await until(func() -> bool: return not get_tree().paused, 10)
	var y0 := rudy().global_position.y
	var max_dy := 0.0
	for i in 30:
		await wait(1)
		max_dy = maxf(max_dy, absf(rudy().global_position.y - y0))
	check("TP3", not get_tree().paused and not hud().is_showing_paused() and max_dy == 0.0 and sfx(&"jump") == jumps
			and focus_text() == "(none)" and main.state == Main.State.PLAYING,
			"Space on Resume resumes play, and Rudy does not jump; nothing is left focused",
			"paused %s, menu showing %s; y moved at most %.2f px over 30 ticks; jump sounds +%d; focus %s" % [
				get_tree().paused, hud().is_showing_paused(), max_dy, sfx(&"jump") - jumps, focus_text()],
			"M4, F6")

	# TP4
	print("INPUT: Esc")
	await press_once(KEY_ESCAPE)
	await wait(3)
	var paused_once := get_tree().paused and hud().is_showing_paused() and focus_text() == "Resume"
	print("INPUT: Esc")
	await press_once(KEY_ESCAPE)
	await wait(3)
	check("TP4", paused_once and not get_tree().paused and not hud().is_showing_paused() and focus_text() == "(none)",
			"Esc pauses, with Resume focused, and Esc again resumes",
			"paused with Resume focused %s; then paused %s, focus %s" % [paused_once, get_tree().paused, focus_text()],
			"M4: Esc as before")

	# TP5: the dunes, after a hit.
	await fresh_main(DUNES, false)
	print("FIXTURE: Main on the dunes, in play (title_shown true)")
	var start_x := (main.get_child(0).get_node("StartPoint") as Marker2D).global_position.x
	place(Vector2(1100, GROUND_Y), "200 px left of scorpion A (1300), inside its wake radius, standing still")
	if not await until(func() -> bool: return rudy().hearts < 3, 300):
		abort("scorpion A did not hit Rudy within 300 frames")
		return
	var hit_hearts := rudy().hearts
	var a_state := s_name(scorpion("ScorpionA"))
	print("SEEN: Rudy hit, %d hearts; scorpion A %s" % [hit_hearts, a_state])
	print("INPUT: Esc")
	await press_once(KEY_ESCAPE)
	await wait(2)
	await step(KEY_DOWN)
	var old_id := main.get_instance_id()
	if not await accept(KEY_ENTER, "Restart level"):
		abort("Restart level did not have the focus")
		return
	if not await follow_reload(old_id, 30):
		abort("Restart level did not start a new Main")
		return
	await wait(2)
	var fresh := scorpions_fresh()
	check("TP5", level_file() == DUNES and main.state == Main.State.PLAYING and mode_name() == "PLAY" and not get_tree().paused
			and not hud().is_showing_title() and not hud().is_showing_paused() and rudy().hearts == 3 and rudy().gear == Rudy.Gear.NONE
			and absf(rudy().global_position.x - start_x) < 1.0 and fresh == "all four BURIED at their starts",
			"after a hit in the dunes, Restart level runs the dunes again from the opening, in play, with 3 hearts and four BURIED scorpions",
			"before: %d hearts, A %s; after: level %s, state %s, Rudy %s at x %.1f (start %.1f), hearts %d, gear %s, paused %s; %s" % [
				hit_hearts, a_state, level_file(), state_name(), mode_name(), rudy().global_position.x, start_x, rudy().hearts,
				Rudy.Gear.keys()[rudy().gear], get_tree().paused, fresh],
			"M5")

	# TP6
	print("INPUT: Esc")
	await press_once(KEY_ESCAPE)
	await wait(2)
	await step(KEY_DOWN)
	await step(KEY_DOWN)
	old_id = main.get_instance_id()
	if not await accept(KEY_ENTER, "Title"):
		abort("Title did not have the focus")
		return
	if not await follow_reload(old_id, 30):
		abort("Title did not start a new Main")
		return
	await wait(2)
	check("TP6", level_file() == LEVEL_1 and Main.level_path == "" and not Main.title_shown and main.state == Main.State.TITLE
			and hud().is_showing_title() and mode_name() == "WAITING" and focus_text() == "New journey" and not get_tree().paused,
			"Title from the dunes goes back to the title over Level 1, with both static variables reset and New journey focused",
			"level %s (level_path \"%s\", title_shown %s), state %s, Rudy %s, focus %s, paused %s" % [
				level_file(), Main.level_path, Main.title_shown, state_name(), mode_name(), focus_text(), get_tree().paused],
			"M5, F5")

	# TP7
	var main_id := main.get_instance_id()
	if not await accept(KEY_ENTER, "New journey"):
		abort("New journey did not have the focus")
		return
	await until(func() -> bool: return main.state == Main.State.PLAYING, 10)
	await wait(2)
	check("TP7", main.state == Main.State.PLAYING and mode_name() == "PLAY" and same_main(main_id) and level_file() == LEVEL_1,
			"New journey then starts Level 1, in play, on the same screen",
			"state %s, Rudy %s, same Main %s, level %s" % [state_name(), mode_name(), same_main(main_id), level_file()],
			"F5: New journey after Title runs Level 1, not the dunes")
	finish()
