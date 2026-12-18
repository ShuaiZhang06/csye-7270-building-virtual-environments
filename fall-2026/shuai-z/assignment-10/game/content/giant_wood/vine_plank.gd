class_name VinePlank
extends AnimatableBody2D
## A swaying vine plank (ENV-VINE-PLANK and ENV-VINE; GDD Level 3, beat 3;
## CHANGE-BRIEF.md Revision 9, R9.2, decision G3). A level plank, 160 x 24 px
## and one-way (vine_plank.tscn), its top at the node's origin, hung from two
## vines 128 px apart, each 260 px long.
## - Each physics tick its angle is 25 deg x sin(2 pi (ticks + phase_ticks) /
##   180): 3 s and 25 deg (GDD). Its position is its pivot + 260 x (sin, cos)
##   of that angle, where the pivot is 260 px above where the scene puts it at
##   rest. It stays level: `rotation` is always 0, because nothing sets it. On
##   4.7.2, setting `rotation` on this synced body after its `position`, in the
##   same tick, undid the move (found while building the level), so _place()
##   sets only the position.
## - Godot's CharacterBody2D carries a body standing on a moving floor by
##   itself, in move_and_slide(), so Rudy rides it with rudy.gd unchanged
##   (R9.1: 0.00 px of drift). Jumping off adds its velocity for at most
##   3 ticks, about 4 px, by Godot's default platform_on_leave.
## - `ticks` counts physics ticks since the level loaded: nothing moves while
##   the tree is paused, and a death does not reset it.
## The vines are drawn from their tops, the pivot +/- 64 px, rotated by the
## same angle, so the plank and the two vines are a parallelogram.

const VINE_LENGTH := 260.0 ## px
const SWING_DEG := 25.0 ## either way
const PERIOD_TICKS := 180 ## 3 s
const VINE_GAP := 128.0 ## px between the two vines

@export var phase_ticks := 0 ## ticks ahead of a plank with phase 0

var ticks := 0 ## physics ticks since the level loaded

var _pivot := Vector2.ZERO

@onready var _vines: Array[Sprite2D] = [$VineLeft, $VineRight]


func _ready() -> void:
	_pivot = position - Vector2(0.0, VINE_LENGTH)
	_place()


func _physics_process(_delta: float) -> void:
	ticks += 1
	_place()


func _place() -> void:
	var angle := deg_to_rad(SWING_DEG) * sin(TAU * float(ticks + phase_ticks) / float(PERIOD_TICKS))
	var hang := Vector2(sin(angle), cos(angle)) * VINE_LENGTH
	position = _pivot + hang
	for i in _vines.size():
		var side := -1.0 if i == 0 else 1.0
		_vines[i].position = Vector2(side * VINE_GAP / 2.0, 0.0) - hang
		_vines[i].rotation = -angle
