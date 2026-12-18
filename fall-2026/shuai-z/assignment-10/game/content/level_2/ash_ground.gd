@tool
class_name AshGround
extends StaticBody2D
## A block of Level 2's ground (CHANGE-BRIEF.md Revision 6, R6.2). The node's
## position is its top-left corner, on the walk line; it sizes its own
## collision box from `size`, in the editor too. A gap between two blocks is
## the pit.
## It draws ENV-ASH-GROUND-TILE (art/placeholders.json) tile after tile from
## its left end, stored at 2 texture px per game px, with the tile's top 97 px
## above the walk line as Level 1's ground has it (the manifest's origin, row
## 194), so the crust stands above the line and the rock runs to the bottom of
## the view. The last tile is cut at the right end. The tiles are drawn one by
## one, as Level 1's GroundSegment draws its own, rather than as one repeating
## texture, which would bleed the bottom rows into the top edge. It has no
## cliff pieces.

const TILE := preload("res://content/level_2/art/ENV-ASH-GROUND-TILE.png")
const DENSITY := 2.0 ## texture px per game px
const ART_TOP := -97.0 ## the tile's top, from the walk line

@export var size := Vector2(1920, 240):
	set(value):
		size = value
		_fit_shape()
		queue_redraw()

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


func _draw() -> void:
	var tile := Vector2(TILE.get_size()) / DENSITY
	var x := 0.0
	while x < size.x:
		var w := minf(tile.x, size.x - x)
		draw_texture_rect_region(TILE, Rect2(x, ART_TOP, w, tile.y), Rect2(0.0, 0.0, w * DENSITY, TILE.get_height()))
		x += tile.x
