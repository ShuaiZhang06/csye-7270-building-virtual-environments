class_name DigLedge
extends CrumblingLedge
## A crumbling ledge at the edge of the dig (ENV-DIG-LEDGE; CHANGE-BRIEF.md
## Revision 19, R19.2, Y8). It extends Level 2's CrumblingLedge, which does
## not change, and only its art differs: SOLID, TOUCHED, CRACKED 36 ticks
## after the touch, FALLEN 24 after that, SOLID 180 after the fall, as Level
## 2's. It replaces _enter() to call the ledge's own and then set its own
## frames.

const DIG_SOLID := preload("res://content/level_6/art/ENV-DIG-LEDGE.png")
const DIG_CRACKED := preload("res://content/level_6/art/ENV-DIG-LEDGE-CRACKED.png")


func _enter(next: State) -> void:
	super(next)
	match next:
		State.SOLID:
			_art.texture = DIG_SOLID
		State.CRACKED:
			_art.texture = DIG_CRACKED
