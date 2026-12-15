extends "res://tests/scorpion_rule_test.gd"
## R2 (CHANGE-BRIEF.md section 4.2): BURIED -> EMERGING on the first tick that
## Rudy, in play, is within 250 px.
##   scripts/run-test.sh test_scorpion_r02_wake.tscn 60
##
## Rudy walks right from the start by input alone. Each sample comes after both
## the scorpion and Rudy have moved, and the scorpion reads where Rudy was at
## the end of the previous tick. So if tick t0 is the first sample with Rudy
## within 250 px, A must be BURIED up to t0 and EMERGING on t0 + 1.


func _ready() -> void:
	await start_main(DUNES, false)
	var a := scorpion("ScorpionA")
	var others: Array[Scorpion] = [scorpion("ScorpionB"), scorpion("ScorpionC"), scorpion("ScorpionD")]
	var t := 0
	var t0 := -1
	var d_before := INF
	var d_t0 := INF
	var early := ""
	var after := ""
	var others_woke := ""
	var d_prev := dist(a)
	key(KEY_D, true)
	for i in 240:
		await wait(1)
		t += 1
		var d := dist(a)
		for s in others:
			if s.state != Scorpion.State.BURIED and others_woke == "":
				others_woke = "%s %s at tick %d" % [s.name, s_name(s), t]
		if t0 < 0:
			if a.state != Scorpion.State.BURIED:
				early = "%s on tick %d with Rudy %.1f px away (%.1f the tick before)" % [s_name(a), t, d, d_prev]
				break
			if d <= WAKE_RADIUS:
				t0 = t
				d_before = d_prev
				d_t0 = d
		else:
			after = s_name(a)
			break
		d_prev = d
	key(KEY_D, false)
	check("R2.1", early == "" and t0 > 0,
			"A stays BURIED while Rudy is farther than 250 px",
			("BURIED on ticks 1-%d" % t0) if early == "" else early,
			"it must not wake before Rudy is within SENSE_RADIUS (250 px)")
	check("R2.2", t0 > 0 and after == "EMERGING",
			"A turns EMERGING on the tick after the first sample with Rudy within 250 px",
			"Rudy %.1f px away at tick %d and %.1f px at tick %d; A BURIED at %d, %s at %d" % [
				d_before, t0 - 1, d_t0, t0, t0, after, t0 + 1],
			"it decides on the distance it sensed this tick, which is where Rudy was at the end of the last one")
	await wait(3)
	check("R2.3", others_woke == "",
			"B, C and D, far away, stay BURIED",
			"none woke" if others_woke == "" else others_woke,
			"each scorpion senses its own distance to Rudy")
	finish()
