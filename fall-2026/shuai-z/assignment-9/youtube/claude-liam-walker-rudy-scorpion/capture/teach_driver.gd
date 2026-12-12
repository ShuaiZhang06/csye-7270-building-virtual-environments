extends Node
## Film-only autoload, added to two isolated copies of teach/starter/ (never
## to the project itself): the starter as committed, and the starter with the
## E1 fix typed in (capture/try/02-e1-fix.diff). Its main scene,
## res://scenes/e1_wake.tscn, boots as F5 runs it. This node sends key events
## with Input.parse_input_event(), as the exercise checks do: F3, Enter, D. It
## never calls a method of the stand-in or the scorpion and assigns nothing in
## the scene; it only presses keys and reads state.
##
## The take: the title line; F3 (the debug view); Enter; D held until the
## stand-in is within 250 px of the scorpion, as E1's check walks him; then
## four seconds standing still.
##
## Each drawn frame prints one "frame N ..." line: the stand-in's x and mode,
## the scorpion's state, x, ticks in state and sensed distance, and whether
## the view shows. Each physics tick prints a "tick" line when the scorpion's
## state changes. Under Movie Maker it ends the take (exit 3) if the window
## cannot draw (see film_driver.gd).

var _scene: Node
var _rudy: Node
var _sc: Node
var _frame := 0
var _tick := 0
var _last := ""
var _movie := OS.has_feature("movie")
var _can_draw := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000
	process_physics_priority = 1000
	print("teach driver: movie %s, project %s" % [_movie, ProjectSettings.get_setting("application/config/name")])
	await get_tree().process_frame
	_scene = get_tree().current_scene
	_rudy = _scene.get_node("Rudy")
	_sc = _scene.get_node("Scorpion")
	_play()


func _st() -> String:
	return ["BURIED", "EMERGING", "CHASING", "BURROWING"][_sc.state]


func _physics_process(_delta: float) -> void:
	if _sc == null:
		return
	var now := _st()
	if now != _last:
		print("tick %d frame %d: scorpion %s -> %s at x %.1f, Rudy %.1f px (x %.1f)" % [
			_tick, _frame, _last if _last != "" else "-", now, _sc.position.x, _sc.sensed_distance, _rudy.global_position.x])
		_last = now
	_tick += 1


func _process(_delta: float) -> void:
	if _sc == null:
		_frame += 1
		return
	if _movie:
		var can := int(DisplayServer.window_can_draw())
		if can != _can_draw:
			print("draw %d %s" % [_frame, can == 1])
			_can_draw = can
			if can == 0:
				print("step: THE WINDOW CANNOT DRAW from frame %d: this take is void" % _frame)
				get_tree().quit(3)
	print("frame %d rudy x %.1f in_play %s | scorpion %s x %.1f t %d d %.1f view %s" % [
		_frame, _rudy.global_position.x, _rudy.is_in_play(), _st(), _sc.position.x, _sc.ticks_in_state,
		_sc.sensed_distance, _sc.get_node("AiDebug").visible])
	_frame += 1


func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	print("key %d: %s %s" % [_frame, OS.get_keycode_string(code), "down" if pressed else "up"])


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _press_once(code: Key) -> void:
	_key(code, true)
	await _frames(1)
	_key(code, false)


func _step(text: String) -> void:
	print("step %d: %s" % [_frame, text])


func _play() -> void:
	_step("the title line")
	await _frames(30)
	_step("F3: the debug view on")
	await _press_once(KEY_F3)
	await _frames(30)
	_step("Enter: play starts")
	await _press_once(KEY_ENTER)
	await _frames(15)
	_step("D held: walk right toward the scorpion until within 250 px")
	_key(KEY_D, true)
	for i in 240:
		await _frames(1)
		if _sc.sensed_distance <= 250.0:
			break
	_key(KEY_D, false)
	_step("D released, %.1f px away" % _sc.sensed_distance)
	await _frames(120)
	_step("quit")
	get_tree().quit()
