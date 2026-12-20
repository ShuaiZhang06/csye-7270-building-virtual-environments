class_name CrystalSpikes
extends Node2D
## The crystal spikes on the crater's floor (ENV-CRYSTAL-SPIKES;
## CHANGE-BRIEF.md Revision 19, R19.2). The node's position is the line's left
## end, on the crater floor; it is 640 px wide. Voss calls glow() on the
## tell's first tick: the floor glows (drawn in code). He calls rise() on
## SPIKES's first tick: a line of spikes rises over 8 ticks to 110 px, holds
## 40 and sinks over 12. While they are up, a Rudy inside them is hit,
## take_hit() only: spikes are never blocked (GDD) and never ask block_shot().
## reset() puts them down at once. States DOWN, GLOW, RISING, UP, SINKING;
## `state` and `height` are read-only (their setters push an error), with
## `ticks_in_state`. The art shows the top `height` px of the spikes above the
## floor, so they come up out of it.

enum State { DOWN, GLOW, RISING, UP, SINKING }

const WIDTH := 640.0
const TALL := 110.0
const RISE_TICKS := 8
const HOLD_TICKS := 40
const SINK_TICKS := 12
const PLAYER_LAYER := 2
const TIPS_ROW := 4.0 ## the art's tallest tips, in texture rows
const DENSITY := 2.0 ## texture px per game px
const GLOW := Color(1.0, 0.7, 0.24)

## Which part of its rise it is in. Read-only.
var state: State:
	get:
		return _state
	set(_value):
		push_error("CrystalSpikes.state is read-only")
## How far the spikes stand above the floor, px. Read-only.
var height: float:
	get:
		return _height
	set(_value):
		push_error("CrystalSpikes.height is read-only")
var ticks_in_state := 0

var _state := State.DOWN
var _height := 0.0
var _query := PhysicsShapeQueryParameters2D.new()
var _box := RectangleShape2D.new()

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	_query.shape = _box
	_query.collision_mask = PLAYER_LAYER
	_query.collide_with_areas = false
	_show()


func glow() -> void:
	_enter(State.GLOW)


func rise() -> void:
	_enter(State.RISING)


func reset() -> void:
	_enter(State.DOWN)
	_height = 0.0
	_show()


func _enter(next: State) -> void:
	_state = next
	ticks_in_state = 0
	queue_redraw()


func _physics_process(_delta: float) -> void:
	ticks_in_state += 1
	match _state:
		State.RISING:
			_height = TALL * ticks_in_state / RISE_TICKS
			if ticks_in_state >= RISE_TICKS:
				_enter(State.UP)
		State.UP:
			_height = TALL
			if ticks_in_state >= HOLD_TICKS:
				_enter(State.SINKING)
		State.SINKING:
			_height = TALL * (1.0 - float(ticks_in_state) / SINK_TICKS)
			if ticks_in_state >= SINK_TICKS:
				_height = 0.0
				_enter(State.DOWN)
	if _height > 0.0:
		_box.size = Vector2(WIDTH, _height)
		_query.transform = Transform2D(0.0, global_position + Vector2(WIDTH / 2.0, -_height / 2.0))
		for contact in get_world_2d().direct_space_state.intersect_shape(_query, 4):
			var rudy := contact.collider as Rudy
			if rudy != null and rudy.can_be_touched():
				rudy.take_hit(rudy.global_position + Vector2(0, 10))
	_show()


## The art: the top `height` px of the spikes, their bottom on the floor.
func _show() -> void:
	_art.visible = _height > 0.0
	if _art.visible:
		var rows := TIPS_ROW + _height * DENSITY
		_art.region_rect = Rect2(0.0, 0.0, _art.texture.get_width(), rows)
		_art.offset = Vector2(0.0, -rows)


## The floor glowing before the spikes rise.
func _draw() -> void:
	if _state == State.GLOW:
		var pulse := 0.5 + 0.5 * sin(ticks_in_state * 0.35)
		draw_rect(Rect2(0, -16, WIDTH, 16), Color(GLOW, 0.3 + 0.3 * pulse))
		draw_rect(Rect2(0, -5, WIDTH, 5), Color(1.0, 0.9, 0.6, 0.6 + 0.3 * pulse))
