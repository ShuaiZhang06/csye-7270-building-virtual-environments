extends "res://tests/menu_test.gd"
## The controls line on the pause screen (CHANGE-BRIEF.md Revision 21, K1-K5,
## R21.3, R21.4). Run 7.
##   HOME=../scratch-home ./scripts/run-test.sh test_pause_controls.tscn 60
##   ./scripts/run-test.sh test_pause_controls.tscn 60
## PC1 on the title, and in play before Esc: Hud/Paused/Controls exists, is a
##     Label, and is not visible in the tree;
## PC2 Esc in play: the tree is paused, the Label is visible in the tree, its
##     text is exactly K3's two rows, its focus_mode is none, and the focus is
##     on Resume;
## PC3 it fits: each row, measured with the Label's own font, size and outline,
##     is at most 1840 px wide; the Label's rect lies inside the view; it does
##     not overlap Paused/Lines/Menu's rect (both rects must have a size, so a
##     layout that never ran cannot pass). Every number is printed;
## PC4 every key bound to the input map's actions, except Godot's built-in
##     ui_* ones, and F9 (read in code, vsync_debug.gd) is named on the line, as
##     a whole word, through NAMES below (R21.1). This reads every project
##     action, not only the twelve R21.4 names; P2 pins that there are twelve.
##     A key with no name, or a name not on the line, fails it;
## PC5 Esc again: the tree is not paused, and the Label is hidden.
## It reaches no teleport circle, so it saves nothing; it runs under the
## scratch HOME and plain. Expected values come from Revision 21, never from
## hud.tscn.

const CONTROLS := "Hud/Paused/Controls"
## K3: the two rows, joined by one line break.
const CONTROLS_ROWS := "←/→ or A/D move · Space, W or ↑ jump · J or X slash · hold K or C block · Esc pause · ↑/↓ and Enter choose\nM music on/off · N sound effects on/off · F1 debug line · F3 scorpion debug view · F9 vsync on/off"
## R21.4: the widest a row may be, the 1920 px view less 40 px each side.
const MAX_ROW_W := 1840.0
## R21.1: each bound key's name on the line, by key code. Keypad Enter is "Enter".
const NAMES := {
	KEY_A: "A", KEY_D: "D", KEY_W: "W", KEY_J: "J", KEY_X: "X", KEY_K: "K", KEY_C: "C",
	KEY_M: "M", KEY_N: "N", KEY_F1: "F1", KEY_F3: "F3", KEY_F9: "F9",
	KEY_ESCAPE: "Esc", KEY_SPACE: "Space", KEY_ENTER: "Enter", KEY_KP_ENTER: "Enter",
	KEY_LEFT: "←", KEY_RIGHT: "→", KEY_UP: "↑",
}


func controls() -> Label:
	return main.get_node_or_null(CONTROLS) as Label


func label_state() -> String:
	var n := main.get_node_or_null(CONTROLS)
	if n == null:
		return "no node at %s" % CONTROLS
	return "%s, visible in tree %s" % [n.get_class(), (n as CanvasItem).is_visible_in_tree() if n is CanvasItem else false]


## The line's words: split on spaces, "/" and ",", so a single letter matches
## only a whole word.
func words(text: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for w in text.replace("/", " ").replace(",", " ").replace("\n", " ").split(" ", false):
		out.append(w)
	return out


func _ready() -> void:
	use_save(setup_dir("pause-controls") + "/progress.json") # no file there: empty progress (S3)
	await start_main(LEVEL_1, true)
	print("FIXTURE: Main started with the title over Level 1 (level_path \"\", title_shown false)")
	await until(func() -> bool: return focus_text() == "New journey", 10)

	# PC1
	var on_title := label_state()
	var title_ok := controls() != null and not controls().is_visible_in_tree() and hud().is_showing_title()
	var started := await accept(KEY_ENTER, "New journey")
	if started:
		await until(func() -> bool: return main.state == Main.State.PLAYING, 10)
		await until(func() -> bool: return rudy().is_on_floor(), 60)
		await wait(5)
	var in_play := label_state()
	var play_ok := started and main.state == Main.State.PLAYING and controls() != null and not controls().is_visible_in_tree()
	check("PC1", title_ok and play_ok,
			"on the title, and in play before Esc, Hud/Paused/Controls exists, is a Label, and is hidden",
			"title: %s; in play (state %s): %s" % [on_title, state_name(), in_play],
			"K2: the Label is a child of Paused")
	if not started:
		abort("New journey did not have the focus")
		return

	# PC2
	print("INPUT: Esc")
	await press_once(KEY_ESCAPE)
	await until(func() -> bool: return get_tree().paused and controls() != null and controls().is_visible_in_tree(), 10)
	await wait(2) # containers sort at the end of a frame; read the rects after it
	var l := controls()
	var text: String = l.text if l != null else "(no node)"
	var fmode: int = l.focus_mode if l != null else -1
	check("PC2", get_tree().paused and l != null and l.is_visible_in_tree() and text == CONTROLS_ROWS
			and fmode == Control.FOCUS_NONE and focus_text() == "Resume",
			"Esc in play pauses; the Label shows K3's two rows exactly, takes no focus, and Resume keeps the focus",
			"paused %s; %s; text %s; focus_mode %d; focus %s" % [get_tree().paused, label_state(), JSON.stringify(text), fmode, focus_text()],
			"K3, K5, M4")

	# PC3
	var menu := main.get_node(PAUSE_MENU) as Control
	var view := get_viewport().get_visible_rect()
	if l == null:
		check("PC3", false, "the Label fits on the screen", "no node at %s" % CONTROLS, "K2")
	else:
		var font := l.get_theme_font("font")
		var size := l.get_theme_font_size("font_size")
		var outline := l.get_theme_constant("outline_size")
		var widths: PackedStringArray = []
		var widest := 0.0
		for row in l.text.split("\n"):
			var w := font.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + outline
			widest = maxf(widest, w)
			widths.append("%.1f" % w)
		var rect := l.get_global_rect()
		var mrect := menu.get_global_rect()
		var inside := view.encloses(rect)
		var sized := rect.size.x > 0.0 and rect.size.y > 0.0 and mrect.size.x > 0.0 and mrect.size.y > 0.0
		check("PC3", widest <= MAX_ROW_W and inside and sized and not rect.intersects(mrect),
				"each row is at most %.0f px wide with the Label's own font, size and outline; the Label lies inside the view and clear of the pause menu" % MAX_ROW_W,
				"font %s, size %d, outline %d; rows %s px (each with the outline added); Label rect %s; Menu rect %s; view %s; inside %s" % [
					font.get_font_name(), size, outline, ", ".join(widths), rect, mrect, view, inside],
				"K2, K3: two rows at 28 px, at the bottom of the view")

	# PC4
	var line_words := words(text)
	var unnamed: PackedStringArray = []
	var missing: PackedStringArray = []
	var seen: PackedStringArray = []
	var codes: Array = [] # [action, code]
	for a in InputMap.get_actions():
		if str(a).begins_with("ui_"):
			continue
		for e in InputMap.action_get_events(a):
			if e is InputEventKey:
				var k := e as InputEventKey
				codes.append([str(a), k.physical_keycode if k.physical_keycode != 0 else k.keycode])
	codes.append(["(code) vsync_debug.gd", KEY_F9])
	for pair in codes:
		var code: int = pair[1]
		if not NAMES.has(code):
			unnamed.append("%s %s (%d)" % [pair[0], OS.get_keycode_string(code), code])
		elif not line_words.has(NAMES[code]):
			missing.append("%s %s" % [pair[0], NAMES[code]])
		else:
			seen.append("%s %s" % [pair[0], NAMES[code]])
	for u in unnamed:
		print("UNNAMED: %s" % u)
	for m in missing:
		print("MISSING: %s" % m)
	check("PC4", unnamed.is_empty() and missing.is_empty() and not codes.is_empty(),
			"every key bound to the project's actions, and F9, is named on the line",
			"%d keys; named %s; unnamed %s; missing %s" % [codes.size(), ", ".join(seen), str(unnamed), str(missing)],
			"R21.1: a key bound later must be added to the line")

	# PC5
	print("INPUT: Esc")
	await press_once(KEY_ESCAPE)
	await until(func() -> bool: return not get_tree().paused, 10)
	await wait(2)
	check("PC5", not get_tree().paused and controls() != null and not controls().is_visible_in_tree(),
			"Esc again resumes, and the Label is hidden",
			"paused %s; %s" % [get_tree().paused, label_state()],
			"M4")
	finish()
