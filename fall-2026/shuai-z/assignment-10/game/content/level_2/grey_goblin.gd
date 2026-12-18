class_name GreyGoblin
extends Goblin
## A grey goblin of the Ashen Reach (GDD Level 2, beat 1; CHANGE-BRIEF.md
## Revision 6, R6.2). It is Level 1's goblin in every way: it patrols, a stomp
## defeats it, any other touch is a hit, and one sword cut defeats it. Only its
## frames are its own (ENEMY-GOBLIN-GREY-*, art/placeholders.json), drawn from
## the same origin, its feet, so this script replaces _show_frame() alone.
## goblin.gd does not change: its patrol, defeat() and reset() call
## _show_frame(), which is this one for a grey goblin.

const GREY_WALK_A := preload("res://content/level_2/art/ENEMY-GOBLIN-GREY-WALK-A.png")
const GREY_WALK_B := preload("res://content/level_2/art/ENEMY-GOBLIN-GREY-WALK-B.png")
const GREY_SQUASH := preload("res://content/level_2/art/ENEMY-GOBLIN-GREY-SQUASH.png")


## The frame for its state, facing the way it walks, as the goblin's.
func _show_frame() -> void:
	_art.texture = GREY_SQUASH if dead else (GREY_WALK_B if _walk_frame() == 1 else GREY_WALK_A)
	_art.flip_h = facing < 0
