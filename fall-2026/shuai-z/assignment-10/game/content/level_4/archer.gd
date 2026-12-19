class_name Archer
extends Goblin
## A goblin archer (ENEMY-ARCHER; GDD :133 and Level 4, beats 1, 3 and 4;
## CHANGE-BRIEF.md Revision 11, R11.2, decision H1; Revision 13, N1-N3).
## Rooted: it never walks.
## - States IDLE, DRAWING and SHOOTING; defeated is the goblin's `dead`.
##   `state` is read-only (its setter pushes an error), with `ticks_in_state`.
## - Awake while Rudy is within 900 px of it in x. In IDLE and DRAWING it turns
##   to face him. When IDLE has lasted at least 72 ticks, he is in range and
##   his chest is within its aim, it DRAWS for exactly 36 ticks (0.6 s, GDD:
##   its tell); then SHOOTS for 12 ticks, its arrow leaving on SHOOTING's first
##   tick; then IDLE again. So while he stays in range and within its aim an
##   arrow leaves every 120 ticks (2 s, GDD).
## - Its aim (Revision 13): the line from its bow to his chest, ahead of the
##   bow on the side it faces, at most 15 degrees above level and at most 75
##   below it. Outside it no draw starts: it waits in IDLE, still facing him.
## - Its arrow leaves from the bow, 30 px in front of its centre and 72 px
##   above its feet, aimed once, at release, at Rudy's chest (64 px above his
##   feet) as he is on that tick (arrow.gd). If he has left its aim during the
##   draw, the arrow leaves along the nearer edge, 15 degrees up or 75 down,
##   so every draw ends in a shot.
## - Its box is the goblin's, 40 x 118 px (archer.tscn), so the goblin's own
##   _touch() gives the stomp: landing on it from above defeats it with one
##   stomp sound and bounces Rudy; any other touch is a hit. One sword cut
##   defeats it: Rudy's swing defeats every Goblin. Its squashed frame shows
##   for the goblin's SQUASH_TIME, then it is hidden.
## - After Rudy dies the level calls reset(): alive, IDLE, facing left, its
##   arrow gone.
## _patrol() (the goblin's per-tick hook, here its state machine),
## _show_frame() and reset() are replaced, and _ready() extended; goblin.gd
## does not change. Its frames (ENEMY-ARCHER-*, art/placeholders.json) are
## drawn at half scale from their origin, its feet, facing right, and mirrored
## when it faces left.

enum State { IDLE, DRAWING, SHOOTING }

const ARCHER_IDLE := preload("res://content/level_4/art/ENEMY-ARCHER-IDLE.png")
const ARCHER_DRAW := preload("res://content/level_4/art/ENEMY-ARCHER-DRAW.png")
const ARCHER_SHOOT := preload("res://content/level_4/art/ENEMY-ARCHER-SHOOT.png")
const ARCHER_SQUASH := preload("res://content/level_4/art/ENEMY-ARCHER-SQUASH.png")
const WAKE_RANGE := 900.0 ## px in x
const IDLE_TICKS := 72 ## at least this long in IDLE before a draw
const DRAW_TICKS := 36 ## 0.6 s
const SHOOT_TICKS := 12
const BOW_AHEAD := 30.0 ## px in front of its centre, where the arrow leaves
const BOW_HEIGHT := 72.0 ## px above its feet
const CHEST := 64.0 ## px above Rudy's feet, where it aims
const AIM_UP_DEG := 15.0 ## it aims at most this far above level
const AIM_DOWN_DEG := 75.0 ## and at most this far below it

## Which part of its cycle it is in. Read-only.
var state: State:
	get:
		return _state
	set(_value):
		push_error("Archer.state is read-only")
var ticks_in_state := 0 ## ticks since its state last changed

var _state := State.IDLE
var _rudy: Rudy

@onready var _arrow: Arrow = $Arrow


func _ready() -> void:
	super()
	_rudy = _find_rudy()
	facing = -1
	_show_frame()


## Back where it started: alive, IDLE, facing left, its arrow gone.
func reset() -> void:
	super()
	facing = -1
	_state = State.IDLE
	ticks_in_state = 0
	_arrow.burst()
	_show_frame()


## Its state machine, once a tick while it is alive (the goblin calls it).
func _patrol(_delta: float) -> void:
	ticks_in_state += 1
	match _state:
		State.IDLE:
			if _awake():
				_face_rudy()
				if ticks_in_state >= IDLE_TICKS and _in_cone():
					_enter(State.DRAWING)
		State.DRAWING:
			if _awake():
				_face_rudy()
			if ticks_in_state >= DRAW_TICKS:
				_enter(State.SHOOTING)
		State.SHOOTING:
			if ticks_in_state >= SHOOT_TICKS:
				_enter(State.IDLE)
	_show_frame()


func _enter(next: State) -> void:
	_state = next
	ticks_in_state = 0
	if next == State.SHOOTING and _rudy != null:
		var from := _bow()
		var chest := _rudy.global_position + Vector2(0.0, -CHEST)
		if _in_cone():
			_arrow.launch(from, (chest - from).normalized())
		else:
			var a := clampf(_aim_angle(), -deg_to_rad(AIM_UP_DEG), deg_to_rad(AIM_DOWN_DEG))
			_arrow.launch(from, Vector2(cos(a) * facing, sin(a)))


func _bow() -> Vector2:
	return global_position + Vector2(BOW_AHEAD * facing, -BOW_HEIGHT)


## The angle from level, on the side it faces, of the line from its bow to
## Rudy's chest: negative above level, positive below. Behind the bow, straight
## up or straight down.
func _aim_angle() -> float:
	var from := _bow()
	var chest := _rudy.global_position + Vector2(0.0, -CHEST)
	var ahead := (chest.x - from.x) * facing
	var dy := chest.y - from.y
	if ahead <= 0.0:
		return -PI / 2.0 if dy < 0.0 else PI / 2.0
	return atan2(dy, ahead)


func _in_cone() -> bool:
	var a := _aim_angle()
	return a >= -deg_to_rad(AIM_UP_DEG) and a <= deg_to_rad(AIM_DOWN_DEG)


func _awake() -> bool:
	return _rudy != null and absf(_rudy.global_position.x - global_position.x) <= WAKE_RANGE


func _face_rudy() -> void:
	var dx := _rudy.global_position.x - global_position.x
	if dx < 0.0:
		facing = -1
	elif dx > 0.0:
		facing = 1


## The frame for its state, facing the way it faces.
func _show_frame() -> void:
	if dead:
		_art.texture = ARCHER_SQUASH
	else:
		match _state:
			State.DRAWING:
				_art.texture = ARCHER_DRAW
			State.SHOOTING:
				_art.texture = ARCHER_SHOOT
			_:
				_art.texture = ARCHER_IDLE
	_art.flip_h = facing < 0


## Rudy is Main's child, beside the level, as the mushroom finds him.
func _find_rudy() -> Rudy:
	var node := get_parent()
	while node != null:
		var found := node.get_node_or_null(^"Rudy")
		if found is Rudy:
			return found
		node = node.get_parent()
	return null
