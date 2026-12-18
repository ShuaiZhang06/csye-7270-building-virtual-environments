class_name Mushroom
extends Goblin
## A spore mushroom (ENEMY-MUSHROOM; GDD S-04 and Level 3, beats 1, 2 and 4;
## CHANGE-BRIEF.md Revision 9, R9.2). Rooted: it never walks.
## - States IDLE, SWELLING and PUFFING; defeated is the goblin's `dead`. `state`
##   is read-only (its setter pushes an error), with `ticks_in_state`.
## - Awake while Rudy is within 900 px of it in x. In IDLE it turns to face him.
##   When IDLE has lasted at least 108 ticks and he is in range, it SWELLS for
##   exactly 30 ticks (0.5 s, GDD: the cap swells, its tell), its facing fixed;
##   then PUFFS for 12 ticks, its spore leaving on PUFFING's first tick; then
##   IDLE again. So while he stays in range a spore leaves every 150 ticks
##   (2.5 s, GDD).
## - Its box is 72 x 104 px (mushroom.tscn). Landing on it from above defeats
##   it with one stomp sound and bounces Rudy, measured from its own 104 px top
##   (GDD S-04: stomp yes); any other touch is a hit. One sword cut defeats it:
##   Rudy's swing defeats every Goblin (rudy.gd:265-266). Its squashed frame
##   shows for the goblin's SQUASH_TIME, then it is hidden.
## - After Rudy dies the level calls reset(): alive, IDLE, facing left, its
##   spore gone.
## _patrol() (the goblin's per-tick hook, here its state machine), _touch(),
## _show_frame() and reset() are replaced, and _ready() extended; goblin.gd
## does not change. Its frames (ENEMY-MUSHROOM-*, art/placeholders.json) are
## drawn at half scale from their origin, its feet, facing right, and mirrored
## when it faces left.

enum State { IDLE, SWELLING, PUFFING }

const MUSHROOM_IDLE := preload("res://content/giant_wood/art/ENEMY-MUSHROOM-IDLE.png")
const MUSHROOM_SWELL := preload("res://content/giant_wood/art/ENEMY-MUSHROOM-SWELL.png")
const MUSHROOM_PUFF := preload("res://content/giant_wood/art/ENEMY-MUSHROOM-PUFF.png")
const MUSHROOM_SQUASH := preload("res://content/giant_wood/art/ENEMY-MUSHROOM-SQUASH.png")
const TOP := 104.0 ## px: its box's top above its feet, where Rudy stomps it
const WAKE_RANGE := 900.0 ## px in x
const IDLE_TICKS := 108 ## at least this long in IDLE before a swell
const SWELL_TICKS := 30 ## 0.5 s
const PUFF_TICKS := 12
const SPORE_AHEAD := 40.0 ## px in front of its centre, where the spore leaves
const SPORE_HEIGHT := 64.0 ## px above its feet

## Which part of its cycle it is in. Read-only.
var state: State:
	get:
		return _state
	set(_value):
		push_error("Mushroom.state is read-only")
var ticks_in_state := 0 ## ticks since its state last changed

var _state := State.IDLE
var _rudy: Rudy

@onready var _spore: Spore = $Spore


func _ready() -> void:
	super()
	_rudy = _find_rudy()
	facing = -1
	_show_frame()


## Back where it started: alive, IDLE, facing left, its spore gone.
func reset() -> void:
	super()
	facing = -1
	_state = State.IDLE
	ticks_in_state = 0
	_spore.burst()
	_show_frame()


## Its state machine, once a tick while it is alive (the goblin calls it).
func _patrol(_delta: float) -> void:
	ticks_in_state += 1
	match _state:
		State.IDLE:
			if _awake():
				_face_rudy()
				if ticks_in_state >= IDLE_TICKS:
					_enter(State.SWELLING)
		State.SWELLING:
			if ticks_in_state >= SWELL_TICKS:
				_enter(State.PUFFING)
		State.PUFFING:
			if ticks_in_state >= PUFF_TICKS:
				_enter(State.IDLE)
	_show_frame()


func _enter(next: State) -> void:
	_state = next
	ticks_in_state = 0
	if next == State.PUFFING:
		_spore.launch(global_position + Vector2(SPORE_AHEAD * facing, -SPORE_HEIGHT), facing)


func _awake() -> bool:
	return _rudy != null and absf(_rudy.global_position.x - global_position.x) <= WAKE_RANGE


func _face_rudy() -> void:
	var dx := _rudy.global_position.x - global_position.x
	if dx < 0.0:
		facing = -1
	elif dx > 0.0:
		facing = 1


## A stomp from above defeats it; any other touch is a hit.
func _touch(rudy: Rudy, delta: float) -> void:
	if not rudy.can_be_touched():
		return
	var top := global_position.y - TOP
	var soles_before := rudy.global_position.y - rudy.velocity.y * delta
	if rudy.velocity.y > 0.0 and soles_before <= top + STOMP_MARGIN:
		defeat(&"stomp")
		rudy.bounce()
	else:
		rudy.take_hit(global_position)


## The frame for its state, facing the way it faces.
func _show_frame() -> void:
	if dead:
		_art.texture = MUSHROOM_SQUASH
	else:
		match _state:
			State.SWELLING:
				_art.texture = MUSHROOM_SWELL
			State.PUFFING:
				_art.texture = MUSHROOM_PUFF
			_:
				_art.texture = MUSHROOM_IDLE
	_art.flip_h = facing < 0


## Rudy is Main's child, beside the level, as the scorpion finds him.
func _find_rudy() -> Rudy:
	var node := get_parent()
	while node != null:
		var found := node.get_node_or_null(^"Rudy")
		if found is Rudy:
			return found
		node = node.get_parent()
	return null
