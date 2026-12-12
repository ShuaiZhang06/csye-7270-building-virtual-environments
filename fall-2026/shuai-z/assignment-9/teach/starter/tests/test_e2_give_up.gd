extends "res://tests/exercise_check.gd"
## E2 · Chase and give up (objective O2; CHANGE-BRIEF.md section 6).
##
## Scene: scenes/e2_give_up.tscn. The scorpion starts CHASING at x 600 with
## its seed set in the scene; Rudy starts in play, 350 px to its right.
## The check works out this chase's give-up time from the seed, then:
## E2.1 Rudy keeps between 250 and 450 px for 2 s (120 ticks), running from it
##      when it comes nearer than 330 px and stopping when he is farther than
##      370: it keeps CHASING.
## E2.2 Rudy goes beyond 450 px for 30 ticks in a row, comes back within
##      400 px, and goes out again: it keeps CHASING while his time beyond
##      450 px in a row is shorter than the give-up time, so the second time
##      out counts from zero.
## E2.3 Rudy stays out: it enters BURROWING on the tick his time beyond 450 px
##      in a row reaches the give-up time.
## Every stage prints the distances it saw.

const FIRST_OUT := 30 ## ticks Rudy stays beyond 450 px the first time


func _ready() -> void:
	header("E2 - chase and give up (O2)", "test_e2_give_up.tscn")
	if not await start("res://scenes/e2_give_up.tscn"):
		return
	var s := scorpion()
	var r := rudy()
	if s.state != Scorpion.State.CHASING or not r.is_in_play() or r.global_position.x <= s.global_position.x:
		abort("e2_give_up.tscn should start with the scorpion CHASING and Rudy in play to its right; it starts %s, Rudy %s at x %.0f" % [
				state_name(s), "in play" if r.is_in_play() else "waiting", r.global_position.x])
		return
	var n := expected_give_up(s.rng_seed, 1)
	print("SEED: the scorpion's rng_seed is %d, so this chase gives up after %d ticks (%.2f s) beyond 450 px in a row" % [s.rng_seed, n, float(n) / TICKS_PER_S])
	if not await _keep_in_between(s, r):
		check("E2.2", false, "the second time beyond 450 px counts from zero", "not measured", "The chase ended in E2.1; make E2.1 pass first.")
		check("E2.3", false, "enters BURROWING when the time beyond 450 px in a row reaches the give-up time", "not measured", "The chase ended in E2.1; make E2.1 pass first.")
		finish()
		return
	await _out_back_out(s, n)
	finish()


## E2.1. Returns whether the scorpion was still CHASING at the end.
func _keep_in_between(s: Scorpion, r: StandIn) -> bool:
	print("INPUT: for 120 ticks, D held while Rudy is nearer than 330 px and released once he is farther than 370 px")
	var holding := false
	var lo := INF
	var hi := 0.0
	var left := ""
	for i in 120:
		var now := s.global_position.distance_to(r.global_position)
		if now < 330.0 and not holding:
			key(KEY_D, true)
			holding = true
		elif now > 370.0 and holding:
			key(KEY_D, false)
			holding = false
		await step()
		var d := sensed()
		lo = minf(lo, d)
		hi = maxf(hi, d)
		if left == "" and s.state != Scorpion.State.CHASING:
			left = "%s on tick %d, Rudy %.1f px away" % [state_name(s), tick, d]
	if holding:
		key(KEY_D, false)
	if left == "" and (lo <= WAKE_RADIUS or hi > LOSE_RADIUS):
		abort("the drive did not keep Rudy between 250 and 450 px (%.1f to %.1f px)" % [lo, hi])
		return false
	check("E2.1", left == "", "keeps CHASING while Rudy stays between 250 and 450 px for 2 s (120 ticks)",
			"Rudy %.1f to %.1f px away; %s" % [lo, hi, "CHASING on all 120 ticks" if left == "" else left],
			"Rudy stayed between 250 and 450 px, but the scorpion stopped chasing. A chase that has begun goes on until Rudy has been beyond 450 px (LOSE_RADIUS) for the give-up time; 250 px only decides when a buried scorpion wakes.")
	return left == ""


## E2.2 and E2.3.
func _out_back_out(s: Scorpion, n: int) -> void:
	var run := 0 ## ticks in a row Rudy has been beyond 450 px, as the scorpion sensed him
	var ended := {} ## where the chase ended: stage, tick, run, distance, state

	print("INPUT: D held until Rudy has been beyond 450 px for %d ticks in a row" % FIRST_OUT)
	key(KEY_D, true)
	var out1_far := 0.0
	for i in 300:
		await step()
		var d := sensed()
		run = run + 1 if d > LOSE_RADIUS else 0
		out1_far = maxf(out1_far, d)
		if s.state != Scorpion.State.CHASING:
			ended = {"stage": "first time out", "tick": tick, "run": run, "d": d, "state": state_name(s)}
			break
		if run >= FIRST_OUT:
			break
	key(KEY_D, false)
	var out1 := run

	var back := 0
	var back_near := INF
	var back_ran := ended.is_empty()
	if back_ran:
		print("INPUT: A held until Rudy is back within 400 px")
		key(KEY_A, true)
		for i in 300:
			await step()
			var d := sensed()
			run = run + 1 if d > LOSE_RADIUS else 0
			if d <= LOSE_RADIUS:
				back += 1
				back_near = minf(back_near, d)
			if s.state != Scorpion.State.CHASING:
				ended = {"stage": "coming back", "tick": tick, "run": run, "d": d, "state": state_name(s)}
				break
			if d <= 400.0:
				break
		key(KEY_A, false)

	var longest := 0 ## the longest run of the second time out while it was still CHASING
	var out2_far := 0.0
	if ended.is_empty():
		print("INPUT: D held, Rudy runs out beyond 450 px again and stays out")
		key(KEY_D, true)
		for i in n + 300:
			await step()
			var d := sensed()
			run = run + 1 if d > LOSE_RADIUS else 0
			if d <= LOSE_RADIUS:
				back += 1
				back_near = minf(back_near, d)
			out2_far = maxf(out2_far, d)
			if s.state != Scorpion.State.CHASING:
				ended = {"stage": "second time out", "tick": tick, "run": run, "d": d, "state": state_name(s)}
				break
			longest = run
			if run >= n + 30:
				break
		key(KEY_D, false)

	# E2.2: still CHASING on every tick whose run is shorter than n.
	var early: bool = not ended.is_empty() and ended.run < n
	var parts: Array[String] = ["first time out: %s in a row, up to %.0f px" % [plural(out1), out1_far]]
	if back_ran:
		parts.append("back within 450 px for %s, down to %.0f px" % [plural(back), back_near])
	if not early:
		var chasing_to: int = longest if ended.is_empty() else ended.run - 1
		parts.append("second time out: CHASING on every tick up to %s in a row" % plural(chasing_to))
	else:
		parts.append("%s on tick %d (%s), after %s in a row beyond 450 px, Rudy %.0f px away" % [ended.state, ended.tick, ended.stage, plural(ended.run), ended.d])
	var measured := "; ".join(parts)
	var hint := ""
	if early and ended.stage == "second time out":
		hint = "Rudy came back within 450 px and left again, and the scorpion entered BURROWING early (after %s in a row beyond 450 px; the seed gives %d). Check whether the out-of-range timer is reset to zero when he comes back within range." % [plural(ended.run), n]
		if ended.state != "BURROWING":
			hint = "The scorpion left CHASING for %s after %s in a row beyond 450 px; a chase gives up only after %d (the seed's give-up time), and into BURROWING." % [ended.state, plural(ended.run), n]
	elif early:
		hint = "The scorpion left CHASING for %s during the %s, after only %s in a row beyond 450 px; the seed gives %d. Check the comparison with give_up_ticks: it is in physics ticks, drawn when the chase began." % [ended.state, ended.stage, plural(ended.run), n]
	check("E2.2", not early, "after Rudy goes out for %d ticks, comes back and goes out again, the second time out counts from zero: CHASING while it is shorter than %d ticks" % [FIRST_OUT, n],
			measured, hint)

	# E2.3: BURROWING on the tick the run reaches n.
	var on_time: bool = not ended.is_empty() and ended.run == n and ended.state == "BURROWING" and ended.stage == "second time out"
	var measured3 := ""
	var hint3 := ""
	if early:
		measured3 = "not reached: it left CHASING after %s in a row" % plural(ended.run)
		hint3 = "The chase ended before Rudy's time beyond 450 px reached the give-up time; see E2.2."
	elif ended.is_empty():
		measured3 = "still CHASING after %s in a row beyond 450 px (up to %.0f px); the seed's give-up time is %d" % [plural(longest), out2_far, n]
		hint3 = "Rudy has been beyond 450 px for %d ticks in a row, this chase's give-up time, but the scorpion is still CHASING. A chase must end in BURROWING on the tick Rudy's time beyond 450 px in a row reaches give_up_ticks." % n
	else:
		measured3 = "%s on tick %d, after %s in a row beyond 450 px (Rudy %.0f px away); the seed's give-up time is %d" % [ended.state, ended.tick, plural(ended.run), ended.d, n]
		if ended.state != "BURROWING":
			hint3 = "The scorpion left CHASING for %s; a chase that gives up enters BURROWING." % ended.state
		else:
			hint3 = "It entered BURROWING %s later than the seed's give-up time. On the tick Rudy's time beyond 450 px in a row reaches give_up_ticks, the scorpion should already be BURROWING." % plural(ended.run - n)
	check("E2.3", on_time, "enters BURROWING on the tick Rudy's time beyond 450 px in a row reaches the give-up time (%d ticks)" % n,
			measured3, hint3)
