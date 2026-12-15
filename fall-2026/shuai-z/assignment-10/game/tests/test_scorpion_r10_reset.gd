extends "res://tests/scorpion_rule_test.gd"
## R10 (CHANGE-BRIEF.md section 4.2): after any death, every scorpion is back
## where it started, alive, BURIED, with its RNG reseeded (GDD S-04, M-11).
##   scripts/run-test.sh test_scorpion_r10_reset.tscn 60
##
## Rudy wakes A and stands; A chases him to its territory's edge and defeats
## him in three hits. Its one chase drew its first give-up time. After the
## respawn every scorpion is at its start x, BURIED and visible (R10.1). Rudy
## wakes A again and runs away: A burrows on t0 + its first draw again, not
## its second, so reset() reseeded it (R10.2; F8). For seed 1300 the first
## draw is 76 ticks and the second 90.


func _ready() -> void:
	await start_main(DUNES, false)
	var a := scorpion("ScorpionA")
	var n1 := expected_give_up(a.rng_seed, 1)
	var n2 := expected_give_up(a.rng_seed, 2)
	if n1 == n2:
		abort("A's seed %d draws %d twice: the test could not tell a reseed from none" % [a.rng_seed, n1])
		return
	var hurt0 := sfx(&"hurt")
	if not await wake_by_walking(a, 240):
		abort("A did not wake (state %s)" % s_name(a))
		return
	var chased_to := a.global_position.x
	var dying := false
	for i in 900:
		chased_to = minf(chased_to, a.global_position.x)
		if main.state == Main.State.DYING:
			dying = true
			break
		await wait(1)
	if not dying:
		abort("A did not defeat Rudy (hearts %d, A %s, %.1f px away)" % [rudy().hearts, s_name(a), dist(a)])
		return
	var hits := sfx(&"hurt") - hurt0
	if not await until(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 300):
		abort("Rudy did not get back up after the defeat (state %s, Rudy %s)" % [state_name(), mode_name()])
		return
	await wait(2)

	# R10.1 Every scorpion back at its start, BURIED and visible.
	var back := []
	var all_back := true
	for s in scorpions():
		back.append("%s %s at %.0f%s" % [s.name, s_name(s), s.global_position.x, "" if s.visible else " hidden"])
		all_back = all_back and s.state == Scorpion.State.BURIED and s.visible \
				and is_equal_approx(s.global_position.x, SCORPION_STARTS.get(String(s.name), -1.0))
	check("R10.1", hits == 3 and chased_to < SCORPION_STARTS["ScorpionA"] and all_back and back.size() == 4,
			"after A chased Rudy to x %.0f and defeated him, every scorpion is back at its start, BURIED and visible" % chased_to,
			"%d hits; %s" % [hits, ", ".join(back)],
			"Main calls reset() on every child of the level's Enemies: start x, start state, visible")

	# R10.2 A's next chase gives up on its first draw again.
	if not await wake_by_walking(a, 240) or not await until(func() -> bool: return a.state == Scorpion.State.CHASING, 40):
		abort("A did not wake and start chasing after the respawn (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return
	print("INPUT: A held from A's first CHASING tick after the respawn until it burrows")
	key(KEY_A, true)
	var tick := 0
	var t0 := -1
	var burrow := -1
	for i in 300:
		await wait(1)
		tick += 1
		if a.state == Scorpion.State.BURROWING:
			burrow = tick
			break
		if t0 < 0 and dist(a) > LOSE_RADIUS:
			t0 = tick
		elif t0 >= 0 and dist(a) <= LOSE_RADIUS:
			t0 = -1
	key(KEY_A, false)
	print("TICKS: R10.2 A seed %d, first draw %d, second %d, t0 %d, BURROWING at %d" % [a.rng_seed, n1, n2, t0, burrow])
	check("R10.2", t0 >= 0 and burrow == t0 + n1,
			"after the reset, A's next chase gives up on its first draw again (%d ticks), not its second (%d)" % [n1, n2],
			"t0 %d, BURROWING at %s (t0 + %s)" % [t0, str(burrow) if burrow >= 0 else "never",
				str(burrow - t0) if burrow >= 0 and t0 >= 0 else "-"],
			"reset() must seed the scorpion's RNG again with rng_seed, so every life replays the same draws")
	finish()
