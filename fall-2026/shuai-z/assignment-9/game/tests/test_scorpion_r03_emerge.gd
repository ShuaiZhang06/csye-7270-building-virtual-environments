extends "res://tests/scorpion_rule_test.gd"
## R3 (CHANGE-BRIEF.md section 4.2): EMERGING is the tell. It lasts 24 ticks,
## harmless and untouchable, then becomes CHASING.
##   scripts/run-test.sh test_scorpion_r03_emerge.tscn 60
##
## Rudy wakes scorpion A by walking right. On A's first EMERGING tick he is
## placed 260 px above its spot (a fixture): he falls onto it and stands on it
## while it emerges. A fall onto it is not a stomp, and standing on it costs
## nothing, until its first CHASING tick.


func _ready() -> void:
	await start_main(DUNES, false)
	var a := scorpion("ScorpionA")
	if not await wake_by_walking(a, 240):
		abort("A did not wake while Rudy walked right (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return
	if a.state != Scorpion.State.EMERGING:
		abort("A woke into %s, not EMERGING" % s_name(a))
		return
	place(Vector2(a.global_position.x, GROUND_Y - 260.0), "260 px above scorpion A, on its first EMERGING tick")
	var hearts0 := rudy().hearts
	var hurt0 := sfx(&"hurt")
	var stomp0 := sfx(&"stomp")
	var emerging := 1 # this sample is its first EMERGING tick
	var on_it := 0
	var harmed := ""
	var lowest_vy := INF
	var next := ""
	for i in 40:
		await wait(1)
		var r := rudy()
		if a.state != Scorpion.State.EMERGING:
			next = s_name(a)
			break
		emerging += 1
		# Rudy's feet within its box: over its width, below its top.
		if absf(r.global_position.x - a.global_position.x) < box_half_width(a) and r.global_position.y > box_top(a):
			on_it += 1
		lowest_vy = minf(lowest_vy, r.velocity.y)
		if harmed == "" and (r.hearts != hearts0 or sfx(&"hurt") != hurt0 or sfx(&"stomp") != stomp0):
			harmed = "on EMERGING tick %d: hearts %d, hurt +%d, stomp +%d" % [emerging, r.hearts, sfx(&"hurt") - hurt0,
				sfx(&"stomp") - stomp0]
	check("R3.1", emerging == EMERGE_TICKS and next == "CHASING",
			"EMERGING lasts exactly 24 ticks, then A is CHASING",
			"EMERGING on %d ticks, then %s" % [emerging, next],
			"count the ticks in EMERGING from 0 on the tick it enters; it becomes CHASING when the count reaches 24")
	check("R3.2", on_it > 0 and harmed == "",
			"while EMERGING it is harmless, with Rudy standing on its spot",
			"Rudy's feet in its box on %d ticks; %s" % [on_it, "hearts, hurt and stomp unchanged" if harmed == "" else harmed],
			"only a CHASING scorpion hurts Rudy; the touch it senses must not count in EMERGING")
	check("R3.3", sfx(&"stomp") == stomp0 and lowest_vy >= 0.0,
			"a fall onto it while EMERGING is no stomp: no stomp sound and no bounce",
			"stomp +%d, Rudy's lowest velocity.y %.1f" % [sfx(&"stomp") - stomp0, lowest_vy],
			"only a CHASING scorpion can be stomped")
	var r := rudy()
	check("R3.4", next == "CHASING" and r.hearts == hearts0 - 1 and sfx(&"hurt") == hurt0 + 1,
			"on its first CHASING tick, Rudy still on its spot takes one hit",
			"%s; hearts %d -> %d, hurt +%d, Rudy %s" % [next, hearts0, r.hearts, sfx(&"hurt") - hurt0, mode_name()],
			"once CHASING, a touch from the side costs Rudy a hit, as the goblin's does")
	finish()
