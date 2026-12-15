class_name Hud
extends CanvasLayer
## The HUD: the title over the opening (UI-TITLE, STORYBOARD.md panel 1), Rudy's
## hearts (UI-HEART), which appear when play starts and take on the waystone's
## glow while he is invulnerable, the debug line, the black fade, and the end
## card: "Level complete" over a high view of the road to the castle
## (ENV-ENDCARD, STORYBOARD.md panel 7), which fades in from the black; and
## "Paused" over a dimmed screen while play is paused. The debug line shows
## Rudy's pose ID, whether he is on the ground, his speed and position, the
## level's state, how many times each sound ID has played, and whether the
## music and the sound effects are muted (it only shows the buses' state). It
## is hidden when the game starts; F1 shows or hides it.
##
## The menus (Assignment 10, Run 3a; CHANGE-BRIEF.md M1-M5, M7, Revision 2
## decisions A-C). The title's buttons are New journey, Continue (only when
## Main says a level in the list is completed) and Quit; the pause menu's are
## Resume, Restart level, Title and Quit. Quit is hidden on the Web. Each menu's
## first visible button takes the focus when the menu shows, with
## grab_focus.call_deferred(); ↑ and ↓ move it, and it does not wrap. Enter or
## Space (Godot's ui_accept) activates the focused button, which the HUD passes
## on as one of its signals; Main decides what each does. Every button's
## accessibility_name equals its text (set in hud.tscn), and every menu line is
## a Label. The pause menu processes while the tree is paused.

signal new_journey_chosen
signal continue_chosen
signal resume_chosen
signal restart_level_chosen
signal title_chosen
signal quit_chosen

var _rudy: Rudy
var _status := ""

@onready var _hearts: Hearts = $Hearts
@onready var _debug: Label = $Debug
@onready var _fade: ColorRect = $Fade
@onready var _end_card: Control = $EndCard
@onready var _time: Label = $EndCard/Lines/Time
@onready var _enter_hint: Label = $EndCard/Lines/Hint
@onready var _save_warning: Label = $EndCard/Lines/SaveWarning
@onready var _title: Control = $Title
@onready var _load_warning: Label = $Title/Warning
@onready var _paused: Control = $Paused
@onready var _title_menu: Control = $Title/Menu
@onready var _continue: Button = $Title/Menu/Continue
@onready var _pause_menu: Control = $Paused/Lines/Menu


func _ready() -> void:
	var web := OS.has_feature("web")
	($Title/Menu/Quit as Button).visible = not web
	($Paused/Lines/Menu/Quit as Button).visible = not web
	_choose($Title/Menu/NewJourney, new_journey_chosen)
	_choose(_continue, continue_chosen)
	_choose($Title/Menu/Quit, quit_chosen)
	_choose($Paused/Lines/Menu/Resume, resume_chosen)
	_choose($Paused/Lines/Menu/RestartLevel, restart_level_chosen)
	_choose($Paused/Lines/Menu/Title, title_chosen)
	_choose($Paused/Lines/Menu/Quit, quit_chosen)
	_chain_focus(_title_menu)
	_chain_focus(_pause_menu)


## A press of `button` lets go of the focus, so a key held on into play
## cannot press it again, then passes the choice on.
func _choose(button: Button, chosen: Signal) -> void:
	button.pressed.connect(func() -> void:
		button.release_focus()
		chosen.emit())


## ↑ and ↓ step through a menu's visible buttons and stop at either end
## (decision C): the first's top neighbour and the last's bottom neighbour are
## themselves, and so are every button's left and right.
func _chain_focus(menu: Control) -> void:
	var shown: Array[Button] = []
	for child in menu.get_children():
		if child is Button and child.visible:
			shown.append(child)
	for i in shown.size():
		var b := shown[i]
		var self_path := b.get_path_to(b)
		b.focus_neighbor_top = b.get_path_to(shown[i - 1]) if i > 0 else self_path
		b.focus_neighbor_bottom = b.get_path_to(shown[i + 1]) if i < shown.size() - 1 else self_path
		b.focus_neighbor_left = self_path
		b.focus_neighbor_right = self_path
		b.focus_next = b.focus_neighbor_bottom
		b.focus_previous = b.focus_neighbor_top


## The first visible button of a menu, or null.
func _first_button(menu: Control) -> Button:
	for child in menu.get_children():
		if child is Button and child.visible:
			return child
	return null


func track(rudy: Rudy) -> void:
	_rudy = rudy
	_hearts.max_hearts = rudy.max_hearts
	set_hearts(rudy.hearts)
	rudy.hearts_changed.connect(set_hearts)


func set_hearts(hearts: int) -> void:
	_hearts.shown = hearts


func hearts_shown() -> int:
	return _hearts.shown


func set_status(text: String) -> void:
	_status = text


## Fades the screen to black (alpha 1) or back (alpha 0); await it.
func fade_to(alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, duration)
	await tween.finished


## Shows the title, with the hearts hidden until play starts, and its first
## button focused from the first frame (M1).
func show_title() -> void:
	_title.visible = true
	_title.modulate.a = 1.0
	_hearts.modulate.a = 0.0
	_focus_first(_title_menu)


## Shows Continue or hides it (M1, decision B); the focus stays where it is.
func set_continue_shown(shown: bool) -> void:
	_continue.visible = shown
	_chain_focus(_title_menu)


func _focus_first(menu: Control) -> void:
	var first := _first_button(menu)
	if first:
		first.grab_focus.call_deferred()


## Sets the title's warning line from the save module (S5, S6); "" hides it.
func set_title_warning(warning: String) -> void:
	_load_warning.text = warning
	_load_warning.visible = warning != ""


## Fades the title out and the hearts in, over `duration`.
func hide_title(duration: float) -> void:
	_release_focus_in(_title_menu)
	var tween := create_tween().set_parallel()
	tween.tween_property(_title, "modulate:a", 0.0, duration)
	tween.tween_property(_hearts, "modulate:a", 1.0, duration)
	tween.chain().tween_callback(_title.hide)


func is_showing_title() -> bool:
	return _title.visible


## Shows the end card, fading it in over `duration`, under "Level complete":
## `lines` are Main's time line and Enter line (M6, decision F; Run 3b). A
## `save_warning` from the save module (S7) shows as the last line; "" shows
## none.
func show_end_card(duration: float, lines: PackedStringArray, save_warning := "") -> void:
	_time.text = lines[0] if lines.size() > 0 else ""
	_enter_hint.text = lines[1] if lines.size() > 1 else ""
	_save_warning.text = save_warning
	_save_warning.visible = save_warning != ""
	_end_card.modulate.a = 0.0
	_end_card.visible = true
	create_tween().tween_property(_end_card, "modulate:a", 1.0, duration)


func is_showing_end_card() -> bool:
	return _end_card.visible


## Shows or hides "Paused" and its menu; shown, Resume has the focus (M4).
func show_paused(paused: bool) -> void:
	_paused.visible = paused
	if paused:
		_focus_first(_pause_menu)
	else:
		_release_focus_in(_pause_menu)


func _release_focus_in(menu: Control) -> void:
	var focused := get_viewport().gui_get_focus_owner()
	if focused and menu.is_ancestor_of(focused):
		focused.release_focus()


func is_showing_paused() -> bool:
	return _paused.visible


func _process(_delta: float) -> void:
	if _rudy == null:
		return
	_tint_hearts()
	if not _debug.visible:
		return
	_debug.text = "%s   %s   %s   speed %d, %d   x %d   level %s\nSfx: %s   music %s, effects %s (M, N)   (F1 hides this line)" % [
		_rudy.pose,
		"sword and shield" if _rudy.gear == Rudy.Gear.SWORD else "no gear",
		"on the ground" if _rudy.is_on_floor() else "in the air",
		roundi(_rudy.velocity.x), roundi(_rudy.velocity.y),
		roundi(_rudy.global_position.x),
		_status,
		Sfx.summary(),
		_on_or_muted(Music.BUS),
		_on_or_muted(Sfx.BUS),
	]


## The hearts take on the lit waystone's glow while Rudy is invulnerable,
## fading with the time left (CHANGE-BRIEF.md). Reads his state, never sets it.
func _tint_hearts() -> void:
	(_hearts.material as ShaderMaterial).set_shader_parameter(&"tint_amount", _rudy._invulnerable_left / _rudy.invulnerable_time)


func _on_or_muted(bus_name: StringName) -> String:
	return "muted" if AudioServer.is_bus_mute(AudioServer.get_bus_index(bus_name)) else "on"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_debug"):
		_debug.visible = not _debug.visible
