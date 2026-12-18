@tool
class_name WoodGround
extends StaticBody2D
## A block of Giant Wood's ground, the fallen log or the canopy branch
## (CHANGE-BRIEF.md Revision 9, R9.2). The node's position is its top-left
## corner, on its walk line; it sizes its own collision box from `size`, in the
## editor too. A gap between two blocks is a pit.
## With a `tile` texture it draws that tile again and again from its left end,
## stored at 2 texture px per game px, with the tile's top `art_top` px above
## the walk line (ENV-FOREST-GROUND-TILE and ENV-SAND-GROUND-TILE have the walk
## line at row 194, so 97 px), and cuts the last tile at the right end. The
## tiles are drawn one by one, as Level 2's AshGround draws its own (whose tile
## is a constant, so it cannot be reused), rather than as one repeating
## texture, which would bleed the bottom rows into the top edge. With no tile
## it draws nothing: the log and the branch each have one Art sprite.
## With `one_way`, Rudy can jump up through it and land on it (the branch).

const DENSITY := 2.0 ## texture px per game px

@export var tile: Texture2D:
	set(value):
		tile = value
		queue_redraw()
@export var art_top := -97.0 ## the tile's top, from the walk line
@export var size := Vector2(1920, 240):
	set(value):
		size = value
		_fit_shape()
		queue_redraw()
@export var one_way := false:
	set(value):
		one_way = value
		_fit_shape()

var _shape: CollisionShape2D


func _ready() -> void:
	_shape = CollisionShape2D.new()
	add_child(_shape)
	_fit_shape()


func _fit_shape() -> void:
	if _shape == null:
		return
	var box := RectangleShape2D.new()
	box.size = size
	_shape.shape = box
	_shape.position = size / 2.0
	_shape.one_way_collision = one_way


func _draw() -> void:
	if tile == null:
		return
	var piece := Vector2(tile.get_size()) / DENSITY
	var x := 0.0
	while x < size.x:
		var w := minf(piece.x, size.x - x)
		draw_texture_rect_region(tile, Rect2(x, art_top, w, piece.y), Rect2(0.0, 0.0, w * DENSITY, tile.get_height()))
		x += piece.x
