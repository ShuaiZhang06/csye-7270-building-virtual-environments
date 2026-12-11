extends "res://tests/scorpion_rule_test.gd"
## R15 (CHANGE-BRIEF.md, Revision 3): a scorpion never chases beyond its
## territory, its start x +- 300 px. At the territory's edge it stops and waits
## in CHASING, facing Rudy, as at a ledge. Every scorpion's territory is its own.
##   scripts/run-test.sh test_scorpion_r15_territory.tscn 60
##
## Added after my playtest of step 4a, where B, C and D chased Rudy to the
## gap's edge, stacked there, and moved on together (TEST-REPORT.md, "Human
## check for 4a").
##
## Two parts, each on a fresh stretch:
## 1. Rudy wakes A by walking, then runs left past A's territory and stops.
##    A never goes below x 1000 (R15.1, which also catches F11, a check on the
##    position before the step that lets it creep past by a step per tick), and
##    waits there, CHASING and facing him, for 60 ticks (R15.2). He stops about
##    350 px from it, inside the 450 px lose radius, so the give-up of step 4b
##    does not end the chase.
## 2. Rudy, placed between B and C (a fixture), wakes both and runs right past
##    C's territory. B stops at 3200 and C at 3500, 300 px apart, and neither
##    leaves its own territory on any tick (R15.3).

const TERRITORY := 300.0 ## R15: px either side of a scorpion's start (the brief's number, not the script's)
const HOLD := 60 ## ticks it must wait at the edge
const SETTLE := 200 ## ticks allowed to reach the edge once Rudy has stopped

# Watched on every tick. Members, not lambda captures: a lambda that assigns a
# captured local does not change the outer variable.
var _lowest := INF
var _out := ""
var _watched: Array[Scorpion] = []


func _ready() -> void:
	await _left_edge()
	if aborted:
		return
	await _two_territories()
	if aborted:
		return
	finish()


func _left_edge() -> void:
	await start_main(DUNES, false)
	var a := scorpion("ScorpionA")
	var lo := SCORPION_STARTS["ScorpionA"] - TERRITORY
	if not await wake_by_walking(a, 240):
		abort("A did not wake while Rudy walked right (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return
	_lowest = a.global_position.x
	_watched = [a]

	# Rudy runs left until he is well past A's left edge, then stops.
	key(KEY_A, true)
	print("INPUT: A held until Rudy is left of x 680")
	for i in 120:
		if rudy().global_position.x <= 680.0:
			break
		await wait(1)
		_watch()
	key(KEY_A, false)
	if rudy().global_position.x > 680.0:
		abort("Rudy did not run left past x 680 (at %.1f)" % rudy().global_position.x)
		return

	# A comes after him as far as its territory lets it.
	for i in SETTLE:
		if a.global_position.x <= lo + 0.5 and absf(rudy().velocity.x) < 1.0:
			break
		await wait(1)
		_watch()
	var reached := a.global_position.x

	# R15.2 It waits at the edge: same x, CHASING, facing Rudy, for HOLD ticks.
	var waited := 0
	var bad := ""
	var hearts0 := rudy().hearts
	for i in HOLD:
		await wait(1)
		_watch()
		if absf(a.global_position.x - lo) < 0.01 and a.state == Scorpion.State.CHASING and a.facing == -1:
			waited += 1
		elif bad == "":
			bad = "; first miss at tick %d: x %.2f, %s, facing %d" % [i + 1, a.global_position.x, s_name(a), a.facing]

	# R15.1 Over the whole chase it never went below the edge.
	check("R15.1", _lowest >= lo - 0.01 and absf(reached - lo) < 0.5 and rudy().global_position.x < lo,
			"chasing a Rudy who ran left past its territory, A never goes below x %.0f (its start %.0f - %.0f)" % [lo,
				SCORPION_STARTS["ScorpionA"], TERRITORY],
			"lowest x %.2f, x when Rudy had stopped %.2f, Rudy at x %.1f" % [_lowest, reached, rudy().global_position.x],
			"clamp the step's target to start x +- the territory before the ground probe, and clamp the position after the step, not the one before it")
	check("R15.2", waited == HOLD and rudy().hearts == hearts0,
			"at its territory's edge A stops and waits, CHASING and facing Rudy, for %d ticks" % HOLD,
			"%d of %d ticks at x %.0f, %.1f px from Rudy, hearts %d -> %d%s" % [waited, HOLD, lo, dist(a), hearts0,
				rudy().hearts, bad],
			"at the edge it takes no step but stays in CHASING, facing him, as it does at a ledge (R5); the edge is no state change")


func _two_territories() -> void:
	await fresh_main(DUNES, false)
	var b := scorpion("ScorpionB")
	var c := scorpion("ScorpionC")
	var d := scorpion("ScorpionD")
	var b_lo := SCORPION_STARTS["ScorpionB"] - TERRITORY
	var b_hi := SCORPION_STARTS["ScorpionB"] + TERRITORY
	var c_lo := SCORPION_STARTS["ScorpionC"] - TERRITORY
	var c_hi := SCORPION_STARTS["ScorpionC"] + TERRITORY
	place(Vector2(3080, GROUND_Y), "between B (2900) and C (3200), within 250 px of both")
	_out = ""
	_watched = [b, c]

	# Rudy runs right past C's territory and stops short of D's sense radius.
	key(KEY_D, true)
	print("INPUT: D held until Rudy is right of x 3550")
	for i in 120:
		if rudy().global_position.x >= 3550.0:
			break
		await wait(1)
		_watch()
	key(KEY_D, false)
	if rudy().global_position.x < 3550.0:
		abort("Rudy did not run right past x 3550 (at %.1f)" % rudy().global_position.x)
		return
	if b.state == Scorpion.State.BURIED or c.state == Scorpion.State.BURIED:
		abort("B and C did not both wake (B %s, C %s)" % [s_name(b), s_name(c)])
		return

	for i in SETTLE:
		if absf(b.global_position.x - b_hi) < 0.5 and absf(c.global_position.x - c_hi) < 0.5 and absf(rudy().velocity.x) < 1.0:
			break
		await wait(1)
		_watch()

	# R15.3 Each stops at its own right edge, 300 px apart, and waits there.
	var waited := 0
	var hearts0 := rudy().hearts
	for i in HOLD:
		await wait(1)
		_watch()
		if absf(b.global_position.x - b_hi) < 0.01 and absf(c.global_position.x - c_hi) < 0.01 \
				and b.state == Scorpion.State.CHASING and c.state == Scorpion.State.CHASING and b.facing == 1 and c.facing == 1:
			waited += 1
	check("R15.3", _out == "" and waited == HOLD and rudy().hearts == hearts0,
			"chasing the same Rudy, B stops at x %.0f and C at x %.0f, each at its own territory's edge, and waits %d ticks" % [
				b_hi, c_hi, HOLD],
			"B at x %.2f %s, C at x %.2f %s, %.1f px apart, %d of %d ticks waiting; Rudy at x %.1f, hearts %d -> %d, D %s%s" % [
				b.global_position.x, s_name(b), c.global_position.x, s_name(c), c.global_position.x - b.global_position.x,
				waited, HOLD, rudy().global_position.x, hearts0, rudy().hearts, s_name(d), _out],
			"each scorpion keeps its own start x and clamps to it; a shared or missing territory lets them stack where Rudy is")


## Each watched scorpion: the lowest x so far, and the first tick it is outside
## its own start x +- TERRITORY.
func _watch() -> void:
	for s in _watched:
		var x := s.global_position.x
		var start: float = SCORPION_STARTS[String(s.name)]
		_lowest = minf(_lowest, x)
		if _out == "" and (x < start - TERRITORY - 0.01 or x > start + TERRITORY + 0.01):
			_out = "; %s left its territory at x %.2f" % [s.name, x]
