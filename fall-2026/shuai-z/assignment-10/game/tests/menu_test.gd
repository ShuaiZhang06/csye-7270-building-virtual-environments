extends "res://tests/save_game_test.gd"
## The shared base of Run 3a's menu tests (CHANGE-BRIEF.md M1-M5, M7, F5-F7;
## Revision 2, decisions A-C). It extends the save tests' base, so it runs the
## real Main at --fixed-fps 60 and sets its own save path under
## ../scratch-home/save-tests/, printed as a FIXTURE.
##
## Rules every menu test keeps (the test contract, section 2; Revision 2, R2.2):
## - It drives the menus only with key events sent through
##   Input.parse_input_event, each carrying keycode and physical_keycode, as a
##   real keyboard's do (Revision 3). It never emits `pressed` and never calls a
##   handler.
## - It reads which menu is visible, get_viewport().gui_get_focus_owner(), each
##   button's text, accessibility_name and visible, Main.state,
##   get_tree().paused, and the file of the level running.
## - Before every Enter or Space it checks which button has the focus, and
##   sends nothing if that is not the button it means, or if it is Quit.
## - Its expected texts are copied from the brief, never from hud.tscn.

const TITLE_MENU := "Hud/Title/Menu"
const PAUSE_MENU := "Hud/Paused/Lines/Menu"
## M1, M4: the buttons in order, as the brief names them (Quit: not on the Web).
const TITLE_BUTTONS := ["New journey", "Continue", "Quit"]
const PAUSE_BUTTONS := ["Resume", "Restart level", "Title", "Quit"]
## Decision A: the title's controls line. Re-pinned by Revision 15 (2026-12-19):
## "K block" after "J slash", for the shield block.
const CONTROLS_LINE := "←/→ or A/D move · Space jump · J slash · K block · Esc pause · ↑/↓ and Enter choose"


# --- Reading ---

## The text of the focused control, or "(none)".
func focus_text() -> String:
	var f := get_viewport().gui_get_focus_owner()
	if f == null:
		return "(none)"
	return (f as Button).text if f is Button else str(f.name)


## The texts of a menu's visible buttons, in order.
func shown_buttons(menu_path: String) -> Array[String]:
	var out: Array[String] = []
	for child in main.get_node(menu_path).get_children():
		if child is Button and child.visible:
			out.append(child.text)
	return out


## Every button of a menu, visible or not: "text = accessibility_name" where
## the two differ (M7). Empty when all match.
func name_mismatches(menu_path: String) -> Array[String]:
	var out: Array[String] = []
	for child in main.get_node(menu_path).get_children():
		if child is Button:
			var b := child as Button
			var has := "accessibility_name" in b
			if not has or str(b.get("accessibility_name")) != b.text:
				out.append("%s = %s" % [b.text, str(b.get("accessibility_name")) if has else "(no property)"])
	return out


func menu_shown(menu_path: String) -> bool:
	return (main.get_node(menu_path) as Control).is_visible_in_tree()


# --- Driving ---

## Enter or Space on the focused button, only if it is `expected` and not Quit.
## Returns false, and sends nothing, otherwise.
func accept(code: Key, expected: String) -> bool:
	var f := focus_text()
	if f != expected or f == "Quit":
		print("NOT SENT: %s, since the focus is on %s, not %s" % [OS.get_keycode_string(code), f, expected])
		return false
	print("INPUT: %s on %s" % [OS.get_keycode_string(code), f])
	await press_once(code)
	return true


## A tap of ↑ or ↓, then the focus it leaves.
func step(code: Key) -> String:
	print("INPUT: %s" % OS.get_keycode_string(code))
	await taps(code, 1)
	return focus_text()


## A save file holding exactly these levels, each with a best of 12.65 s;
## loaded as the game's launch would. Printed as fixtures.
func save_with(folder: String, level_ids: Array) -> void:
	var entries: PackedStringArray = []
	for id: String in level_ids:
		entries.append("\"%s\": {\"best_seconds\": 12.65}" % id)
	var path := setup_dir(folder) + "/progress.json"
	write_fixture(path, "{\"version\": 1, \"format\": \"%s\", \"levels\": {%s}}" % [FORMAT, ", ".join(entries)])
	use_save(path)


## Every scorpion of the running level BURIED at its start (brief section 1).
func scorpions_fresh() -> String:
	var wrong: PackedStringArray = []
	for s in scorpions():
		if s.state != Scorpion.State.BURIED or not is_equal_approx(s.global_position.x, SCORPION_STARTS[str(s.name)]):
			wrong.append("%s %s at %.1f" % [s.name, s_name(s), s.global_position.x])
	return "all four BURIED at their starts" if wrong.is_empty() and scorpions().size() == 4 else "; ".join(wrong)
