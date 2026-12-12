extends Node
## Film-only autoload, added to an isolated copy of game/ (never to the project
## itself). The real main scene, res://app/main.tscn, boots as F5 runs it. This
## node sends key events with Input.parse_input_event(), as the scorpion's rule
## tests do (game/tests/scorpion_rule_test.gd, key()): D, A, Space, J, Enter,
## the right arrow, Esc and F3. It never calls a method of Rudy, Main or a
## scorpion, never places anything, and assigns nothing in the game: it only
## presses keys and reads state, to choose when to press them.
##
## The take (one fresh boot):
##  Level 1: the title; Enter; the run to the teleport circle, jumping the
##    spikes, the goblins and the two cliffs; the end card; the right arrow
##    (go_on, R13): the desert stretch starts.
##  The stretch: F3 turns the scorpions' debug view on (R12).
##    S1, flat ground, and the territory: A wakes, emerges and chases; Rudy
##      runs back left; A stops at its territory's edge, x 1000 (R15); Esc
##      pauses and resumes (R11); A gives up and burrows (R7, R8).
##    S4 without the sword: A wakes again; Rudy jumps it while it emerges,
##      stops beyond it, and stomps it as it chases him (R4, R9).
##    The sword and the waystone. S4 with the sword: B wakes, chases, and one
##      cut defeats it.
##    S2: he runs on, over C and D, and jumps the gap. D stops at the gap's
##      edge, facing him (R5); C gives up at its territory's edge.
##    A failure: he walks back left into the gap. A heart is lost; he gets
##      back up at the waystone, every scorpion back where it started, BURIED
##      (R10, R14).
##    S3 and hysteresis: he runs right again, over B and C, and stops short of
##      D. B and C wait at their territories' edges, 300 px apart (R15). D
##      wakes and he stomps it. He steps on: beyond 450 px of B, within 450 px
##      of C. B gives up on its seed's time; C chases on (R6). He walks back
##      into C: a touch costs a heart (R4). C gives up on its own time once he
##      runs on (R7).
##    The teleport circle and the stretch's end card;
##    the right arrow does nothing there (R13); Enter plays the stretch again.
##
## Logs. Each drawn frame prints one "frame N ..." line, after the frame's last
## physics tick: the level, Main's state, Rudy, and each scorpion's state, x,
## ticks in state, give-up count and distance. Each physics tick prints a "tick"
## line for each change: a scorpion's state, Rudy's mode, hearts or gear,
## Main's state, the pause. "key" lines name each key event sent, with the
## frame. "step" lines name the script's steps.
##
## The window. On macOS Godot skips drawing while its window is covered or off
## the visible desktop, and Movie Maker then writes the last image again while
## the game runs on (Assignment 7's CAPTURE.md). So under Movie Maker the driver
## prints a "draw" line when DisplayServer.window_can_draw() changes, and ends
## the take at once (exit 3) if it turns false: that take is void.
## OS.has_feature("movie") is true under Movie Maker; Godot's own flags are not
## in OS.get_cmdline_args(), which is why Assignment 7's guard never ran.

var _main: Node
var _main_id := 0
var _rudy: Node
var _frame := 0
var _tick := 0
var _movie := OS.has_feature("movie")
var _can_draw := -1
var _last := {} ## what the last tick saw, for the "tick" change lines
var _failed := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000 # print after every other _process()
	process_physics_priority = 1000 # read each tick after the scorpions' and Rudy's
	print("film driver: movie %s" % _movie)
	await get_tree().process_frame
	_play()


# --- Reading (never writing) ---

func _bind() -> bool:
	var cs := get_tree().current_scene
	if cs == null or not cs.has_node(^"Rudy"):
		return false
	if cs.get_instance_id() != _main_id:
		_main = cs
		_main_id = cs.get_instance_id()
		_rudy = cs.get_node("Rudy")
		print("scene %d: %s, level %s" % [_frame, cs.name, _level_name()])
	return true


func _level() -> Node:
	return _main.get_child(0)


func _level_name() -> String:
	return String(_level().name)


func _in_dunes() -> bool:
	return _level_name() == "Dunes"


func _scorpions() -> Array:
	if not _in_dunes():
		return []
	return _level().get_node("Enemies").get_children()


func _sc(letter: String) -> Node:
	return _level().get_node("Enemies/Scorpion" + letter)


func _st(s: Node) -> String:
	return ["BURIED", "EMERGING", "CHASING", "BURROWING", "DEFEATED"][s.state]


func _main_state() -> String:
	return ["TITLE", "PLAYING", "DYING", "COMPLETE"][_main.state]


func _mode() -> String:
	return ["WAITING", "PLAY", "HURT", "DEFEATED", "FALLEN", "RESPAWNING", "CELEBRATING"][_rudy.mode]


func _end_card() -> bool:
	return _main.get_node("Hud").is_showing_end_card()


func _view_on() -> bool:
	for s in _scorpions():
		return s.get_node("AiDebug").visible
	return false


func _physics_process(_delta: float) -> void:
	if not _bind():
		return
	var now := {
		"main": _main_state(), "mode": _mode(), "hearts": _rudy.hearts, "gear": _rudy.gear,
		"paused": get_tree().paused, "level": _level_name(),
	}
	for s in _scorpions():
		now[String(s.name)] = _st(s)
	for k in now:
		if _last.get(k) != now[k]:
			var extra := ""
			if String(k).begins_with("Scorpion"):
				var s := _level().get_node("Enemies/" + String(k))
				extra = " at x %.1f, Rudy %.1f px (x %.1f), out %d/%d, seed %d" % [
					s.position.x, s.sensed_distance, _rudy.global_position.x, s.out_ticks, s.give_up_ticks, s.rng_seed]
			print("tick %d frame %d: %s %s -> %s%s" % [_tick, _frame, k, _last.get(k, "-"), now[k], extra])
	_last = now
	_tick += 1


func _process(_delta: float) -> void:
	if not _bind():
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
	var line := "frame %d %s %s rudy x %.1f y %.1f %s hearts %d gear %d face %d floor %s paused %s view %s" % [
		_frame, _level_name(), _main_state(), _rudy.global_position.x, _rudy.global_position.y, _mode(),
		_rudy.hearts, _rudy.gear, _rudy.facing, _rudy.is_on_floor(), get_tree().paused, _view_on()]
	for s in _scorpions():
		line += " | %s %s x %.1f t %d out %d/%d d %.1f face %d probe %s %s" % [
			String(s.name).substr(8), _st(s), s.position.x, s.ticks_in_state, s.out_ticks, s.give_up_ticks,
			s.sensed_distance, s.facing, s.probe_fresh, s.probe_hit]
	print(line)
	_frame += 1


# --- Keys ---

func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	print("key %d: %s %s" % [_frame, OS.get_keycode_string(code), "down" if pressed else "up"])


## A press read on the next frame, released on that frame (as press_once() in
## scorpion_rule_test.gd).
func _press_once(code: Key) -> void:
	_key(code, true)
	await _frames(1)
	_key(code, false)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _until(what: String, cond: Callable, limit: int) -> bool:
	for i in limit:
		if _bind() and cond.call():
			return true
		await _frames(1)
	if _bind() and cond.call():
		return true
	print("step: FAILED waiting for: %s (frame %d)" % [what, _frame])
	_failed = true
	return false


## Holds a key until cond holds; releases it either way.
func _hold_until(code: Key, what: String, cond: Callable, limit: int) -> bool:
	_key(code, true)
	var ok := await _until(what, cond, limit)
	_key(code, false)
	return ok


func _rx() -> float:
	return _rudy.global_position.x


## True when something Rudy should jump over starts close ahead: in Level 1 a
## cliff, spikes or a live goblin, as checks.gd's route decides; in the
## stretch the gap (unless `into_gap`) and any scorpion that is out of the sand.
func _obstacle_ahead(into_gap := false) -> bool:
	var x := _rx()
	if not _in_dunes():
		for gap in [4300.0, 6400.0]:
			if x >= gap - 100.0 and x < gap:
				return true
		for spikes in _level().get_node("Hazards").get_children():
			var left: float = spikes.global_position.x - 40.0
			if x >= left - 100.0 and x < left:
				return true
		for goblin in _level().get_node("Enemies").get_children():
			if not goblin.dead:
				var left: float = goblin.global_position.x - 20.0
				if x >= left - 220.0 and x < left:
					return true
		return false
	if not into_gap and x >= 4000.0 and x < 4100.0:
		return true
	for s in _scorpions():
		var st: String = _st(s)
		if st == "EMERGING" or st == "CHASING":
			var left: float = s.global_position.x - 36.0
			if x >= left - 160.0 and x < left:
				return true
	return false


## Runs right with D held, jumping what is ahead, until cond holds.
func _run_right(what: String, cond: Callable, limit: int, into_gap := false) -> bool:
	_key(KEY_D, true)
	var space_up_at := -1
	var ok := false
	for i in limit:
		await _frames(1)
		if not _bind():
			continue
		if cond.call():
			ok = true
			break
		if i == space_up_at:
			_key(KEY_SPACE, false)
		if space_up_at < i and _rudy.is_on_floor() and _main.state == 1 and _obstacle_ahead(into_gap):
			_key(KEY_SPACE, true)
			space_up_at = i + 2
	_key(KEY_D, false)
	if space_up_at >= 0:
		_key(KEY_SPACE, false)
	if not ok:
		print("step: FAILED waiting for: %s (frame %d)" % [what, _frame])
		_failed = true
	return ok


# --- The take ---

func _step(text: String) -> void:
	print("step %d: %s" % [_frame, text])


func _play() -> void:
	await _until("Main", func() -> bool: return true, 30)
	_step("Level 1's title")
	await _frames(45)
	_step("Enter on the title")
	await _press_once(KEY_ENTER)
	await _frames(20)
	_step("run Level 1 to the teleport circle, jumping spikes, goblins and cliffs")
	await _run_right("Level 1 complete", func() -> bool: return _main.state == 3, 1200)
	_step("on the circle")
	await _until("Level 1's end card", func() -> bool: return _end_card(), 400)
	_step("Level 1's end card")
	await _frames(60)
	_step("the right arrow on Level 1's end card: go_on")
	var l1 := _main_id
	await _press_once(KEY_RIGHT)
	await _until("the stretch", func() -> bool: return _main_id != l1 and _in_dunes(), 60)
	_step("the desert stretch, in play")
	await _frames(40)
	_step("F3: the debug view on")
	await _press_once(KEY_F3)
	await _frames(45)

	# S1, flat ground; the territory; the pause; the give-up.
	var a := _sc("A")
	_step("S1: walk right toward A until it wakes")
	await _hold_until(KEY_D, "A wakes", func() -> bool: return _st(a) != "BURIED", 240)
	_step("A wakes; Rudy stops")
	await _until("A chases", func() -> bool: return _st(a) == "CHASING", 60)
	await _frames(6)
	_step("run back left, out of A's reach")
	await _hold_until(KEY_A, "Rudy beyond 450 px of A", func() -> bool: return a.sensed_distance > 470.0, 240)
	_step("Rudy stops, past A's lose radius; A waits at its territory's edge")
	await _frames(14)
	_step("Esc: pause")
	await _press_once(KEY_ESCAPE)
	await _frames(45)
	_step("Esc: resume")
	await _press_once(KEY_ESCAPE)
	await _until("A burrows", func() -> bool: return _st(a) == "BURROWING", 180)
	await _until("A buried again", func() -> bool: return _st(a) == "BURIED", 60)
	_step("A buried at its territory's edge")
	await _frames(30)

	# S4 without the sword: a stomp.
	_step("S4: run right; A wakes again; jump it while it emerges, and stop beyond it")
	await _run_right("past A", func() -> bool: return _rx() >= 1250.0 and _rudy.is_on_floor(), 240)
	_step("Rudy stops; A chases toward him")
	await _until("A within 150 px, Rudy standing", func() -> bool:
		return _st(a) == "CHASING" and _rudy.is_on_floor() and absf(_rudy.velocity.x) < 1.0 \
			and absf(a.global_position.x - _rx()) <= 150.0, 240)
	_step("Space: a jump straight up, so A walks under him")
	_key(KEY_SPACE, true)
	await _until("A stomped", func() -> bool: return _st(a) == "DEFEATED", 60)
	_key(KEY_SPACE, false)
	_step("A stomped")
	await _frames(40)

	# The sword, the waystone, and a cut.
	var b := _sc("B")
	_step("walk right: the sword, the waystone")
	await _hold_until(KEY_D, "the sword", func() -> bool: return _rudy.gear == 1, 300)
	await _hold_until(KEY_D, "B wakes", func() -> bool: return _st(b) != "BURIED", 300)
	_step("B wakes; Rudy stops, facing it")
	await _until("B within 100 px, chasing", func() -> bool:
		return _st(b) == "CHASING" and absf(b.global_position.x - _rx()) <= 100.0, 240)
	_step("J: one cut")
	await _press_once(KEY_J)
	await _until("B cut", func() -> bool: return _st(b) == "DEFEATED", 30)
	_step("B cut")
	await _frames(40)

	# S2, a ledge; then a failure: into the gap.
	var c := _sc("C")
	var d := _sc("D")
	_step("S2: run right, over C and D as they come out, and over the gap")
	await _run_right("past the gap", func() -> bool: return _rx() >= 4400.0 and _rudy.is_on_floor(), 400)
	_step("stand past the gap: D waits at its edge; C gives up at its territory's edge")
	await _until("C buried", func() -> bool: return _st(c) == "BURIED", 300)
	await _frames(30)
	_step("a failure: walk back left, into the gap")
	await _hold_until(KEY_A, "the fall", func() -> bool: return _main.state == 2, 240)
	_step("fallen; the fade and the respawn at the waystone")
	await _until("back in play", func() -> bool: return _main.state == 1 and _rudy.mode == 1, 300)
	_step("back at the waystone; every scorpion back where it started, BURIED")
	await _frames(45)

	# S3: two seeds; and hysteresis.
	_step("S3: run right, over B and C as they come out; stop short of D")
	await _run_right("between C and D", func() -> bool: return _rx() >= 3550.0 and _rudy.is_on_floor(), 400)
	_step("Rudy stops; B and C wait at their territories' edges")
	await _until("Rudy standing", func() -> bool: return absf(_rudy.velocity.x) < 1.0, 30)
	await _frames(20)
	_step("step right until D wakes")
	await _hold_until(KEY_D, "D wakes", func() -> bool: return _st(d) != "BURIED", 60)
	await _until("D within 150 px, Rudy standing", func() -> bool:
		return _st(d) == "CHASING" and _rudy.is_on_floor() and absf(_rudy.velocity.x) < 1.0 \
			and absf(d.global_position.x - _rx()) <= 150.0, 240)
	_step("Space: D walks under him")
	_key(KEY_SPACE, true)
	await _until("D stomped", func() -> bool: return _st(d) == "DEFEATED", 60)
	_key(KEY_SPACE, false)
	_step("D stomped")
	await _frames(20)
	_step("walk right: beyond 450 px of B, still within 450 px of C")
	await _hold_until(KEY_D, "Rudy at x 3830", func() -> bool: return _rx() >= 3810.0, 120)
	await _until("B burrows", func() -> bool: return _st(b) == "BURROWING", 300)
	await _until("B buried", func() -> bool: return _st(b) == "BURIED", 60)
	_step("B buried; C still chasing, between 250 and 450 px")
	await _frames(45)
	_step("walk left into C: a touch costs a heart")
	await _hold_until(KEY_A, "C touches him", func() -> bool: return _rudy.mode == 2, 120)
	await _until("back in control", func() -> bool: return _rudy.mode == 1 and _rudy.is_on_floor(), 120)
	await _frames(40)
	_step("run right, over the gap, to the circle; C gives up on its own time")
	await _run_right("the stretch complete", func() -> bool: return _main.state == 3, 300)
	await _until("C buried", func() -> bool: return _st(c) == "BURIED", 120)
	await _until("the stretch's end card", func() -> bool: return _end_card(), 400)
	_step("the stretch's end card")
	await _frames(45)
	_step("the right arrow on the stretch's card: nothing")
	var dunes_id := _main_id
	await _press_once(KEY_RIGHT)
	await _frames(45)
	if _main_id != dunes_id:
		print("step: FAILED: the right arrow changed the scene on the stretch's card")
		_failed = true
	_step("Enter: the stretch again")
	await _press_once(KEY_ENTER)
	await _until("the stretch again", func() -> bool: return _main_id != dunes_id and _in_dunes(), 60)
	await _frames(45)
	_step("quit%s" % (" WITH FAILURES" if _failed else ""))
	get_tree().quit(2 if _failed else 0)
