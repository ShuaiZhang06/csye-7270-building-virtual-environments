extends Node
## Film 2's capture driver: an autoload added to an isolated copy of game/
## (never to the project itself; capture/game-project.godot.diff). The real
## main scene, res://app/main.tscn, boots as it does for a player.
##
## Input only as key events: Input.parse_input_event() with an InputEventKey
## that carries both keycode and physical_keycode, as a real keyboard's does
## (CHANGE-BRIEF.md Revision 3). It never calls a method defined by the game's
## scripts, never places anything and assigns nothing in the game. It reads
## properties (Main.state, Rudy's mode, hearts, gear and position, a scorpion's
## public fields, the HUD's labels) and two engine getters, is_on_floor() and
## gui_get_focus_owner(), to choose when to press keys and to log.
##
## Level routes are the walk test's own, read from res://tests/level_routes/,
## stepped as game/tests/test_level_walk.gd steps them: each step holds exactly
## its keys, one process frame at a time, until its condition holds. The takes
## run at --fixed-fps 60, so a frame is one physics tick, as in the walk test.
##
## The take is chosen by the environment variable FILM_TAKE:
##  gdd-01  a fresh HOME: the title with no Continue; New journey; Level 1 by
##          its route; its end card (the time, the best, New best); Enter;
##          Level 2 by its route; its end card; quit.
##  gdd-02  the same HOME, relaunched: the title now shows Continue; the down
##          arrow and Enter on Continue start Level 3 (no best time yet); its
##          route up to the desert; F3, the scorpions' debug view; Scorpion A:
##          it wakes, chases, waits at its territory's edge while Rudy stands
##          between 250 and 450 px, then gives up once he is beyond 450 px and
##          burrows; quit.
##  gdd-03  the same HOME again: Continue, Level 3, its route as far as the
##          landing past Scorpion D, before the gap; F3; Rudy stands still with
##          no input; D's hit knocks him into the gap; the respawn; quit.
##
## Logs. Each drawn frame prints one "frame N ..." line after the frame's last
## physics tick. Each physics tick prints a "tick" line for each change. "key"
## lines name each key event, "step" lines the script's steps, "card" and
## "title" lines what the HUD shows. Under Movie Maker the driver prints a
## "draw" line when DisplayServer.window_can_draw() changes, and ends the take
## at once (exit 3) if it turns false: on macOS a covered window is not drawn
## and Movie Maker writes the last image again, so that take is void
## (Assignment 9's film, capture/film_driver.gd).
##
## Written by Claude Code (Claude Opus 5.5) for Film 2, 2026-12-20, from
## Assignment 9's film driver.

const ROUTES := "res://tests/level_routes/"
const KEYS := {"A": KEY_A, "D": KEY_D, "W": KEY_W, "SPACE": KEY_SPACE, "J": KEY_J, "X": KEY_X,
	"LEFT": KEY_LEFT, "RIGHT": KEY_RIGHT, "UP": KEY_UP}
const MAIN_STATES := ["TITLE", "PLAYING", "DYING", "COMPLETE"]
const MODES := ["WAITING", "PLAY", "HURT", "DEFEATED", "FALLEN", "RESPAWNING", "CELEBRATING"]
const SC_STATES := ["BURIED", "EMERGING", "CHASING", "BURROWING", "DEFEATED"]

var _take := OS.get_environment("FILM_TAKE")
var _main: Node
var _main_id := 0
var _rudy: Node
var _frame := 0
var _tick := 0
var _movie := OS.has_feature("movie")
var _can_draw := -1
var _last := {}
var _held: Array[String] = []
var _held_since := {} ## key -> the frame the driver pressed it
var _failed := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000
	process_physics_priority = 1000
	print("film driver: take %s, movie %s" % [_take, _movie])
	await get_tree().process_frame
	match _take:
		"gdd-01":
			_take_01()
		"gdd-02":
			_take_02()
		"gdd-03":
			_take_03()
		_:
			print("step: FAILED: unknown FILM_TAKE '%s'" % _take)
			get_tree().quit(2)


# --- Reading (never writing) ---

func _bind() -> bool:
	var cs := get_tree().current_scene
	if cs == null or not cs.has_node(^"Rudy") or not cs.has_node(^"Hud"):
		return false
	if cs.get_instance_id() != _main_id:
		_main = cs
		_main_id = cs.get_instance_id()
		_rudy = cs.get_node("Rudy")
		print("scene %d: %s, level %s" % [_frame, cs.name, _level_id()])
	return true


func _level() -> Node:
	return _main.get_child(0)


func _level_id() -> String:
	return _level().scene_file_path.get_file().get_basename()


func _scorpions() -> Array:
	var out := []
	if _level_id() != "giant_wood":
		return out
	for n in _level().get_node("Enemies").get_children():
		if String(n.name).begins_with("Scorpion"):
			out.append(n)
	return out


func _sc(letter: String) -> Node:
	return _level().get_node("Enemies/Scorpion" + letter)


func _st(s: Node) -> String:
	return SC_STATES[s.state]


func _ms() -> String:
	return MAIN_STATES[_main.state]


func _mode() -> String:
	return MODES[_rudy.mode]


func _hud(path: String) -> Node:
	return _main.get_node("Hud/" + path)


func _ui() -> String:
	if _hud("EndCard").visible:
		return "card"
	if _hud("Paused").visible:
		return "pause"
	if _hud("Title").visible:
		return "title"
	return "play"


func _focus() -> String:
	var f := get_viewport().gui_get_focus_owner()
	if f is Button:
		return (f as Button).text
	return "-"


func _view_on() -> bool:
	for s in _scorpions():
		return s.get_node("AiDebug").visible
	return false


func _rx() -> float:
	return _rudy.global_position.x


func _card_lines() -> String:
	var lines := []
	for n in ["Title", "Time", "Hint", "SaveWarning"]:
		var l: Label = _hud("EndCard/Lines/" + n)
		if l.visible and l.text != "":
			lines.append(l.text)
	return " / ".join(lines)


func _title_buttons() -> String:
	var shown := []
	for n in ["NewJourney", "Continue", "Quit"]:
		var b: Button = _hud("Title/Menu/" + n)
		if b.visible:
			shown.append(b.text)
	return ", ".join(shown)


func _physics_process(_delta: float) -> void:
	if not _bind():
		return
	var now := {
		"main": _ms(), "mode": _mode(), "hearts": _rudy.hearts, "gear": _rudy.gear,
		"paused": get_tree().paused, "level": _level_id(), "ui": _ui(),
	}
	for s in _scorpions():
		now[String(s.name)] = _st(s)
	for k in now:
		if _last.get(k) != now[k]:
			var extra := ""
			if String(k).begins_with("Scorpion"):
				var s := _level().get_node("Enemies/" + String(k))
				extra = " at x %.1f, Rudy %.1f px (x %.1f), out %d/%d, seed %d" % [
					s.position.x, s.sensed_distance, _rx(), s.out_ticks, s.give_up_ticks, s.rng_seed]
			elif k == "mode" or k == "hearts":
				extra = " (Rudy at x %.1f, y %.1f)" % [_rx(), _rudy.global_position.y]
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
	# A held key that something other than this driver released (macOS: Godot
	# releases every pressed key when its window loses focus) makes the run
	# diverge from its dry run: the take is void at once (exit 4).
	for k: String in _held:
		# A key event takes effect when the next frame flushes the input buffer.
		if _frame - int(_held_since.get(k, _frame)) >= 2 and not Input.is_physical_key_pressed(KEYS[k]):
			print("step: KEY %s RELEASED OUTSIDE THE DRIVER at frame %d: this take is void" % [k, _frame])
			get_tree().quit(4)
	var line := "frame %d %s %s rudy x %.1f y %.1f %s hearts %d gear %d face %d floor %s paused %s view %s ui %s" % [
		_frame, _level_id(), _ms(), _rx(), _rudy.global_position.y, _mode(),
		_rudy.hearts, _rudy.gear, _rudy.facing, _rudy.is_on_floor(), get_tree().paused, _view_on(), _ui()]
	for s in _scorpions():
		line += " | %s %s x %.1f t %d out %d/%d d %.1f face %d probe %s %s" % [
			String(s.name).substr(8), _st(s), s.position.x, s.ticks_in_state, s.out_ticks, s.give_up_ticks,
			s.sensed_distance, s.facing, s.probe_fresh, s.probe_hit]
	print(line)
	_frame += 1


## When macOS takes the focus from the window (another app is clicked), Godot
## releases every pressed key. In that same notification, before the next
## physics tick, the driver sends the key-down event of each key it holds
## again, the same event it sent before, and flushes Input's buffer so that it
## applies at once. A key-down for a key Input already holds changes nothing.
## Whether the tick then still matches the dry run is not assumed: compare.py
## checks every frame, tick and key line, and the release check in _process()
## voids the take if the key is still up.
func _notification(what: int) -> void:
	var names := {NOTIFICATION_APPLICATION_FOCUS_IN: "application focus in", NOTIFICATION_APPLICATION_FOCUS_OUT: "application focus out",
		NOTIFICATION_WM_WINDOW_FOCUS_IN: "window focus in", NOTIFICATION_WM_WINDOW_FOCUS_OUT: "window focus out"}
	if what in names:
		print("focus %d: %s" % [_frame, names[what]])
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		for k: String in _held:
			var e := InputEventKey.new()
			e.keycode = KEYS[k]
			e.physical_keycode = KEYS[k]
			e.pressed = true
			Input.parse_input_event(e)
			print("focus %d: %s down again, physical key pressed before: %s" % [_frame, k, Input.is_physical_key_pressed(KEYS[k])])
		if not _held.is_empty():
			Input.flush_buffered_events()


# --- Keys ---

func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	print("key %d: %s %s" % [_frame, OS.get_keycode_string(code), "down" if pressed else "up"])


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


func _hold_until(code: Key, what: String, cond: Callable, limit: int) -> bool:
	_key(code, true)
	var ok := await _until(what, cond, limit)
	_key(code, false)
	return ok


## Holds exactly these keys, as test_level_walk.gd's _hold() does.
func _hold(keys: Array) -> void:
	for k: String in _held.duplicate():
		if not k in keys:
			_key(KEYS[k], false)
			_held.erase(k)
	for k: String in keys:
		if not k in _held:
			_key(KEYS[k], true)
			_held.append(k)
			_held_since[k] = _frame


func _met(u: Dictionary, frames: int) -> bool:
	for c: String in u.keys():
		var v: Variant = u[c]
		match c:
			"x_at_least":
				if _rx() < float(v):
					return false
			"x_at_most":
				if _rx() > float(v):
					return false
			"ticks":
				if frames < int(v):
					return false
			"on_floor":
				if _rudy.is_on_floor() != bool(v):
					return false
			"complete":
				if _main.state != 3:
					return false
	return true


## Steps a level's walk-test route from `first` to `last` (inclusive; -1 for
## the end). Keys still held when it returns stay held unless `release`.
func _route(id: String, first := 0, last := -1, release := true) -> bool:
	var f := FileAccess.open(ROUTES + id + ".json", FileAccess.READ)
	var route: Dictionary = JSON.parse_string(f.get_as_text())
	var steps: Array = route["steps"]
	if last < 0:
		last = steps.size() - 1
	_step("route %s, steps %d to %d of %d (game/tests/level_routes/%s.json)" % [id, first, last, steps.size() - 1, id])
	for n in range(first, last + 1):
		var s: Dictionary = steps[n]
		var limit := int(s.get("limit", 600))
		_hold(s["keys"])
		var frames := 0
		while not _met(s["until"], frames):
			if _main.state == 3:
				break
			if _main.state == 2:
				_hold([])
				print("step: FAILED: a death on %s step %d (frame %d)" % [id, n, _frame])
				_failed = true
				return false
			if frames >= limit:
				_hold([])
				print("step: FAILED: %s step %d did not finish within %d (frame %d)" % [id, n, limit, _frame])
				_failed = true
				return false
			await _frames(1)
			frames += 1
		print("route %s step %d done after %d frames: frame %d, Rudy x %.1f y %.1f, hearts %d" % [
			id, n, frames, _frame, _rx(), _rudy.global_position.y, _rudy.hearts])
		if _main.state == 3:
			break
	if release:
		_hold([])
	return true


func _step(text: String) -> void:
	print("step %d: %s" % [_frame, text])


func _quit() -> void:
	_hold([])
	_step("quit%s" % (" WITH FAILURES" if _failed else ""))
	await _frames(2)
	get_tree().quit(2 if _failed else 0)


# --- Shared pieces ---

func _title(hold: int) -> void:
	await _until("Main on the title", func() -> bool: return _main.state == 0 and _ui() == "title", 120)
	await _frames(2)
	print("title %d: buttons %s; focus %s" % [_frame, _title_buttons(), _focus()])
	await _frames(hold)


func _in_play(id: String, from_id: int) -> void:
	await _until("%s in play at its opening" % id, func() -> bool:
		return _main_id != from_id and _level_id() == id and _main.state == 1 and _rudy.mode == 1 \
			and _rudy.is_on_floor(), 240)
	_step("%s in play: Rudy at x %.1f, hearts %d, gear %d" % [id, _rx(), _rudy.hearts, _rudy.gear])


func _card(hold: int) -> void:
	await _until("the end card", func() -> bool: return _ui() == "card", 600)
	await _frames(2)
	print("card %d: %s" % [_frame, _card_lines()])
	await _frames(hold)


func _continue_to_level_3() -> void:
	await _title(150)
	if _title_buttons() != "New journey, Continue, Quit" or _focus() != "New journey":
		print("step: FAILED: the title is not New journey, Continue, Quit with New journey focused")
		_failed = true
	_step("the down arrow: the focus moves to Continue")
	await _press_once(KEY_DOWN)
	await _frames(40)
	print("title %d: focus %s" % [_frame, _focus()])
	if _focus() != "Continue":
		print("step: FAILED: Continue is not focused")
		_failed = true
		return
	_step("Enter on Continue")
	var t := _main_id
	await _press_once(KEY_ENTER)
	await _in_play("giant_wood", t)


# --- The takes ---

func _take_01() -> void:
	await _until("Main", func() -> bool: return true, 60)
	_step("a fresh launch, with no saved progress")
	await _title(150)
	if _title_buttons() != "New journey, Quit" or _focus() != "New journey":
		print("step: FAILED: the title is not New journey, Quit with New journey focused")
		_failed = true
	_step("Enter on New journey")
	var t := _main_id
	await _press_once(KEY_ENTER)
	await _until("Level 1 in play", func() -> bool: return _main.state == 1 and _rudy.mode == 1, 120)
	_step("level_1 in play: Rudy at x %.1f, hearts %d" % [_rx(), _rudy.hearts])
	await _frames(20)
	await _route("level_1")
	_step("on Level 1's circle")
	await _card(240)
	_step("Enter on Level 1's card")
	var l1 := _main_id
	await _press_once(KEY_ENTER)
	await _in_play("level_2", l1)
	await _frames(20)
	await _route("level_2")
	_step("on Level 2's circle")
	await _card(240)
	await _quit()


func _take_02() -> void:
	await _until("Main", func() -> bool: return true, 60)
	_step("relaunched on the same HOME, after gdd-01 saved Levels 1 and 2")
	await _continue_to_level_3()
	await _frames(20)
	await _route("giant_wood", 0, 28)
	_step("on to the desert, short of Scorpion A's wake radius")
	await _hold_until(KEY_D, "Rudy at x 8250", func() -> bool: return _rx() >= 8250.0, 120)
	await _until("Rudy standing", func() -> bool: return absf(_rudy.velocity.x) < 1.0 and _rudy.is_on_floor(), 60)
	await _frames(30)
	_step("F3: the scorpions' debug view on")
	await _press_once(KEY_F3)
	await _frames(90)
	var a := _sc("A")
	_step("walk right toward A until it wakes")
	await _hold_until(KEY_D, "A wakes", func() -> bool: return _st(a) != "BURIED", 120)
	_step("A wakes with Rudy %.1f px away; he stops" % a.sensed_distance)
	await _until("A chases", func() -> bool: return _st(a) == "CHASING", 60)
	await _frames(6)
	_step("walk back left, to between 250 and 450 px of A's territory edge")
	await _hold_until(KEY_A, "Rudy at x 8330", func() -> bool: return _rx() <= 8330.0, 120)
	await _until("Rudy standing", func() -> bool: return absf(_rudy.velocity.x) < 1.0, 30)
	await _until("A at its territory's edge", func() -> bool: return absf(a.position.x - 8660.0) < 1.0, 120)
	_step("A waits at its territory's edge, still chasing: Rudy %.1f px away" % a.sensed_distance)
	await _frames(150)
	if _st(a) != "CHASING":
		print("step: FAILED: A stopped chasing while Rudy was within 450 px")
		_failed = true
	_step("walk left until Rudy is beyond 450 px of A")
	await _hold_until(KEY_A, "Rudy beyond 470 px", func() -> bool: return a.sensed_distance > 470.0, 120)
	_step("Rudy stops %.1f px from A" % a.sensed_distance)
	await _until("A burrows", func() -> bool: return _st(a) == "BURROWING", 300)
	_step("A burrows, out %d/%d" % [a.out_ticks, a.give_up_ticks])
	await _until("A buried", func() -> bool: return _st(a) == "BURIED", 60)
	_step("A buried at its territory's edge, x %.1f" % a.position.x)
	await _frames(90)
	await _quit()


func _take_03() -> void:
	await _until("Main", func() -> bool: return true, 60)
	_step("relaunched on the same HOME again")
	await _continue_to_level_3()
	await _frames(20)
	await _route("giant_wood", 0, 28, false)
	_step("F3: the scorpions' debug view on, D still held")
	await _press_once(KEY_F3)
	await _route("giant_wood", 29, 44)
	var d := _sc("D")
	_step("landed past D at x %.1f, before the gap (11760); no input from here" % _rx())
	await _until("D hits Rudy", func() -> bool: return _rudy.mode == 2, 300)
	_step("D's hit: Rudy at x %.1f, hearts %d" % [_rx(), _rudy.hearts])
	await _until("the fall", func() -> bool: return _main.state == 2 or _rudy.mode == 4, 300)
	_step("Rudy falls into the gap from x %.1f, hearts %d" % [_rx(), _rudy.hearts])
	await _until("back in play", func() -> bool: return _main.state == 1 and _rudy.mode == 1 and _rudy.is_on_floor(), 400)
	_step("back up at the waystone: x %.1f, hearts %d; D %s at x %.1f" % [_rx(), _rudy.hearts, _st(d), d.position.x])
	await _frames(90)
	await _quit()
