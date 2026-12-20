class_name VossPortal
extends GatedPortal
## The teleport circle where Voss knelt (CHANGE-BRIEF.md Revision 19, R19.2,
## Y6). It extends Level 4's GatedPortal, which does not change; its one guard
## is Voss. While he lives it is hidden as well as locked, and a touch shows
## no hint, so a player who reaches it to cut him meets no circle. When he is
## dead it shows, its ring of light spreads once, and Rudy in it ends the
## level, as any circle does.


func _show_lock(open: bool) -> void:
	super(open)
	visible = open


func _start_hint() -> void:
	pass
