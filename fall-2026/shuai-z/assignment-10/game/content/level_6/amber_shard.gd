class_name AmberShard
extends Node2D
## One of Voss's falling amber shards (PROP-AMBER-SHARD; CHANGE-BRIEF.md
## Revision 19, R19.2). Three are his top_level children. On SHARDS's tell
## Voss calls mark(x): the shard waits above the view at (x, -40), and the
## ground under it glows (a spot on the first solid surface below, and a faint
## column above it, drawn in code), so the player sees where it will land. On
## SHARDS's first tick drop() lets it fall at 32 px a tick, its art shown. Its
## box is 36 x 72 px. It passes through one-way shapes and bursts, hidden, on
## solid terrain or on Rudy, with take_hit() only: a shard is never blocked
## (GDD), and it never asks block_shot(). `x`, `marked` and `falling` are read
## by tests and written only here.

const SPEED := 32.0 ## px a tick
const SIZE := Vector2(36, 72)
const TOP := -40.0 ## where it waits and starts its fall, above the view
const GONE_Y := 1300.0 ## Main's kill line: past it a shard is gone
const TERRAIN_LAYER := 1
const PLAYER_LAYER := 2
const GLOW := Color(1.0, 0.72, 0.26)

var x := 0.0 ## its spot
var marked := false ## from mark() until it bursts
var falling := false ## from drop() until it bursts

var _ground_y := 0.0
var _query := PhysicsShapeQueryParameters2D.new()

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	var box := RectangleShape2D.new()
	box.size = SIZE
	_query.shape = box
	_query.collision_mask = TERRAIN_LAYER | PLAYER_LAYER
	_query.collide_with_areas = false
	visible = false


func mark(at_x: float) -> void:
	x = at_x
	global_position = Vector2(at_x, TOP)
	_ground_y = _ground_below(at_x)
	marked = true
	falling = false
	visible = true
	_art.visible = false
	queue_redraw()


func drop() -> void:
	falling = true
	_art.visible = true
	queue_redraw()


func burst() -> void:
	marked = false
	falling = false
	visible = false


func _physics_process(_delta: float) -> void:
	if not falling:
		return
	global_position.y += SPEED
	if global_position.y > GONE_Y or _hit_something():
		burst()


func _hit_something() -> bool:
	_query.transform = Transform2D(0.0, global_position)
	for contact in get_world_2d().direct_space_state.intersect_shape(_query, 8):
		var rudy := contact.collider as Rudy
		if rudy != null:
			if rudy.can_be_touched():
				rudy.take_hit(global_position)
				return true
			continue
		if _one_way(contact.collider as CollisionObject2D, contact.shape):
			continue
		return true
	return false


func _one_way(body: CollisionObject2D, shape_index: int) -> bool:
	if body == null:
		return false
	var owner_node := body.shape_owner_get_owner(body.shape_find_owner(shape_index)) as CollisionShape2D
	return owner_node != null and owner_node.one_way_collision


## The first solid surface below the view's top at x, skipping one-way shapes,
## as the shard itself will: where the glow goes.
func _ground_below(at_x: float) -> float:
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(Vector2(at_x, TOP), Vector2(at_x, GONE_Y), TERRAIN_LAYER)
	for _i in 8:
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			return GONE_Y
		if _one_way(hit["collider"] as CollisionObject2D, hit["shape"]):
			var skip: Array[RID] = query.exclude
			skip.append(hit["rid"])
			query.exclude = skip
			continue
		return hit["position"].y
	return GONE_Y


## While it waits: a glowing spot on the ground and a faint column above it.
func _draw() -> void:
	if not marked or falling:
		return
	var ground := _ground_y - TOP
	draw_rect(Rect2(-SIZE.x / 2.0, 0.0, SIZE.x, ground), Color(GLOW, 0.14))
	draw_set_transform(Vector2(0.0, ground), 0.0, Vector2(1.0, 0.3))
	draw_circle(Vector2.ZERO, 46.0, Color(GLOW, 0.35))
	draw_circle(Vector2.ZERO, 30.0, Color(GLOW, 0.55))
	draw_circle(Vector2.ZERO, 14.0, Color(1.0, 0.92, 0.7, 0.8))
