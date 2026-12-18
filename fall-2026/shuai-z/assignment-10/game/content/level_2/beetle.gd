class_name Beetle
extends Goblin
## The thorn-back ash beetle (ENEMY-BEETLE; GDD S-04 and Level 2, beats 2, 3
## and 6; CHANGE-BRIEF.md Revision 6, R6.2).
## - It crawls back and forth, as a goblin patrols, between where it starts and
##   patrol_distance px to its right, at 60 px/s (beetle.tscn sets `speed`).
##   Each level places that span inside the beetle's ledge or spot, so it turns
##   there and never walks off: the GDD's "turns at ledges", by placement, not
##   by sensing the edge.
## - The spikes on its back mean "do not stomp" (P2): landing on it is a hit
##   like any other touch (M-03), and no stomp sound plays.
## - One sword cut defeats it: Rudy's swing defeats every Goblin
##   (rudy.gd:254-255), and a beetle is one. Its defeated frame shows for the
##   goblin's SQUASH_TIME, then it disappears.
## - After a death the level calls reset(), and it is back where it started,
##   as a goblin is.
## Only _touch() and _show_frame() are replaced; goblin.gd does not change.
## Its box, 96 x 56 px, is its body under the spikes (beetle.tscn). Its frames
## (ENEMY-BEETLE-*, art/placeholders.json) are drawn at half scale from their
## origin, its feet, and mirrored when it walks left.

const BEETLE_WALK_A := preload("res://content/level_2/art/ENEMY-BEETLE-WALK-A.png")
const BEETLE_WALK_B := preload("res://content/level_2/art/ENEMY-BEETLE-WALK-B.png")
const BEETLE_DEFEAT := preload("res://content/level_2/art/ENEMY-BEETLE-DEFEAT.png")


## Any touch, from above too, is a hit: it is never stomped.
func _touch(rudy: Rudy, _delta: float) -> void:
	if rudy.can_be_touched():
		rudy.take_hit(global_position)


## The frame for its state, facing the way it crawls.
func _show_frame() -> void:
	_art.texture = BEETLE_DEFEAT if dead else (BEETLE_WALK_B if _walk_frame() == 1 else BEETLE_WALK_A)
	_art.flip_h = facing < 0
