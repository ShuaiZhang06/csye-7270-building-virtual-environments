extends Node
## Film-only autoload for Assignment 10's Film 1 (the walkthrough). It is added
## to an isolated copy of game/ outside the repository, never to the project
## itself (capture/game-project.godot.diff). The real main scene,
## res://app/main.tscn, boots as F5 runs it. This node sends key events with
## Input.parse_input_event(), each carrying keycode and physical_keycode, as
## the tests' key() does (game/tests/scorpion_rule_test.gd). It never calls a
## method of Rudy, Main, the HUD or an enemy, never places anything, and
## assigns nothing in the game: it only presses keys, and reads state to
## choose when to press them. Written by Claude Code (Claude Opus 5.5) for
## Shuai Zhang (shuai-z), 2026-12-20.
##
## The take is chosen by a user argument after "--": --take=launch1,
## --take=launch2 or --take=probe.
##
## launch1 (a fresh HOME, no save): the title (New journey and Quit); ↓ and ↑
##   move the focus; Enter on New journey. Then the six levels in list order,
##   Level 1 by the runner below (the title stays up longer than in the walk
##   test, which shifts the goblins' patrols, so Level 1's fixed route took a
##   goblin's hit in the dry run); Levels 2-6 each by its walk-test route
##   (game/tests/level_routes/<id>.json), replayed as test_level_walk.gd's
##   _walk() does: hold exactly the step's keys, check its conditions before
##   each frame. Between levels it waits on the end card,
##   then Enter, and follows the reload with the same frame waits as the walk
##   test (follow_reload: 3, then 2), so each level from Level 2 on starts
##   frame for frame as the test's did. In Level 3 the route stops after
##   quicksand B (step 28) for the scorpion scene: F3 on; walk right until
##   scorpion A wakes; run back left beyond 450 px; A stops at its territory's
##   edge, gives up and burrows; walk right again; A wakes and he walks into
##   it: the touch knocks his sword away (the sword goes first, then a heart)
##   and he flashes, invulnerable; he jumps over A into its territory, stops,
##   and as A chases him, jumps straight up so it walks under him: a stomp. F3
##   off. The route resumes at step 32 (quicksand C); steps 29-31, the jump
##   over A, are skipped, since A is defeated. After Level 6's card, Enter
##   returns to the title, which now shows Continue.
## launch2 (the same HOME): the title with Continue; ↓ to Continue and ↑ back;
##   Enter on New journey. Level 1, by a runner that jumps what is close ahead
##   (cliffs, spikes, live goblins); Esc pauses (the pause menu and the
##   controls line) and Esc resumes; past the lit waystone he runs into the
##   second cliff on purpose: a heart is lost and he gets back up at the
##   waystone; on to the circle. The card shows this run's time and the best
##   time the first launch saved.
## probe: the title, Enter, and Level 1's first steps, to measure frame sizes.
##
## Logs. Each drawn frame prints one "frame N ..." line: the level, Main's
## state, Rudy, the title, card and pause, the HUD's black fade (its alpha,
## read from Hud/Fade), and in Level 3's desert the four
## scorpions, in Level 6 Voss once awake. Each physics tick prints a "tick"
## line for each change. "key" lines name each key event sent, with the frame;
## "step" and "route" lines name the script's steps; "card" lines copy each
## end card's visible lines.
##
## The window. On macOS Godot can skip drawing while its window is covered,
## and Movie Maker then writes the last image again while the game runs on. So
## under Movie Maker (OS.has_feature("movie")) the driver prints a "draw" line
## when DisplayServer.window_can_draw() changes, and ends the take at once
## (exit 3) if it turns false: that take is void.

const ROUTES_DIR := "res://tests/level_routes/"
const KEYS := {"A": KEY_A, "D": KEY_D, "W": KEY_W, "SPACE": KEY_SPACE, "J": KEY_J, "X": KEY_X,
	"LEFT": KEY_LEFT, "RIGHT": KEY_RIGHT, "UP": KEY_UP}
const STATES := ["TITLE", "PLAYING", "DYING", "COMPLETE"]
const MODES := ["WAITING", "PLAY", "HURT", "DEFEATED", "FALLEN", "RESPAWNING", "CELEBRATING"]
const SC := ["BURIED", "EMERGING", "CHASING", "BURROWING", "DEFEATED"]
const VS := ["HOVER", "TELEGRAPH", "VOLLEY", "SHARDS", "SPIKES", "BEAM", "LAND", "HURT", "DEFEATED"]
const LEVEL_IDS := ["level_1", "level_2", "giant_wood", "level_4", "level_5", "level_6"]
const CARD_HOLD := 150 ## frames each end card stays before Enter (2.5 s)
const DESERT_X := 7900.0 ## Level 3's desert half, where the scorpions are logged

var _take := "launch1"
var _main: Node
var _main_id := 0
var _rudy: Node
var _frame := 0
var _tick := 0
var _movie := OS.has_feature("movie")
var _can_draw := -1
var _last := {}
var _failed := false
var _held: Array[String] = []
var _pressed_at := {} ## route key -> the frame it was pressed, for the "lost" diagnostic


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000 # print after every other _process()
	process_physics_priority = 1000 # read each tick after the game's own nodes
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--take="):
			_take = a.substr(7)
	print("film driver: take %s, movie %s" % [_take, _movie])
	await get_tree().process_frame
	match _take:
		"launch1": await _launch1()
		"launch2": await _launch2()
		"probe": await _probe()
		_:
			print("step: FAILED: unknown take %s" % _take)
			_failed = true
	_step("quit%s" % (" WITH FAILURES" if _failed else ""))
	get_tree().quit(2 if _failed else 0)


# --- Reading (never writing) ---

func _bind() -> bool:
	var cs := get_tree().current_scene
	if cs == null or not cs.has_node(^"Rudy") or not cs.has_node(^"Hud"):
		return false
	if cs.get_instance_id() != _main_id:
		_main = cs
		_main_id = cs.get_instance_id()
		_rudy = cs.get_node("Rudy")
		print("scene %d: %s, level %s" % [_frame, cs.name, _lvl()])
	return true


func _level() -> Node:
	return _main.get_child(0)


func _lvl() -> String:
	return _level().scene_file_path.get_file().get_basename()


func _hud() -> Node:
	return _main.get_node("Hud")


func _state() -> String:
	return STATES[_main.state]


func _mode() -> String:
	return MODES[_rudy.mode]


func _rx() -> float:
	return _rudy.global_position.x


func _scorpions() -> Array:
	var out := []
	if _lvl() != "giant_wood":
		return out
	for c in _level().get_node("Enemies").get_children():
		if c is Scorpion:
			out.append(c)
	return out


func _sc(letter: String) -> Node:
	return _level().get_node("Enemies/Scorpion" + letter)


func _voss() -> Node:
	if _lvl() != "level_6":
		return null
	return _level().get_node_or_null("Enemies/Voss")


func _focus() -> String:
	var f := get_viewport().gui_get_focus_owner()
	if f == null:
		return "(none)"
	return (f as Button).text if f is Button else str(f.name)


func _card_lines() -> Array[String]:
	var out: Array[String] = []
	for child in _main.get_node("Hud/EndCard/Lines").get_children():
		if child is Label and child.visible:
			out.append(child.text)
	return out


func _view_on() -> bool:
	for s in _scorpions():
		return s.get_node("AiDebug").visible
	return false


func _physics_process(_delta: float) -> void:
	if not _bind():
		return
	var now := {
		"level": _lvl(), "main": _state(), "mode": _mode(), "hearts": _rudy.hearts, "gear": _rudy.gear,
		"paused": get_tree().paused, "title": _hud().is_showing_title(), "card": _hud().is_showing_end_card(),
		"focus": _focus(),
	}
	for s in _scorpions():
		now[String(s.name)] = SC[s.state]
	var v := _voss()
	if v:
		now["voss"] = "%s hp %d phase %d" % [VS[v.state], v.health, v.phase]
	for k in now:
		if _last.get(k) != now[k]:
			var extra := ""
			if String(k).begins_with("Scorpion"):
				var s := _level().get_node("Enemies/" + String(k))
				extra = " at x %.1f, Rudy %.1f px (x %.1f), out %d/%d, seed %d" % [
					s.position.x, s.sensed_distance, _rx(), s.out_ticks, s.give_up_ticks, s.rng_seed]
			print("tick %d frame %d: %s %s -> %s%s" % [_tick, _frame, k, _last.get(k, "-"), now[k], extra])
	_last = now
	_tick += 1


## Focus changes, printed as "focus" lines (diagnostics; compare.py does not read them). On macOS a window that loses
## key focus releases every held key, so a window take that prints one may part from its dry run.
func _notification(what: int) -> void:
	var names := {NOTIFICATION_APPLICATION_FOCUS_IN: "application in", NOTIFICATION_APPLICATION_FOCUS_OUT: "application out",
		NOTIFICATION_WM_WINDOW_FOCUS_IN: "window in", NOTIFICATION_WM_WINDOW_FOCUS_OUT: "window out"}
	if names.has(what):
		print("focus %d: %s" % [_frame, names[what]])


func _process(_delta: float) -> void:
	for k: String in _held:
		if _frame - int(_pressed_at.get(k, _frame)) >= 2 and not Input.is_physical_key_pressed(KEYS[k]):
			print("lost %d: %s is held by the route but not pressed" % [_frame, k])
			_pressed_at[k] = 1 << 40 # report once per press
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
	var line := "frame %d %s %s rudy x %.1f y %.1f %s hearts %d gear %d face %d floor %s paused %s title %s card %s view %s fade %.2f" % [
		_frame, _lvl(), _state(), _rudy.global_position.x, _rudy.global_position.y, _mode(), _rudy.hearts,
		_rudy.gear, _rudy.facing, _rudy.is_on_floor(), get_tree().paused, _hud().is_showing_title(),
		_hud().is_showing_end_card(), _view_on(), _hud().get_node("Fade").color.a]
	if _lvl() == "giant_wood" and _rx() >= DESERT_X:
		for s in _scorpions():
			line += " | %s %s x %.1f t %d out %d/%d d %.1f face %d probe %s %s" % [
				String(s.name).substr(8), SC[s.state], s.position.x, s.ticks_in_state, s.out_ticks, s.give_up_ticks,
				minf(s.sensed_distance, 99999.0), s.facing, s.probe_fresh, s.probe_hit]
	var v := _voss()
	if v and v.awake:
		line += " | voss %s x %.1f y %.1f hp %d phase %d t %d" % [VS[v.state], v.global_position.x,
			v.global_position.y, v.health, v.phase, v.ticks_in_state]
	print(line)
	_frame += 1


# --- Keys ---

func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	print("key %d: %s %s" % [_frame, OS.get_keycode_string(code), "down" if pressed else "up"])


## A press read on the next frame, released on that frame (press_once() in the
## tests).
func _press_once(code: Key) -> void:
	_key(code, true)
	await _frames(1)
	_key(code, false)


## A menu tap of ↑ or ↓ (taps() in the tests): down 3 frames, up 3 frames.
func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(3)
	_key(code, false)
	await _frames(3)


## Enter on the focused button, only if it is `expected` and never on Quit.
func _accept(expected: String) -> bool:
	var f := _focus()
	if f != expected or f == "Quit":
		print("step: FAILED: Enter not sent, the focus is on %s, not %s" % [f, expected])
		_failed = true
		return false
	_step("Enter on %s" % f)
	await _press_once(KEY_ENTER)
	return true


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


## Holds exactly these route keys: releases the dropped ones, presses the new.
func _hold(keys: Array) -> void:
	for k: String in _held.duplicate():
		if not k in keys:
			_key(KEYS[k], false)
			_held.erase(k)
	for k: String in keys:
		if not k in _held:
			_key(KEYS[k], true)
			_held.append(k)
			_pressed_at[k] = _frame


# --- Routes (test_level_walk.gd's _walk(), with logging) ---

func _route(id: String) -> Array:
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(ROUTES_DIR + id + ".json")) != OK:
		print("step: FAILED: route %s does not parse" % id)
		_failed = true
		return []
	return json.data["steps"]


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


## Walks steps first..last (inclusive; -1 is the route's end) of a level's
## route in the running Main. True when they ran, or Main reached COMPLETE.
func _walk(id: String, first := 0, last := -1) -> bool:
	var steps := _route(id)
	if steps.is_empty():
		return false
	if last < 0:
		last = steps.size() - 1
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
				print("step: FAILED: %s step %d did not finish within %d (frame %d, x %.1f)" % [id, n, limit, _frame, _rx()])
				_failed = true
				return false
			await _frames(1)
			frames += 1
		print("route %d: %s step %d %s done after %d frames, Rudy x %.1f hearts %d" % [
			_frame, id, n, JSON.stringify(s["until"]), frames, _rx(), _rudy.hearts])
		if _main.state == 3:
			_hold([])
			return true
	return true


## After the circle: the card, held for the viewer, then Enter and the reload,
## followed with the walk test's waits (until a new Main, then 3, then 2).
func _card_then_enter(id: String) -> bool:
	if not await _until("%s's end card" % id, func() -> bool: return _hud().is_showing_end_card(), 300):
		return false
	await _frames(2)
	print("card %d: %s: %s" % [_frame, id, " / ".join(_card_lines())])
	await _frames(CARD_HOLD)
	var old := _main_id
	if not await _accept("(none)"):
		return false
	if not await _until("the next Main", func() -> bool:
			var cs := get_tree().current_scene
			return cs != null and cs.get_instance_id() != old, 30):
		return false
	await _frames(3)
	await _frames(2)
	return true


# --- The runner for launch 2 (Level 1 only) ---

## True when something Rudy should jump over starts close ahead in Level 1: a
## cliff (unless it is `into` the gap he means to fall in), spikes, or a live
## goblin. As Assignment 9's film driver, from checks.gd's route.
func _obstacle_ahead(into := -1.0) -> bool:
	var x := _rx()
	for gap in [4300.0, 6400.0]:
		if gap != into and x >= gap - 100.0 and x < gap:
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


## Runs right with D held, jumping what is ahead, until cond holds.
func _run_right(what: String, cond: Callable, limit: int, into := -1.0) -> bool:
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
		if space_up_at < i and _rudy.is_on_floor() and _main.state == 1 and _obstacle_ahead(into):
			_key(KEY_SPACE, true)
			space_up_at = i + 3
	_key(KEY_D, false)
	if space_up_at >= 0:
		_key(KEY_SPACE, false)
	if not ok:
		print("step: FAILED waiting for: %s (frame %d)" % [what, _frame])
		_failed = true
	return ok


## Level 3's desert: runs right with D held, jumping scorpion `s` when its
## front is less than 160 px ahead, until he stands at `past_x` or beyond.
func _jump_over(s: Node, past_x: float) -> bool:
	_key(KEY_D, true)
	var up_at := -1
	var ok := false
	for i in 240:
		await _frames(1)
		if _rx() >= past_x and _rudy.is_on_floor():
			ok = true
			break
		if i == up_at:
			_key(KEY_SPACE, false)
		var gap: float = s.global_position.x - 36.0 - _rx()
		if up_at < i and _rudy.is_on_floor() and SC[s.state] != "DEFEATED" and gap >= 0.0 and gap < 160.0:
			_key(KEY_SPACE, true)
			up_at = i + 3
	_key(KEY_D, false)
	if up_at >= 0:
		_key(KEY_SPACE, false)
	if not ok:
		print("step: FAILED waiting for: Rudy past x %.0f (frame %d)" % [past_x, _frame])
		_failed = true
	return ok


# --- The takes ---

func _step(text: String) -> void:
	print("step %d: %s" % [_frame, text])


func _title_to_play(show_continue: bool) -> bool:
	await _until("Main", func() -> bool: return true, 30)
	_step("the title%s" % (", with Continue" if show_continue else ""))
	await _frames(75)
	_step("↓: the focus moves to %s" % ("Continue" if show_continue else "Quit"))
	await _tap(KEY_DOWN)
	await _frames(45)
	_step("↑: back to New journey")
	await _tap(KEY_UP)
	await _frames(30)
	if not await _accept("New journey"):
		return false
	return await _until("play", func() -> bool: return _main.state == 1, 30)


func _probe() -> void:
	if not await _title_to_play(false):
		return
	await _walk("level_1", 0, 8)
	_hold([])
	await _frames(10)


func _launch1() -> void:
	if not await _title_to_play(false):
		return
	for i in LEVEL_IDS.size():
		var id: String = LEVEL_IDS[i]
		if _lvl() != id or _main.state != 1:
			print("step: FAILED: expected %s in play, found %s %s" % [id, _lvl(), _state()])
			_failed = true
			return
		_step("%s: %s" % [id, "the runner (the title's length shifts the goblins' patrols)" if id == "level_1" else "the route"])
		if id == "level_1":
			if not await _run_right("Level 1 complete", func() -> bool: return _main.state == 3, 1500):
				return
		elif id == "giant_wood":
			if not await _walk(id, 0, 28):
				return
			_hold([])
			if not await _scorpion_scene():
				return
			_step("giant_wood: the route again from step 32 (quicksand C)")
			if not await _walk(id, 32):
				return
		elif not await _walk(id):
			return
		if _main.state != 3:
			print("step: FAILED: %s's route ended before the circle" % id)
			_failed = true
			return
		_step("%s: on the circle" % id)
		if not await _card_then_enter(id):
			return
	_step("the title again, after the last level")
	await _until("the title", func() -> bool: return _hud().is_showing_title(), 30)
	await _frames(120)


## Level 3's desert: scorpion A with the debug view on.
func _scorpion_scene() -> bool:
	var a := _sc("A")
	_step("the desert: walk right, short of A's sense radius")
	if not await _hold_until(KEY_D, "x 8300", func() -> bool: return _rx() >= 8300.0, 200):
		return false
	await _until("Rudy standing", func() -> bool: return absf(_rudy.velocity.x) < 1.0 and _rudy.is_on_floor(), 30)
	await _frames(20)
	_step("F3: the scorpions' debug view on")
	await _press_once(KEY_F3)
	await _frames(70)
	_step("walk right until A wakes")
	if not await _hold_until(KEY_D, "A wakes", func() -> bool: return SC[a.state] != "BURIED", 240):
		return false
	_step("A wakes; Rudy stops")
	if not await _until("A chases", func() -> bool: return SC[a.state] == "CHASING", 60):
		return false
	await _frames(8)
	_step("run back left, beyond A's lose radius")
	if not await _hold_until(KEY_A, "Rudy beyond 450 px of A", func() -> bool: return a.sensed_distance > 470.0, 240):
		return false
	_step("Rudy stops; A waits at its territory's edge, then gives up and burrows")
	if not await _until("A burrows", func() -> bool: return SC[a.state] == "BURROWING", 180):
		return false
	if not await _until("A buried", func() -> bool: return SC[a.state] == "BURIED", 60):
		return false
	_step("A buried at its territory's edge")
	await _frames(40)
	_step("walk right; A wakes again")
	if not await _hold_until(KEY_D, "A wakes again", func() -> bool: return SC[a.state] != "BURIED", 240):
		return false
	if not await _until("A chases", func() -> bool: return SC[a.state] == "CHASING", 60):
		return false
	_step("walk into A: a touch")
	var gear: int = _rudy.gear
	var hearts: int = _rudy.hearts
	if not await _hold_until(KEY_D, "A touches him", func() -> bool: return _rudy.mode == 2, 120):
		return false
	_step("hit: %s; invulnerable" % ("the sword knocked away, hearts %d" % _rudy.hearts if gear == 1 and _rudy.gear == 0
		else "hearts %d -> %d" % [hearts, _rudy.hearts]))
	if not await _until("back in control", func() -> bool: return _rudy.mode == 1 and _rudy.is_on_floor(), 120):
		return false
	_step("run right and jump A, into its territory")
	if not await _jump_over(a, 8880.0):
		return false
	_step("Rudy stops; A chases him")
	if not await _until("A within 150 px, Rudy standing, or A already stomped", func() -> bool:
			return SC[a.state] == "DEFEATED" or (SC[a.state] == "CHASING" and _rudy.is_on_floor()
				and absf(_rudy.velocity.x) < 1.0 and absf(a.global_position.x - _rx()) <= 150.0), 240):
		return false
	if SC[a.state] != "DEFEATED":
		_step("Space: a jump straight up, so A walks under him")
		_key(KEY_SPACE, true)
		var ok := await _until("A stomped", func() -> bool: return SC[a.state] == "DEFEATED", 60)
		_key(KEY_SPACE, false)
		if not ok:
			return false
	_step("A stomped")
	await _frames(50)
	_step("F3: the debug view off")
	await _press_once(KEY_F3)
	await _frames(30)
	return true


func _launch2() -> void:
	if not await _title_to_play(true):
		return
	_step("level_1: run to x 700")
	if not await _run_right("x 700", func() -> bool: return _rx() >= 700.0 and _rudy.is_on_floor(), 200):
		return
	await _until("Rudy standing", func() -> bool: return absf(_rudy.velocity.x) < 1.0, 30)
	await _frames(15)
	_step("Esc: pause")
	await _press_once(KEY_ESCAPE)
	await _frames(150)
	_step("Esc: resume")
	await _press_once(KEY_ESCAPE)
	await _frames(20)
	_step("run on, past the waystone, and into the second cliff")
	if not await _run_right("the fall", func() -> bool: return _main.state == 2, 900, 6400.0):
		return
	_step("fallen: the fade, and the respawn at the lit waystone")
	if not await _until("back in play", func() -> bool: return _main.state == 1 and _rudy.mode == 1, 300):
		return
	_step("back at the waystone, x %.1f, hearts %d" % [_rx(), _rudy.hearts])
	await _frames(45)
	_step("run to the circle")
	if not await _run_right("Level 1 complete", func() -> bool: return _main.state == 3, 900):
		return
	if not await _until("the end card", func() -> bool: return _hud().is_showing_end_card(), 300):
		return
	await _frames(2)
	print("card %d: level_1: %s" % [_frame, " / ".join(_card_lines())])
	await _frames(210)
