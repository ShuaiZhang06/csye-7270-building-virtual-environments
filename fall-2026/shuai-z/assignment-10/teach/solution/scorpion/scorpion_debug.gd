class_name ScorpionDebug
extends Node2D
## The scorpion's debug view: the input action toggle_ai_debug (F3) shows or
## hides it. Off at start. The same view as the game's
## (game/content/scorpion/scorpion_debug.gd), without the game's territory.
##
## It draws, around its scorpion:
## - the state's name, with which of its ticks this is for the timed states
##   (EMERGING 1/24 on the first, 24/24 on the last), Rudy's distance and
##   whether he is in play, and where it is: its origin's x and its front's x
##   (x 963.0, front 999.0);
## - the 250 px wake circle and the 450 px lose circle, the one that matters
##   in the current state drawn bright;
## - in CHASING: a line to Rudy, the give-up count (out 0.42 / 1.17 s), and
##   the ground ray of this tick, green on ground and red over a gap, with its
##   x (ray x 1039.3, ground).
##
## It only reads the scorpion's public fields, from the scorpion's own last
## tick; it never makes a query and never writes anything. The scorpion never
## reads anything from it. It runs while the game is paused, so F3 works then.

const FONT_SIZE := 22
const WAKE_COLOR := Color(1.0, 0.85, 0.2)
const LOSE_COLOR := Color(0.35, 0.7, 1.0)
const HIT_COLOR := Color(0.2, 1.0, 0.3)
const MISS_COLOR := Color(1.0, 0.25, 0.2)
const TEXT_COLOR := Color(1, 1, 1)
const DIM := 0.3 ## alpha for the circle that does not matter in this state

@onready var _scorpion: Scorpion = get_parent()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_ai_debug"):
		visible = not visible


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


## The lines of text the view shows, read from the scorpion now. The first
## names its state.
func label() -> PackedStringArray:
	var s := _scorpion
	var st: String = Scorpion.State.keys()[s.state]
	match s.state:
		Scorpion.State.EMERGING:
			st += " %d/%d" % [s.ticks_in_state + 1, Scorpion.EMERGE_TICKS]
		Scorpion.State.BURROWING:
			st += " %d/%d" % [s.ticks_in_state + 1, Scorpion.BURROW_TICKS]
	var lines := PackedStringArray([st])
	lines.append("Rudy %.0f px%s" % [s.sensed_distance, "" if s.rudy_in_play else ", not in play"])
	var x := s.global_position.x
	lines.append("x %.1f, front %.1f" % [x, x + s.facing * Scorpion.HALF_WIDTH])
	if s.state == Scorpion.State.CHASING:
		var tps := float(Engine.physics_ticks_per_second)
		lines.append("out %.2f / %.2f s" % [s.out_ticks / tps, s.give_up_ticks / tps])
		if s.probe_fresh:
			lines.append("ray x %.1f, %s" % [s.probe_from.x, "ground" if s.probe_hit else "gap"])
	return lines


func _draw() -> void:
	var s := _scorpion
	var chasing := s.state == Scorpion.State.CHASING
	var buried := s.state == Scorpion.State.BURIED
	draw_arc(Vector2.ZERO, Scorpion.SENSE_RADIUS, 0.0, TAU, 96,
			Color(WAKE_COLOR, 1.0 if buried else DIM), 3.0 if buried else 2.0)
	draw_arc(Vector2.ZERO, Scorpion.LOSE_RADIUS, 0.0, TAU, 128,
			Color(LOSE_COLOR, 1.0 if chasing else DIM), 3.0 if chasing else 2.0)
	if chasing:
		draw_line(Vector2(0, -18), to_local(s.sensed_rudy_at) + Vector2(0, -18), LOSE_COLOR, 2.0)
		if s.probe_fresh:
			var col := HIT_COLOR if s.probe_hit else MISS_COLOR
			draw_line(to_local(s.probe_from), to_local(s.probe_to), col, 4.0)
			draw_circle(to_local(s.probe_to), 4.0, col)
	var y := -110.0
	for line in label():
		draw_string(ThemeDB.fallback_font, Vector2(-80, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, TEXT_COLOR)
		y += FONT_SIZE + 4
