extends Node
## Probe (Run 3a): how Buttons take input on Godot 4.7.2, checked inside the
## game's project before Main or the HUD relies on it (CHANGE-BRIEF.md
## Revision 2, R2.1; CLAUDE.md, "Unconfirmed"). Run from the assignment folder:
##   ./scripts/run-test.sh probe_menu_input.tscn 60
##
## It builds its own Buttons, not the game's, and counts their `pressed`
## signal through a counter it connects. It never emits a signal and never
## calls a handler: every press is a key event sent with
## Input.parse_input_event, or (P1 only) an action sent with
## Input.action_press.
##
## P0 the default events of the ui_* actions the menus use (printed);
## P1 F4: a focused Button receives neither ui_accept nor restart sent with
##    Input.action_press;
## P2 key events, sent twice. With physical_keycode only, as the game's tests
##    built them before Revision 3: Enter and Space activate no Button, and
##    Down and Up move no focus (observed; R3.1). With keycode as well, as a
##    real keyboard sends them: Enter and Space activate the focused Button,
##    and Down and Up move the focus;
## P3 the Button acts on the release of ui_accept, not on the press;
## P4 while the tree is paused, a Button in a pausable branch gets no key
##    input, and one with PROCESS_MODE_ALWAYS or PROCESS_MODE_WHEN_PAUSED
##    does, after grab_focus.call_deferred();
## P5 Control has accessibility_name: it can be set and read back;
## P6 on a vertical stack of equal-width Buttons, Right and Left leave the
##    focus where it is;
## P7 hiding a focused Button's container leaves nothing focused.
## Prints one PASS/FAIL line per check, then a RESULT line; quits 1 on a failure.

var _failures := 0
var _checks := 0
var _counts := {}
var _physical_only := true


func _ready() -> void:
	await _wait(2)
	_p0()
	var menu := _menu("Plain", ["A", "B", "C"], Node.PROCESS_MODE_INHERIT)
	await _wait(2)
	await _p1(menu)
	await _p2(menu, true)
	await _p2(menu, false)
	# P3, P4 and P6 send keys as a real keyboard does, with keycode as well,
	# since P2 shows the ui_* actions match on keycode (P0).
	_physical_only = false
	await _p3(menu)
	await _p5(menu)
	await _p6(menu)
	await _p7(menu)
	await _p4()
	_physical_only = true
	print("RESULT %s: %d checks, %d failed" % ["PASS" if _failures == 0 else "FAIL", _checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


# --- Building ---

## A vertical stack of equal-width Buttons, each counting its own presses.
func _menu(menu_name: String, texts: Array, mode: Node.ProcessMode) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = menu_name
	box.process_mode = mode
	box.position = Vector2(100, 100)
	box.size = Vector2(400, 300)
	for t: String in texts:
		var b := Button.new()
		b.name = t
		b.text = t
		b.custom_minimum_size = Vector2(400, 60)
		var key := "%s/%s" % [menu_name, t]
		_counts[key] = 0
		b.pressed.connect(func() -> void: _counts[key] += 1)
		box.add_child(b)
	add_child(box)
	return box


func _count(menu: Node, t: String) -> int:
	return _counts["%s/%s" % [menu.name, t]]


func _focus_name() -> String:
	var f := get_viewport().gui_get_focus_owner()
	return "%s/%s" % [f.get_parent().name, f.name] if f else "(none)"


# --- Checks ---

func _p0() -> void:
	for action: StringName in [&"ui_accept", &"ui_select", &"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_cancel", &"ui_focus_next"]:
		var shown: PackedStringArray = []
		for e in InputMap.action_get_events(action):
			if e is InputEventKey:
				var k := e as InputEventKey
				shown.append("%s (keycode %d, physical %d)" % [k.as_text(), k.keycode, k.physical_keycode])
			else:
				shown.append(e.get_class())
		print("P0 %s: %s" % [action, ", ".join(shown)])


func _p1(menu: Node) -> void:
	(menu.get_node("A") as Button).grab_focus()
	await _wait(2)
	var before := _count(menu, "A")
	for action: StringName in [&"ui_accept", &"restart"]:
		Input.action_press(action)
		await _wait(3)
		Input.action_release(action)
		await _wait(3)
	_check("P1", _count(menu, "A") == before and _focus_name() == "Plain/A",
		"F4: a focused Button receives neither ui_accept nor restart sent with Input.action_press",
		"presses %d -> %d, focus %s" % [before, _count(menu, "A"), _focus_name()])


func _p2(menu: Node, physical_only: bool) -> void:
	_physical_only = physical_only
	var form := "physical_keycode only" if physical_only else "keycode and physical_keycode"
	(menu.get_node("A") as Button).grab_focus()
	await _wait(2)
	var before := _count(menu, "A")
	await _tap(KEY_ENTER)
	var after_enter := _count(menu, "A")
	await _tap(KEY_SPACE)
	var after_space := _count(menu, "A")
	await _tap(KEY_DOWN)
	var after_down := _focus_name()
	await _tap(KEY_UP)
	var after_up := _focus_name()
	var measured := "presses %d -> %d after Enter, %d after Space; focus %s after Down, %s after Up" % [before, after_enter, after_space, after_down, after_up]
	if physical_only:
		# What the probe observed (CHANGE-BRIEF.md Revision 3, R3.1): the ui_*
		# actions match keycode, so an event with physical_keycode only never
		# reaches a menu. This is why every test helper sends both codes (R3.2).
		_check("P2 (%s)" % form, after_enter == before and after_space == before and after_down == "Plain/A" and after_up == "Plain/A",
			"Enter and Space carrying physical_keycode only activate no Button; Down and Up move no focus",
			measured)
	else:
		_check("P2 (%s)" % form, after_enter == before + 1 and after_space == before + 2 and after_down == "Plain/B" and after_up == "Plain/A",
			"Enter and Space sent as key events each activate the focused Button once; Down and Up move the focus",
			measured)
	_physical_only = true


func _p3(menu: Node) -> void:
	var a := menu.get_node("A") as Button
	a.grab_focus()
	await _wait(2)
	var before := _count(menu, "A")
	_key(KEY_ENTER, true)
	var while_held := 0
	for i in 4:
		await _wait(1)
		while_held = _count(menu, "A") - before
	_key(KEY_ENTER, false)
	var frames_to_press := -1
	for i in 4:
		await _wait(1)
		if frames_to_press < 0 and _count(menu, "A") > before:
			frames_to_press = i + 1
	_check("P3", a.action_mode == BaseButton.ACTION_MODE_BUTTON_RELEASE and while_held == 0 and frames_to_press == 1,
		"a Button acts on the release of ui_accept: nothing while Enter is held for 4 frames, one press on the frame its release is read",
		"action_mode %d; presses while held %d; press seen %d frame(s) after the release was sent" % [a.action_mode, while_held, frames_to_press])


func _p4() -> void:
	var pausable := _menu("Pausable", ["P"], Node.PROCESS_MODE_INHERIT)
	var always := _menu("Always", ["Q"], Node.PROCESS_MODE_ALWAYS)
	var when_paused := _menu("WhenPaused", ["W"], Node.PROCESS_MODE_WHEN_PAUSED)
	await _wait(2)
	get_tree().paused = true
	await _wait(1)
	var p := pausable.get_node("P") as Button
	p.grab_focus.call_deferred()
	await _wait(2)
	var p_focus := _focus_name()
	await _tap(KEY_ENTER)
	var p_presses := _count(pausable, "P")
	var q := always.get_node("Q") as Button
	q.grab_focus.call_deferred()
	await _wait(1)
	var q_focus := _focus_name()
	await _tap(KEY_ENTER)
	var q_presses := _count(always, "Q")
	var w := when_paused.get_node("W") as Button
	w.grab_focus.call_deferred()
	await _wait(1)
	var w_focus := _focus_name()
	await _tap(KEY_ENTER)
	var w_presses := _count(when_paused, "W")
	get_tree().paused = false
	await _wait(1)
	_check("P4", p_presses == 0 and q_focus == "Always/Q" and q_presses == 1 and w_focus == "WhenPaused/W" and w_presses == 1,
		"paused: a pausable Button gets no Enter; ALWAYS and WHEN_PAUSED Buttons take focus from grab_focus.call_deferred() and one press each",
		"pausable: focus %s, presses %d; ALWAYS: focus %s, presses %d; WHEN_PAUSED: focus %s, presses %d" % [
			p_focus, p_presses, q_focus, q_presses, w_focus, w_presses])


func _p5(menu: Node) -> void:
	var b := menu.get_node("B") as Button
	var has := "accessibility_name" in b
	if has:
		b.set("accessibility_name", "New journey")
	var read: Variant = b.get("accessibility_name") if has else null
	_check("P5", has and read == "New journey",
		"Control has accessibility_name on 4.7.2: set and read back",
		"\"accessibility_name\" in Button: %s; read back %s" % [has, str(read)])


func _p6(menu: Node) -> void:
	(menu.get_node("B") as Button).grab_focus()
	await _wait(2)
	await _tap(KEY_RIGHT)
	var after_right := _focus_name()
	await _tap(KEY_LEFT)
	var after_left := _focus_name()
	var sizes := "%s, %s, %s" % [(menu.get_node("A") as Control).size, (menu.get_node("B") as Control).size, (menu.get_node("C") as Control).size]
	_check("P6", after_right == "Plain/B" and after_left == "Plain/B",
		"on a vertical stack of equal-width Buttons, Right and Left leave the focus where it is",
		"focus after Right %s, after Left %s; sizes %s" % [after_right, after_left, sizes])


func _p7(menu: Control) -> void:
	(menu.get_node("A") as Button).grab_focus()
	await _wait(2)
	var before := _focus_name()
	menu.hide()
	await _wait(1)
	var after := _focus_name()
	menu.show()
	await _wait(1)
	_check("P7", before == "Plain/A" and after == "(none)",
		"hiding a focused Button's container leaves nothing focused",
		"focus %s before, %s after the hide" % [before, after])


# --- Driving and reporting ---

func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	if not _physical_only:
		e.keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)


func _tap(code: Key) -> void:
	_key(code, true)
	await _wait(3)
	_key(code, false)
	await _wait(3)


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _check(id: String, ok: bool, what: String, measured: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("%s  %s %s  (%s)" % ["PASS" if ok else "FAIL", id, what, measured])
