class_name ObjectiveBanner
extends CanvasLayer
## Level 4's goal, said at the top of the screen (CHANGE-BRIEF.md Revision 17,
## R17.3, decision U3): the circle on the pirates' deck lights only when the
## three archers on that ship have fallen (Revision 11, H4), and without this a
## player learns it only on reaching the circle.
## - `Band`, a dark strip at the top centre, below the hearts, and `Band/Text`,
##   a Label in the HUD's colours. It is hidden in the scene, and only this
##   script shows, fades and hides it.
## - The start line, from the level's first physics tick: fully shown for
##   START_TICKS (4 s), then it fades over FADE_TICKS, and it is hidden exactly
##   START_TICKS + FADE_TICKS ticks after it appeared.
## - The boarding line: on the tick Rudy's x goes from below `board_x` (7100,
##   the pirates' ship) to `board_x` or more while any of the circle's guards
##   lives, "3 archers left on this ship", "2 archers ..." or "1 archer ...",
##   counted from the circle's `guards`. Shown BOARD_TICKS (3 s), then the same
##   fade; hidden exactly BOARD_TICKS + FADE_TICKS ticks after it appeared. It
##   replaces a line still showing.
## - It counts physics ticks, so the pause stops it. It is not under Enemies,
##   so a death neither shows the start line again nor hides a line that is
##   showing; Restart level and Continue load the level afresh, and with it the
##   start line.
## It reads only Rudy's position and the guards' `dead`, and changes nothing.

const START_LINE := "Defeat the 3 archers on the pirate ship to light the teleport circle"
const START_TICKS := 240 ## the start line, fully shown (4 s)
const BOARD_TICKS := 180 ## the boarding line, fully shown (3 s)
const FADE_TICKS := 30 ## then each fades out over this many ticks (0.5 s)

@export var portal: NodePath ## the GatedPortal whose guards it counts
@export var board_x := 7100.0 ## world x where the pirates' ship begins

var _left := 0 ## ticks until the line showing is hidden; 0 when none shows
var _rudy: Rudy
var _prev_x := 0.0

@onready var _band: Control = $Band
@onready var _text: Label = $Band/Text


func _ready() -> void:
	_rudy = _find_rudy()
	_prev_x = _rudy.global_position.x if _rudy != null else 0.0
	_say(START_LINE, START_TICKS)


func _physics_process(_delta: float) -> void:
	if _left > 0:
		_left -= 1
		_band.modulate.a = clampf(float(_left) / FADE_TICKS, 0.0, 1.0)
		if _left == 0:
			_band.visible = false
	if _rudy == null:
		return
	var x := _rudy.global_position.x
	if _prev_x < board_x and x >= board_x:
		var left := _guards_left()
		if left > 0:
			_say("%d archer%s left on this ship" % [left, "" if left == 1 else "s"], BOARD_TICKS)
	_prev_x = x


## Shows `line`, fully for `ticks`, then fading over FADE_TICKS.
func _say(line: String, ticks: int) -> void:
	_text.text = line
	_left = ticks + FADE_TICKS
	_band.modulate.a = 1.0
	_band.visible = true


## How many of the circle's guards are alive.
func _guards_left() -> int:
	var circle := get_node_or_null(portal) as GatedPortal
	if circle == null:
		return 0
	var alive := 0
	for path in circle.guards:
		var guard := circle.get_node_or_null(path) as Goblin
		if guard != null and not guard.dead:
			alive += 1
	return alive


func _find_rudy() -> Rudy:
	var node := get_parent()
	while node != null:
		var found := node.get_node_or_null(^"Rudy")
		if found is Rudy:
			return found
		node = node.get_parent()
	return null
