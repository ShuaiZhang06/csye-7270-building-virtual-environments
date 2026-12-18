class_name CrumblingLedge
extends StaticBody2D
## A ledge that falls (ENV-CRUMBLE-LEDGE; GDD Level 2, beats 4 and 6;
## CHANGE-BRIEF.md Revision 6, R6.2). The node's position is its top-left
## corner, on its walk line. It is 192 px wide and one-way: Rudy can jump up
## through it from below and land on it.
## - SOLID until Rudy stands on it;
## - TOUCHED from the first tick he does;
## - CRACKED 36 ticks later (0.6 s): it shows its cracked frame and shakes;
## - FALLEN 24 ticks after that (1.0 s after the touch): it stops holding him,
##   and its art drops away and fades;
## - SOLID again 180 ticks (3 s) after it fell, or on the first tick after that
##   when Rudy is not inside its box.
## Once started, a cycle runs on whether he stays or not. A death does not
## reset it: it recovers on its own. The times are physics ticks, so a run at
## fixed fps repeats them exactly, and nothing moves while the game is paused.
## "Stands on it": he is on the floor, and his body touches a thin strip along
## its top. It asks the physics space each tick, as the goblin does.
## `state` is read-only: its setter pushes an error, as the scorpion's does.

enum State { SOLID, TOUCHED, CRACKED, FALLEN }

const SOLID_ART := preload("res://content/level_2/art/ENV-CRUMBLE-LEDGE.png")
const CRACKED_ART := preload("res://content/level_2/art/ENV-CRUMBLE-LEDGE-CRACKED.png")
const WIDTH := 192.0
const THICKNESS := 32.0 ## its collision box, down from the walk line
const CRACK_TICKS := 36 ## after the touch: 0.6 s
const FALL_TICKS := 24 ## after the crack: 1.0 s after the touch
const BACK_TICKS := 180 ## after the fall: 3 s
const STRIP := 12.0 ## px: the strip along its top, from 10 px above the walk line to 2 px below
const SHAKE_PX := 2.0
const SHAKE_HALF_PERIOD := 3 ## ticks
const DROP_PER_TICK := 15.0 ## px its art drops each tick after the fall
const DROP_TICKS := 20 ## ticks the art takes to drop and fade out

## Which part of its cycle it is in. Read-only.
var state: State:
	get:
		return _state
	set(_value):
		push_error("CrumblingLedge.state is read-only")
var ticks_in_state := 0 ## ticks since its state last changed

var _state := State.SOLID
var _strip := PhysicsShapeQueryParameters2D.new()
var _inside := PhysicsShapeQueryParameters2D.new()

@onready var _shape: CollisionShape2D = $Shape
@onready var _art: Sprite2D = $Art


func _ready() -> void:
	var strip := RectangleShape2D.new()
	strip.size = Vector2(WIDTH, STRIP)
	_strip.shape = strip
	_strip.transform = Transform2D(0.0, global_position + Vector2(WIDTH / 2.0, 2.0 - STRIP / 2.0))
	_inside.shape = _shape.shape
	_inside.transform = _shape.global_transform
	for query in [_strip, _inside]:
		query.collision_mask = 2 # the Player layer
		query.collide_with_areas = false


func _physics_process(_delta: float) -> void:
	ticks_in_state += 1
	match _state:
		State.SOLID:
			if _rudy_stands_on_it():
				_enter(State.TOUCHED)
		State.TOUCHED:
			if ticks_in_state >= CRACK_TICKS:
				_enter(State.CRACKED)
		State.CRACKED:
			_art.position.x = SHAKE_PX if posmod(ticks_in_state, 2 * SHAKE_HALF_PERIOD) < SHAKE_HALF_PERIOD else -SHAKE_PX
			if ticks_in_state >= FALL_TICKS:
				_enter(State.FALLEN)
		State.FALLEN:
			if ticks_in_state <= DROP_TICKS:
				_art.position.y = DROP_PER_TICK * ticks_in_state
				_art.modulate.a = 1.0 - float(ticks_in_state) / DROP_TICKS
			if ticks_in_state >= BACK_TICKS and not _rudy_inside():
				_enter(State.SOLID)


func _enter(next: State) -> void:
	_state = next
	ticks_in_state = 0
	match next:
		State.SOLID:
			_shape.set_deferred("disabled", false)
			_art.texture = SOLID_ART
			_art.position = Vector2.ZERO
			_art.modulate.a = 1.0
		State.CRACKED:
			_art.texture = CRACKED_ART
		State.FALLEN:
			_shape.set_deferred("disabled", true)
			_art.position.x = 0.0


func _rudy_stands_on_it() -> bool:
	for contact in get_world_2d().direct_space_state.intersect_shape(_strip, 4):
		var rudy := contact.collider as Rudy
		if rudy != null and rudy.is_on_floor() and rudy.velocity.y >= 0.0:
			return true
	return false


func _rudy_inside() -> bool:
	for contact in get_world_2d().direct_space_state.intersect_shape(_inside, 4):
		if contact.collider is Rudy:
			return true
	return false
