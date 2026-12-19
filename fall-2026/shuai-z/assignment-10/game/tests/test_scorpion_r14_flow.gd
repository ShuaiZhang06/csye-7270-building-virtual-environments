extends "res://tests/scorpion_rule_test.gd"
## R14 (CHANGE-BRIEF.md section 4.2): the desert stretch runs Main's level
## flow. A fall brings Rudy back to its start, or to its waystone once it is
## lit; its teleport circle shows the end card; Enter there plays the stretch
## again, from its start. Written in step 2a, with no scorpions yet; step 4a
## added R14.6, a defeat by a scorpion before the waystone
## (sessions/plan-2-review.md).
##   scripts/run-test.sh test_scorpion_r14_flow.tscn 60
##
## The stretch is started straight into play, as go_on will start it (R13).
## Rudy is moved between the checks by fixtures, each printed; every move after
## a fixture is input.
##
## Assignment 10, Run 4 (CHANGE-BRIEF.md R2.3) re-pinned R14.4 and R14.5 for D4
## and decision F. The dunes are the last level in the list, so its card shows
## "Level complete", the time and "Press Enter to return to the title", and
## Enter there returns to the title over Level 1, New journey focused. No save
## path is set, so the time line is the time alone (S9). The time is ticks this
## test counts itself, and it includes R14.2's and R14.3's falls and respawns,
## as S10 says. R14.6 starts from a fresh stretch, a printed fixture.
##
## The Level 4 session (CHANGE-BRIEF.md Revision 11, R11.5) re-pinned R14.4 and
## R14.5: Level 4 now follows the dunes, so the dunes are a middle level. Their
## card shows a middle level's lines, "Level complete", the time and "Press
## Enter to go on", and Enter there goes on to Level 4: a new Main, in play, no
## title, 3 hearts, no gear, Rudy at its start, arriving as level_4_fresh()
## checks. Before, the card said "Press Enter to return to the title" and Enter
## gave the title over Level 1. That rule is now checked on whichever level is
## last by the walk test's LW4 and LW5 (R11.5, "What this gives up").
##
## The Revision 14 session (CHANGE-BRIEF.md Revision 14, R14.6, J6) re-pinned
## R14.4 and R14.5 again: Level 3 is one level now, and the dunes left the list,
## their stretch moved into Giant Wood's desert half. dunes.tscn stays as the
## rule tests' stage, and R14 runs on it as before. Main treats a scene the list
## does not hold as the last level (levels.gd's next_path() gives "" for it), so
## the stage's card shows "Level complete", the time and "Press Enter to return
## to the title", and Enter there gives the title over Level 1: a new Main,
## Main.level_path "", New journey focused, Rudy WAITING, 3 hearts, no gear.
## That is Run 4's wording, back. Level 3's card, a middle level's, is read by
## R13.7 and EC4. R14.1-R14.3 and R14.6 are unchanged. LEVEL_4_START is no
## longer used.

const START := Vector2(300, 840) ## dunes.tscn StartPoint
const BEFORE_GAP := Vector2(4000, 840) ## 100 px left of the gap (4100 to 4300)
const BEFORE_WAYSTONE := Vector2(2150, 840) ## right of the sword (2000), left of the waystone (2300)
const AFTER_GAP := Vector2(4500, 840) ## past the gap, left of the circle (4800)
const TO_TITLE_LINE := "Press Enter to return to the title" ## Revision 2, decision F, line 3 on the last level
const GO_ON_LINE := "Press Enter to go on" ## Revision 2, decision F, line 3; the dunes' since Revision 11
const NEW_JOURNEY := "New journey" ## M1: the title's first button
const LEVEL_4_START := Vector2(300, 840) ## Revision 11, R11.2: Level 4's StartPoint

var _ticks_of := {} ## physics ticks in play (PLAYING or DYING, S10), per Main instance id


## Counts each tick the current Main is in play, under that Main's id, so a
## reload never mixes two levels' counts. It only reads.
func _physics_process(_delta: float) -> void:
	var n := get_tree().current_scene
	if n is Main and is_instance_valid(n) and n.is_inside_tree() and n.is_node_ready() \
			and ((n as Main).state == Main.State.PLAYING or (n as Main).state == Main.State.DYING):
		var id := n.get_instance_id()
		_ticks_of[id] = _ticks_of.get(id, 0) + 1


func _ready() -> void:
	await start_main(DUNES, false)

	# R14.1 The stretch starts in play at its start.
	var r := rudy()
	check("R14.1", level_file() == DUNES and main.state == Main.State.PLAYING and not hud().is_showing_title()
			and r.mode == Rudy.Mode.PLAY and r.global_position.distance_to(START) < 1.0 and r.hearts == 3
			and r.gear == Rudy.Gear.NONE,
			"the stretch starts in play, at its start, with 3 hearts and no gear",
			"level %s, state %s, title %s, Rudy %s at %s, hearts %d, gear %s" % [level_file(), state_name(),
				hud().is_showing_title(), mode_name(), r.global_position, r.hearts, Rudy.Gear.keys()[r.gear]],
			"Main must run the level level_path names, with its StartPoint")
	if level_file() != DUNES:
		abort("Main is not running the stretch, so the other R14 checks cannot run")
		return

	# R14.2 A fall before the waystone is lit: back at the start.
	place(BEFORE_GAP, "100 px left of the gap, the waystone still dark")
	if not await _fall():
		return
	r = rudy()
	check("R14.2", main.checkpoint_name == "start" and r.global_position.distance_to(START) < 2.0 and r.hearts == 2,
			"a fall in the gap before the waystone is lit brings Rudy back to the start",
			"checkpoint %s, Rudy at %s, hearts %d" % [main.checkpoint_name, r.global_position, r.hearts],
			"after a fall with hearts left, Rudy gets up at the start while the waystone is dark")

	# R14.3 Light the waystone, then fall: back at the waystone.
	place(BEFORE_WAYSTONE, "150 px left of the waystone")
	if not await hold_until(KEY_D, func() -> bool: return main.checkpoint_name == "waystone", 90):
		abort("walking right past the waystone did not light it (Rudy at %s)" % rudy().global_position)
		return
	await wait(10)
	var spawn: Vector2 = (main.get_child(0).get_node("Waystone") as Waystone).spawn_point.global_position
	place(BEFORE_GAP, "100 px left of the gap, the waystone lit")
	if not await _fall():
		return
	r = rudy()
	check("R14.3", main.checkpoint_name == "waystone" and r.global_position.distance_to(spawn) < 2.0 and r.hearts == 1,
			"a fall in the gap after the waystone is lit brings Rudy back to the waystone",
			"checkpoint %s, Rudy at %s, waystone spawn %s, hearts %d" % [main.checkpoint_name, r.global_position, spawn,
				r.hearts],
			"after a fall with hearts left, Rudy gets up at the lit waystone")

	# R14.4 The teleport circle shows the end card.
	place(AFTER_GAP, "past the gap, 300 px left of the teleport circle")
	if not await hold_until(KEY_D, func() -> bool: return main.state == Main.State.COMPLETE, 120):
		abort("Rudy did not reach the teleport circle (at %s)" % rudy().global_position)
		return
	if not await until(func() -> bool: return hud().is_showing_end_card(), 300):
		abort("the end card did not show")
		return
	await wait(2)
	var t: int = _ticks_of.get(main.get_instance_id(), 0)
	var expected := ["Level complete", "Time %.2f s" % (t / 60.0), TO_TITLE_LINE] # Revision 14, R14.6: a scene outside the list ends as the last level
	check("R14.4", main.state == Main.State.COMPLETE and rudy().mode == Rudy.Mode.CELEBRATING
			and card_lines() == expected,
			"the teleport circle shows the end card, with the last level's lines under decision F, as for any scene outside the list",
			"state %s, Rudy %s, lines %s; expected %s from %d ticks counted in play, two falls included" % [state_name(),
				mode_name(), card_lines(), expected, t],
			"decision F on the last level: Level complete, the time alone (no save path), Press Enter to return to the title; the stage is outside the list (Revision 14, J6); S10: falls and respawns count")

	# R14.5 Enter on the stage's card returns to the title over Level 1 (D4; Revision 14, R14.6).
	var id := main.get_instance_id()
	await taps(KEY_ENTER, 1)
	if not await follow_reload(id, 30):
		check("R14.5", false, "Enter on the dunes' card returns to the title over Level 1", "same Main after 30 frames: no reload",
				"Enter on the last level's card must reload the scene with the title")
		finish()
		return
	r = rudy()
	var focus := get_viewport().gui_get_focus_owner()
	var focus_text: String = (focus as Button).text if focus is Button else "(none)"
	check("R14.5", level_file() == LEVEL_1 and Main.level_path == "" and main.state == Main.State.TITLE and hud().is_showing_title()
			and focus_text == NEW_JOURNEY and r.mode == Rudy.Mode.WAITING and r.hearts == 3 and r.gear == Rudy.Gear.NONE
			and main.checkpoint_name == "start",
			"Enter on the dunes' card returns to the title over Level 1, New journey focused",
			"level %s (level_path \"%s\"), state %s, title %s, focus %s, Rudy %s, hearts %d, gear %s, checkpoint %s" % [level_file(),
				Main.level_path, state_name(), hud().is_showing_title(), focus_text, mode_name(), r.hearts, Rudy.Gear.keys()[r.gear],
				main.checkpoint_name],
			"D4: Enter on the last level's card returns to the title over Level 1 (M1: New journey focused; M2: Rudy WAITING); the stage is outside the list (Revision 14, J6)")

	# R14.6 (step 4a) Defeated by scorpion A before the waystone: back at the
	# start with 3 hearts, and every scorpion back where it started, BURIED.
	await fresh_main(DUNES, false)
	print("FIXTURE: a fresh Main on the stretch, in play at its start (Main.level_path the dunes, title_shown true), for R14.6")
	var a := scorpion("ScorpionA")
	var hurt0 := sfx(&"hurt")
	if not await wake_by_walking(a, 240):
		abort("A did not wake while Rudy walked right (state %s)" % s_name(a))
		return
	if not await until(func() -> bool: return main.state == Main.State.DYING, 900):
		abort("A did not defeat Rudy (hearts %d, A %s, %.1f px away)" % [rudy().hearts, s_name(a), dist(a)])
		return
	var cause := mode_name()
	var hits := sfx(&"hurt") - hurt0
	var chased_to := a.global_position.x
	if not await until(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 300):
		abort("Rudy did not get back up after the defeat (state %s, Rudy %s)" % [state_name(), mode_name()])
		return
	await wait(2)
	r = rudy()
	var back := []
	var all_back := true
	for s in scorpions():
		back.append("%s %s at %.0f" % [s.name, s_name(s), s.global_position.x])
		all_back = all_back and s.state == Scorpion.State.BURIED and s.visible \
				and is_equal_approx(s.global_position.x, SCORPION_STARTS.get(String(s.name), -1.0))
	check("R14.6", cause == "DEFEATED" and hits == 3 and main.checkpoint_name == "start"
			and r.global_position.distance_to(START) < 2.0 and r.hearts == 3 and all_back and back.size() == 4,
			"defeated by scorpion A before the waystone, Rudy starts over at the start, and every scorpion is back, BURIED",
			"Rudy %s after %d hits, A had chased to x %.0f; then checkpoint %s, Rudy at %s, hearts %d; %s" % [cause, hits,
				chased_to, main.checkpoint_name, r.global_position, r.hearts, ", ".join(back)],
			"Main calls reset() on every child of the level's Enemies after a death: start x, start state, visible")
	finish()


## Walks right into the gap and waits for Main to bring Rudy back.
func _fall() -> bool:
	if not await hold_until(KEY_D, func() -> bool: return main.state == Main.State.DYING, 120):
		abort("Rudy did not fall into the gap (at %s, state %s)" % [rudy().global_position, state_name()])
		return false
	if not await until(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 300):
		abort("Rudy did not get back up after the fall (state %s, Rudy %s)" % [state_name(), mode_name()])
		return false
	await wait(2)
	return true
