extends Node
## The shared base of the three exercise checks: test_e1_emerge,
## test_e2_give_up and test_e3_ledge. The same files are in
## teach/starter/tests/ and teach/solution/tests/. Run a check from the root
## of the repository, on the starter or on the solution:
##   GODOT_PROJECT=teach/starter scripts/run-test.sh test_e1_emerge.tscn 60
##
## Rules every check keeps:
## - It runs one of this project's scenario scenes through the real game loop
##   at --fixed-fps 60, one physics tick per frame, and reads the scene after
##   each frame.
## - Rudy (the stand-in) moves only through key events for the project's
##   keys, sent with Input.parse_input_event. A placement of Rudy is a
##   fixture, and place() prints "FIXTURE:".
## - It reads the scorpion's state, position, facing and rng_seed (a setting
##   in the scene), the size of its Shape, Rudy's position and is_in_play(),
##   and the ground blocks' position and size. It never calls the scorpion's
##   functions and never sets its state.
## - Its expected numbers are written here, from the exercise plan
##   (CHANGE-BRIEF.md sections 4.2 and 6), never read from scorpion.gd: a check
##   that took its expected value from the code under test would follow a
##   broken value and pass.
## - One PASS or FAIL line per assertion, with what it measured, and on a FAIL
##   a hint for the learner. Then a RESULT line, and exit 1 on any failure.

const GROUND_Y := 840.0 ## the ground line of every scene: Rudy's and the scorpion's feet
const WAKE_RADIUS := 250.0 ## E1: px
const EMERGE_TICKS := 24 ## E1: 0.4 s at 60 ticks/s
const LOSE_RADIUS := 450.0 ## E2: px
const GIVE_UP_S := 1.0 ## E2: s beyond LOSE_RADIUS, before the random part
const GIVE_UP_SPREAD_S := 0.5 ## E2: s, the most the random part adds
const TICKS_PER_S := 60
const CHASE_STEP := 260.0 / 60.0 ## E3: 260 px/s, in px per tick
const LEDGE_SLACK := 10.0 ## E3: its front stops within this many px of the edge

var scene: Node2D
var tick := 0 ## physics ticks since the current scene started
var _failures := 0
var _checks := 0
var _done := false
var _scorpion_before := Vector2.ZERO ## where the scorpion was when the last tick began


## Prints what the check is and which project it runs on.
func header(title: String, file: String) -> void:
	print("CHECK %s" % title)
	print("PROJECT: %s" % ProjectSettings.get_setting("application/config/name"))
	print("RUN: GODOT_PROJECT=teach/<starter or solution> scripts/run-test.sh %s 60" % file)


## Starts a scenario scene under this node, freeing the one before.
func start(path: String) -> bool:
	if scene != null and is_instance_valid(scene):
		scene.queue_free()
		await get_tree().process_frame
	scene = (load(path) as PackedScene).instantiate()
	add_child(scene)
	tick = 0
	print("SCENE: %s" % path)
	if rudy().get_index() > scorpion().get_index():
		abort("%s puts the Scorpion before Rudy among its children; Rudy must come first, so the scorpion senses him after his move on each tick" % path)
		return false
	return true


# --- Reading ---

func rudy() -> StandIn:
	return scene.get_node("Rudy")


func scorpion() -> Scorpion:
	return scene.get_node("Scorpion")


func state_name(s: Scorpion) -> String:
	return Scorpion.State.keys()[s.state]


## The distance the scorpion sensed on the last tick: Rudy where he is now
## (he moved before it on that tick), the scorpion where it was before its
## own move. Feet to feet, as the scorpion measures it.
func sensed() -> float:
	return _scorpion_before.distance_to(rudy().global_position)


## Half the width of the scorpion's box, from its Shape in the scene: its
## front is this far ahead of its origin.
func half_width(s: Scorpion) -> float:
	return ((s.get_node("Shape") as CollisionShape2D).shape as RectangleShape2D).size.x / 2.0


## E2: the give-up time, in ticks, of the k-th chase since the scorpion was
## seeded (k from 1), worked out here from the exercise plan: 1.0 s plus
## 0-0.5 s, drawn once per chase from a RandomNumberGenerator seeded with the
## scorpion's rng_seed, in whole ticks rounded up.
func expected_give_up(seed: int, k: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var n := 0
	for i in k:
		n = ceili((GIVE_UP_S + rng.randf_range(0.0, GIVE_UP_SPREAD_S)) * TICKS_PER_S)
	return n


# --- Driving ---

## One physics tick: the next frame, at --fixed-fps 60.
func step() -> void:
	_scorpion_before = scorpion().global_position
	await get_tree().process_frame
	tick += 1


func key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)


## A press read on the next tick, released on that tick.
func press_once(code: Key) -> void:
	key(code, true)
	await step()
	key(code, false)


func until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await step()
	return cond.call()


func place(at: Vector2, why: String) -> void:
	rudy().global_position = at
	print("FIXTURE: Rudy placed at %s, %s" % [at, why])


# --- Reporting ---

## "1 tick", "2 ticks".
func plural(n: int, word := "tick") -> String:
	return "%d %s%s" % [n, word, "" if n == 1 else "s"]


func check(id: String, ok: bool, what: String, measured: String, hint: String) -> void:
	_checks += 1
	if ok:
		print("PASS  %s %s  (%s)" % [id, what, measured])
	else:
		_failures += 1
		print("FAIL  %s %s  (%s)" % [id, what, measured])
		print("      HINT: %s" % hint)


## A setup step that did not happen: the check cannot go on.
func abort(why: String) -> void:
	_failures += 1
	print("FAIL  setup: %s" % why)
	finish()


func finish() -> void:
	if _done:
		return
	_done = true
	print("RESULT %s: %d checks, %d failed" % ["PASS" if _failures == 0 else "FAIL", _checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)
