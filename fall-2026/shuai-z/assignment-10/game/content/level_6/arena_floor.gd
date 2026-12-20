class_name ArenaFloor
extends StaticBody2D
## An outer floor of Voss's arena, either side of the crater
## (ENV-CRATER-GROUND-TILE; CHANGE-BRIEF.md Revision 19, R19.2). The node's
## position is its top-left corner, on its walk line, and it sizes its Shape
## from `size`. It draws its tile along its width as Giant Wood's WoodGround
## does, with the tile's top 97 px above the walk line. Only Voss calls it:
## crumble() (phase 3) shakes it for 36 ticks (0.6 s), then its collision goes
## off and its art drops away and fades, so a Rudy on it falls into the pit
## below, Main's own fall; mend() (a full reset) makes it whole. States SOLID,
## SHAKING, FALLEN; `state` is read-only (its setter pushes an error), with
## `ticks_in_state`.

enum State { SOLID, SHAKING, FALLEN }

const SHAKE_TICKS := 36
const SHAKE_PX := 3.0
const SHAKE_HALF_PERIOD := 3 ## ticks
const DROP_PER_TICK := 15.0 ## px its art drops each tick after the fall
const DROP_TICKS := 20 ## ticks the art takes to drop and fade out
const DENSITY := 2.0 ## texture px per game px

@export var tile: Texture2D
@export var art_top := -97.0 ## the tile's top, from the walk line
@export var size := Vector2(320, 460)

## Whole, shaking or fallen. Read-only.
var state: State:
	get:
		return _state
	set(_value):
		push_error("ArenaFloor.state is read-only")
var ticks_in_state := 0

var _state := State.SOLID
var _art_offset := Vector2.ZERO
var _art_alpha := 1.0

@onready var _shape: CollisionShape2D = $Shape


func _ready() -> void:
	var box := RectangleShape2D.new()
	box.size = size
	_shape.shape = box
	_shape.position = size / 2.0


func crumble() -> void:
	if _state == State.SOLID:
		_enter(State.SHAKING)


func mend() -> void:
	_enter(State.SOLID)
	_shape.set_deferred("disabled", false)
	_art_offset = Vector2.ZERO
	_art_alpha = 1.0
	queue_redraw()


func _enter(next: State) -> void:
	_state = next
	ticks_in_state = 0


func _physics_process(_delta: float) -> void:
	ticks_in_state += 1
	match _state:
		State.SHAKING:
			_art_offset.x = SHAKE_PX if posmod(ticks_in_state, 2 * SHAKE_HALF_PERIOD) < SHAKE_HALF_PERIOD else -SHAKE_PX
			if ticks_in_state >= SHAKE_TICKS:
				_enter(State.FALLEN)
				_shape.set_deferred("disabled", true)
				_art_offset.x = 0.0
			queue_redraw()
		State.FALLEN:
			if ticks_in_state <= DROP_TICKS:
				_art_offset.y = DROP_PER_TICK * ticks_in_state
				_art_alpha = 1.0 - float(ticks_in_state) / DROP_TICKS
				queue_redraw()


func _draw() -> void:
	if tile == null or _art_alpha <= 0.0:
		return
	var piece := Vector2(tile.get_size()) / DENSITY
	var tint := Color(1, 1, 1, _art_alpha)
	var x := 0.0
	while x < size.x:
		var w := minf(piece.x, size.x - x)
		draw_texture_rect_region(tile, Rect2(_art_offset + Vector2(x, art_top), Vector2(w, piece.y)),
				Rect2(0.0, 0.0, w * DENSITY, tile.get_height()), tint)
		x += piece.x
