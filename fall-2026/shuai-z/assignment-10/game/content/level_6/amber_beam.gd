class_name AmberBeam
extends Node2D
## Voss's beam (PROP-AMBER-BEAM; CHANGE-BRIEF.md Revision 19, R19.2), his
## top_level child. On its tell's first tick aim() fixes its height and shows a
## thin line across the arena there (drawn in code). On BEAM's first tick
## launch() sends a bar 200 x 28 px from him toward the arena's far side at
## 18 px a tick. It passes through terrain and bursts on Rudy: it asks
## block_shot() first, then take_hit(). It does not push him back (Y4). It is
## hidden once it leaves the arena, which ends BEAM. `aiming` and `direction`
## are read by tests and written only here.

const SPEED := 18.0 ## px a tick
const SIZE := Vector2(200, 28)
const PLAYER_LAYER := 2
const LINE := Color(1.0, 0.8, 0.32)

var aiming := false ## from aim() until launch()
var direction := Vector2.RIGHT ## (1, 0) or (-1, 0), set at launch

var _left := 0.0
var _right := 0.0
var _query := PhysicsShapeQueryParameters2D.new()

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	var box := RectangleShape2D.new()
	box.size = SIZE
	_query.shape = box
	_query.collision_mask = PLAYER_LAYER
	_query.collide_with_areas = false
	visible = false


func aim(y: float, left: float, right: float) -> void:
	_left = left
	_right = right
	aiming = true
	visible = true
	_art.visible = false
	global_position = Vector2(left, y)
	queue_redraw()


## The bar's middle starts half a bar ahead of `at`, the way `dir` (+1 or -1) says.
func launch(at: Vector2, dir: float) -> void:
	aiming = false
	direction = Vector2(dir, 0.0)
	global_position = at + Vector2(dir * SIZE.x / 2.0, 0.0)
	visible = true
	_art.visible = true
	_art.flip_h = dir < 0.0
	queue_redraw()


func burst() -> void:
	aiming = false
	visible = false


func _physics_process(_delta: float) -> void:
	if not visible or aiming:
		return
	global_position.x += direction.x * SPEED
	if global_position.x < _left - SIZE.x or global_position.x > _right + SIZE.x:
		burst()
		return
	_query.transform = Transform2D(0.0, global_position)
	for contact in get_world_2d().direct_space_state.intersect_shape(_query, 4):
		var rudy := contact.collider as Rudy
		if rudy != null and rudy.can_be_touched():
			if not rudy.block_shot(direction):
				rudy.take_hit(global_position)
			burst()
			return


## While it is aimed: a thin line across the arena at its height.
func _draw() -> void:
	if aiming:
		draw_line(Vector2.ZERO, Vector2(_right - _left, 0.0), Color(LINE, 0.25), 9.0)
		draw_line(Vector2.ZERO, Vector2(_right - _left, 0.0), Color(LINE, 0.75), 3.0)
