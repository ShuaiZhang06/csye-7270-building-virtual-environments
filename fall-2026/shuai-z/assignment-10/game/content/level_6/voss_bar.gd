class_name VossBar
extends CanvasLayer
## Voss's health on screen (CHANGE-BRIEF.md Revision 19, R19.2, Y5): "Aldric
## Voss" over 12 pips, one per cut, with a gap after the 4th and the 8th (16
## and 8, where his phases change), at the top centre, clear of the hearts. It
## is visible exactly while he is awake and not dead. Lit pips are his health
## halved. It reads Voss's `awake`, `health` and `dead`, and writes only its
## own nodes; the HUD does not change. `lit_pips` is read-only (its setter
## pushes an error): the number of pips it shows lit.
## Its node has `process_physics_priority = 1` (level_6.tscn), so it updates
## after every node at the default priority, Rudy included: a cut his swing
## makes shows on the bar in the same tick, not one tick late. Godot 4.7.2 has
## the property (checked by the Level 6 session with a probe outside the
## repository: a priority-1 node added first ran after a priority-0 one).

const LIT := Color(0.93, 0.64, 0.2)
const DIM := Color(0.2, 0.15, 0.13, 0.7)

@export var voss: NodePath

## How many pips it shows lit. Read-only.
var lit_pips: int:
	get:
		return _lit
	set(_value):
		push_error("VossBar.lit_pips is read-only")

var _lit := -1
var _voss: Voss

@onready var _pips: Array = $Panel/Pips.get_children()


func _ready() -> void:
	_voss = get_node_or_null(voss) as Voss
	visible = false
	_show(0)


func _physics_process(_delta: float) -> void:
	var up := _voss != null and _voss.awake and not _voss.dead
	visible = up
	_show(_voss.health / 2 if up else 0)


func _show(lit: int) -> void:
	if lit == _lit:
		return
	_lit = lit
	for i in _pips.size():
		(_pips[i] as ColorRect).color = LIT if i < lit else DIM
