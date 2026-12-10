extends Node
## Step 0 probe (Assignment 9): six Godot 4.7.2 facts the scorpion plan relies on
## or is unsure of (sessions/session-2-answer.md, step 0; sessions/plan-2-review.md).
## Not part of the game. It runs in a scratch copy of game/, with this file, its
## scene and probe_getter_only.gd copied into that copy's tests/ (README.md).
## Each probe prints FACT lines with what it measured. A probe that cannot run
## prints FACT n: ERROR. Exit 0 once all six have printed.

const GetterOnly := preload("res://tests/probe_getter_only.gd")

const ENEMY_LAYER := 4 ## layer 3 "Enemy" (project.godot), as goblin.tscn and rudy.gd use it
const WORLD_LAYER := 1 ## layer 1 "World"

var _watch := 0 ## frames left to watch for probe 6
var _frame := 0
var _seen: Array[String] = []


func _ready() -> void:
	print("Godot ", Engine.get_version_info().string, ", physics ticks/s ", Engine.physics_ticks_per_second)
	await get_tree().process_frame
	_probe_getter_only()
	await _probe_monitorable()
	await _probe_ray()
	await _probe_draw()
	await _probe_input_timing()
	await _probe_current_scene() # last: it reloads a scene
	print("PROBE DONE")
	get_tree().quit(0)


# --- 2. A getter-only property ---

func _probe_getter_only() -> void:
	var o: Variant = GetterOnly.new()
	print("FACT 2: before: state = %d" % o.state)
	o.state = 5
	print("FACT 2: after o.state = 5: state reads %d, _state is %d" % [o.state, o._state])
	o.set("state", 7)
	print("FACT 2: after o.set(\"state\", 7): state reads %d, _state is %d" % [o.state, o._state])


# --- 3. Does intersect_shape see an Area2D whose monitorable is false? ---

func _probe_monitorable() -> void:
	var cases := [
		["monitorable true from the start", true, false],
		["monitorable false from the start", false, false],
		["monitorable turned off with set_deferred after entering the tree", true, true],
	]
	var x := 5000.0
	for c in cases:
		var area := Area2D.new()
		area.collision_layer = ENEMY_LAYER
		area.collision_mask = 0
		area.monitoring = false
		area.monitorable = c[1]
		var cs := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(72, 36)
		cs.shape = r
		area.add_child(cs)
		area.position = Vector2(x, 0)
		add_child(area)
		await get_tree().physics_frame
		await get_tree().physics_frame
		if c[2]:
			area.set_deferred(&"monitorable", false)
			await get_tree().physics_frame
			await get_tree().physics_frame
		var q := PhysicsShapeQueryParameters2D.new()
		var qs := RectangleShape2D.new()
		qs.size = Vector2(40, 40)
		q.shape = qs
		q.transform = Transform2D(0.0, Vector2(x, 0))
		q.collision_mask = ENEMY_LAYER
		q.collide_with_areas = true
		q.collide_with_bodies = false
		var hits := get_viewport().world_2d.direct_space_state.intersect_shape(q)
		var found := hits.any(func(h: Dictionary) -> bool: return h.collider == area)
		print("FACT 3: %s: monitorable is %s; an areas query on the Enemy layer %s it (%d hits)" % [
			c[0], area.monitorable, "finds" if found else "does not find", hits.size()])
		area.queue_free()
		x += 1000.0


# --- 4. The ground ray at a block's edge ---

func _probe_ray() -> void:
	var block := StaticBody2D.new()
	block.collision_layer = WORLD_LAYER
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(400, 100)
	cs.shape = r
	cs.position = Vector2(200, 890) # the block spans x 0..400, its top at y = 840
	block.add_child(cs)
	block.position = Vector2(20000, 0)
	add_child(block)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var space := get_viewport().world_2d.direct_space_state
	for dx in [-0.5, 0.5]:
		var x: float = 20000.0 + 400.0 + dx
		var p := PhysicsRayQueryParameters2D.create(Vector2(x, 830), Vector2(x, 850), WORLD_LAYER)
		var hit := space.intersect_ray(p)
		print("FACT 4: ray down at %+.1f px from the block's right edge: %s" % [
			dx, ("hit at y %.2f" % hit.position.y) if not hit.is_empty() else "miss"])
	block.queue_free()


# --- 5. The drawing calls the debug view needs ---

class DrawProbe extends Node2D:
	var drew := false

	func _draw() -> void:
		draw_string(ThemeDB.fallback_font, Vector2(0, -60), "BURIED", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
		draw_arc(Vector2.ZERO, 250.0, 0.0, TAU, 64, Color.YELLOW, 2.0)
		draw_line(Vector2.ZERO, Vector2(100, 0), Color.RED, 2.0)
		drew = true


func _probe_draw() -> void:
	for m in ["draw_string", "draw_arc", "draw_line", "queue_redraw"]:
		print("FACT 5: CanvasItem.%s exists: %s" % [m, ClassDB.class_has_method("CanvasItem", m)])
	for info in ClassDB.class_get_method_list("CanvasItem", true):
		if info.name == "draw_string":
			var args: Array[String] = []
			for a in info.args:
				args.append(a.name)
			print("FACT 5: draw_string(%s)" % ", ".join(args))
	print("FACT 5: ThemeDB.fallback_font is %s" % ThemeDB.fallback_font)
	var d := DrawProbe.new()
	add_child(d)
	d.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	print("FACT 5: headless, _draw() ran with those calls: %s" % d.drew)
	d.queue_free()


# --- 6. When does a parse_input_event key press show as just pressed? ---

func _probe_input_timing() -> void:
	_frame = 0
	_seen.clear()
	_watch = 4
	var e := InputEventKey.new()
	e.physical_keycode = KEY_ENTER
	e.pressed = true
	print("FACT 6: Enter (restart) sent with Input.parse_input_event in _ready's coroutine, after process frame %d" % Engine.get_process_frames())
	print("FACT 6: immediately after sending: is_action_just_pressed = %s, is_action_pressed = %s" % [
		Input.is_action_just_pressed(&"restart"), Input.is_action_pressed(&"restart")])
	Input.parse_input_event(e)
	print("FACT 6: right after parse_input_event, same call: just_pressed = %s, pressed = %s" % [
		Input.is_action_just_pressed(&"restart"), Input.is_action_pressed(&"restart")])
	while _watch > 0:
		await get_tree().process_frame
	for line in _seen:
		print("FACT 6: " + line)
	var up := InputEventKey.new()
	up.physical_keycode = KEY_ENTER
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().process_frame


func _physics_process(_delta: float) -> void:
	if _watch > 0:
		_seen.append("frame +%d _physics_process: just_pressed = %s, pressed = %s" % [
			_frame, Input.is_action_just_pressed(&"restart"), Input.is_action_pressed(&"restart")])


func _process(_delta: float) -> void:
	if _watch > 0:
		_frame += 1
		_seen.append("frame +%d _process: just_pressed = %s, pressed = %s" % [
			_frame, Input.is_action_just_pressed(&"restart"), Input.is_action_pressed(&"restart")])
		_watch -= 1


# --- 1. A node added under root as current_scene, and reload_current_scene() ---

func _probe_current_scene() -> void:
	var main: Node = (load("res://app/main.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	get_tree().current_scene = main
	print("FACT 1: current_scene assigned to an added Main: %s" % (get_tree().current_scene == main))
	var old_id := main.get_instance_id()
	var err := get_tree().reload_current_scene()
	print("FACT 1: reload_current_scene() returned %s" % error_string(err))
	for i in 3:
		await get_tree().process_frame
		var cs := get_tree().current_scene
		print("FACT 1: frame +%d: current_scene %s (new instance: %s), old Main valid: %s, this probe in tree: %s, root children: %s" % [
			i + 1, cs.name if cs else "null", (cs != null and cs.get_instance_id() != old_id),
			is_instance_valid(instance_from_id(old_id)), is_inside_tree(),
			", ".join(get_tree().root.get_children().map(func(n: Node) -> String: return n.name))])
