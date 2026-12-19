class_name Spore
extends Node2D
## A mushroom's spore (PROP-SPORE; GDD S-04, the mushroom row; CHANGE-BRIEF.md
## Revision 9, R9.2). Each mushroom has one, its child Spore, drawn in world
## space (`top_level` in mushroom.tscn), so it flies on its own line whatever
## its mushroom does.
## - The mushroom launches it on PUFFING's first tick, 40 px in front of its
##   centre and 64 px above its feet. It stays there on that tick, then flies
##   level, the way the mushroom faced, 6 px a tick (360 px/s), for at most
##   900 px. A new launch takes it back to the start, so there is one spore at
##   a time.
## - It bursts, hidden, on the first tick its 28 x 28 px box touches Rudy
##   while he can be touched (he takes a hit: the sword first, then a heart,
##   GDD M-09), any terrain body (physics layer 1: the ground, the log, the
##   branch, a plank, the quicksand), or at 900 px.
## - It cannot be cut (GDD): it is not a Goblin and is on no physics layer, so
##   Rudy's swing never finds it. A Rudy who cannot be touched lets it through.
## - His shield stops it (CHANGE-BRIEF.md Revision 15; GDD M-05): on that tick
##   it asks rudy.block_shot() with the way it flies first, and calls
##   take_hit() only if the shield did not stop it. Either way it bursts.
## - A defeated mushroom's spore flies on while the mushroom's squashed frame
##   shows; it bursts when its mushroom is hidden. On 4.7.2 a top_level child
##   is hidden with its parent (the Level 3 session's probe), so a spore that
##   flew on after that would hurt while unseen.
## It asks the physics space each tick, as the goblin does.

const SPEED := 6.0 ## px a tick
const RANGE := 900.0 ## px from where it left
const SIZE := Vector2(28, 28) ## its box
const TERRAIN_LAYER := 1
const PLAYER_LAYER := 2

var _direction := -1
var _travelled := 0.0
var _fresh := false ## launched this tick: it does not move until the next
var _query := PhysicsShapeQueryParameters2D.new()

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	var box := RectangleShape2D.new()
	box.size = SIZE
	_query.shape = box
	_query.collision_mask = TERRAIN_LAYER | PLAYER_LAYER
	_query.collide_with_areas = false
	visible = false


## Sends it from `at`, global, flying toward `direction` (-1 left, 1 right).
func launch(at: Vector2, direction: int) -> void:
	global_position = at
	_direction = direction
	_travelled = 0.0
	_fresh = true
	_art.flip_h = direction < 0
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
		global_position.x += SPEED * _direction
		_travelled += SPEED
	if _hit_something():
		burst()
	elif _travelled >= RANGE:
		burst()


func _hit_something() -> bool:
	_query.transform = Transform2D(0.0, global_position)
	for contact in get_world_2d().direct_space_state.intersect_shape(_query, 8):
		var rudy := contact.collider as Rudy
		if rudy == null:
			return true # terrain
		if rudy.can_be_touched():
			# His shield stops a spore that comes toward his front (Revision 15).
			if not rudy.block_shot(Vector2(_direction, 0)):
				rudy.take_hit(global_position)
			return true
	return false
