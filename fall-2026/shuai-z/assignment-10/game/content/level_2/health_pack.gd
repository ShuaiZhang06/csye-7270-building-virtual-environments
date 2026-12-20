class_name HealthPack
extends Area2D
## The health pack (PROP-HEALTH-PACK; GDD S-02 and Level 2, beat 6;
## CHANGE-BRIEF.md Revision 6, R6.2, and Revision 8, R8.1). On Rudy's touch,
## while he can be touched, it gives him one heart back through Rudy.heal() if
## he has fewer than his full hearts: then it is taken and hidden, with one
## heal sound (SFX-HEAL; Revision 22). At full hearts it is not taken and gives nothing, and it stays
## for later; but a new touch shakes the flask and shows FullHint, "Hearts
## full", so the player can tell "not now" from "broken" (Revision 8).
## It asks the physics space each tick whether its circle touches him, as the
## goblin does, so a Rudy who stands in it and then loses a heart gets the
## heart at once. The level keeps it under Enemies, because Main calls reset()
## on that node's children after every death (main.gd:264-265), and every
## pickup is back after one (GDD M-10).
## It floats HEIGHT px above its origin, bobbing a little, as the sword pickup
## does. The origin is on the ground below it. The bob moves only Art's y, in
## _process; the shake moves only its x, in _physics_process, so a test at a
## fixed frame rate can count it.

const HEIGHT := 60.0 ## px from the ground to its centre
const BOB := 6.0 ## px up and down
const BOB_PERIOD := 1.6 ## s
const SHAKE_TICKS := 18 ## the flask's shake on a touch at full hearts (0.3 s)
const SHAKE_PX := 6.0 ## at most this far from its place, either way
const SHAKE_PERIOD := 6.0 ## ticks per swing back and forth
const HINT_TICKS := 60 ## FullHint is hidden this many ticks after it appeared (1.0 s)
const HINT_RISE := 24.0 ## px it rises over its life
const HINT_FADE_FROM := 30 ## ticks into its life when it starts to fade

var taken := false
var _clock := 0.0
var _touching := false ## whether a touchable Rudy overlapped it on the last tick
var _shake_left := 0
var _hint_left := 0
var _hint_home := Vector2.ZERO
var _query := PhysicsShapeQueryParameters2D.new()
@onready var _art: Sprite2D = $Art
@onready var _box: CollisionShape2D = $Shape
@onready var _hint: Label = $FullHint


func _ready() -> void:
	_query.shape = _box.shape
	_query.collision_mask = 2 # Rudy's body
	_query.collide_with_areas = false
	_hint_home = _hint.position
	_stop_feedback()


func _process(delta: float) -> void:
	_clock += delta
	_art.position.y = -HEIGHT + sin(_clock * TAU / BOB_PERIOD) * BOB


func _physics_process(_delta: float) -> void:
	if taken:
		return
	_step_feedback()
	var touching := false
	_query.transform = _box.global_transform
	for contact in get_world_2d().direct_space_state.intersect_shape(_query, 4):
		var rudy := contact.collider as Rudy
		if rudy == null or not rudy.can_be_touched():
			continue
		touching = true
		if rudy.hearts < rudy.max_hearts:
			if rudy.heal():
				taken = true
				visible = false
				_stop_feedback()
				Sfx.play(&"heal")
				return
		elif not _touching:
			_start_feedback()
		break
	_touching = touching


func reset() -> void:
	taken = false
	visible = true
	_touching = false
	_stop_feedback()


## A new touch at full hearts: the shake and the line, both from the start.
func _start_feedback() -> void:
	_shake_left = SHAKE_TICKS
	_hint_left = HINT_TICKS
	_hint.visible = true
	_place_feedback()


## One tick of the shake and the line; each stops on its last tick.
func _step_feedback() -> void:
	if _shake_left > 0:
		_shake_left -= 1
	if _hint_left > 0:
		_hint_left -= 1
		if _hint_left == 0:
			_hint.visible = false
	_place_feedback()


func _place_feedback() -> void:
	if _shake_left > 0:
		var e := SHAKE_TICKS - _shake_left
		var fade := 1.0 - float(e) / SHAKE_TICKS
		_art.position.x = SHAKE_PX * sin(e * TAU / SHAKE_PERIOD) * fade
	else:
		_art.position.x = 0.0
	if _hint_left > 0:
		var e := HINT_TICKS - _hint_left
		_hint.position = _hint_home + Vector2(0.0, -HINT_RISE * e / HINT_TICKS)
		var fading := maxi(e - HINT_FADE_FROM, 0)
		_hint.modulate.a = 1.0 - float(fading) / (HINT_TICKS - HINT_FADE_FROM)


func _stop_feedback() -> void:
	_shake_left = 0
	_hint_left = 0
	_art.position.x = 0.0
	_hint.visible = false
	_hint.position = _hint_home
	_hint.modulate.a = 1.0
