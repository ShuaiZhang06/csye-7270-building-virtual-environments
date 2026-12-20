class_name ArenaStand
extends SwordPickup
## The sword stand at the arena's entrance (CHANGE-BRIEF.md Revision 19, R19.2,
## Y9). It extends Level 1's SwordPickup, which does not change, under
## Enemies, so Main's reset brings it back after a death. When it is taken it
## comes back 180 ticks (3 s) later, and then gives the sword to a Rudy with
## no gear who is already standing in it (no new body_entered comes then).
## Any other stand keeps the GDD's rule (M-08): empty until a respawn.
## The 180 ticks count from the tick after the one it was taken on, whether
## the take came from body_entered (emitted before this node's tick) or from
## its own overlap check (inside its tick): test_level_6's AS1 found it back
## after 179 ticks when it counted the take's own tick.

const BACK_TICKS := 180

var _back_left := 0
var _taken_on := -1 ## the physics frame it was taken on


func _physics_process(_delta: float) -> void:
	if taken:
		if _back_left > 0 and Engine.get_physics_frames() != _taken_on:
			_back_left -= 1
			if _back_left == 0:
				reset()
	elif monitoring:
		for body in get_overlapping_bodies():
			if body is Rudy:
				_on_body_entered(body)


func _on_body_entered(body: Node2D) -> void:
	var was := taken
	super(body)
	if taken and not was:
		_back_left = BACK_TICKS
		_taken_on = Engine.get_physics_frames()


func reset() -> void:
	super()
	_back_left = 0
