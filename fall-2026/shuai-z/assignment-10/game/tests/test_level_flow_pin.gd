extends Node
## Pin: Level 1's flow around the end card (Assignment 9; the accepted plan,
## sessions/plan-2-review.md). Written in step 1, before the scorpion change;
## L1 and L2 re-pinned in step 3 for the go_on line and key step 2b added. Run
## from the assignment folder:
##   scripts/run-test.sh test_level_flow_pin.tscn 60
##
## It runs the real Main: main.tscn is added under root and made the current
## scene, so Enter on the end card takes Main's real path,
## reload_current_scene() (main.gd:207-209), which no earlier test covers
## (evidence/step-0-probe/README.md, fact 1). This node is a sibling and
## survives the reload.
##
## L1 Level 1's end card shows exactly "Level complete", "Press Enter to play
##    again" and "Press → to go on to the dunes";
## L2 a fresh press of D on Level 1's card goes on to the desert stretch, in
##    play (R13.6 and R13.8 cover the right arrow and D in full);
## L3 Enter on the card plays Level 1 again: a new Main, in play, no title,
##    3 hearts, no gear;
## L4 D during play changes no level;
## L5 D on the title changes no level.
## Step 1 pinned L1 as two lines and L2 as "D and the right arrow on the card
## do nothing". Both failed in step 2b as planned and were re-pinned in step 3.
## Since D now leaves Level 1, L2 runs after L3, on a second card.
##
## Rules this test keeps:
## - Rudy is driven only by InputEventKey events for the project's physical
##   keys, sent with Input.parse_input_event. One placement is a fixture, and
##   it prints "FIXTURE:".
## - It reads Main's public state, the HUD's is_showing_* methods, the end
##   card's labels and Rudy's mode, hearts and gear. It never calls Main's or
##   Rudy's methods.
## Prints one PASS/FAIL line per check, then a RESULT line; quits 1 on a failure.

const MAIN_SCENE := "res://app/main.tscn"
const LEVEL_1 := "res://content/level_1/level_1.tscn"
const PINNED_LINES := ["Level complete", "Press Enter to play again", "Press → to go on to the dunes"]
const DUNES := "res://content/dunes/dunes.tscn"
const NEAR_PORTAL := Vector2(6900, 840) ## on Segment3, 300 px left of the portal (level_1.tscn)

var _failures := 0
var _checks := 0
var _frames := 0


func _ready() -> void:
	Main.title_shown = false # the game's own start: the title shows once
	var main: Main = (load(MAIN_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().process_frame
	get_tree().current_scene = main
	await _wait(2)

	# L5: D on the title.
	var id := main.get_instance_id()
	var rudy_x := _rudy(main).global_position.x
	await _taps(KEY_D, 3)
	await _hold(KEY_D, 30)
	await _wait(5)
	_check("L5", _same(id) and main.state == Main.State.TITLE and _hud(main).is_showing_title()
			and _rudy(main).mode == Rudy.Mode.WAITING and is_equal_approx(_rudy(main).global_position.x, rudy_x),
			"D on the title changes no level",
			"same Main %s, state %s, title shown %s, Rudy %s, x %.1f -> %.1f" % [_same(id), Main.State.keys()[main.state],
				_hud(main).is_showing_title(), Rudy.Mode.keys()[_rudy(main).mode], rudy_x, _rudy(main).global_position.x],
			"D on the title must do nothing; only Enter starts play")

	# Enter starts play, as before (checks.tscn covers it; here it is setup).
	await _taps(KEY_ENTER, 1)
	if not await _until(func() -> bool: return main.state == Main.State.PLAYING, 30):
		_abort("setup: Enter on the title did not start play (state %s)" % Main.State.keys()[main.state])
		return

	# L4: D during play.
	await _taps(KEY_D, 5)
	await _hold(KEY_D, 30)
	await _wait(5)
	_check("L4", _same(id) and main.state == Main.State.PLAYING and _on_level_1(main)
			and not _hud(main).is_showing_end_card(),
			"D during play changes no level",
			"same Main %s, state %s, Level 1 %s, end card %s, Rudy at x %.1f" % [_same(id), Main.State.keys()[main.state],
				_on_level_1(main), _hud(main).is_showing_end_card(), _rudy(main).global_position.x],
			"D in play only moves Rudy; it must never change the level or the scene")

	# To the teleport circle.
	await _wait(10)
	if not await _reach_card(main):
		return

	# L1: the card's lines.
	var lines := _card_lines(main)
	_check("L1", lines == PINNED_LINES, "Level 1's end card shows exactly its three lines",
			"lines %s" % [lines],
			"Level 1's card has its two lines and the go_on line (CHANGE-BRIEF.md 4.3, R13), nothing else")

	# L3: Enter plays Level 1 again.
	await _taps(KEY_ENTER, 1)
	if not await _until(func() -> bool: return not _same(id), 30):
		_check("L3", false, "Enter on the card plays Level 1 again", "same Main after 30 frames: no reload",
				"Enter on the end card must reload the scene")
		_finish()
		return
	await _wait(3)
	var fresh: Main = get_tree().current_scene
	var r := _rudy(fresh)
	_check("L3", _on_level_1(fresh) and fresh.state == Main.State.PLAYING and not _hud(fresh).is_showing_title()
			and r.mode == Rudy.Mode.PLAY and r.hearts == 3 and r.gear == Rudy.Gear.NONE,
			"Enter on the card plays Level 1 again",
			"new Main, Level 1 %s, state %s, title %s, Rudy %s, hearts %d, gear %s" % [_on_level_1(fresh),
				Main.State.keys()[fresh.state], _hud(fresh).is_showing_title(), Rudy.Mode.keys()[r.mode], r.hearts,
				Rudy.Gear.keys()[r.gear]],
			"after Enter the level starts again in play, with full hearts and no gear")

	# L2: on a second card, a fresh press of D goes on to the stretch.
	if not await _reach_card(fresh):
		return
	id = fresh.get_instance_id()
	await _taps(KEY_D, 1)
	if not await _until(func() -> bool: return not _same(id), 30):
		_check("L2", false, "a fresh press of D on Level 1's card goes on to the desert stretch, in play",
				"same Main after 30 frames: D did nothing on the card", "D is go_on on Level 1's card (R13)")
		_finish()
		return
	await _wait(3)
	var next: Main = get_tree().current_scene
	_check("L2", next.get_child(0).scene_file_path == DUNES and next.state == Main.State.PLAYING
			and not _hud(next).is_showing_title(),
			"a fresh press of D on Level 1's card goes on to the desert stretch, in play",
			"new Main, level %s, state %s, title %s" % [next.get_child(0).scene_file_path, Main.State.keys()[next.state],
				_hud(next).is_showing_title()],
			"D is go_on on Level 1's card (R13)")
	_finish()


## A fixture carries Rudy near the circle; D held walks him in; then waits for
## the end card.
func _reach_card(main: Main) -> bool:
	_rudy(main).global_position = NEAR_PORTAL
	print("FIXTURE: Rudy placed at %s, 300 px left of the teleport circle, to reach the end card" % NEAR_PORTAL)
	_key(KEY_D, true)
	var reached := await _until(func() -> bool: return main.state == Main.State.COMPLETE, 120)
	_key(KEY_D, false)
	if not reached:
		_abort("setup: Rudy did not reach the teleport circle (x %.1f)" % _rudy(main).global_position.x)
		return false
	if not await _until(func() -> bool: return _hud(main).is_showing_end_card(), 300):
		_abort("setup: the end card did not show")
		return false
	await _wait(2)
	return true


# --- Reading ---

func _rudy(main: Node) -> Rudy:
	return main.get_node("Rudy")


func _hud(main: Node) -> Hud:
	return main.get_node("Hud")


func _same(id: int) -> bool:
	var cs := get_tree().current_scene
	return cs != null and cs.get_instance_id() == id


func _on_level_1(main: Node) -> bool:
	var level := main.get_node_or_null("Level1")
	return level != null and level.scene_file_path == LEVEL_1


func _card_lines(main: Node) -> Array[String]:
	var out: Array[String] = []
	for child in main.get_node("Hud/EndCard/Lines").get_children():
		if child is Label and child.visible:
			out.append(child.text)
	return out


# --- Driving ---

func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)


func _taps(code: Key, n: int) -> void:
	for i in n:
		_key(code, true)
		await _wait(3)
		_key(code, false)
		await _wait(3)


func _hold(code: Key, frames: int) -> void:
	_key(code, true)
	await _wait(frames)
	_key(code, false)


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame
		_frames += 1


func _until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await _wait(1)
	return cond.call()


# --- Reporting ---

func _check(id: String, ok: bool, what: String, measured: String, hint: String) -> void:
	_checks += 1
	if ok:
		print("PASS  %s %s  (%s)" % [id, what, measured])
	else:
		_failures += 1
		print("FAIL  %s %s  (%s) - %s" % [id, what, measured, hint])


func _abort(why: String) -> void:
	_failures += 1
	print("FAIL  %s" % why)
	_finish()


func _finish() -> void:
	print("RESULT %s: %d checks, %d failed, %d frames" % ["PASS" if _failures == 0 else "FAIL", _checks, _failures, _frames])
	get_tree().quit(1 if _failures > 0 else 0)
