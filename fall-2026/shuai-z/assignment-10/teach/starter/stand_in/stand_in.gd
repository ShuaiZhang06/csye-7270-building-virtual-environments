class_name StandIn
extends CharacterBody2D
## A greybox stand-in for Rudy, the player character of walker-rudy. Rudy's
## art is not shared with a learner, so this box moves on the game's keys with
## the game's numbers (game/content/rudy/rudy.gd: run 560 px/s, reached in
## 0.1 s; gravity 4000 px/s² up and 6400 down; a jump of 1500 px/s, 294 px
## high), and it has the two of Rudy's modes the scorpion cares about.
##
## The node is named Rudy in every scene, and the scorpion finds it by that
## name. The scorpion reads only its position and is_in_play().

enum Mode {
	WAITING, ## on the title, before play starts; the keys do nothing but Enter
	PLAY, ## under the player's control
}

const RUN_SPEED := 560.0 ## px/s
const RUN_ACCEL := 5600.0 ## px/s²: full speed, or a stop, in 0.1 s
const GRAVITY := 4000.0 ## px/s² on the way up
const FALL_GRAVITY := 6400.0 ## px/s² on the way down
const JUMP_VELOCITY := 1500.0 ## px/s
const FALL_LIMIT := 1600.0 ## px: below this (in a gap) he is put back where he started

## True in the E2 and E3 scenes, which start in play; false in e1_wake.tscn,
## which starts on the title and waits for Enter.
@export var start_in_play := false

var mode := Mode.WAITING
var facing := 1 ## 1 faces right, -1 faces left

var _start := Vector2.ZERO

@onready var _look: Node2D = $Look


func _ready() -> void:
	_start = global_position
	mode = Mode.PLAY if start_in_play else Mode.WAITING


## Whether the scorpion should treat him as in play: not while the title shows.
func is_in_play() -> bool:
	return mode == Mode.PLAY


func _physics_process(delta: float) -> void:
	if mode == Mode.WAITING:
		if Input.is_action_just_pressed(&"start"):
			mode = Mode.PLAY
		return
	var dir := Input.get_axis(&"move_left", &"move_right")
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
		_look.scale.x = facing
	velocity.x = move_toward(velocity.x, dir * RUN_SPEED, RUN_ACCEL * delta)
	if not is_on_floor():
		velocity.y += (FALL_GRAVITY if velocity.y >= 0.0 else GRAVITY) * delta
	elif Input.is_action_just_pressed(&"jump"):
		# A fresh press with ground underfoot: holding the key cannot jump again.
		velocity.y = -JUMP_VELOCITY
	move_and_slide()
	if global_position.y > FALL_LIMIT:
		global_position = _start
		velocity = Vector2.ZERO
