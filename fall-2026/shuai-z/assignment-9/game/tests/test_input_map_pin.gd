extends SceneTree
## Pin: the game's input map as it is before the scorpion change (Assignment 9,
## step 1 of the accepted plan, sessions/plan-2-review.md). Run from the
## assignment folder:
##   scripts/run-test.sh test_input_map_pin.gd 60
##
## It reads InputMap only, so it needs no game class and runs as --script.
## P1 the nine actions keep their exact keys; P2 there are exactly these nine
## non-ui_ actions; P3 no action uses F3; P4 D and the right arrow belong to
## move_right only. Step 2b adds toggle_ai_debug (F3) and go_on (D, right
## arrow), so P2, P3 and P4 are expected to fail there, and step 3 re-pins them.
## Prints one PASS/FAIL line per check, then a RESULT line; quits 1 on a failure.

const PINNED := {
	"move_left": ["A", "Left"],
	"move_right": ["D", "Right"],
	"jump": ["Space", "W", "Up"],
	"toggle_debug": ["F1"],
	"restart": ["Enter", "Kp Enter"],
	"slash": ["J", "X"],
	"pause": ["Escape"],
	"mute_music": ["M"],
	"mute_sfx": ["N"],
}

var _failures := 0
var _checks := 0


func _init() -> void:
	var actions := _game_actions()
	print("INPUT MAP (non-ui_ actions, as read):")
	for action in actions:
		print("  %s: %s" % [action, ", ".join(_keys_of(action))])

	# P1: each pinned action keeps exactly its keys.
	var wrong: Array[String] = []
	for action in PINNED:
		if not InputMap.has_action(action):
			wrong.append("%s missing" % action)
			continue
		var keys := _keys_of(action)
		var want: Array = PINNED[action].duplicate()
		keys.sort()
		want.sort()
		if keys != want:
			wrong.append("%s has %s, pinned %s" % [action, keys, want])
	_check("P1", wrong.is_empty(), "the nine actions keep their keys",
			"%d actions compared" % PINNED.size() if wrong.is_empty() else "; ".join(wrong),
			"an existing action's keys changed; the brief allows no change to existing actions (section 4.3)")

	# P2: exactly the nine pinned actions, no more.
	var extra: Array[String] = []
	for action in actions:
		if not PINNED.has(action):
			extra.append(action)
	_check("P2", extra.is_empty() and actions.size() == PINNED.size(), "exactly the nine pinned actions exist",
			"%d actions%s" % [actions.size(), "" if extra.is_empty() else ", not pinned: %s" % ", ".join(extra)],
			"the input map gained an action; if it is the change's own, re-pin it in its own step")

	# P3: F3 is free.
	var on_f3 := _actions_with("F3", actions)
	_check("P3", on_f3.is_empty(), "no action uses F3",
			"on F3: %s" % ("none" if on_f3.is_empty() else ", ".join(on_f3)),
			"F3 is now bound; the brief reserves it for toggle_ai_debug (R12)")

	# P4: D and the right arrow belong to move_right only.
	var on_d := _actions_with("D", actions)
	var on_right := _actions_with("Right", actions)
	_check("P4", on_d == ["move_right"] and on_right == ["move_right"], "D and the right arrow belong to move_right only",
			"on D: %s; on Right: %s" % [", ".join(on_d), ", ".join(on_right)],
			"D or the right arrow now does a second thing; check it cannot fire in play (brief F10, R13)")

	print("RESULT %s: %d checks, %d failed" % ["PASS" if _failures == 0 else "FAIL", _checks, _failures])
	quit(1 if _failures > 0 else 0)


func _game_actions() -> Array[String]:
	var out: Array[String] = []
	for action in InputMap.get_actions():
		if not String(action).begins_with("ui_"):
			out.append(String(action))
	return out


## Every event of an action, by key name; a non-key event by its class.
func _keys_of(action: String) -> Array[String]:
	var out: Array[String] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var code: Key = event.keycode if event.keycode != KEY_NONE else event.physical_keycode
			out.append(OS.get_keycode_string(code))
		else:
			out.append(event.get_class())
	return out


func _actions_with(key_name: String, actions: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for action in actions:
		if key_name in _keys_of(action):
			out.append(action)
	return out


func _check(id: String, ok: bool, what: String, measured: String, hint: String) -> void:
	_checks += 1
	if ok:
		print("PASS  %s %s  (%s)" % [id, what, measured])
	else:
		_failures += 1
		print("FAIL  %s %s  (%s) - %s" % [id, what, measured, hint])
