class_name AmberBolt
extends Node2D
## One of Voss's amber bolts (PROP-AMBER-BOLT; CHANGE-BRIEF.md Revision 19,
## R19.2). Three are his top_level children, drawn in world space. On VOLLEY's
## first tick launch() puts each at his hand, aimed once; it stays there that
## tick, then flies straight at 8 px a tick (480 px/s), turned to its line,
## for at most 2400 px. Its box is 24 x 24 px, turned with it. It passes
## through one-way shapes and bursts, hidden, on solid terrain (the closed
## gate included) or on Rudy: it asks block_shot() first, as Level 3's spores
## and Level 4's arrows do, and calls take_hit() only if he did not block it.
## It is not a Goblin, so a swing never cuts one. Its art has its trail on the
## left, so the trail follows it whichever way it flies. `direction` is read by
## tests and written only here.

const SPEED := 8.0 ## px a tick
const RANGE := 2400.0 ## px
const SIZE := Vector2(24, 24)
const TERRAIN_LAYER := 1
const PLAYER_LAYER := 2

var direction := Vector2.LEFT ## the line it flies along, set at launch

var _travelled := 0.0
var _fresh := false
var _query := PhysicsShapeQueryParameters2D.new()


func _ready() -> void:
	var box := RectangleShape2D.new()
	box.size = SIZE
	_query.shape = box
	_query.collision_mask = TERRAIN_LAYER | PLAYER_LAYER
	_query.collide_with_areas = false
	visible = false


## At `at`, along `dir`, from this tick (Voss calls it).
func launch(at: Vector2, dir: Vector2) -> void:
	global_position = at
	direction = dir
	rotation = dir.angle()
	_travelled = 0.0
	_fresh = true
	visible = true


func burst() -> void:
	visible = false
	_fresh = false


func _physics_process(_delta: float) -> void:
	if not visible:
		return
	if _fresh:
		_fresh = false
	else:
		global_position += direction * SPEED
		_travelled += SPEED
	if _hit_something() or _travelled >= RANGE:
		burst()


func _hit_something() -> bool:
	_query.transform = Transform2D(rotation, global_position)
	for contact in get_world_2d().direct_space_state.intersect_shape(_query, 8):
		var rudy := contact.collider as Rudy
		if rudy != null:
			if rudy.can_be_touched():
				if not rudy.block_shot(direction):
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
