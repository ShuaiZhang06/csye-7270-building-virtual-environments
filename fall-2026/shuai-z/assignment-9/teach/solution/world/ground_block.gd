@tool
class_name GroundBlock
extends StaticBody2D
## A greybox block of ground on the World layer (layer 1). Its top-left corner
## is at the node's position, so its top edge is the ground line. It builds
## its collision shape when the game runs, and draws itself in the editor too.

@export var size := Vector2(1000, 400):
	set(value):
		size = value
		queue_redraw()
@export var color := Color(0.86, 0.73, 0.47):
	set(value):
		color = value
		queue_redraw()


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = size / 2.0
	add_child(collision)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), color)
