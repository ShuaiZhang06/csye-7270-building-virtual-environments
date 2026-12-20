@tool
class_name PassGround
extends WoodGround
## A block of the mountain pass (CHANGE-BRIEF.md Revision 16, R16.2): the
## summit, the two slopes, the rocks and the log. It is Giant Wood's
## WoodGround, extended, not changed: the same tile drawing and the same box,
## plus `cut`, the px from its left end that the snow wall has taken.
## - cut_to(x) cuts it back to world x, never less than it was, and its box then
##   covers only what is left; once all of it is taken, its box is off.
## - mend() makes it whole.
## Only the snow wall (avalanche.gd) calls them. Its art is not cut: the wall's
## art, drawn over everything, covers it.

## px of its left end the snow has taken. Read-only.
var cut: float:
	get:
		return _cut
	set(_value):
		push_error("PassGround.cut is read-only")

var _cut := 0.0


## Everything left of world x `x` is gone, if more than before.
func cut_to(x: float) -> void:
	var c := clampf(x - global_position.x, 0.0, size.x)
	if c > _cut:
		_cut = c
		_fit_shape()


## Whole again.
func mend() -> void:
	if _cut > 0.0:
		_cut = 0.0
		_fit_shape()


## WoodGround's box, less what the snow has taken.
func _fit_shape() -> void:
	if _shape == null:
		return
	if _cut >= size.x:
		_shape.disabled = true
		return
	_shape.disabled = false
	var box := RectangleShape2D.new()
	box.size = Vector2(size.x - _cut, size.y)
	_shape.shape = box
	_shape.position = Vector2(_cut + box.size.x / 2.0, size.y / 2.0)
	_shape.one_way_collision = one_way
