class_name Avalanche
extends Node2D
## The snow wall of the avalanche chase (GDD Level 5, beats 1 and 4;
## CHANGE-BRIEF.md Revision 16, R16.2, decision K1; Revision 17, R17.3,
## decisions U1 and U2). Main's camera follows Rudy sideways only, so the
## GDD's screen that scrolls on its own at 480 px/s is a wall inside the level,
## under `Enemies`, so Main's reset brings it back.
## - States WAITING, RUNNING, SETTLING and SPENT. `state` is read-only (its
##   setter pushes an error), with `ticks_in_state` and `front`, the world x of
##   its front.
## - WAITING, hidden, its front at `start_front` (x 60). It starts RUNNING,
##   shown, on the first tick after Rudy's x goes from below `trigger_x` (900)
##   to `trigger_x` or more.
## - RUNNING: on every tick its front becomes the larger of front + 8 (480 px/s,
##   GDD) and Rudy's x - 840, at most `end_x` (6000), so it is never further
##   behind him than 840 px and stays on screen; and every block under
##   `pass_ground` (pass_ground.gd) is cut to it. A Rudy it reaches has no
##   ground under him and falls below Main's kill line: Main's own fall, one
##   heart with or without gear (M-10, GDD), back at the last checkpoint.
## - SETTLING from the tick the front reaches `end_x`, the foot of the pass
##   (Revision 17). The front stays there. With t its ticks_in_state:
##   - t 1-24: two shudders in place. Art's x is 18 sin(2 pi t / 12) px, then
##     10 sin(2 pi t / 12) px from t 13; 0 on t 12 and t 24. Its y and scale
##     never change;
##   - t 25-72: Art fades where it stands, alpha 1 - (t - 24) / 48;
##   - from t 20 to t 56, 120 soft puffs of powder bloom across its face and
##     drift forward and up, each fading out over its life, all gone by t 96.
##     They come from a fixed seed, so every settle is the same;
##   - the cut stays, so a Rudy who walks left past `end_x` still falls.
## - SPENT on t 96: hidden, and every block of the pass mended, since the
##   pass's art was never cut and must not hide a pit. It never starts again
##   until Main's reset.
## - Its art (ENV-AVALANCHE) and the powder are drawn over Rudy (z_index 1), so
##   a Rudy it reaches vanishes into it as he falls.
## - reset(), which Main calls after every death once Rudy is back on his feet:
##   WAITING, hidden, the front back at `start_front`, Art back in place and
##   opaque, no powder, the pass mended.
## It changes nothing of Rudy's; it reads only his position.

enum State { WAITING, RUNNING, SETTLING, SPENT }

const STEP := 8.0 ## px a tick: 480 px/s at 60 ticks/s (GDD)
const LEAD := 840.0 ## px: never further behind Rudy than this
const SHUDDER_TICKS := 12 ## one shudder; two of them open SETTLING
const SHUDDER_PX := [18.0, 10.0] ## the first shudder's swing, then the second's
const FADE_FROM := 24 ## SETTLING tick after which the wall fades
const FADE_TICKS := 48 ## it fades out over this many ticks
const SETTLE_TICKS := 96 ## SPENT, hidden, the pass mended, this many ticks after SETTLING began
const PUFFS := 120 ## puffs of powder over one settle
const PUFF_SEED := 6000 ## their RNG seed: every settle is the same
const PUFF_BORN := Vector2i(20, 56) ## the SETTLING ticks they are born between
const PUFF_LIFE := Vector2i(34, 40) ## ticks each lives; born by 56 and at most 40, all gone by 96
const PUFF_X := Vector2(-1760.0, 60.0) ## where on the wall's face, from its front
const PUFF_Y := Vector2(40.0, 1060.0)
const PUFF_VX := Vector2(0.6, 3.0) ## px a tick forward
const PUFF_VY := Vector2(-1.4, -0.2) ## px a tick up
const PUFF_R := Vector2(50.0, 100.0) ## px, its radius at birth
const PUFF_GROW := 0.9 ## it grows to (1 + this) times its birth radius
const PUFF_ALPHA := 0.95 ## its alpha at its fullest
const PUFF_COLOR := Color(0.96, 0.98, 1.0) ## snow white, a little blue

@export var start_front := 60.0 ## world x of the front while it waits
@export var trigger_x := 900.0 ## Rudy crossing this x from its left starts it
@export var end_x := 6000.0 ## world x where it stops and settles
@export var pass_ground: NodePath ## the node whose children it cuts

## Which part of the chase it is in. Read-only.
var state: State:
	get:
		return _state
	set(_value):
		push_error("Avalanche.state is read-only")
var ticks_in_state := 0 ## ticks since its state last changed
var front := 0.0 ## world x of its front

var _state := State.WAITING
var _rudy: Rudy
var _prev_x := 0.0
var _puffs: Array[Dictionary] = []
var _puff_texture: GradientTexture2D

@onready var _art: Sprite2D = $Art
@onready var _powder: Node2D = $Powder


func _ready() -> void:
	_rudy = _find_rudy()
	_puff_texture = _soft_dot()
	_powder.draw.connect(_draw_powder)
	reset()


## Waiting again at its start, hidden, the pass whole.
func reset() -> void:
	_state = State.WAITING
	ticks_in_state = 0
	front = start_front
	position.x = front
	visible = false
	_art.position = Vector2.ZERO
	_art.modulate.a = 1.0
	_puffs.clear()
	_powder.queue_redraw()
	for block in _blocks():
		block.mend()
	_prev_x = _rudy.global_position.x if _rudy != null else 0.0


func _physics_process(_delta: float) -> void:
	if _rudy == null:
		return
	ticks_in_state += 1
	var x := _rudy.global_position.x
	match _state:
		State.WAITING:
			if _prev_x < trigger_x and x >= trigger_x:
				_enter(State.RUNNING)
				visible = true
		State.RUNNING:
			front = minf(maxf(front + STEP, x - LEAD), end_x)
			for block in _blocks():
				block.cut_to(front)
			if front >= end_x:
				_enter(State.SETTLING)
				_throw_puffs()
		State.SETTLING:
			_settle(ticks_in_state)
			if ticks_in_state >= SETTLE_TICKS:
				_enter(State.SPENT)
				visible = false
				_puffs.clear()
				for block in _blocks():
					block.mend()
	position.x = front
	_prev_x = x


func _enter(next: State) -> void:
	_state = next
	ticks_in_state = 0


## Tick t of SETTLING: the shudders, then the fade; the powder redrawn.
func _settle(t: int) -> void:
	if t <= 2 * SHUDDER_TICKS:
		var swing: float = SHUDDER_PX[0] if t <= SHUDDER_TICKS else SHUDDER_PX[1]
		_art.position.x = swing * sin(TAU * t / SHUDDER_TICKS)
	else:
		_art.position.x = 0.0
	_art.modulate.a = 1.0 - clampf(float(t - FADE_FROM) / FADE_TICKS, 0.0, 1.0)
	_powder.queue_redraw()


## The puffs of one settle, drawn from a fixed seed.
func _throw_puffs() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = PUFF_SEED
	_puffs.clear()
	for i in PUFFS:
		_puffs.append({
			"born": rng.randi_range(PUFF_BORN.x, PUFF_BORN.y),
			"life": rng.randi_range(PUFF_LIFE.x, PUFF_LIFE.y),
			"at": Vector2(rng.randf_range(PUFF_X.x, PUFF_X.y), rng.randf_range(PUFF_Y.x, PUFF_Y.y)),
			"v": Vector2(rng.randf_range(PUFF_VX.x, PUFF_VX.y), rng.randf_range(PUFF_VY.x, PUFF_VY.y)),
			"r": rng.randf_range(PUFF_R.x, PUFF_R.y),
		})


## Each live puff, growing and fading over its life.
func _draw_powder() -> void:
	if _state != State.SETTLING:
		return
	for p in _puffs:
		var age: int = ticks_in_state - int(p["born"])
		var life: int = p["life"]
		if age < 0 or age >= life:
			continue
		var k := float(age) / life
		var r: float = p["r"] * (1.0 + PUFF_GROW * k)
		var at: Vector2 = p["at"] + p["v"] * age
		var a := PUFF_ALPHA * (1.0 - k) * (1.0 - k) * minf(1.0, age / 4.0)
		var tint := PUFF_COLOR
		tint.a = a
		_powder.draw_texture_rect(_puff_texture, Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, tint)


## A soft round dot, white at its centre and clear at its edge, made in code.
static func _soft_dot() -> GradientTexture2D:
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 1))
	ramp.set_color(1, Color(1, 1, 1, 0))
	var dot := GradientTexture2D.new()
	dot.gradient = ramp
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.width = 64
	dot.height = 64
	return dot


func _blocks() -> Array[PassGround]:
	var blocks: Array[PassGround] = []
	var holder := get_node_or_null(pass_ground)
	if holder != null:
		for child in holder.get_children():
			if child is PassGround:
				blocks.append(child)
	return blocks


func _find_rudy() -> Rudy:
	var node := get_parent()
	while node != null:
		var found := node.get_node_or_null(^"Rudy")
		if found is Rudy:
			return found
		node = node.get_parent()
	return null
