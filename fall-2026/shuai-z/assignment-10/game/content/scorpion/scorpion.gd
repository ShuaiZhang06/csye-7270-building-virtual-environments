class_name Scorpion
extends Area2D
## The sand scorpion (GDD S-04): a finite state machine for a character the
## player does not control (CHANGE-BRIEF.md section 4; Assignment 9).
##
##   BURIED -> EMERGING -> CHASING -> BURROWING -> BURIED
##                            |
##                            +-> DEFEATED (stomped, or cut by the sword)
##
## Once every physics tick it senses, decides and acts:
## - _sense() reads how far Rudy is, whether he is in play, and whether he is
##   touching its box, and how (from above or not). It changes nothing.
## - _decide() is the only place the state changes, through _enter().
## - _act() does what the state it is in now does: chase, hurt, squash.
## Whatever the sensor reports, only the state decides whether it matters: a
## touch hurts Rudy only in CHASING, and only a CHASING scorpion can be
## defeated. Buried, emerging and burrowing, it is harmless and untouchable.
## (Its `monitorable` is not part of that: an area query finds this area
## whether or not it is monitorable, evidence/step-0-probe/README.md, fact 3.)
##
## Timers count physics ticks, not seconds, so a test can name the exact tick.
## The scorpion is in the level, ahead of Rudy among Main's children, so each
## tick it reads where Rudy was at the end of the previous tick, as the goblin
## does. It never writes to Rudy: it reads his position, velocity and mode, and
## calls take_hit() and bounce(), his public API.
##
## A chase ends when Rudy has stayed farther than LOSE_RADIUS for its give-up
## time: it burrows where it is, and from there it can wake again. The give-up
## time is drawn on each entry to CHASING from the scorpion's own
## RandomNumberGenerator, seeded from rng_seed in _ready() and reset(), so it
## repeats from run to run and differs between scorpions (R6-R8, R10).
##
## Each scorpion has a territory, TERRITORY px either side of where it starts.
## It chases only inside it, so scorpions that start apart do not end up on top
## of one another (R15, CHANGE-BRIEF.md Revision 3).
##
## Two shapes on its area. Shape, its 36 px body, is what touches Rudy and
## what he stomps: _feel_for_rudy() queries that shape alone. CutShape, 66 px
## tall like the drawn scorpion with its tail, is what Rudy's sword finds: his
## sword box starts 41 px above his feet, so it passes over a 36 px body on
## the same ground (step 5). The area has no other use for CutShape.
##
## Art: greybox shapes, facing right, mirrored when it faces left. The origin
## is at its feet, on the ground line.

enum State { BURIED, EMERGING, CHASING, BURROWING, DEFEATED }
enum Touch { NONE, SIDE, STOMP } ## what the sensor felt of Rudy this tick

const SENSE_RADIUS := 250.0 ## px: Rudy in play this close wakes it (R2; GDD S-04)
const EMERGE_TICKS := 24 ## 0.4 s at 60 ticks/s, the tell (R3)
const BURROW_TICKS := 24 ## 0.4 s back into the sand (R8)
const SQUASH_TICKS := 24 ## 0.4 s squashed before it disappears (R9), like goblin.gd SQUASH_TIME
const SPEED := 260.0 ## px/s along x while chasing (R4); Rudy runs at 560
const TERRITORY := 300.0 ## px either side of where it starts: it never chases beyond (R15)
const LOSE_RADIUS := 450.0 ## px: a chase goes on while Rudy is no farther than this (R6, R7)
const GIVE_UP_BASE := 1.0 ## s beyond LOSE_RADIUS before it gives up, before the random part (R7)
const GIVE_UP_SPREAD := 0.5 ## s: the most the random part adds, drawn on each entry to CHASING (R7)
const FACE_DEADZONE := 2.0 ## px: with Rudy closer than this in x, it keeps its facing
const HALF_WIDTH := 36.0 ## px: half its box's width, so its front is this far ahead of its origin
const HEIGHT := 36.0 ## px: its box's height; a stomp lands on its top
## px: Rudy's soles must have been at most this far below its top before his
## last move. The goblin allows 14 px (goblin.gd), a small part of its 118 px.
## On this 36 px scorpion, 14 px let the hop of a knockback count as a stomp:
## the hop lifts his soles to 12.6 px below its top, never above it, and the
## scorpion, following him, was under him as he came down (step 4a, R14.6).
const STOMP_MARGIN := 4.0
const PROBE_REACH := 10.0 ## px above and below its feet that the ground ray spans
const WORLD_LAYER := 1
const PLAYER_LAYER := 2

## The state it starts in, and returns to after a death. Set only in a scene
## file: every scorpion in the game starts BURIED, and the teaching scenes and
## the cost arena start some in CHASING.
@export var start_state := State.BURIED

## Seeds its own RandomNumberGenerator in _ready() and in reset(). Set in the
## scene: each scorpion in the stretch has its own (its start x).
@export var rng_seed := 0

## Read-only: tests and the debug view read it; only _enter() changes it.
var state: State:
	get:
		return _state
	set(_value):
		push_error("Scorpion.state is read-only; only _enter() changes it")

var facing := 1 ## 1 faces right, -1 faces left; written only by this script

## Read-only, for the debug view: where it started (its territory's centre),
## whether Rudy was in play on its last tick, and its ticks in its state.
var start_x: float:
	get:
		return _start_x
var rudy_in_play: bool:
	get:
		return _rudy_in_play
var ticks_in_state: int:
	get:
		return _ticks_in_state

# What the last tick sensed and probed, kept for the debug view (step 6).
var sensed_distance := INF ## px from its feet to Rudy's
var sensed_rudy_at := Vector2.ZERO ## Rudy's feet, global, as the last tick sensed them
var probe_from := Vector2.ZERO
var probe_to := Vector2.ZERO
var probe_hit := false ## whether the ground ray found ground ahead
var probe_fresh := false ## whether the last tick cast the ray (a chase step was due)
## This chase's give-up time, in ticks, and how many ticks in a row Rudy has
## been beyond LOSE_RADIUS in it. Written only by _enter() and _decide(); the
## debug view shows them, and tests work the give-up tick out from the seed.
var give_up_ticks := 0
var out_ticks := 0

var _state := State.BURIED
var _ticks_in_state := 0 ## physics ticks since it entered its state; 0 on the tick it entered
var _start_x := 0.0
var _rudy: Rudy
var _rudy_in_play := false
var _touch := Touch.NONE
var _cut := false ## the sword hit it since its last tick
var _rng := RandomNumberGenerator.new() ## its own; never randomize()d
var _touch_query := PhysicsShapeQueryParameters2D.new()
var _ground_query := PhysicsRayQueryParameters2D.new()

@onready var _box: CollisionShape2D = $Shape
@onready var _ripple: Line2D = $Ripple
@onready var _look: Node2D = $Look
@onready var _body: Node2D = $Look/Body
@onready var _squash: Node2D = $Look/Squash


func _ready() -> void:
	_start_x = position.x
	_rudy = _find_rudy()
	_touch_query.shape = _box.shape
	_touch_query.collision_mask = PLAYER_LAYER
	_touch_query.collide_with_areas = false
	_ground_query.collision_mask = WORLD_LAYER
	_rng.seed = rng_seed
	_enter(start_state)


func _physics_process(delta: float) -> void:
	if _rudy == null:
		return
	_ticks_in_state += 1
	_sense(delta)
	_decide()
	_cut = false
	_act(delta)


## The sword's hit (Rudy calls it from his swing). It counts only if the
## scorpion is still CHASING at its next decision.
func defeat(cause: StringName) -> void:
	if cause == &"slash":
		_cut = true


## After Rudy dies, Main calls this on every enemy: back where it started, in
## its start state, visible again, its RNG reseeded so its draws repeat (R10).
func reset() -> void:
	position.x = _start_x
	_rng.seed = rng_seed
	facing = 1
	_look.scale.x = facing
	_cut = false
	_touch = Touch.NONE
	visible = true
	_enter(start_state)


# --- Sense ---

func _sense(delta: float) -> void:
	sensed_distance = global_position.distance_to(_rudy.global_position)
	sensed_rudy_at = _rudy.global_position
	_rudy_in_play = _rudy.can_be_touched()
	_touch = _feel_for_rudy(delta) if _rudy_in_play else Touch.NONE


## Whether Rudy's body overlaps its box, and whether he came down on it from
## above: falling, with his soles at most STOMP_MARGIN below its top before
## his last move (as goblin.gd _touch(), with a smaller margin).
func _feel_for_rudy(delta: float) -> Touch:
	_touch_query.transform = _box.global_transform
	for contact in get_world_2d().direct_space_state.intersect_shape(_touch_query, 4):
		if contact.collider == _rudy:
			var top := global_position.y - HEIGHT
			var soles_before := _rudy.global_position.y - _rudy.velocity.y * delta
			if _rudy.velocity.y > 0.0 and soles_before <= top + STOMP_MARGIN:
				return Touch.STOMP
			return Touch.SIDE
	return Touch.NONE


# --- Decide ---

## Every change of state is here, and only here. It reads what _sense() found
## and how long it has been in its state; it moves nothing. In CHASING it also
## keeps the give-up timer: one more tick while Rudy is beyond LOSE_RADIUS,
## back to zero as soon as he is within it (R7).
func _decide() -> void:
	match _state:
		State.BURIED:
			if _rudy_in_play and sensed_distance <= SENSE_RADIUS:
				_enter(State.EMERGING)
		State.EMERGING:
			if _ticks_in_state >= EMERGE_TICKS:
				_enter(State.CHASING)
		State.CHASING:
			out_ticks = out_ticks + 1 if sensed_distance > LOSE_RADIUS else 0
			if _touch == Touch.STOMP or _cut:
				_enter(State.DEFEATED)
			elif out_ticks >= give_up_ticks:
				_enter(State.BURROWING)
		State.BURROWING:
			if _ticks_in_state >= BURROW_TICKS:
				_enter(State.BURIED)
		State.DEFEATED:
			pass # it stays defeated until reset()


## Sets up the state it enters: its timer, what shows, and anything that
## happens once on the way in.
func _enter(next: State) -> void:
	_state = next
	_ticks_in_state = 0
	match next:
		State.BURIED:
			_show(true, false, false)
		State.EMERGING:
			_face_rudy()
			_body.scale.y = 0.0
			_show(true, true, false)
		State.CHASING:
			_body.scale.y = 1.0
			_show(false, true, false)
			give_up_ticks = ceili((GIVE_UP_BASE + _rng.randf_range(0.0, GIVE_UP_SPREAD)) * Engine.physics_ticks_per_second)
			out_ticks = 0
		State.BURROWING:
			_show(true, true, false)
		State.DEFEATED:
			_show(false, false, true)
			if _touch == Touch.STOMP:
				Sfx.play(&"stomp")
				_rudy.bounce()


# --- Act ---

## What the state it is in now does, this tick.
func _act(delta: float) -> void:
	match _state:
		State.EMERGING:
			_body.scale.y = float(_ticks_in_state + 1) / EMERGE_TICKS
		State.CHASING:
			_chase(delta)
			if _touch == Touch.SIDE:
				_rudy.take_hit(global_position)
		State.BURROWING:
			_body.scale.y = 1.0 - float(_ticks_in_state + 1) / BURROW_TICKS
		State.DEFEATED:
			if _ticks_in_state >= SQUASH_TICKS:
				visible = false


## Toward Rudy along x at SPEED, never past him, never out of its territory
## and never off the ground. The step is cut short at the territory's edge
## (R15), and it is taken only if the ground ray finds ground under its front
## after the step (R5). Either way, where it cannot go it waits, facing Rudy.
func _chase(delta: float) -> void:
	probe_fresh = false
	_face_rudy()
	var dx := _rudy.global_position.x - global_position.x
	var to_x := position.x + signf(dx) * minf(SPEED * delta, absf(dx))
	to_x = clampf(to_x, _start_x - TERRITORY, _start_x + TERRITORY)
	var step := to_x - position.x
	if step == 0.0:
		return
	if _ground_ahead(global_position.x + step + signf(step) * HALF_WIDTH):
		position.x = to_x


## Casts a short ray down through the ground line at x: true if it hits the
## world. The ray starts above the ground, since a ray that starts inside a
## body does not hit it.
func _ground_ahead(x: float) -> bool:
	probe_from = Vector2(x, global_position.y - PROBE_REACH)
	probe_to = Vector2(x, global_position.y + PROBE_REACH)
	_ground_query.from = probe_from
	_ground_query.to = probe_to
	probe_hit = not get_world_2d().direct_space_state.intersect_ray(_ground_query).is_empty()
	probe_fresh = true
	return probe_hit


func _face_rudy() -> void:
	if _rudy == null:
		return
	var dx := _rudy.global_position.x - global_position.x
	if absf(dx) >= FACE_DEADZONE:
		facing = 1 if dx > 0.0 else -1
	_look.scale.x = facing


func _show(ripple: bool, body: bool, squash: bool) -> void:
	_ripple.visible = ripple
	_body.visible = body
	_squash.visible = squash


## The nearest ancestor's child named Rudy: Main's in the game.
func _find_rudy() -> Rudy:
	var node := get_parent()
	while node != null:
		var found := node.get_node_or_null(^"Rudy")
		if found is Rudy:
			return found
		node = node.get_parent()
	return null
