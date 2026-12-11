extends "res://tests/scorpion_rule_test.gd"
## R5 (CHANGE-BRIEF.md section 4.2), scenario S2: a chasing scorpion never
## leaves the ground. At a ledge it stops, its front within 10 px of the edge,
## and waits facing Rudy.
##   scripts/run-test.sh test_scorpion_r05_ledge.tscn 60
##
## Rudy is placed between scorpion D (3850) and the gap (4100 to 4300), 150 px
## from D (a fixture), so D wakes at once. He runs right holding D, jumps the
## gap with Space and stops on the far side, within 450 px of D.

const EDGE := 4100.0 ## the right edge of the ground west of the gap
const STAND_TICKS := 60


func _ready() -> void:
	await start_main(DUNES, false)
	var d := scorpion("ScorpionD")
	place(Vector2(4000, GROUND_Y), "between scorpion D and the gap, 150 px from D")
	var worst_front := -INF
	var off_ground := ""
	var ticks := 0
	var jumped := false
	var landed := false
	key(KEY_D, true)
	# Run, jump the gap, land.
	for i in 120:
		await wait(1)
		ticks += 1
		var r := rudy()
		worst_front = maxf(worst_front, _front(d))
		if d.global_position.y != GROUND_Y and off_ground == "":
			off_ground = "y %.2f at tick %d" % [d.global_position.y, ticks]
		if not jumped and r.global_position.x >= 4030.0 and r.is_on_floor():
			key(KEY_SPACE, true)
			jumped = true
			print("INPUT: Space at x %.1f" % r.global_position.x)
		elif jumped and r.is_on_floor() and r.global_position.x > 4300.0:
			landed = true
			break
	key(KEY_D, false)
	key(KEY_SPACE, false)
	if not landed:
		abort("Rudy did not land across the gap (at %s, state %s)" % [rudy().global_position, state_name()])
		return
	# D comes to the edge and stops.
	var stopped_at := -1
	var x_prev := d.global_position.x
	for i in 120:
		await wait(1)
		ticks += 1
		worst_front = maxf(worst_front, _front(d))
		if d.global_position.y != GROUND_Y and off_ground == "":
			off_ground = "y %.2f at tick %d" % [d.global_position.y, ticks]
		if d.state == Scorpion.State.CHASING and d.global_position.x == x_prev:
			stopped_at = ticks
			break
		x_prev = d.global_position.x
	# A scorpion that never stops has walked past the edge: R5.1 reports it,
	# and R5.2 fails with it.
	var stop_x := d.global_position.x
	var still := 0
	var facing_ok := 0
	for i in (STAND_TICKS if stopped_at >= 0 else 0):
		await wait(1)
		ticks += 1
		worst_front = maxf(worst_front, _front(d))
		if d.global_position.x == stop_x and d.state == Scorpion.State.CHASING:
			still += 1
		if d.facing == int(signf(rudy().global_position.x - d.global_position.x)):
			facing_ok += 1
	check("R5.1", worst_front <= EDGE and off_ground == "",
			"on every tick, D's front stays at or before the edge and its feet on the ground line",
			"furthest front x %.2f (edge %.0f), %s, over %d ticks" % [worst_front, EDGE,
				"y always 840" if off_ground == "" else off_ground, ticks],
			"probe the ground under its front after the step, and step only if the probe hits")
	check("R5.2", stopped_at >= 0 and EDGE - _front(d) <= LEDGE_SLACK and still == STAND_TICKS
			and facing_ok == STAND_TICKS,
			"D stops within 10 px of the edge and waits there, CHASING and facing Rudy across the gap",
			"%s; front %.2f px from the edge, still on %d and facing Rudy on %d of %d ticks, Rudy %.1f px away at x %.1f" % [
				"stopped" if stopped_at >= 0 else "never stopped in 120 ticks", EDGE - _front(d), still, facing_ok,
				STAND_TICKS, dist(d), rudy().global_position.x],
			"it should keep chasing up to the edge and stop there, not stop early")
	finish()


## The x of its leading edge, on the side it faces.
func _front(s: Scorpion) -> float:
	return s.global_position.x + s.facing * box_half_width(s)
