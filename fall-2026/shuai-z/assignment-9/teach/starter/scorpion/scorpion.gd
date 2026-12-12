class_name Scorpion
extends Area2D
## The sand scorpion: a finite state machine for a character the player does
## not control. This is the teaching copy of the scorpion in walker-rudy
## (game/content/scorpion/scorpion.gd), cut down to the four states and the
## rules that the three exercises use. The game's scorpion can also hurt
## Rudy, be stomped or cut, and keep to a territory; this one cannot.
##
## This is the starter. The parts marked TODO (E1), TODO (E2) and TODO (E3)
## are yours to write; teach/TUTORIAL.md has the exercises. Until you write
## them, the stubs run: the scorpion never wakes, never gives up a chase, and
## believes there is ground everywhere.
##
##   BURIED -> EMERGING -> CHASING -> BURROWING -> BURIED
##
## Once every physics tick it senses, decides and acts:
## - _sense() reads how far Rudy is and whether he is in play. It changes nothing.
## - _decide() is the only place the state changes, through _enter().
## - _act() does what the state it is in now does: grow, chase, shrink.
##
## Timers count physics ticks, not seconds, so a check can name the exact
## tick. In every scene of this project Rudy comes before the scorpion, so on
## each tick the scorpion senses where Rudy is after his own move that tick.
## It never writes to Rudy: it reads his position and is_in_play().
##
## Art: greybox shapes, facing right, mirrored when it faces left. The origin
## is at its feet, on the ground line.

enum State { BURIED, EMERGING, CHASING, BURROWING }

const SENSE_RADIUS := 250.0 ## px: Rudy in play this close wakes it (E1)
const EMERGE_TICKS := 24 ## 0.4 s at 60 ticks/s (E1)
const LOSE_RADIUS := 450.0 ## px: a chase goes on while Rudy is no farther than this (E2)
const GIVE_UP_BASE := 1.0 ## s beyond LOSE_RADIUS before it gives up, before the random part (E2)
const GIVE_UP_SPREAD := 0.5 ## s: the most the random part adds, drawn on each entry to CHASING (E2)
const BURROW_TICKS := 24 ## 0.4 s back into the sand
const SPEED := 260.0 ## px/s along x while chasing; Rudy runs at 560
const HALF_WIDTH := 36.0 ## px: half its box's width, so its front is this far ahead of its origin (E3)
const PROBE_REACH := 10.0 ## px above and below its feet that the ground ray spans (E3)
const WORLD_LAYER := 1 ## the physics layer the ground is on
const FACE_DEADZONE := 2.0 ## px: with Rudy closer than this in x, it keeps its facing

## The state it starts in. Set only in a scene file: e1_wake.tscn starts it
## BURIED, the E2 and E3 scenes start it CHASING.
@export var start_state := State.BURIED

## Seeds its own RandomNumberGenerator in _ready(), so its give-up times repeat
## from run to run. Set in the scene.
@export var rng_seed := 0

## Read-only: the checks and the debug view read it; only _enter() changes it.
var state: State:
	get:
		return _state
	set(_value):
		push_error("Scorpion.state is read-only; only _enter() changes it")

var facing := 1 ## 1 faces right, -1 faces left

## Read-only, for the debug view: whether Rudy was in play on its last tick,
## and how many ticks it has been in its state.
var rudy_in_play: bool:
	get:
		return _rudy_in_play
var ticks_in_state: int:
	get:
		return _ticks_in_state

# What the last tick sensed and probed, kept for the debug view.
var sensed_distance := INF ## px from its feet to Rudy's
var sensed_rudy_at := Vector2.ZERO ## Rudy's feet, global, as the last tick sensed them
var probe_from := Vector2.ZERO
var probe_to := Vector2.ZERO
var probe_hit := false ## whether the ground ray found ground
var probe_fresh := false ## whether the last tick cast the ray
## This chase's give-up time, in ticks, drawn in _enter(); and out_ticks, for
## the count your E2 code keeps of Rudy's time beyond LOSE_RADIUS. The debug
## view shows both.
var give_up_ticks := 0
var out_ticks := 0

var _state := State.BURIED
var _ticks_in_state := 0 ## physics ticks since it entered its state; 0 on the tick it entered
var _rudy: StandIn
var _rudy_in_play := false
var _rng := RandomNumberGenerator.new() ## its own; never randomize()d

@onready var _ripple: Line2D = $Ripple
@onready var _look: Node2D = $Look
@onready var _body: Node2D = $Look/Body


func _ready() -> void:
	_rudy = _find_rudy()
	_rng.seed = rng_seed
	_enter(start_state)


func _physics_process(delta: float) -> void:
	if _rudy == null:
		return
	_ticks_in_state += 1
	_sense()
	_decide()
	_act(delta)


# --- Sense ---

func _sense() -> void:
	sensed_distance = global_position.distance_to(_rudy.global_position)
	sensed_rudy_at = _rudy.global_position
	_rudy_in_play = _rudy.is_in_play()


# --- Decide ---

## Every change of state is here, and only here. It reads what _sense() found
## and how long it has been in its state; it moves nothing.
func _decide() -> void:
	match _state:
		State.BURIED:
			pass # TODO (E1): wake up, into EMERGING. See teach/TUTORIAL.md, E1.
		State.EMERGING:
			pass # TODO (E1): after the emerge time, into CHASING.
		State.CHASING:
			pass # TODO (E2): give up the chase, into BURROWING. See teach/TUTORIAL.md, E2.
		State.BURROWING:
			if _ticks_in_state >= BURROW_TICKS:
				_enter(State.BURIED)


## Sets up the state it enters: its timer, what shows, and anything that
## happens once on the way in.
func _enter(next: State) -> void:
	_state = next
	_ticks_in_state = 0
	match next:
		State.BURIED:
			_show(true, false)
		State.EMERGING:
			_face_rudy()
			_body.scale.y = 0.0
			_show(true, true)
		State.CHASING:
			_body.scale.y = 1.0
			_show(false, true)
			give_up_ticks = ceili((GIVE_UP_BASE + _rng.randf_range(0.0, GIVE_UP_SPREAD)) * Engine.physics_ticks_per_second)
			out_ticks = 0
		State.BURROWING:
			_show(true, true)


# --- Act ---

## What the state it is in now does, this tick.
func _act(delta: float) -> void:
	match _state:
		State.EMERGING:
			_body.scale.y = float(_ticks_in_state + 1) / EMERGE_TICKS
		State.CHASING:
			_chase(delta)
		State.BURROWING:
			_body.scale.y = 1.0 - float(_ticks_in_state + 1) / BURROW_TICKS


## Toward Rudy along x at SPEED, never past him.
func _chase(delta: float) -> void:
	probe_fresh = false
	_face_rudy()
	var dx := _rudy.global_position.x - global_position.x
	var step := signf(dx) * minf(SPEED * delta, absf(dx))
	if step == 0.0:
		return
	# TODO (E3): stop before a gap. See teach/TUTORIAL.md, E3.
	position.x += step


## Whether there is ground at x on the ground line. A placeholder: it always
## says there is. The debug view draws probe_from to probe_to, green if
## probe_hit and red if not, on the ticks this runs.
func _ground_ahead(x: float) -> bool:
	probe_from = Vector2(x, global_position.y - PROBE_REACH)
	probe_to = Vector2(x, global_position.y + PROBE_REACH)
	# TODO (E3): cast a ray from probe_from to probe_to that hits only the
	# world (WORLD_LAYER), and set probe_hit to whether it hit anything.
	probe_hit = true
	probe_fresh = true
	return probe_hit


func _face_rudy() -> void:
	var dx := _rudy.global_position.x - global_position.x
	if absf(dx) >= FACE_DEADZONE:
		facing = 1 if dx > 0.0 else -1
	_look.scale.x = facing


func _show(ripple: bool, body: bool) -> void:
	_ripple.visible = ripple
	_body.visible = body


## The nearest ancestor's child named Rudy: the scene root's, in every scene
## of this project.
func _find_rudy() -> StandIn:
	var node := get_parent()
	while node != null:
		var found := node.get_node_or_null(^"Rudy")
		if found is StandIn:
			return found
		node = node.get_parent()
	return null
