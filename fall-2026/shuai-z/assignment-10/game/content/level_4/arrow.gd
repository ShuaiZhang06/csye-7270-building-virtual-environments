class_name Arrow
extends Node2D
## An archer's arrow (PROP-ARROW; GDD :133; CHANGE-BRIEF.md Revision 11, R11.2,
## decision H1). Each archer has one, its child Arrow, drawn in world space
## (`top_level` in archer.tscn), so it flies on its own line whatever its
## archer does.
## - The archer launches it on SHOOTING's first tick, from its bow, aimed at
##   Rudy's chest as he is on that tick. It stays there on that tick, then
##   flies straight along that line, 9 px a tick (540 px/s), turned to it, for
##   at most 1080 px. A new launch takes it back to the start, so there is one
##   arrow at a time.
## - It bursts, hidden, on the first tick its 24 x 12 px box, turned with it,
##   touches Rudy while he can be touched (he takes a hit: the sword first,
##   then a heart, GDD M-09), a solid terrain body (physics layer 1: the wharf,
##   the gangplank, the decks, the warehouse, the crates, the cargo, the
##   level's bounds), or at 1080 px.
## - It passes through one-way shapes (the ratlines, the yards, the rope
##   planks), so an archer on a yard can shoot down past it. It reads which
##   kind it touched from the CollisionShape2D that owns the shape it hit
##   (shape_find_owner(), shape_owner_get_owner()), checked on 4.7.2 in the
##   Level 4 session's probe.
## - It cannot be cut: it is not a Goblin and is on no physics layer, so
##   Rudy's swing never finds it. A Rudy who cannot be touched lets it through.
## - His shield stops it (CHANGE-BRIEF.md Revision 15; GDD M-05): on that tick
##   it asks rudy.block_shot() with the way it flies first, and calls
##   take_hit() only if the shield did not stop it. Either way it bursts.
## - An arrow in the air when its archer is defeated flies on while the
##   archer's squashed frame shows, and bursts when its archer is hidden. On
##   4.7.2 a top_level child is hidden with its parent (the Level 3 session's
##   probe), so an arrow that flew on after that would hurt while unseen.
## It asks the physics space each tick, as the goblin and the spore do.

const SPEED := 9.0 ## px a tick
const RANGE := 1080.0 ## px from where it left
const SIZE := Vector2(24, 12) ## its box, turned with it
const TERRAIN_LAYER := 1
const PLAYER_LAYER := 2

var _direction := Vector2.LEFT
var _travelled := 0.0
var _fresh := false ## launched this tick: it does not move until the next
var _query := PhysicsShapeQueryParameters2D.new()


func _ready() -> void:
	var box := RectangleShape2D.new()
	box.size = SIZE
	_query.shape = box
	_query.collision_mask = TERRAIN_LAYER | PLAYER_LAYER
	_query.collide_with_areas = false
	visible = false


## Sends it from `at`, global, flying along `direction`, a unit vector.
func launch(at: Vector2, direction: Vector2) -> void:
	global_position = at
	_direction = direction
	rotation = direction.angle()
	_travelled = 0.0
	_fresh = true
	visible = true


## Gone, until the next launch.
func burst() -> void:
	visible = false
	_fresh = false


func _physics_process(_delta: float) -> void:
	if not visible:
		return
	if not get_parent().visible:
		burst()
		return
	if _fresh:
		_fresh = false
	else:
		global_position += _direction * SPEED
		_travelled += SPEED
	if _hit_something():
		burst()
	elif _travelled >= RANGE:
		burst()


func _hit_something() -> bool:
	_query.transform = Transform2D(rotation, global_position)
	for contact in get_world_2d().direct_space_state.intersect_shape(_query, 8):
		var rudy := contact.collider as Rudy
		if rudy != null:
			if rudy.can_be_touched():
				# His shield stops an arrow that comes toward his front (Revision 15).
				if not rudy.block_shot(_direction):
					rudy.take_hit(global_position)
				return true
			continue
		if _one_way(contact.collider as CollisionObject2D, contact.shape):
			continue
		return true # solid terrain
	return false


## Whether the shape it touched is one-way, read from the CollisionShape2D
## that owns it.
func _one_way(body: CollisionObject2D, shape_index: int) -> bool:
	if body == null:
		return false
	var owner_node := body.shape_owner_get_owner(body.shape_find_owner(shape_index)) as CollisionShape2D
	return owner_node != null and owner_node.one_way_collision
