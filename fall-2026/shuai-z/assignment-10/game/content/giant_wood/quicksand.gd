class_name Quicksand
extends AnimatableBody2D
## A quicksand pit (ENV-QUICKSAND-TILE; GDD Level 3, beat 6, and M-10;
## CHANGE-BRIEF.md Revision 9, R9.2, decision G2). A sand floor filling its pit
## between two banks: the node's position is its top-left corner, on the walk
## line, and its box is `width` px wide and 240 px deep.
## - States STILL, SINKING, RISING and SWALLOWED; `state` is read-only (its
##   setter pushes an error), with `depth` in px and `ticks_in_state`.
## - SINKING while Rudy stands on it: on the floor, his soles on its top, his x
##   at least 20 px inside the pit (his capsule's radius). It moves down
##   40 px/s (GDD), 2/3 px a tick, and Godot's CharacterBody2D carries him down
##   with it (R9.1), so rudy.gd does not change. His jump stays full: the
##   GDD's "jumps only half as high" is not built (G2).
## - At 120 px (180 ticks, 3 s) it is SWALLOWED: no collision, so he falls
##   through to Main's kill line, a fall (GDD M-10): a heart, then back at the
##   last lit waystone.
## - RISING whenever he is not on it: up 80 px/s, 4/3 px a tick, to the walk
##   line, then STILL. After a swallow it is back, STILL at the walk line,
##   90 ticks later, on the first tick he is not inside its box.
## - Its Front (z_index 1) is drawn over Rudy, from 16 px above the walk line
##   to the bottom of the view, and does not sink, so the deeper he sinks the
##   less of him shows. It is ENV-QUICKSAND-TILE, tile after tile, cut at the
##   right end, as WoodGround draws the ground.
## It is not under Enemies, like Level 2's ledges: it recovers by itself.
## Depth is counted in whole ticks of sinking (a rise is two), so 180 ticks of
## sinking are exactly 120 px.

enum State { STILL, SINKING, RISING, SWALLOWED }

const TILE := preload("res://content/giant_wood/art/ENV-QUICKSAND-TILE.png")
const DENSITY := 2.0 ## texture px per game px
const TILE_ORIGIN_Y := 32.0 ## texture px: the walk line's row in the tile
const DEPTH_PER_TICK := 40.0 / 60.0 ## px: one tick of sinking
const RISE_STEPS := 2 ## a tick of rising undoes this many ticks of sinking: 80 px/s
const SWALLOW_TICKS := 180 ## ticks of sinking to 120 px
const BACK_TICKS := 90 ## after a swallow
const EDGE := 20.0 ## px: his x at least this far inside the pit
const SOLE_TOLERANCE := 4.0 ## px between his soles and its top
const RUDY_HEIGHT := 136.0 ## px: his capsule, for "inside its box"
const RUDY_RADIUS := 20.0
const BOX_DEPTH := 240.0 ## px: its box, down from the walk line

@export var width := 520.0 ## px

## Which part of its cycle it is in. Read-only.
var state: State:
	get:
		return _state
	set(_value):
		push_error("Quicksand.state is read-only")
var depth := 0.0 ## px below the walk line
var ticks_in_state := 0 ## ticks since its state last changed

var _state := State.STILL
var _sunk_ticks := 0
var _top := 0.0
var _rudy: Rudy

@onready var _shape: CollisionShape2D = $Shape
@onready var _front: Node2D = $Front


func _ready() -> void:
	_top = position.y
	_rudy = _find_rudy()
	var box := RectangleShape2D.new()
	box.size = Vector2(width, BOX_DEPTH)
	_shape.shape = box
	_shape.position = box.size / 2.0
	_lay_front()


func _physics_process(_delta: float) -> void:
	ticks_in_state += 1
	if _state == State.SWALLOWED:
		if ticks_in_state >= BACK_TICKS and not _rudy_inside():
			_sunk_ticks = 0
			_shape.set_deferred("disabled", false)
			_enter(State.STILL)
	elif _rudy_on():
		if _state != State.SINKING:
			_enter(State.SINKING)
		_sunk_ticks += 1
		if _sunk_ticks >= SWALLOW_TICKS:
			_sunk_ticks = SWALLOW_TICKS
			_shape.set_deferred("disabled", true)
			_enter(State.SWALLOWED)
	elif _sunk_ticks > 0:
		if _state != State.RISING:
			_enter(State.RISING)
		_sunk_ticks = maxi(_sunk_ticks - RISE_STEPS, 0)
		if _sunk_ticks == 0:
			_enter(State.STILL)
	elif _state != State.STILL:
		_enter(State.STILL)
	depth = _sunk_ticks * DEPTH_PER_TICK
	position.y = _top + depth
	_front.position.y = -depth


func _enter(next: State) -> void:
	_state = next
	ticks_in_state = 0


## Read before it moves this tick, so its top is where his soles were left.
func _rudy_on() -> bool:
	if _rudy == null or not _rudy.is_on_floor():
		return false
	var feet := _rudy.global_position
	var left := global_position.x
	if feet.x < left + EDGE or feet.x > left + width - EDGE:
		return false
	return absf(feet.y - global_position.y) <= SOLE_TOLERANCE


## Whether his capsule overlaps its box at the walk line.
func _rudy_inside() -> bool:
	if _rudy == null:
		return false
	var feet := _rudy.global_position
	var left := global_position.x
	return feet.x + RUDY_RADIUS > left and feet.x - RUDY_RADIUS < left + width \
		and feet.y > _top and feet.y - RUDY_HEIGHT < _top + BOX_DEPTH


func _lay_front() -> void:
	var piece := float(TILE.get_width()) / DENSITY
	var x := 0.0
	while x < width:
		var sprite := Sprite2D.new()
		sprite.texture = TILE
		sprite.centered = false
		sprite.scale = Vector2.ONE / DENSITY
		sprite.offset = Vector2(0.0, -TILE_ORIGIN_Y)
		sprite.position = Vector2(x, 0.0)
		var w := minf(piece, width - x)
		if w < piece:
			sprite.region_enabled = true
			sprite.region_rect = Rect2(0.0, 0.0, w * DENSITY, TILE.get_height())
		_front.add_child(sprite)
		x += piece


## Rudy is Main's child, beside the level, as the scorpion finds him.
func _find_rudy() -> Rudy:
	var node := get_parent()
	while node != null:
		var found := node.get_node_or_null(^"Rudy")
		if found is Rudy:
			return found
		node = node.get_parent()
	return null
