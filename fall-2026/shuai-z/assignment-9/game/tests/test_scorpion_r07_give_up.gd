extends "res://tests/scorpion_rule_test.gd"
## R7 (CHANGE-BRIEF.md section 4.2): CHASING -> BURROWING once Rudy has stayed
## beyond the 450 px lose radius for the give-up time, 1.0 s plus 0-0.5 s drawn
## from the scorpion's own RandomNumberGenerator, seeded from its rng_seed.
## Coming back within 450 px resets that timer.
##   scripts/run-test.sh test_scorpion_r07_give_up.tscn 60
##
## The test works the give-up time out from the seed itself
## (expected_give_up() in the base); it never reads the scorpion's timer.
## "t0" is the first tick the test sees Rudy beyond 450 px, in the unbroken
## stretch out that ends in the burrow. The scorpion senses
## where Rudy was at the end of the previous tick, so on that test tick it
## counts nothing yet; it burrows on exactly t0 + N.
##
## Three parts, each on a fresh stretch, Rudy moved by input:
## 1. Rudy wakes A, then runs left and away: BURROWING on exactly t0 + N, its
##    first draw, and CHASING on every tick before (R7.1).
## 2. Rudy wakes A, runs out for 20 ticks, comes back within 450 px, then runs
##    out again from t0': no BURROWING before, and BURROWING on exactly t0' + N,
##    so the timer started again from zero (R7.2; F7).
## 3. S3: Rudy, placed between B and C (a fixture), wakes both, runs left,
##    jumping over B while it emerges, and stops past their reach. B and C,
##    with different seeds, each burrow on its own t0 + N, and on different
##    ticks (R7.3). (Running right instead woke D, which surfaced under him.)
##
## Each part prints a "TICKS:" line. The brief asks for the same ticks in three
## fresh processes (F8): the scene is run three times and those lines compared
## (TEST-REPORT.md, step 4b).

const OUT_FIRST := 20 ## ticks Rudy stays out before he comes back, in part 2
const BACK_TO := 400.0 ## px: in part 2, he comes back until A is this close


func _ready() -> void:
	await _give_up()
	if aborted:
		return
	await _come_back()
	if aborted:
		return
	await _two_seeds()
	if aborted:
		return
	finish()


func _give_up() -> void:
	await start_main(DUNES, false)
	var a := scorpion("ScorpionA")
	var n := expected_give_up(a.rng_seed, 1)
	if not await wake_by_walking(a, 240) or not await until(func() -> bool: return a.state == Scorpion.State.CHASING, 40):
		abort("A did not wake and start chasing (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return
	print("INPUT: A held from A's first CHASING tick until it burrows")
	key(KEY_A, true)
	var tick := 0
	var t0 := -1
	var burrow := -1
	var before := ""
	var back_in := ""
	for i in 300:
		await wait(1)
		tick += 1
		if t0 < 0 and dist(a) > LOSE_RADIUS:
			t0 = tick
		if a.state == Scorpion.State.BURROWING:
			burrow = tick
			break
		if a.state != Scorpion.State.CHASING and before == "":
			before = "; %s at tick %d" % [s_name(a), tick]
		if t0 >= 0 and dist(a) <= LOSE_RADIUS and back_in == "":
			back_in = "; Rudy back within 450 px at tick %d" % tick
	key(KEY_A, false)
	print("TICKS: R7.1 A seed %d, N %d, t0 %d, BURROWING at %d, frame %d" % [a.rng_seed, n, t0, burrow, _frames])
	check("R7.1", t0 >= 0 and burrow == t0 + n and before == "" and back_in == "",
			"with Rudy beyond 450 px from t0, A chases until it burrows on exactly t0 + N (N from its seed)",
			"seed %d gives N %d; t0 %d, BURROWING at %s (t0 + %s), A at x %.1f, %.1f px away%s%s" % [a.rng_seed, n, t0,
				str(burrow) if burrow >= 0 else "never", str(burrow - t0) if burrow >= 0 and t0 >= 0 else "-",
				a.global_position.x, dist(a), before, back_in],
			"count ticks while Rudy is beyond the lose radius and burrow when the count reaches this chase's give-up ticks, drawn on entry to CHASING from the scorpion's own seeded RNG")


func _come_back() -> void:
	await fresh_main(DUNES, false)
	var a := scorpion("ScorpionA")
	var n := expected_give_up(a.rng_seed, 1)
	if not await wake_by_walking(a, 240) or not await until(func() -> bool: return a.state == Scorpion.State.CHASING, 40):
		abort("A did not wake and start chasing (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return
	var tick := 0
	var early := ""
	var out_first := 0
	var in_between := 0
	# Out: run left until beyond 450 px, and OUT_FIRST ticks more.
	print("INPUT: A held until A is %d ticks beyond 450 px, then D until it is within %.0f px, then A again" % [
			OUT_FIRST, BACK_TO])
	key(KEY_A, true)
	var phase := "out"
	var t0b := -1
	var burrow := -1
	for i in 400:
		await wait(1)
		tick += 1
		var d := dist(a)
		if a.state == Scorpion.State.BURROWING:
			burrow = tick
			if phase != "out again" and early == "":
				early = "; BURROWING at tick %d, while %s" % [tick, phase]
			break
		match phase:
			"out":
				if d > LOSE_RADIUS:
					out_first += 1
					if out_first >= OUT_FIRST:
						key(KEY_A, false)
						key(KEY_D, true)
						phase = "coming back"
			"coming back":
				if d > LOSE_RADIUS:
					out_first += 1
				else:
					in_between += 1
				if d <= BACK_TO:
					key(KEY_D, false)
					key(KEY_A, true)
					phase = "back in"
			"back in":
				if d > LOSE_RADIUS:
					t0b = tick
					phase = "out again"
				else:
					in_between += 1
	key(KEY_A, false)
	key(KEY_D, false)
	if out_first >= n:
		abort("Rudy was out for %d ticks the first time, not fewer than N %d: the test proves nothing" % [out_first, n])
		return
	print("TICKS: R7.2 A seed %d, N %d, out %d ticks, in %d ticks, t0' %d, BURROWING at %d, frame %d" % [a.rng_seed, n,
			out_first, in_between, t0b, burrow, _frames])
	check("R7.2", early == "" and t0b >= 0 and burrow == t0b + n,
			"out for %d ticks, back within 450 px, then out again from t0': A burrows on exactly t0' + N, not before" % out_first,
			"N %d; out %d ticks, within 450 px for %d ticks, t0' %d, BURROWING at %s (t0' + %s)%s" % [n, out_first,
				in_between, t0b, str(burrow) if burrow >= 0 else "never",
				str(burrow - t0b) if burrow >= 0 and t0b >= 0 else "-", early],
			"when Rudy comes back within 450 px, set the out-of-range count back to zero; pausing it adds the two times together")


func _two_seeds() -> void:
	await fresh_main(DUNES, false)
	var b := scorpion("ScorpionB")
	var c := scorpion("ScorpionC")
	var nb := expected_give_up(b.rng_seed, 1)
	var nc := expected_give_up(c.rng_seed, 1)
	var hurt0 := sfx(&"hurt")
	place(Vector2(3080, GROUND_Y), "between B (2900) and C (3200), within 250 px of both")
	# He runs left and jumps over B while it is still emerging, then runs on
	# until he is past both territories' reach, and stops short of A's.
	print("INPUT: A held; Space at x <= 3000; A released at x <= 2120")
	key(KEY_A, true)
	var tick := 0
	var t0 := {b: -1, c: -1} ## the first tick of the current stretch beyond 450 px
	var returns := {b: 0, c: 0} ## times Rudy came back within 450 px after a stretch out
	var burrow := {b: -1, c: -1}
	var before := ""
	var jumped := false
	var running := true
	for i in 300:
		await wait(1)
		tick += 1
		var r := rudy()
		if not jumped and r.global_position.x <= 3000.0 and r.is_on_floor():
			key(KEY_SPACE, true)
			jumped = true
		elif jumped and r.is_on_floor():
			key(KEY_SPACE, false)
		if running and r.global_position.x <= 2120.0:
			key(KEY_A, false)
			running = false
		for s: Scorpion in [b, c]:
			if burrow[s] >= 0:
				continue
			if s.state == Scorpion.State.BURROWING:
				burrow[s] = tick
				continue
			if t0[s] >= 0 and s.state != Scorpion.State.CHASING and before == "":
				before = "; %s %s at tick %d" % [s.name, s_name(s), tick]
			# Mid-jump he can be beyond 450 px of a scorpion and back within it
			# when he lands: only the last unbroken stretch out counts.
			if s.state == Scorpion.State.CHASING and dist(s) > LOSE_RADIUS:
				if t0[s] < 0:
					t0[s] = tick
			elif t0[s] >= 0:
				t0[s] = -1
				returns[s] += 1
		if burrow[b] >= 0 and burrow[c] >= 0:
			break
	key(KEY_A, false)
	key(KEY_SPACE, false)
	if sfx(&"hurt") != hurt0 or rudy().mode != Rudy.Mode.PLAY:
		abort("Rudy was hit on the way (hurt +%d, Rudy %s at x %.1f): the scenario did not run clean" % [
				sfx(&"hurt") - hurt0, mode_name(), rudy().global_position.x])
		return
	print("TICKS: R7.3 B seed %d N %d t0 %d BURROWING at %d; C seed %d N %d t0 %d BURROWING at %d; frame %d" % [
			b.rng_seed, nb, t0[b], burrow[b], c.rng_seed, nc, t0[c], burrow[c], _frames])
	print("RETURNS: Rudy came back within 450 px of B %d times and of C %d times before the stretch that counted" % [
			returns[b], returns[c]])
	check("R7.3", nb != nc and t0[b] >= 0 and t0[c] >= 0 and burrow[b] == t0[b] + nb and burrow[c] == t0[c] + nc
			and burrow[b] != burrow[c] and before == "",
			"B and C, seeded differently, each burrow on its own t0 + N, on different ticks",
			"B: seed %d, N %d, t0 %d, BURROWING at %d (t0 + %d) at x %.1f; C: seed %d, N %d, t0 %d, BURROWING at %d (t0 + %d) at x %.1f; Rudy at x %.1f, no hit%s" % [
				b.rng_seed, nb, t0[b], burrow[b], burrow[b] - t0[b], b.global_position.x, c.rng_seed, nc, t0[c],
				burrow[c], burrow[c] - t0[c], c.global_position.x, rudy().global_position.x, before],
			"each scorpion draws from its own RandomNumberGenerator, seeded from its own rng_seed; a shared RNG or one seed for all puts them in step")
