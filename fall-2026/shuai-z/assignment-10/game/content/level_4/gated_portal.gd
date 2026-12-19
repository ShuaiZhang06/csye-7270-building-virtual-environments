class_name GatedPortal
extends Portal
## The teleport circle on the pirates' deck, which lights only when the last
## archer on that ship falls (GDD Level 4, beat 6; CHANGE-BRIEF.md Revision 11,
## R11.2, decision H4). It extends Portal: portal.gd and portal.tscn do not
## change, and Main takes it as the level's Portal (main.gd:96) and ends the
## level on its `reached`, as for any circle.
## - `guards` lists the archers it waits for (Archers C, D and E in
##   level_4.tscn). `unlocked` is read-only and derived whenever it is read:
##   true exactly when every guard is `dead`.
## - While locked, Rudy in it does nothing; its art is dimmed; and a new touch
##   (he overlaps it now and did not on the tick before) shows LockHint, "3
##   archers left", "2 archers left" or "1 archer left", in the style of Level
##   2's FullHint, rising 24 px and fading, hidden exactly 60 ticks after it
##   appeared.
## - On the tick it finds itself unlocked, its art goes back to full
##   brightness and Ring, a ring of light drawn by code, spreads once from it
##   over 40 ticks.
## - Unlocked, it emits `reached` once, on the first tick Rudy is in it, also
##   when he was already standing in it as the last guard fell (no new
##   body_entered comes then). It never emits from body_entered.
## - Main's reset after a death brings the guards back, so it is locked and
##   dim again, and the hint forgets the last touch.
## It asks the physics space each tick whether its box touches Rudy, as the
## goblin does, so a touch counts on the tick it happens.

const DIM := Color(0.45, 0.45, 0.5) ## its art while locked
const HINT_TICKS := 60 ## LockHint is hidden this many ticks after it appeared (1.0 s)
const HINT_RISE := 24.0 ## px it rises over its life
const HINT_FADE_FROM := 30 ## ticks into its life when it starts to fade
const RING_TICKS := 40 ## how long the ring of light spreads
const RING_FROM := 60.0 ## px, its radius at the start
const RING_TO := 300.0 ## px, at the end
const RING_FLAT := 0.32 ## it lies on the ground: its height over its width

@export var guards: Array[NodePath] = []

## True exactly when every guard is dead. Read-only.
var unlocked: bool:
	get:
		return _guards_left() == 0
	set(_value):
		push_error("GatedPortal.unlocked is read-only")

var _was_unlocked := false
var _touching := false
var _sent := false
var _hint_left := 0
var _hint_home := Vector2.ZERO
var _ring_left := 0
var _query := PhysicsShapeQueryParameters2D.new()

@onready var _art: Sprite2D = $Art
@onready var _box: CollisionShape2D = $Shape
@onready var _hint: Label = $LockHint
@onready var _ring: Node2D = $Ring


func _ready() -> void:
	super()
	_query.shape = _box.shape
	_query.collision_mask = 2 # the Player layer
	_query.collide_with_areas = false
	_hint_home = _hint.position
	_ring.draw.connect(_draw_ring)
	_was_unlocked = unlocked
	_show_lock(_was_unlocked)
	_hint.visible = false
	_ring.visible = false


## The circle answers Rudy from _physics_process only.
func _on_body_entered(_body: Node2D) -> void:
	pass


func _physics_process(_delta: float) -> void:
	_step_hint() # first, as the health pack does: a hint started this tick shows for 60 ticks
	_step_ring()
	var now := unlocked
	if now != _was_unlocked:
		_was_unlocked = now
		_show_lock(now)
		if now:
			_ring_left = RING_TICKS
			_ring.visible = true
			_ring.queue_redraw()
		else:
			_sent = false
			_ring_left = 0
			_ring.visible = false
			_touching = false
			_stop_hint()
	var was_touching := _touching
	_touching = _rudy_inside()
	if now:
		if _touching and not _sent:
			_sent = true
			reached.emit()
	elif _touching and not was_touching:
		_start_hint()


func _guards_left() -> int:
	var left := 0
	for path in guards:
		var guard := get_node_or_null(path) as Goblin
		if guard != null and not guard.dead:
			left += 1
	return left


func _rudy_inside() -> bool:
	_query.transform = _box.global_transform
	for contact in get_world_2d().direct_space_state.intersect_shape(_query, 4):
		if contact.collider is Rudy:
			return true
	return false


func _show_lock(open: bool) -> void:
	_art.modulate = Color.WHITE if open else DIM


func _start_hint() -> void:
	var left := _guards_left()
	_hint.text = "1 archer left" if left == 1 else "%d archers left" % left
	_hint_left = HINT_TICKS
	_hint.visible = true
	_place_hint()


func _step_hint() -> void:
	if _hint_left > 0:
		_hint_left -= 1
		if _hint_left == 0:
			_hint.visible = false
		_place_hint()


func _place_hint() -> void:
	if _hint_left > 0:
		var e := HINT_TICKS - _hint_left
		_hint.position = _hint_home + Vector2(0.0, -HINT_RISE * e / HINT_TICKS)
		var fading := maxi(e - HINT_FADE_FROM, 0)
		_hint.modulate.a = 1.0 - float(fading) / (HINT_TICKS - HINT_FADE_FROM)


func _stop_hint() -> void:
	_hint_left = 0
	_hint.visible = false
	_hint.position = _hint_home
	_hint.modulate.a = 1.0


func _step_ring() -> void:
	if _ring_left > 0:
		_ring_left -= 1
		if _ring_left == 0:
			_ring.visible = false
		_ring.queue_redraw()


## The ring of light, drawn on Ring when it redraws: a flattened circle
## spreading out and fading.
func _draw_ring() -> void:
	if _ring_left <= 0:
		return
	var t := 1.0 - float(_ring_left) / RING_TICKS
	var radius := lerpf(RING_FROM, RING_TO, t)
	_ring.draw_set_transform(Vector2(0.0, BASE_Y), 0.0, Vector2(1.0, RING_FLAT))
	_ring.draw_arc(Vector2.ZERO, radius, 0.0, TAU, 72, Color(CORE, 0.9 * (1.0 - t)), 10.0)
	_ring.draw_arc(Vector2.ZERO, radius * 0.92, 0.0, TAU, 72, Color(LIGHT, 0.5 * (1.0 - t)), 18.0)
