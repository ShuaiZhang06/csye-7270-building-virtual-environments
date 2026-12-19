extends SceneTree
## Pin: the game's input map (Assignment 9; the accepted plan,
## sessions/plan-2-review.md). Written in step 1, before the scorpion change;
## re-pinned in step 3 for the two actions step 2b added. Run from the
## assignment folder:
##   scripts/run-test.sh test_input_map_pin.gd 60
##
## It reads InputMap only, so it needs no game class and runs as --script.
## P1 the nine earlier actions keep their exact keys; P2 there are exactly
## these nine and the two new ones, toggle_ai_debug (F3) and go_on (D, the
## right arrow); P3 F3 belongs to toggle_ai_debug only; P4 D and the right
## arrow belong to move_right and go_on only. Step 1 pinned P2-P4 without the
## new actions; they failed in step 2b as planned and were re-pinned in step 3.
## Prints one PASS/FAIL line per check, then a RESULT line; quits 1 on a failure.
##
## Assignment 10, CHANGE-BRIEF.md Revision 15 (2026-12-19): P2 re-pinned for
## the one action the shield block adds, block on K and C (ADDED). P1, P3 and
## P4 are unchanged.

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
## Added in step 2b (CHANGE-BRIEF.md 4.3: the input map gains exactly these two).
const ADDED := {
	"toggle_ai_debug": ["F3"],
	"go_on": ["D", "Right"],
	"block": ["K", "C"], ## Assignment 10, CHANGE-BRIEF.md Revision 15: the shield block (GDD M-05, :444)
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

	# P2: exactly the nine earlier actions and the two added ones, with their keys.
	var extra: Array[String] = []
	for action in actions:
		if not PINNED.has(action) and not ADDED.has(action):
			extra.append(action)
	var added_wrong: Array[String] = []
	for action in ADDED:
		if not InputMap.has_action(action):
			added_wrong.append("%s missing" % action)
			continue
		var keys := _keys_of(action)
		var want: Array = ADDED[action].duplicate()
		keys.sort()
		want.sort()
		if keys != want:
			added_wrong.append("%s has %s, pinned %s" % [action, keys, want])
	_check("P2", extra.is_empty() and added_wrong.is_empty() and actions.size() == PINNED.size() + ADDED.size(),
			"exactly the nine earlier actions and toggle_ai_debug, go_on and block exist, with their keys",
			"%d actions%s%s" % [actions.size(), "" if extra.is_empty() else ", not pinned: %s" % ", ".join(extra),
				"" if added_wrong.is_empty() else "; " + "; ".join(added_wrong)],
			"Assignment 9's brief adds exactly toggle_ai_debug on F3 and go_on on D and the right arrow (section 4.3); Assignment 10's Revision 15 adds block on K and C")

	# P3: F3 is free.
	var on_f3 := _actions_with("F3", actions)
	_check("P3", on_f3 == ["toggle_ai_debug"], "F3 belongs to toggle_ai_debug only",
			"on F3: %s" % ("none" if on_f3.is_empty() else ", ".join(on_f3)),
			"F3 is the debug view's key and nothing else's (R12)")

	# P4: D and the right arrow belong to move_right only.
	var on_d := _actions_with("D", actions)
	var on_right := _actions_with("Right", actions)
	on_d.sort()
	on_right.sort()
	_check("P4", on_d == ["go_on", "move_right"] and on_right == ["go_on", "move_right"],
			"D and the right arrow belong to move_right and go_on only",
			"on D: %s; on Right: %s" % [", ".join(on_d), ", ".join(on_right)],
			"D and the right arrow move Rudy and, on Level 1's card only, go on (R13); nothing else may use them")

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
