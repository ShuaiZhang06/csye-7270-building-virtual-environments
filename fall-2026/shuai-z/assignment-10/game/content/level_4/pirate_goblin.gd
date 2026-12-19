class_name PirateGoblin
extends Goblin
## A goblin pirate on the ships' decks (GDD Level 4, beat 3; CHANGE-BRIEF.md
## Revision 11, R11.2). It is Level 1's goblin in every way: it patrols, a
## stomp defeats it, any other touch is a hit, and one sword cut defeats it.
## Only its frames are its own (ENEMY-GOBLIN-PIRATE-*, art/placeholders.json),
## drawn from the same origin, its feet, so this script replaces _show_frame()
## alone, as Level 2's grey goblin does. goblin.gd does not change.

const PIRATE_WALK_A := preload("res://content/level_4/art/ENEMY-GOBLIN-PIRATE-WALK-A.png")
const PIRATE_WALK_B := preload("res://content/level_4/art/ENEMY-GOBLIN-PIRATE-WALK-B.png")
const PIRATE_SQUASH := preload("res://content/level_4/art/ENEMY-GOBLIN-PIRATE-SQUASH.png")


## The frame for its state, facing the way it walks, as the goblin's.
func _show_frame() -> void:
	_art.texture = PIRATE_SQUASH if dead else (PIRATE_WALK_B if _walk_frame() == 1 else PIRATE_WALK_A)
	_art.flip_h = facing < 0
