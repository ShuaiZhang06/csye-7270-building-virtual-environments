extends "res://tests/scorpion_rule_test.gd"
## R13 (CHANGE-BRIEF.md section 4.2): on Level 1's end card, Enter still plays
## Level 1 again, and go_on (the right arrow or D) starts the desert stretch in
## play, with full hearts and no gear. go_on does nothing anywhere else: on the
## title, in play (where D also runs), or on the stretch's own card; and a key
## held from play into the card does not count (F10). Written in step 2b; step
## 4a added R13.9, "four scorpions, every one BURIED" on arrival
## (sessions/plan-2-review.md). R13.9 runs right after R13.6.
##   scripts/run-test.sh test_scorpion_r13_go_on.tscn 60
##
## It starts the game as a player does, on Level 1's title. Fixtures, each
## printed, carry Rudy to the teleport circles, and two reset level_path to
## start Level 1 again, as a new start of the game would.
##
## Assignment 10, Run 4 (CHANGE-BRIEF.md R2.3) re-pinned R13.3, R13.4 and
## R13.7 for D4 and decision F: Level 1's card shows "Level complete", the time
## and "Press Enter to go on"; Enter there goes on to the dunes, arriving as
## go_on does; the dunes' card, the last level's, says "Press Enter to return to
## the title". No save path is set, so each time line is the time alone (S9).
## The time is ticks this test counts itself (S10), per Main. Since Enter now
## leaves Level 1, a fixture before R13.5 starts Level 1 again.
##
## The Level 2 session (CHANGE-BRIEF.md Revision 6, R6.5) re-pinned R13.4,
## R13.6, R13.8 and R13.9: Level 2 now follows Level 1 in the list, so Enter, the
## right arrow and D on Level 1's card go on to Level 2, which arrives fresh
## (level_2_fresh()). R13.9's four BURIED scorpions are checked where the dunes
## are now reached: after R13.6, a fixture carries Rudy to Level 2's circle, and
## Enter on its card goes on to the dunes. R13.7 then runs there, unchanged.
##
## The Level 3 session (CHANGE-BRIEF.md Revision 9, R9.5) changed only R13.9's
## path, a fixture: Giant Wood now follows Level 2, so Enter on Level 2's card
## goes on to Giant Wood (the test aborts, named, if it does not), a fixture
## carries Rudy to Giant Wood's circle (NEAR_PORTAL_GW), and Enter on its card
## goes on to the dunes. R13.9, R13.7 and R13.8 are unchanged.
##
## The Level 4 session (CHANGE-BRIEF.md Revision 11, R11.5) re-pinned R13.7:
## Level 4 now follows the dunes, so the dunes are a middle level, and their
## card's last line is "Press Enter to go on", not "Press Enter to return to the
## title". The right arrow and D still do nothing there: go_on is Level 1's
## card's only. The rest of R13.7 is unchanged.
##
## The Revision 14 session (CHANGE-BRIEF.md Revision 14, R14.6) re-pinned R13.9
## and R13.7: Level 3 is one level now, Giant Wood to the dunes, and the dunes'
## four scorpions stand in its desert half (R14.3). R13.9's path loses Giant
## Wood's card: Enter on Level 2's card goes on to Level 3, which arrives with
## its four scorpions, every one BURIED and visible at LEVEL_3_SCORPIONS on the
## ground line, read through level_3_scorpions() (X12). R13.7 then reads Level
## 3's card, reached from NEAR_PORTAL_GW, now 300 px left of its circle at
## 12460: the same lines, a middle level's, and the right arrow and D do
## nothing there. R13.8 is unchanged. NEAR_PORTAL_DUNES is no longer used.

const NEAR_PORTAL_1 := Vector2(6900, 840) ## Level 1: 300 px left of its circle
const NEAR_PORTAL_DUNES := Vector2(4500, 840) ## the stretch: past the gap, 300 px left of its circle
const GO_ON_LINE := "Press Enter to go on" ## Revision 2, decision F, line 3
const TO_TITLE_LINE := "Press Enter to return to the title" ## F, line 3 on the last level

var _ticks_of := {} ## physics ticks in play (PLAYING or DYING, S10), per Main instance id


## Counts each tick the current Main is in play, under that Main's id, so a
## reload never mixes two levels' counts. It only reads.
func _physics_process(_delta: float) -> void:
	var n := get_tree().current_scene
	if n is Main and is_instance_valid(n) and n.is_inside_tree() and n.is_node_ready() \
			and ((n as Main).state == Main.State.PLAYING or (n as Main).state == Main.State.DYING):
		var id := n.get_instance_id()
		_ticks_of[id] = _ticks_of.get(id, 0) + 1


## The card's lines decision F gives with no save path, from this test's count.
func _expected_card(enter_line: String) -> Array:
	var t: int = _ticks_of.get(main.get_instance_id(), 0)
	return ["Level complete", "Time %.2f s" % (t / 60.0), enter_line]


func _ready() -> void:
	await start_main(LEVEL_1, true)

	# R13.1 D on the title.
	var id := main.get_instance_id()
	await taps(KEY_D, 3)
	await taps(KEY_RIGHT, 3)
	await hold_until(KEY_D, func() -> bool: return false, 30)
	await wait(5)
	check("R13.1", same_main(id) and main.state == Main.State.TITLE and level_file() == LEVEL_1,
			"D and the right arrow on the title change no level",
			"same Main %s, state %s, level %s" % [same_main(id), state_name(), level_file()],
			"go_on must be read only on Level 1's end card")

	await taps(KEY_ENTER, 1)
	if not await until(func() -> bool: return main.state == Main.State.PLAYING, 30):
		abort("Enter on the title did not start play (state %s)" % state_name())
		return

	# R13.2 D in play: tapped 5 times and held 60 ticks.
	await hold_until(KEY_A, func() -> bool: return false, 30) # first to the left bound, so 60 ticks of D stay short of the spikes at 1065
	await taps(KEY_D, 5)
	await hold_until(KEY_D, func() -> bool: return false, 60)
	await wait(5)
	check("R13.2", same_main(id) and main.state == Main.State.PLAYING and level_file() == LEVEL_1,
			"D in play, tapped and held, changes no level",
			"same Main %s, state %s, level %s, Rudy at x %.1f" % [same_main(id), state_name(), level_file(),
				rudy().global_position.x],
			"go_on shares D with move_right; in play it must only move Rudy (F10)")

	# R13.3 Level 1's card: its lines under decision F.
	if not await _to_card(NEAR_PORTAL_1, "Level 1"):
		return
	var expected := _expected_card(GO_ON_LINE)
	check("R13.3", card_lines() == expected, "Level 1's end card shows its lines under decision F",
			"lines %s; expected %s" % [card_lines(), expected],
			"Revision 2, decision F: Level complete, the time alone (no save path), Press Enter to go on")

	# R13.4 Enter goes on to Level 2, arriving as go_on does (R13.6; Revision 6).
	id = main.get_instance_id()
	await taps(KEY_ENTER, 1)
	if not await follow_reload(id, 30):
		abort("Enter on Level 1's card did not reload the scene")
		return
	var r4 := rudy()
	# level_2_fresh() looks its nodes up by name, so if Enter led somewhere else
	# this check fails, naming what is missing, instead of crashing.
	var fresh := level_2_fresh() if level_file() == LEVEL_2 else "not Level 2"
	check("R13.4", level_file() == LEVEL_2 and main.state == Main.State.PLAYING and not hud().is_showing_title()
			and r4.mode == Rudy.Mode.PLAY and r4.global_position.distance_to(LEVEL_2_START) < 1.0 and r4.hearts == 3
			and r4.gear == Rudy.Gear.NONE and fresh == LEVEL_2_FRESH,
			"Enter on Level 1's card goes on to Level 2, arriving as go_on does",
			"level %s, state %s, title %s, Rudy %s at %s, hearts %d, gear %s; %s" % [level_file(), state_name(),
				hud().is_showing_title(), mode_name(), r4.global_position, r4.hearts, Rudy.Gear.keys()[r4.gear], fresh],
			"D4: Enter on a card starts the next level as a fresh level, as go_on does: in play, at its start, full hearts, no gear, every enemy and the health pack at its start (Revision 6)")

	# Fixture: Level 1 again, as a new start of the game would, for R13.5.
	Main.level_path = ""
	id = main.get_instance_id()
	get_tree().reload_current_scene()
	print("FIXTURE: Main.level_path set back to \"\" and the scene reloaded, as a new start of the game would")
	if not await follow_reload(id, 30):
		abort("the fixture's reload did not happen")
		return

	# R13.5 D held from play into the card does not go on.
	place(NEAR_PORTAL_1, "300 px left of Level 1's circle; D stays held into the card")
	id = main.get_instance_id()
	key(KEY_D, true)
	# Stop waiting if the scene is replaced: then main is freed, and reading it
	# would be a script error instead of this check's FAIL.
	if not await until(func() -> bool: return not same_main(id) or hud().is_showing_end_card(), 400):
		key(KEY_D, false)
		abort("the end card did not show (state %s)" % state_name())
		return
	if same_main(id):
		await until(func() -> bool: return not same_main(id), 30)
	var held_ok := same_main(id)
	key(KEY_D, false)
	await wait(5)
	held_ok = held_ok and same_main(id)
	check("R13.5", held_ok and hud().is_showing_end_card(), "D held from play into the card does not go on",
			("same Main true, end card %s, 30 frames after it showed with D still held" % hud().is_showing_end_card())
				if held_ok else "same Main false: the scene was replaced while D was held from play",
			"go_on must need a fresh press on the card (is_action_just_pressed), not a key still held from play")
	if not held_ok:
		finish()
		return

	# R13.6 A fresh press of the right arrow on Level 1's card starts Level 2 (Revision 6).
	await press_once(KEY_RIGHT)
	if not await follow_reload(id, 30):
		check("R13.6", false, "the right arrow on Level 1's card starts Level 2", "same Main after 30 frames",
				"go_on on Level 1's card must load the next level")
		finish()
		return
	_check_arrival("R13.6", "the right arrow on Level 1's card starts Level 2 in play, 3 hearts, no gear")

	# R13.9's way to the scorpions (Revision 6; Revision 14, R14.6): Level 2's
	# card, then Enter to Level 3, whose desert half holds them.
	if not await _to_card(NEAR_PORTAL_2, "Level 2"):
		return
	id = main.get_instance_id()
	await taps(KEY_ENTER, 1)
	if not await follow_reload(id, 30):
		abort("Enter on Level 2's card did not reload the scene")
		return
	if level_file() != GIANT_WOOD:
		abort("Enter on Level 2's card did not go on to Level 3 (level %s)" % level_file())
		return

	# R13.9 (step 4a; Revision 14) Level 3 arrives with its four scorpions, each BURIED where the layout puts it.
	var found := []
	var all_buried := true
	for s in level_3_scorpions():
		found.append("%s %s at %.0f" % [s.name, s_name(s), s.global_position.x])
		all_buried = all_buried and s.state == Scorpion.State.BURIED and s.visible \
				and is_equal_approx(s.global_position.x, LEVEL_3_SCORPIONS.get(String(s.name), -1.0)) \
				and is_equal_approx(s.global_position.y, GROUND_Y)
	check("R13.9", found.size() == LEVEL_3_SCORPIONS.size() and all_buried,
			"Level 3, reached from Level 2's card, has its four scorpions, every one BURIED at its place",
			", ".join(found),
			"giant_wood.tscn places A, B, C and D on the ground line of its desert half (Revision 14, R14.3), and every scorpion starts BURIED")

	# R13.7 Level 3's card has no go_on line, and go_on does nothing there.
	if not await _to_card(NEAR_PORTAL_GW, "Level 3"):
		return
	id = main.get_instance_id()
	var lines := card_lines()
	var level_3_card := _expected_card(GO_ON_LINE) # Revision 11, R11.5; Revision 14, R14.6: a middle level's card
	await taps(KEY_RIGHT, 2)
	await taps(KEY_D, 2)
	await wait(10)
	var stayed := same_main(id) # if not, main is freed: read nothing from it
	check("R13.7", lines == level_3_card and stayed and hud().is_showing_end_card() and main.state == Main.State.COMPLETE,
			"Level 3's card has no go_on line, and the right arrow and D do nothing there",
			("lines %s (expected %s), same Main true, end card %s" % [lines, level_3_card, hud().is_showing_end_card()]) if stayed
				else "lines %s (expected %s), same Main false: the scene was replaced" % [lines, level_3_card],
			"go_on is only for Level 1's card; a middle level's card says Press Enter to go on (decision F; Revisions 11 and 14)")
	if not stayed:
		finish()
		return

	# R13.8 D on Level 1's card starts Level 2 too (Revision 6).
	Main.level_path = ""
	id = main.get_instance_id()
	get_tree().reload_current_scene()
	print("FIXTURE: Main.level_path set back to \"\" and the scene reloaded, as a new start of the game would")
	if not await follow_reload(id, 30):
		abort("the fixture's reload did not happen")
		return
	if not await _to_card(NEAR_PORTAL_1, "Level 1"):
		return
	id = main.get_instance_id()
	await press_once(KEY_D)
	if not await follow_reload(id, 30):
		check("R13.8", false, "D on Level 1's card starts Level 2", "same Main after 30 frames",
				"go_on is on D as well as the right arrow")
		finish()
		return
	_check_arrival("R13.8", "D on Level 1's card starts Level 2 in play, 3 hearts, no gear")
	finish()


## Carries Rudy to a circle (a fixture, then D held until the level is
## complete) and waits for the end card.
func _to_card(at: Vector2, where: String) -> bool:
	place(at, "300 px left of %s's teleport circle" % where)
	if not await hold_until(KEY_D, func() -> bool: return main.state == Main.State.COMPLETE, 120):
		abort("Rudy did not reach %s's circle (at %s)" % [where, rudy().global_position])
		return false
	if not await until(func() -> bool: return hud().is_showing_end_card(), 300):
		abort("%s's end card did not show" % where)
		return false
	await wait(2)
	return true


func _check_arrival(id: String, what: String) -> void:
	var r := rudy()
	check(id, level_file() == LEVEL_2 and main.state == Main.State.PLAYING and not hud().is_showing_title()
			and r.mode == Rudy.Mode.PLAY and r.global_position.distance_to(LEVEL_2_START) < 1.0 and r.hearts == 3
			and r.gear == Rudy.Gear.NONE,
			what,
			"level %s, state %s, title %s, Rudy %s at %s, hearts %d, gear %s" % [level_file(), state_name(),
				hud().is_showing_title(), mode_name(), r.global_position, r.hearts, Rudy.Gear.keys()[r.gear]],
			"go_on starts the next level, Level 2, as a fresh level: in play, at its start, full hearts, no gear (Revision 6)")
