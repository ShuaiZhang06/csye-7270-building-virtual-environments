class_name Main
extends Node2D
## Runs Level 1, or the level `level_path` names (Assignment 9: the desert
## stretch, CHANGE-BRIEF.md section 1). It places Rudy, keeps the camera on
## him, and runs the level's states (CHANGE-BRIEF.md, STORYBOARD.md panels 1
## and 4–7):
## - TITLE: the game opens on the start of the level with the title on top
##   (UI-TITLE) and Rudy idle, out of the player's control; the hearts are
##   hidden. New journey fades the title out and the hearts in, and play starts
##   on the same screen. The title shows once each time the game starts, and
##   again only after the pause menu's Title: Enter on the end card plays again
##   without it;
## - PLAYING;
## - DYING: a fall below a cliff, which costs a heart, or a hit that takes his
##   last heart. After a fade every monster is back where it started, even the
##   defeated ones, and so is the sword-and-shield pickup. After a fall that leaves him hearts, Rudy gets back up at
##   the last checkpoint, the lit waystone or else the start, with the hearts he
##   has left. Once his last heart is gone, by a hit or a fall, the level starts
##   over from the opening: he is at the start with full hearts, and the
##   waystone is dark;
## - COMPLETE: entered once, on the teleport circle. Input stops, Rudy
##   celebrates, the light rises, the camera pulls back, and the screen fades to
##   the end card (M6: "Level complete", the time and best, and the Enter
##   line). Enter goes on to the next level in the level list, in play; on the
##   last level's card it returns to the title over Level 1 (D4, Run 3b). On
##   Level 1's card only, go_on (the right arrow or D) also goes on to the next
##   level, in play (Assignment 9, R13).
## The camera follows Rudy sideways only, so the ground stays at the same height
## on screen and a fall drops him out of the frame. It shakes briefly on a hit.
## A level may hold an arena (Assignment 10, CHANGE-BRIEF.md Revision 19, X28):
## a Marker2D at Bounds/ArenaLeft. While Rudy is at or right of it, the view's
## left edge is held there, eased in, so an arena as wide as the screen stays
## wholly on it; elsewhere, and on every level without the marker, the camera
## is as before.
##
## In play, Esc pauses everything but the music, which drops 12 dB and keeps
## its place, and shows "Paused"; Esc again resumes. Only in play: not on the
## title, through a death and the respawn, or from the teleport circle on.
## SystemKeys reads the key, since this node stops while the game is paused.
##
## The music (Music, CHANGE-BRIEF.md): it starts on the title and plays on when
## Enter starts play; it dips under a hit and through a death and the respawn,
## and never restarts from the top; on the teleport circle it fades out, and
## the end card is silent. A fall plays the hurt sound as he crosses the kill
## line, since it costs a heart.
##
## Saving (Assignment 10, Run 2b; CHANGE-BRIEF.md S5-S7, S10): Main counts the
## physics ticks of play on the level, from the first tick in play to the tick
## Rudy reaches the teleport circle; deaths and respawns count, the title does
## not, and a pause does not, since Main stops with the tree. On the circle it
## hands that count to Progress, the save module, which decides whether to
## write. The title shows Progress's load warning (S5, S6), and the end card
## its save warning (S7). Which level comes next is the level list's (Levels).
##
## The menus (Assignment 10, Run 3a; CHANGE-BRIEF.md M1-M5): the HUD shows
## them and reports which button was chosen; Main does what it means. On the
## title, only its buttons start play: New journey starts the level on the same
## screen, as Enter did before; Continue runs the first level in the list with
## no best time, or the last level if all have one, in play with no title.
## Main no longer reads restart on the title. In the pause menu, Resume is
## Esc's toggle_pause(); Restart level runs the current level again from its
## opening, in play; Title goes back to the title over Level 1, with both static
## variables reset (F5); Quit closes the game. Each acts only in its own state.

signal restart_requested ## only when Main is not the current scene, as in the checks

enum State { TITLE, PLAYING, DYING, COMPLETE }

const KILL_Y := 1300.0 ## below this line he has fallen out of the level
const FALL_HOLD := 0.25 ## s after he crosses the kill line, before the fade
const DEFEAT_HOLD := 0.8 ## s in CHAR-DEFEAT before the fade
const FADE_TIME := 0.35 ## s each way
const CELEBRATE_TIME := 2.0 ## s on the circle before the fade to the end card
const END_ZOOM := Vector2(0.8, 0.8)
const ZOOM_TIME := 1.5
const SHAKE_TIME := 0.2 ## s the camera shakes on a hit
const SHAKE_PX := 8.0

static var title_shown := false ## once the title has shown, a restart goes straight to play
## "" runs the scene's own Level1; otherwise, the level scene to run in its
## place. It survives a reload. Enter on an end card sets it to the next level
## in the level list, or back to Level 1's own after the last level, before the
## reload (D4).
static var level_path := ""

var state := State.PLAYING
var checkpoint_name := "start"

var _checkpoint: Vector2
var _end_card_shown := false
var _shake_left := 0.0
var _play_ticks := 0 ## S10: physics ticks in play on this level; private, no test reads it
var _save_line := "" ## S7: the end card's line, after the save on the circle
var _card_lines := PackedStringArray() ## M6: the card's time line and Enter line
var _arena_left: Node2D ## X28: the level's Bounds/ArenaLeft, or null when it has none

@onready var _level: Node2D = _take_level()
@onready var _rudy: Rudy = $Rudy
@onready var _camera: Camera2D = $Camera
@onready var _hud: Hud = $Hud
@onready var _waystone: Waystone = _level.get_node("Waystone")
@onready var _portal: Portal = _level.get_node("Portal")
@onready var _pickup: SwordPickup = _level.get_node("SwordPickup")


## The level to run: Level1 as the scene has it, or, when `level_path` is set,
## that scene in Level1's place, first among Main's children, so it is drawn
## and ticks before Rudy, as Level1 does. Every level has the nodes Main reads:
## StartPoint, Bounds/Right, Enemies, Waystone, Portal and SwordPickup.
func _take_level() -> Node2D:
	var level_1: Node2D = $Level1
	if level_path == "":
		return level_1
	remove_child(level_1)
	level_1.queue_free()
	var level: Node2D = (load(level_path) as PackedScene).instantiate()
	add_child(level)
	move_child(level, 0)
	return level


func _ready() -> void:
	_checkpoint = (_level.get_node("StartPoint") as Marker2D).global_position
	_rudy.global_position = _checkpoint
	# The right-hand bound marks the end of the level.
	var right_bound: Node2D = _level.get_node("Bounds/Right")
	_camera.limit_right = roundi(right_bound.global_position.x)
	_arena_left = _level.get_node_or_null("Bounds/ArenaLeft")
	_snap_camera()
	_waystone.activated.connect(_on_waystone_activated)
	_portal.reached.connect(_on_portal_reached)
	_rudy.hit.connect(_on_rudy_hit)
	_rudy.defeated.connect(_on_rudy_defeated)
	_hud.track(_rudy)
	_hud.new_journey_chosen.connect(_on_new_journey)
	_hud.continue_chosen.connect(_on_continue)
	_hud.resume_chosen.connect(_on_resume)
	_hud.restart_level_chosen.connect(_on_restart_level)
	_hud.title_chosen.connect(_on_title)
	_hud.quit_chosen.connect(_on_quit)
	Music.start()
	if not title_shown:
		state = State.TITLE
		_rudy.mode = Rudy.Mode.WAITING
		_hud.show_title()
		_show_title_menu.call_deferred()
	_show_status()


## S5, S6: the title's warning line, and M1: Continue, only when a level in
## the list is completed (decision B). Deferred from _ready() because, at the
## game's own launch, Progress loads the save in a call it deferred from its
## own _ready(), which ran first; deferred calls run in the order queued, so
## this one sees the load's result.
func _show_title_menu() -> void:
	if state == State.TITLE:
		_hud.set_title_warning(Progress.load_warning)
		_hud.set_continue_shown(_continue_id() != "")


## The level Continue runs: the first in the list with no best time, or the
## last if every level has one; "" when none is completed, so there is nothing
## to continue (M3, decision B).
func _continue_id() -> String:
	var ids := Levels.ids()
	if not ids.any(func(id: String) -> bool: return Progress.is_completed(id)):
		return ""
	for id: String in ids:
		if not Progress.is_completed(id):
			return id
	return ids[-1]


func _physics_process(_delta: float) -> void:
	if state == State.PLAYING or state == State.DYING:
		_play_ticks += 1
	_camera.position.x = _rudy.global_position.x
	_hold_camera()
	if state == State.PLAYING and _rudy.global_position.y > KILL_Y:
		_die(&"fall")


func _process(delta: float) -> void:
	if _shake_left > 0.0:
		_shake_left -= delta
		var shaking := _shake_left > 0.0
		_camera.offset = Vector2(randf_range(-SHAKE_PX, SHAKE_PX), randf_range(-SHAKE_PX, SHAKE_PX)) if shaking else Vector2.ZERO
	if _end_card_shown and Input.is_action_just_pressed(&"restart"):
		_end_card_shown = false
		_go_on_from_card()
	# go_on shares the right arrow and D with move_right. It is read only on
	# Level 1's end card, and only as a fresh press there: a key held from play
	# into the card does not count (CHANGE-BRIEF.md F10, R13).
	elif _end_card_shown and level_path == "" and Input.is_action_just_pressed(&"go_on"):
		_end_card_shown = false
		level_path = Levels.next_path(level_path)
		_restart()


## New journey (M3): the title fades out, the hearts fade in, and he is the
## player's, on the same screen.
func _on_new_journey() -> void:
	if state == State.TITLE:
		_start_play()


## Continue (M3): the level _continue_id() names, in play with no title.
func _on_continue() -> void:
	if state != State.TITLE:
		return
	var id := _continue_id()
	if id == "":
		return
	level_path = Levels.MAIN_OWN_LEVEL if id == Levels.id_of_path(Levels.MAIN_OWN_LEVEL) else Levels.path_of(id)
	title_shown = true
	_restart()


## Resume (M4): as Esc.
func _on_resume() -> void:
	if get_tree().paused:
		toggle_pause()


## Restart level (M5): the current level from its opening, full hearts, in play.
func _on_restart_level() -> void:
	if not get_tree().paused:
		return
	toggle_pause()
	_restart()


## Title (M5, F5): the title over Level 1, as when the game starts.
func _on_title() -> void:
	if not get_tree().paused:
		return
	toggle_pause()
	title_shown = false
	level_path = Levels.MAIN_OWN_LEVEL
	_restart()


## Quit (M1, M5): never shown on the Web. No test chooses it.
func _on_quit() -> void:
	if state == State.TITLE or get_tree().paused:
		get_tree().quit()


func _start_play() -> void:
	title_shown = true
	state = State.PLAYING
	_rudy.mode = Rudy.Mode.PLAY
	_hud.hide_title(FADE_TIME)
	_show_status()


## A fall below a cliff, or a defeat at zero hearts. Once his last heart is
## gone, the level starts over from the opening.
func _die(cause: StringName) -> void:
	state = State.DYING # set first, so the kill line ignores him from now on
	var start_over := true # a defeat: his last heart is gone
	if cause == &"fall":
		start_over = _rudy.fall_out() # only if the fall took his last heart
		Sfx.play(&"hurt")
	Music.dip(&"death", Music.DEATH_DIP)
	_show_status()
	await get_tree().create_timer(FALL_HOLD if cause == &"fall" else DEFEAT_HOLD).timeout
	await _hud.fade_to(1.0, FADE_TIME)
	if start_over:
		_back_to_the_opening()
	_rudy.respawn_at(_checkpoint, start_over)
	for monster in _level.get_node("Enemies").get_children():
		monster.reset()
	_pickup.reset() # he gets back up without gear, so the pickup is back where it was
	_shake_left = 0.0
	_camera.offset = Vector2.ZERO
	_snap_camera()
	await _hud.fade_to(0.0, FADE_TIME)
	if _rudy.mode == Rudy.Mode.RESPAWNING:
		await _rudy.respawned
	state = State.PLAYING
	Music.end_dip(&"death")
	_show_status()


## As if the level had just begun: the start is the checkpoint again, and the
## waystone is dark.
func _back_to_the_opening() -> void:
	_checkpoint = (_level.get_node("StartPoint") as Marker2D).global_position
	checkpoint_name = "start"
	_waystone.reset()


## Esc: pauses play, or resumes it. Only in play.
func toggle_pause() -> void:
	var tree := get_tree()
	if tree.paused:
		tree.paused = false
		Music.end_dip(&"pause")
		_hud.show_paused(false)
	elif state == State.PLAYING:
		tree.paused = true
		Music.dip(&"pause", Music.PAUSE_DIP)
		_hud.show_paused(true)


func is_paused() -> bool:
	return get_tree().paused


func _on_rudy_hit() -> void:
	_shake_left = SHAKE_TIME
	Music.dip(&"hurt", Music.HURT_DIP, Music.HURT_TIME)


func _on_rudy_defeated() -> void:
	if state == State.PLAYING:
		_die(&"defeat")


func _on_waystone_activated(waystone: Waystone) -> void:
	_checkpoint = waystone.spawn_point.global_position
	checkpoint_name = "waystone"
	_show_status()


func _on_portal_reached() -> void:
	if state != State.PLAYING:
		return
	state = State.COMPLETE # entered once; input stops
	var id := Levels.id_of_path(level_path)
	var result := Progress.record(id, _play_ticks) # S7: it writes only a first or a better time; decision D keeps the result
	_save_line = Progress.save_warning
	_card_lines = _end_card_lines(id, _play_ticks, result)
	_rudy.celebrate()
	Sfx.play(&"portal")
	Music.fade_out()
	_show_status()
	_portal.light_up(CELEBRATE_TIME)
	create_tween().tween_property(_camera, "zoom", END_ZOOM, ZOOM_TIME).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(CELEBRATE_TIME).timeout
	await _hud.fade_to(1.0, FADE_TIME)
	_hud.show_end_card(FADE_TIME, _card_lines, _save_line) # Enter works from its first frame; go_on only after Level 1
	_end_card_shown = true


## M6, decision F: the card's time line and its Enter line. The time is the
## level's ticks / 60 with two decimals (S10). Best is Progress's best, read
## after the save, shown only when a save could happen (a write, a time that
## was not better, or a failed write over an older best); "New best" only when
## the save wrote. With no save path, a newer file, or no load: the time alone.
func _end_card_lines(id: String, ticks: int, result: Progress.Save) -> PackedStringArray:
	var time_line := "Time %.2f s" % (ticks / Progress.TICKS_PER_SECOND)
	var could_save := result == Progress.Save.WRITTEN or result == Progress.Save.NOT_BETTER or result == Progress.Save.FAILED
	if could_save and Progress.is_completed(id):
		time_line += " · Best %.2f s" % Progress.best_seconds(id)
	if result == Progress.Save.WRITTEN:
		time_line += " · New best"
	var last := Levels.next_path(level_path) == ""
	return PackedStringArray([time_line, "Press Enter to return to the title" if last else "Press Enter to go on"])


## D4: Enter on a card goes on to the next level in the list, in play; after
## the last level it returns to the title over Level 1, as the pause menu's
## Title does (both static variables reset, F5).
func _go_on_from_card() -> void:
	var next := Levels.next_path(level_path)
	if next == "":
		title_shown = false
		level_path = Levels.MAIN_OWN_LEVEL
	else:
		level_path = next
	_restart()


## A level that goes away never leaves the game paused.
func _exit_tree() -> void:
	if get_tree().paused:
		get_tree().paused = false
		Music.end_dip(&"pause")


func _restart() -> void:
	if get_tree().current_scene == self:
		get_tree().reload_current_scene()
	else:
		restart_requested.emit()


func _snap_camera() -> void:
	_camera.position.x = _rudy.global_position.x
	_hold_camera()
	_camera.reset_smoothing()


## X28: while Rudy is at or right of the level's Bounds/ArenaLeft, the view's
## left edge is held there, and the camera eases into it (limit_smoothed);
## otherwise the left limit is 0, as Main's scene sets it. Without the marker
## it changes nothing.
func _hold_camera() -> void:
	if _arena_left == null:
		return
	var inside := _rudy.global_position.x >= _arena_left.global_position.x
	_camera.limit_left = roundi(_arena_left.global_position.x) if inside else 0
	_camera.limit_smoothed = inside


func _show_status() -> void:
	_hud.set_status("%s, checkpoint: %s" % [State.keys()[state], checkpoint_name])
