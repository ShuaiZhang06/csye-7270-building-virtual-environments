class_name Voss
extends Goblin
## Aldric Voss, the boss of Level 6 (GDD S-05, :137, :143-147; CHANGE-BRIEF.md
## Revision 19, R19.2, "The things"). His script extends Goblin, which does
## not change: Rudy's _swing() calls defeat(&"slash") on every Goblin in its
## live box on every live tick, and Goblin._physics_process() calls _patrol()
## every tick while he is not dead and _touch() for each contact. He replaces
## _patrol() (his state machine), _touch(), defeat(), reset() and
## _show_frame(). His box is 72 x 180 px, his feet at the node's origin.
## - Asleep at home, HOVER, health 24, phase 1, not awake: his touch and a cut
##   do nothing. On the first tick Rudy's x is 5920 or more he wakes, and the
##   crystal gate closes behind Rudy.
## - A cycle: he flies at 12 px a tick to the side point farther from Rudy
##   (7120 if Rudy is left of x 6560, else 6000), rests 24 ticks (60 after a
##   fall that carries on), then runs his phase's list, and after its LAND
##   starts a new cycle. Phase 1: VOLLEY x3, LAND. Phase 2: SHARDS, VOLLEY,
##   SPIKES, VOLLEY, LAND. Phase 3: BEAM, LAND.
## - Each attack is TELEGRAPH (his glow, the CAST frame), then its own state,
##   then HOVER where he is, so that one attack's tell starts 150 ticks after
##   the last one's (2.5 s); the beam's slot ends when the bar has crossed.
## - LAND: he flies to (6560, 960) and kneels, 120 ticks in phase 1, 90 in
##   phases 2 and 3.
## - A cut, in LAND: the first overlapping tick of each swing takes 2, and
##   nothing more of that swing counts (he waits until Rudy is no longer
##   slashing). At 16 or 8 he is HURT for 30 ticks and no cut counts; then
##   phase 2, or phase 3 and both outer floors crumble, and a new cycle. At 0
##   he is DEFEATED: everything amber in the air bursts; 90 ticks later he is
##   `dead` and hidden.
## - Awake, and not in LAND, HURT or DEFEATED, a cut is refused: his Ward
##   flashes for 18 ticks.
## - His touch is take_hit() while awake and not in LAND, HURT or DEFEATED;
##   otherwise nothing. Landing on him is never a stomp.
## - reset() (Main, after a death): everything amber bursts, the spikes sink,
##   the ward hides. If he is awake and the waystone is lit, he keeps his
##   health and phase, is put at home and starts a new cycle with a 60-tick
##   rest; if he was dead or DEFEATED, he stays dead and hidden. Otherwise:
##   health 24, phase 1, asleep at home, the gate open, both floors mended.
## `state`, `health`, `phase` and `awake` are read-only (their setters push an
## error); `ticks_in_state`, `move`, `landing`, `spots` and `beam_y` are read
## by tests and the bar, and written only here. Counts are physics ticks, so a
## run at fixed fps repeats them exactly, and nothing moves while paused.
## The level is Main's child 0 and ticks before Rudy, so Voss reads Rudy's
## position from the tick before.

enum State { HOVER, TELEGRAPH, VOLLEY, SHARDS, SPIKES, BEAM, LAND, HURT, DEFEATED }
enum Move { VOLLEY, SHARDS, SPIKES, BEAM, LAND }

const ART_HOVER := preload("res://content/level_6/art/ENEMY-VOSS-HOVER.png")
const ART_CAST := preload("res://content/level_6/art/ENEMY-VOSS-CAST.png")
const ART_LAND := preload("res://content/level_6/art/ENEMY-VOSS-LAND.png")
const ART_HURT := preload("res://content/level_6/art/ENEMY-VOSS-HURT.png")
const ART_DEFEAT := preload("res://content/level_6/art/ENEMY-VOSS-DEFEAT.png")
const MAX_HEALTH := 24
const CUT_DAMAGE := 2
const FLY_SPEED := 12.0 ## px a tick
const GLIDE_SPEED := 16.0 ## px a tick, down toward the beam's height during its tell
const TELL := {Move.VOLLEY: 36, Move.SHARDS: 48, Move.SPIKES: 48, Move.BEAM: 36}
const VOLLEY_TICKS := 12
const SHARDS_TICKS := 30
const SPIKES_TICKS := 72
const AFTER := {Move.VOLLEY: 102, Move.SHARDS: 72, Move.SPIKES: 30} ## HOVER after each, so each slot is 150 ticks
const FIRST_REST := 24
const BACK_REST := 60 ## after a fall with the fight carrying on
const LAND_TICKS := [120, 90, 90]
const HURT_TICKS := 30
const DEFEAT_TICKS := 90
const DEFEAT_FADE := 30 ## the last ticks of DEFEATED, over which his art fades
const WARD_TICKS := 18
const SCHEDULE := [
	[Move.VOLLEY, Move.VOLLEY, Move.VOLLEY, Move.LAND],
	[Move.SHARDS, Move.VOLLEY, Move.SPIKES, Move.VOLLEY, Move.LAND],
	[Move.BEAM, Move.LAND],
]
const FAN_DEG := 14.0
const HAND := Vector2(0, -110) ## where his bolts leave, from his feet
const CHEST := 64.0 ## the bolts aim this far above Rudy's feet
const SHARD_SPREAD := 220.0
const SHARD_INSIDE := 40.0 ## a shard's spot stays this far inside the arena
const BEAM_HEAD := 100.0 ## the beam's height: this far above Rudy's feet
const BEAM_FROM := 90.0 ## he glides until his feet are this far below the beam
const WAKE_PAST := 320.0 ## he wakes when Rudy is this far past the arena's left edge
const PHASE_AT := [16, 8] ## health at which phases 2 and 3 begin
const ASLEEP := Color(0.72, 0.7, 0.76) ## his art while asleep
const BOB := 6.0 ## px his art floats up and down
const BOB_PERIOD := 2.0 ## s

@export var arena_left := 5600.0
@export var arena_right := 7520.0
@export var hover_y := 320.0
@export var side_left_x := 6000.0
@export var side_right_x := 7120.0
@export var land_at := Vector2(6560, 960)
@export var waystone: NodePath
@export var gate: NodePath
@export var spikes: NodePath
@export var floors: Array[NodePath] = []

## Which state he is in. Read-only.
var state: State:
	get:
		return _state
	set(_value):
		push_error("Voss.state is read-only")
## His health, 24 to 0. Read-only.
var health: int:
	get:
		return _health
	set(_value):
		push_error("Voss.health is read-only")
## 1, 2 or 3. Read-only.
var phase: int:
	get:
		return _phase
	set(_value):
		push_error("Voss.phase is read-only")
## True from his wake until a full reset. Read-only.
var awake: bool:
	get:
		return _awake
	set(_value):
		push_error("Voss.awake is read-only")
var ticks_in_state := 0 ## ticks since his state last changed
## The attack he is on (or LAND while he flies down to kneel).
var move: Move:
	get:
		return _move
## True while he flies down to kneel.
var landing: bool:
	get:
		return _landing
## The shards' x, fixed on their tell's first tick.
var spots: Array:
	get:
		return _spots.duplicate()
## The beam's height, fixed on its tell's first tick.
var beam_y: float:
	get:
		return _beam_y

var _state := State.HOVER
var _health := MAX_HEALTH
var _phase := 1
var _awake := false
var _step := 0
var _move := Move.VOLLEY
var _target := Vector2.ZERO
var _rest := 0
var _landing := false
var _home := Vector2.ZERO
var _rudy: Rudy
var _beam_y := 0.0
var _spots: Array = []
var _ward_left := 0
var _cut_swing := false
var _clock := 0.0

@onready var _bolts: Array = [$BoltA, $BoltB, $BoltC]
@onready var _shards: Array = [$ShardA, $ShardB, $ShardC]
@onready var _beam: AmberBeam = $Beam
@onready var _ward: Sprite2D = $Ward


func _ready() -> void:
	super()
	_rudy = _find_rudy()
	_home = position
	_target = position
	_ward.visible = false
	_show_frame()


func _process(delta: float) -> void:
	_clock += delta
	var floating := _state != State.LAND and _state != State.DEFEATED
	var y := sin(_clock * TAU / BOB_PERIOD) * BOB if floating else 0.0
	_art.position.y = y
	_ward.position.y = y


## Rudy's swing calls this on every live tick (Goblin's API). Only a cut in
## LAND counts, once per swing; awake at any other time but HURT and
## DEFEATED, his ward flashes.
func defeat(cause: StringName) -> void:
	if dead or cause != &"slash" or not _awake:
		return
	if _state == State.LAND:
		if _cut_swing:
			return
		_cut_swing = true
		_health = maxi(_health - CUT_DAMAGE, 0)
		if _health == 0:
			_clear_hazards()
			_enter(State.DEFEATED)
		elif _health in PHASE_AT:
			_enter(State.HURT)
		_show_frame()
	elif _state != State.HURT and _state != State.DEFEATED:
		if _ward_left <= 0:
			_ward_left = WARD_TICKS
			_ward.visible = true


func reset() -> void:
	_clear_hazards()
	_ward_left = 0
	_ward.visible = false
	_cut_swing = false
	var carry := _awake and _waystone_lit()
	if carry and (dead or _state == State.DEFEATED):
		dead = true
		visible = false
		set_deferred("monitorable", false)
		return
	dead = false
	visible = true
	set_deferred("monitorable", true)
	position = _home
	_landing = false
	if carry:
		_new_cycle(BACK_REST)
	else:
		_health = MAX_HEALTH
		_phase = 1
		_awake = false
		_step = 0
		_target = _home
		_enter(State.HOVER)
		var g := get_node_or_null(gate)
		if g != null:
			g.open()
		for path in floors:
			var f := get_node_or_null(path)
			if f != null:
				f.mend()
	_show_frame()


func _patrol(_delta: float) -> void:
	ticks_in_state += 1
	if _cut_swing and _rudy != null and not _rudy.is_slashing():
		_cut_swing = false
	if _ward_left > 0:
		_ward_left -= 1
		if _ward_left == 0:
			_ward.visible = false
	if not _awake:
		if _rudy != null and _rudy.global_position.x >= arena_left + WAKE_PAST:
			_wake()
		_show_frame()
		return
	match _state:
		State.HOVER:
			_fly()
		State.TELEGRAPH:
			if _move == Move.BEAM:
				position.y = move_toward(position.y, _beam_y + BEAM_FROM, GLIDE_SPEED)
			if ticks_in_state >= TELL[_move]:
				_attack()
		State.VOLLEY:
			if ticks_in_state >= VOLLEY_TICKS:
				_hover_here(AFTER[Move.VOLLEY])
		State.SHARDS:
			if ticks_in_state >= SHARDS_TICKS:
				_hover_here(AFTER[Move.SHARDS])
		State.SPIKES:
			if ticks_in_state >= SPIKES_TICKS:
				_hover_here(AFTER[Move.SPIKES])
		State.BEAM:
			if not _beam.visible:
				_next()
		State.LAND:
			if ticks_in_state >= LAND_TICKS[_phase - 1]:
				_new_cycle(FIRST_REST)
		State.HURT:
			if ticks_in_state >= HURT_TICKS:
				if _phase == 1 and _health <= PHASE_AT[0]:
					_phase = 2
				elif _phase == 2 and _health <= PHASE_AT[1]:
					_phase = 3
					for path in floors:
						var f := get_node_or_null(path)
						if f != null:
							f.crumble()
				_new_cycle(FIRST_REST)
		State.DEFEATED:
			if ticks_in_state >= DEFEAT_TICKS:
				dead = true
				visible = false
				set_deferred("monitorable", false)
	if _rudy != null and _state != State.HURT and _state != State.DEFEATED:
		var dx := _rudy.global_position.x - global_position.x
		if absf(dx) > 1.0:
			facing = 1 if dx > 0.0 else -1
	_show_frame()


func _touch(rudy: Rudy, _delta: float) -> void:
	if not _awake or _state == State.LAND or _state == State.HURT or _state == State.DEFEATED:
		return
	if not rudy.can_be_touched():
		return
	rudy.take_hit(global_position)


func _wake() -> void:
	_awake = true
	var g := get_node_or_null(gate)
	if g != null:
		g.close()
	_new_cycle(FIRST_REST)


func _new_cycle(rest: int) -> void:
	_step = 0
	_landing = false
	var mid := (arena_left + arena_right) / 2.0
	var x := side_right_x if _rudy == null or _rudy.global_position.x < mid else side_left_x
	_target = Vector2(x, hover_y)
	_rest = rest
	_enter(State.HOVER)


## HOVER: fly to the target; there, land if he is landing, else rest, then
## the next item of his list on the tick the rest runs out.
func _fly() -> void:
	position = position.move_toward(_target, FLY_SPEED)
	if position.distance_to(_target) > 0.01:
		return
	if _landing:
		_landing = false
		_enter(State.LAND)
		return
	if _rest > 0:
		_rest -= 1
	if _rest == 0:
		_next()


func _next() -> void:
	var list: Array = SCHEDULE[_phase - 1]
	_move = list[_step]
	_step = (_step + 1) % list.size()
	if _move == Move.LAND:
		_landing = true
		_target = land_at
		_enter(State.HOVER)
		return
	_enter(State.TELEGRAPH)
	match _move:
		Move.SHARDS:
			_spots.clear()
			var x := _rudy.global_position.x
			for dx in [-SHARD_SPREAD, 0.0, SHARD_SPREAD]:
				_spots.append(clampf(x + dx, arena_left + SHARD_INSIDE, arena_right - SHARD_INSIDE))
			for i in 3:
				_shards[i].mark(_spots[i])
		Move.SPIKES:
			get_node(spikes).glow()
		Move.BEAM:
			_beam_y = _rudy.global_position.y - BEAM_HEAD
			_beam.aim(_beam_y, arena_left, arena_right)


func _attack() -> void:
	match _move:
		Move.VOLLEY:
			_enter(State.VOLLEY)
			var from := global_position + HAND
			var chest := _rudy.global_position - Vector2(0, CHEST)
			var dir := (chest - from).normalized()
			_bolts[0].launch(from, dir)
			_bolts[1].launch(from, dir.rotated(deg_to_rad(FAN_DEG)))
			_bolts[2].launch(from, dir.rotated(-deg_to_rad(FAN_DEG)))
		Move.SHARDS:
			_enter(State.SHARDS)
			for s in _shards:
				s.drop()
		Move.SPIKES:
			_enter(State.SPIKES)
			get_node(spikes).rise()
		Move.BEAM:
			_enter(State.BEAM)
			var dir := 1.0 if global_position.x < (arena_left + arena_right) / 2.0 else -1.0
			_beam.launch(Vector2(global_position.x, _beam_y), dir)


func _hover_here(rest: int) -> void:
	_target = position
	_rest = rest
	_enter(State.HOVER)


func _enter(next: State) -> void:
	_state = next
	ticks_in_state = 0


func _clear_hazards() -> void:
	for b in _bolts:
		b.burst()
	for s in _shards:
		s.burst()
	_beam.burst()
	var sp := get_node_or_null(spikes)
	if sp != null:
		sp.reset()


func _waystone_lit() -> bool:
	var w := get_node_or_null(waystone)
	return w != null and w.lit


## The frame for his state, facing Rudy: dim while asleep, CAST through each
## tell, kneeling in LAND, thrown back in HURT, slumped and fading out in
## DEFEATED.
func _show_frame() -> void:
	match _state:
		State.TELEGRAPH:
			_art.texture = ART_CAST
		State.LAND:
			_art.texture = ART_LAND
		State.HURT:
			_art.texture = ART_HURT
		State.DEFEATED:
			_art.texture = ART_DEFEAT
		_:
			_art.texture = ART_HOVER
	_art.flip_h = facing < 0
	var tint := Color.WHITE if _awake else ASLEEP
	if _state == State.DEFEATED:
		tint.a = clampf(float(DEFEAT_TICKS - ticks_in_state) / DEFEAT_FADE, 0.0, 1.0)
	_art.modulate = tint


func _find_rudy() -> Rudy:
	var node := get_parent()
	while node != null:
		var found := node.get_node_or_null(^"Rudy")
		if found is Rudy:
			return found
		node = node.get_parent()
	return null
