extends "res://tests/scorpion_rule_test.gd"
## R6 (CHANGE-BRIEF.md section 4.2): hysteresis. While Rudy is farther than
## the 250 px sense radius but within the 450 px lose radius, a chase goes on
## with no state change; the same distance does not wake a buried scorpion.
##   scripts/run-test.sh test_scorpion_r06_hysteresis.tscn 60
##
## Two parts, each on a fresh stretch, Rudy moved by input:
## 1. Rudy wakes A by walking. Once it chases, he keeps between 330 and about
##    390 px from it for 2 s: he runs left while it is closer than 330 px and
##    stops once it is farther than 370 (distance printed every 0.5 s). A stays
##    CHASING on every tick (R6.1).
## 2. Rudy placed 350 px from a buried A (a fixture), standing in play: A stays
##    BURIED for 2 s (R6.2). My learner challenge 2 (CHANGE-BRIEF.md section 7)
##    asks a learner to predict both cases at 350 px.

const BAND_LO := 330.0 ## px: closer than this, Rudy runs away
const BAND_HI := 370.0 ## px: farther than this, he stops
const WINDOW := 120 ## ticks, 2 s


func _ready() -> void:
	await _chasing_in_band()
	if aborted:
		return
	await _buried_at_350()
	if aborted:
		return
	finish()


func _chasing_in_band() -> void:
	await start_main(DUNES, false)
	var a := scorpion("ScorpionA")
	if not await wake_by_walking(a, 240) or not await until(func() -> bool: return a.state == Scorpion.State.CHASING, 40):
		abort("A did not wake and start chasing (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return
	# Into the band: run left until A is BAND_LO away.
	if not await hold_until(KEY_A, func() -> bool: return dist(a) >= BAND_LO, 60):
		abort("Rudy did not get %.0f px from A (%.1f px)" % [BAND_LO, dist(a)])
		return
	print("INPUT: A held while A is closer than %.0f px, released once it is farther than %.0f px" % [BAND_LO, BAND_HI])
	var lo := INF
	var hi := -INF
	var chasing := 0
	var first_other := ""
	var running := false
	for i in WINDOW:
		var d := dist(a)
		if d < BAND_LO and not running:
			key(KEY_A, true)
			running = true
		elif d > BAND_HI and running:
			key(KEY_A, false)
			running = false
		await wait(1)
		d = dist(a)
		lo = minf(lo, d)
		hi = maxf(hi, d)
		if a.state == Scorpion.State.CHASING:
			chasing += 1
		elif first_other == "":
			first_other = "; %s at tick %d, %.1f px away" % [s_name(a), i + 1, d]
		if (i + 1) % 30 == 0:
			print("DISTANCE: tick %d, %.1f px, A %s at x %.1f" % [i + 1, d, s_name(a), a.global_position.x])
	key(KEY_A, false)
	if lo <= WAKE_RADIUS or hi > LOSE_RADIUS:
		abort("the test did not keep Rudy between %.0f and %.0f px (%.1f to %.1f)" % [WAKE_RADIUS, LOSE_RADIUS, lo, hi])
		return
	check("R6.1", chasing == WINDOW,
			"with Rudy between 250 and 450 px for 2 s, a chasing A stays CHASING on every tick",
			"CHASING on %d of %d ticks, Rudy %.1f to %.1f px away%s" % [chasing, WINDOW, lo, hi, first_other],
			"a chase ends only when Rudy is beyond the lose radius (450 px), not the wake radius (250 px): two distances, one for each way")


func _buried_at_350() -> void:
	await fresh_main(DUNES, false)
	var a := scorpion("ScorpionA")
	place(Vector2(SCORPION_STARTS["ScorpionA"] - 350.0, GROUND_Y), "350 px left of the buried A, in play")
	var buried := 0
	var lo := INF
	var hi := -INF
	for i in WINDOW:
		await wait(1)
		lo = minf(lo, dist(a))
		hi = maxf(hi, dist(a))
		if a.state == Scorpion.State.BURIED:
			buried += 1
	check("R6.2", buried == WINDOW and rudy().mode == Rudy.Mode.PLAY,
			"with Rudy standing 350 px away in play for 2 s, a buried A stays BURIED",
			"BURIED on %d of %d ticks, Rudy %.1f to %.1f px away, Rudy %s" % [buried, WINDOW, lo, hi, mode_name()],
			"a buried scorpion wakes only within the wake radius (250 px); 450 px is for ending a chase")
