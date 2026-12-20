class_name ArenaGate
extends StaticBody2D
## The crystal gate at the arena's left edge (ENV-CRYSTAL-GATE; CHANGE-BRIEF.md
## Revision 19, R19.2): a wall 48 x 840 px at x 5600, its foot at the node's
## origin. Open (its Shape disabled, its art hidden) until Voss wakes; closed
## (solid, shown) after. Only Voss calls close() and open(). `closed` is
## read-only (its setter pushes an error).

## True while the wall stands. Read-only.
var closed: bool:
	get:
		return _closed
	set(_value):
		push_error("ArenaGate.closed is read-only")

var _closed := false

@onready var _shape: CollisionShape2D = $Shape
@onready var _art: Sprite2D = $Art


func _ready() -> void:
	_shape.disabled = true
	_art.visible = false


func close() -> void:
	_closed = true
	_shape.set_deferred("disabled", false)
	_art.visible = true


func open() -> void:
	_closed = false
	_shape.set_deferred("disabled", true)
	_art.visible = false
