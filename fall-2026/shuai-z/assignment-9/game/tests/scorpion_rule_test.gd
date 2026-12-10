extends Node
## The shared base of the scorpion's rule tests, test_scorpion_rNN_*.tscn
## (CHANGE-BRIEF.md sections 4.2 and 4.4; the accepted plan,
## sessions/plan-2-review.md). A rule test extends this file and runs as a
## scene at --fixed-fps 60:
##   scripts/run-test.sh test_scorpion_r14_flow.tscn 60
##
## Rules every rule test keeps:
## - It runs the real Main: main.tscn is added under root and made the current
##   scene, so Enter on an end card takes the real reload_current_scene() path
##   (evidence/step-0-probe/README.md, fact 1).
## - Rudy moves only through InputEventKey events for the project's physical
##   keys, sent with Input.parse_input_event. A placement of Rudy is a fixture,
##   and place() prints "FIXTURE:".
## - It reads only Main's public state, the HUD's is_showing_* methods and the
##   end card's labels, Rudy's position, mode, hearts and gear, and (from
##   step 4) each scorpion's state and position. It never calls a decision
##   function and never sets a state.
## - One PASS/FAIL line per assertion, with what it measured; on a FAIL, a hint.
##   Then a RESULT line, and exit 1 on any failure.

const MAIN_SCENE := "res://app/main.tscn"
const DUNES := "res://content/dunes/dunes.tscn"
const LEVEL_1 := "res://content/level_1/level_1.tscn"

var main: Main
var _failures := 0
var _checks := 0
var _frames := 0


## Starts Main on a level, as the game would: with the title, or straight into
## play, as after Enter on an end card or go_on.
func start_main(level_path: String, with_title: bool) -> void:
	Main.level_path = "" if level_path == LEVEL_1 else level_path
	Main.title_shown = not with_title
	main = (load(MAIN_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().process_frame
	get_tree().current_scene = main
	await wait(2)


## After a reload: the new Main.
func follow_reload(old_id: int, limit: int) -> bool:
	if not await until(func() -> bool: return not same_main(old_id), limit):
		return false
	await wait(3)
	main = get_tree().current_scene
	return true


# --- Reading ---

func rudy() -> Rudy:
	return main.get_node("Rudy")


func hud() -> Hud:
	return main.get_node("Hud")


func same_main(id: int) -> bool:
	var cs := get_tree().current_scene
	return cs != null and cs.get_instance_id() == id


## The level Main runs, by its scene file.
func level_file() -> String:
	var level := main.get_child(0)
	return level.scene_file_path if level else ""


func card_lines() -> Array[String]:
	var out: Array[String] = []
	for child in main.get_node("Hud/EndCard/Lines").get_children():
		if child is Label and child.visible:
			out.append(child.text)
	return out


func state_name() -> String:
	return Main.State.keys()[main.state]


func mode_name() -> String:
	return Rudy.Mode.keys()[rudy().mode]


# --- Driving ---

func key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)


func taps(code: Key, n: int) -> void:
	for i in n:
		key(code, true)
		await wait(3)
		key(code, false)
		await wait(3)


## A press read on the next frame, with its release sent on that frame, so the
## key is up again from the frame after (evidence/step-0-probe/README.md,
## fact 6). For a press that reloads the scene: a longer tap would still hold
## the key in the new scene's first frames.
func press_once(code: Key) -> void:
	key(code, true)
	await wait(1)
	key(code, false)


## Holds a key until cond holds or limit frames pass; releases it either way.
func hold_until(code: Key, cond: Callable, limit: int) -> bool:
	key(code, true)
	var ok := await until(cond, limit)
	key(code, false)
	return ok


func place(at: Vector2, why: String) -> void:
	rudy().global_position = at
	print("FIXTURE: Rudy placed at %s, %s" % [at, why])


func wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame
		_frames += 1


func until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await wait(1)
	return cond.call()


# --- Reporting ---

func check(id: String, ok: bool, what: String, measured: String, hint: String) -> void:
	_checks += 1
	if ok:
		print("PASS  %s %s  (%s)" % [id, what, measured])
	else:
		_failures += 1
		print("FAIL  %s %s  (%s) - %s" % [id, what, measured, hint])


## A setup step that did not happen: the remaining checks cannot run.
func abort(why: String) -> void:
	_failures += 1
	print("FAIL  setup: %s" % why)
	finish()


func finish() -> void:
	print("RESULT %s: %d checks, %d failed, %d frames" % ["PASS" if _failures == 0 else "FAIL", _checks, _failures, _frames])
	get_tree().quit(1 if _failures > 0 else 0)
