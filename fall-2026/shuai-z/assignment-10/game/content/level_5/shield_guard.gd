class_name ShieldGuard
extends Goblin
## A shield guard of the border fortress (ENEMY-GUARD; GDD :134 and Level 5,
## beat 6; CHANGE-BRIEF.md Revision 16, R16.2, decision K2). Level 1's goblin
## with a front.
## - States MARCHING and TURNING; defeated is the goblin's `dead`. `state` is
##   read-only (its setter pushes an error), with `ticks_in_state`.
## - MARCHING: 80 px/s along its beat, from its start to start +
##   `patrol_distance`, turning at each end at once, as the goblin does.
## - TURNING begins on the tick after Rudy's x crosses its x from the side it
##   faces to the side behind it ("after he passes it", GDD). It stands still;
##   on its 48th tick (0.8 s, GDD) it faces the side Rudy is on and is MARCHING
##   again, and it moves from the next tick.
## - A cut: Rudy's swing calls defeat(&"slash"). While he is on the side it
##   faces, or level with it, the cut is refused: the `Clank` sparks show on
##   its shield for 18 ticks, and nothing else happens. From behind, one cut
##   defeats it (GDD).
## - A stomp on its top, the helmet, defeats it with one stomp sound, through
##   the goblin's own _touch() and its 40 x 118 px box. Any other touch is a
##   hit, front or back.
## - Its squashed frame shows for the goblin's SQUASH_TIME, then it is hidden.
## - After Rudy dies the level calls reset(): alive, at its start, MARCHING,
##   facing right, the `Clank` hidden.
## _patrol() (the goblin's per-tick hook, here its state machine), defeat(),
## _show_frame() and reset() are replaced, and _ready() extended; goblin.gd
## does not change. Its frames (ENEMY-GUARD-*, art/placeholders.json) are drawn
## at half scale from their origin, its feet, facing right, and mirrored when
## it faces left.

enum State { MARCHING, TURNING }

const GUARD_WALK_A := preload("res://content/level_5/art/ENEMY-GUARD-WALK-A.png")
const GUARD_WALK_B := preload("res://content/level_5/art/ENEMY-GUARD-WALK-B.png")
const GUARD_TURN := preload("res://content/level_5/art/ENEMY-GUARD-TURN.png")
const GUARD_SQUASH := preload("res://content/level_5/art/ENEMY-GUARD-SQUASH.png")
const TURN_TICKS := 48 ## 0.8 s (GDD)
const CLANK_TICKS := 18 ## how long the sparks show
const CLANK_X := 26.0 ## px in front of its centre: the shield
const CLANK_Y := -70.0 ## px above its feet

## Which part of its beat it is in. Read-only.
var state: State:
	get:
		return _state
	set(_value):
		push_error("ShieldGuard.state is read-only")
var ticks_in_state := 0 ## ticks since its state last changed

var _state := State.MARCHING
var _rudy: Rudy
var _side_before := 1
var _clank_left := 0

@onready var _clank: Sprite2D = $Clank


func _ready() -> void:
	super()
	_rudy = _find_rudy()
	_side_before = _side()


## The cut is refused from its front; anything else is the goblin's defeat.
func defeat(cause: StringName) -> void:
	if dead:
		return
	if cause == &"slash" and _side() > 0:
		if _clank_left <= 0:
			_clank_left = CLANK_TICKS
			_clank.position = Vector2(CLANK_X * facing, CLANK_Y)
			_clank.visible = true
		return
	_clank_left = 0
	_clank.visible = false
	super(cause)


## Back where it started, alive, marching right.
func reset() -> void:
	_state = State.MARCHING
	ticks_in_state = 0
	_clank_left = 0
	_clank.visible = false
	super()
	_side_before = _side()


## +1 while Rudy is on the side it faces, or level with it; -1 behind it.
func _side() -> int:
	return _side_of(global_position.x)


## The same, for the guard standing at x, facing the way it faces now.
func _side_of(x: float) -> int:
	if _rudy == null:
		return 1
	return 1 if (_rudy.global_position.x - x) * facing >= 0.0 else -1


func _patrol(delta: float) -> void:
	ticks_in_state += 1
	if _clank_left > 0:
		_clank_left -= 1
		if _clank_left == 0:
			_clank.visible = false
	var was := _state
	# Where both stood at the end of the last tick: Rudy has not moved yet in
	# this one, since the level is processed before him.
	var x_before := global_position.x
	var side := _side()
	match _state:
		State.MARCHING:
			if _side_before > 0 and side < 0:
				_enter(State.TURNING)
		State.TURNING:
			if ticks_in_state >= TURN_TICKS and _rudy != null:
				facing = 1 if _rudy.global_position.x >= global_position.x else -1
				_enter(State.MARCHING)
	if _state == State.MARCHING and was == State.MARCHING:
		position.x += facing * speed * delta
		if position.x >= _start_x + patrol_distance:
			facing = -1
		elif position.x <= _start_x:
			facing = 1
		_walk_clock += delta
	# The side Rudy was on as both stood at the start of this tick, with the
	# facing it has now. Read after this tick's own step, it would miss a
	# crossing whenever that step carried it past his x (found by SH2).
	_side_before = _side_of(x_before)
	_show_frame()


func _enter(next: State) -> void:
	_state = next
	ticks_in_state = 0


## The frame for its state, facing the way it faces.
func _show_frame() -> void:
	if dead:
		_art.texture = GUARD_SQUASH
	elif _state == State.TURNING:
		_art.texture = GUARD_TURN
	else:
		_art.texture = GUARD_WALK_B if _walk_frame() == 1 else GUARD_WALK_A
	_art.flip_h = facing < 0


func _find_rudy() -> Rudy:
	var node := get_parent()
	while node != null:
		var found := node.get_node_or_null(^"Rudy")
		if found is Rudy:
			return found
		node = node.get_parent()
	return null
