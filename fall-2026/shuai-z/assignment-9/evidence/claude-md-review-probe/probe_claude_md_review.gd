extends SceneTree
## Probe for the review of the Step 1 CLAUDE.md draft (Assignment 9).
## The draft's "Unconfirmed" list left two questions open without running Godot:
##   1. is toggle_debug's keycode 4194332 F1, and is F3 free for toggle_ai_debug?
##   2. do PhysicsRayQueryParameters2D and intersect_ray() exist on 4.7.2?
## Run from assignment-9/ with --path game, so the game's input map is loaded:
##   godot --headless --path game --script "$PWD/evidence/claude-md-review-probe/probe_claude_md_review.gd"
## Prints one PASS/FAIL line per check and quits 1 on any failure.

var _failed := 0


func _check(ok: bool, what: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + what)
	if not ok:
		_failed += 1


func _key_of(event: InputEventKey) -> int:
	return event.keycode if event.keycode != KEY_NONE else event.physical_keycode


func _init() -> void:
	print("Godot ", Engine.get_version_info().string)

	# 1. Keys: list every key bound in the game's input map, by name.
	var f3_users: Array[String] = []
	var debug_keys: Array[String] = []
	for action in InputMap.get_actions():
		if String(action).begins_with("ui_"):
			continue
		var names: Array[String] = []
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				var code := _key_of(event)
				names.append("%s (%d)" % [OS.get_keycode_string(code), code])
				if code == KEY_F3:
					f3_users.append(String(action))
				if action == &"toggle_debug":
					debug_keys.append(OS.get_keycode_string(code))
		print("INPUT %s: %s" % [action, ", ".join(names)])
	_check(OS.get_keycode_string(4194332) == "F1", "keycode 4194332 is %s (expected F1)" % OS.get_keycode_string(4194332))
	_check(debug_keys == ["F1"], "toggle_debug is bound to %s (expected [F1])" % [debug_keys])
	_check(KEY_F3 == 4194334, "KEY_F3 is %d" % KEY_F3)
	_check(f3_users.is_empty(), "no input action uses F3 (found: %s)" % [f3_users])

	# 2. The ground-ahead probe's API on this version.
	_check(ClassDB.class_exists("PhysicsRayQueryParameters2D"), "class PhysicsRayQueryParameters2D exists")
	_check(ClassDB.class_has_method("PhysicsRayQueryParameters2D", "create"), "PhysicsRayQueryParameters2D.create() exists")
	_check(ClassDB.class_has_method("PhysicsDirectSpaceState2D", "intersect_ray"), "PhysicsDirectSpaceState2D.intersect_ray() exists")
	var params := PhysicsRayQueryParameters2D.create(Vector2.ZERO, Vector2(0, 16))
	_check(params.from == Vector2.ZERO and params.to == Vector2(0, 16), "create(from, to) sets from and to")

	# 3. A seeded RandomNumberGenerator repeats (brief, section 9, answer 3).
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var first := [rng.randf(), rng.randf_range(0.0, 0.5)]
	rng.seed = 7
	_check(first == [rng.randf(), rng.randf_range(0.0, 0.5)], "RandomNumberGenerator with seed 7 repeats its draws")

	print("RESULT %s: %d failed" % ["PASS" if _failed == 0 else "FAIL", _failed])
	quit(1 if _failed > 0 else 0)
