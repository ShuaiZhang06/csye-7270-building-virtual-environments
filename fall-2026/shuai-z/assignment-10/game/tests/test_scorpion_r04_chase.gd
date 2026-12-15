extends "res://tests/scorpion_rule_test.gd"
## R4 (CHANGE-BRIEF.md section 4.2): in CHASING it faces Rudy and moves along x
## toward him at 260 px/s, slower than his 560, so he can escape. A touch costs
## him a hit (his gear if he has it, otherwise a heart); a stomp from above
## defeats it and bounces him; one live sword cut defeats it (step 5).
##   scripts/run-test.sh test_scorpion_r04_chase.tscn 60
##
## Four parts, each on a fresh stretch, Rudy moved by input:
## 1. Rudy wakes A by walking and stands still; A chases (R4.1) and catches
##    him without gear (R4.3). The hit's knockback hop lands him back by A,
##    which follows him: that is no stomp (R4.6, added in step 4a after R14.6
##    found it).
## 2. Rudy wakes A and, once it chases, runs away left (R4.2).
## 3. Rudy wakes A, waits for it to come within 150 px, and jumps straight up:
##    a stomp (R4.4).
## 4. From a fixture left of the sword, Rudy walks right, picks it up and wakes
##    B; B catches him with gear (R4.5).
## 5. (step 5) The same start; once B chases within 100 px of him, Rudy swings
##    once with J: B is DEFEATED, with no stomp, no hit, and his sword kept
##    (R4.7).
##
## Until R15 (CHANGE-BRIEF.md, Revision 3) part 1 also ran R4.2, between R4.1
## and R4.3: Rudy ran left about 200 px before he stopped, and A followed him
## to below x 1000. A's territory now ends at x 1000, so R4.2 has a part of its
## own, where A starts the chase at 1300 and is still far from its edge while
## Rudy runs. No assertion changed.

const MEASURED := 20


func _ready() -> void:
	await _chase_and_touch()
	if aborted:
		return
	await _run_away()
	if aborted:
		return
	await _stomp()
	if aborted:
		return
	await _touch_with_gear()
	if aborted:
		return
	await _cut()
	if aborted:
		return
	finish()


func _chase_and_touch() -> void:
	await start_main(DUNES, false)
	var a := scorpion("ScorpionA")
	if not await wake_by_walking(a, 240) or not await until(func() -> bool: return a.state == Scorpion.State.CHASING, 40):
		abort("A did not wake and start chasing (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return

	# R4.1 Rudy stands still; every tick A steps 260/60 px toward him and faces him.
	var good := 0
	var lo := INF
	var hi := -INF
	var bad := ""
	var x_prev := a.global_position.x
	var rx_prev := rudy().global_position.x
	for i in MEASURED:
		await wait(1)
		var step := a.global_position.x - x_prev
		var toward := signf(rudy().global_position.x - a.global_position.x)
		lo = minf(lo, absf(step))
		hi = maxf(hi, absf(step))
		if absf(absf(step) - CHASE_STEP) <= 1.0 and signf(step) == toward and a.facing == int(toward) \
				and absf(rudy().global_position.x - rx_prev) < 0.01 and a.state == Scorpion.State.CHASING:
			good += 1
		elif bad == "":
			bad = "; first miss at tick %d: step %.3f, toward %d, facing %d, %s" % [i + 1, step, toward, a.facing, s_name(a)]
		x_prev = a.global_position.x
		rx_prev = rudy().global_position.x
	check("R4.1", good == MEASURED,
			"chasing a Rudy who stands still, A steps 260/60 px toward him every tick and faces him",
			"%d of %d ticks good, |step| %.3f to %.3f px (expected %.3f +- 1), %.1f px away at the end%s" % [
				good, MEASURED, lo, hi, CHASE_STEP, dist(a), bad],
			"in CHASING, face Rudy, then move SPEED * delta along x toward him")

	# R4.3 Rudy still stands; A catches him: a heart, as the goblin's touch costs.
	var hearts0 := rudy().hearts
	var hurt0 := sfx(&"hurt")
	var caught := await until(func() -> bool: return rudy().hearts != hearts0, 300)
	var r := rudy()
	check("R4.3", caught and r.hearts == hearts0 - 1 and sfx(&"hurt") == hurt0 + 1 and r.gear == Rudy.Gear.NONE
			and r.mode == Rudy.Mode.HURT,
			"A catches a standing Rudy without gear: one heart, one hurt sound, and he is knocked back",
			"hearts %d -> %d, hurt +%d, gear %s, Rudy %s, A %s" % [hearts0, r.hearts, sfx(&"hurt") - hurt0,
				Rudy.Gear.keys()[r.gear], mode_name(), s_name(a)],
			"a CHASING scorpion that touches Rudy from the side calls his take_hit()")

	# R4.6 The knockback's hop carries Rudy up and back down by A, which follows
	# him. His soles never get above its top, so it is no stomp.
	var stomp0 := sfx(&"stomp")
	var highest := INF
	var near := 0
	var states := {}
	for i in 60:
		await wait(1)
		highest = minf(highest, rudy().global_position.y)
		if absf(rudy().global_position.x - a.global_position.x) < box_half_width(a) + 20.0:
			near += 1
		states[s_name(a)] = true
	check("R4.6", states.keys() == ["CHASING"] and sfx(&"stomp") == stomp0 and near > 0,
			"Rudy's knockback hop, landing by the A that follows him, is no stomp: A keeps chasing",
			"his soles rose to y %.1f (A's top %.1f), within A's width on %d of 60 ticks, A %s, stomp +%d" % [highest,
				box_top(a), near, states.keys(), sfx(&"stomp") - stomp0],
			"a stomp needs his soles above its top before his last move (STOMP_MARGIN); a hop from inside its box is not one")


func _run_away() -> void:
	await fresh_main(DUNES, false)
	var a := scorpion("ScorpionA")
	if not await wake_by_walking(a, 240) or not await until(func() -> bool: return a.state == Scorpion.State.CHASING, 40):
		abort("A did not wake and start chasing (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return

	# R4.2 Rudy runs away left: once he is at full speed, the distance grows every tick.
	key(KEY_A, true)
	if not await until(func() -> bool: return rudy().velocity.x <= -rudy().run_speed + 1.0, 30):
		key(KEY_A, false)
		abort("Rudy did not reach full speed running left")
		return
	var grows := 0
	var d_prev := dist(a)
	var d_first := d_prev
	for i in MEASURED:
		await wait(1)
		var d := dist(a)
		if d > d_prev and a.state == Scorpion.State.CHASING and a.facing == -1:
			grows += 1
		d_prev = d
	key(KEY_A, false)
	check("R4.2", grows == MEASURED,
			"Rudy running away at 560 px/s gains on A, which follows facing left",
			"distance grew on %d of %d ticks, %.1f -> %.1f px; A %s at x %.1f, facing %d" % [grows, MEASURED, d_first,
				d_prev, s_name(a), a.global_position.x, a.facing],
			"it must chase slower than Rudy runs (260 < 560 px/s), so he can escape")


func _stomp() -> void:
	await fresh_main(DUNES, false)
	var a := scorpion("ScorpionA")
	if not await wake_by_walking(a, 240):
		abort("A did not wake (state %s)" % s_name(a))
		return
	var hearts0 := rudy().hearts
	var hurt0 := sfx(&"hurt")
	var stomp0 := sfx(&"stomp")
	var defeated := await stomp_by_jumping(a)
	var vy := rudy().velocity.y
	check("R4.4", defeated and sfx(&"stomp") == stomp0 + 1 and vy < 0.0 and rudy().hearts == hearts0
			and sfx(&"hurt") == hurt0,
			"Rudy jumps and comes down on a chasing A: it is DEFEATED, one stomp sound, and he bounces",
			"A %s, stomp +%d, Rudy's velocity.y %.1f on that tick, hearts %d -> %d, hurt +%d" % [s_name(a),
				sfx(&"stomp") - stomp0, vy, hearts0, rudy().hearts, sfx(&"hurt") - hurt0],
			"a touch while Rudy falls, with his soles above its top before his last move, is a stomp: DEFEATED, and bounce()")


func _touch_with_gear() -> void:
	await fresh_main(DUNES, false)
	var b := scorpion("ScorpionB")
	place(Vector2(1900, GROUND_Y), "left of the sword (2000), 600 px right of scorpion A, out of its reach")
	if not await wake_by_walking(b, 240):
		abort("B did not wake (state %s, %.1f px away)" % [s_name(b), dist(b)])
		return
	if rudy().gear != Rudy.Gear.SWORD:
		abort("Rudy walked past the sword without picking it up (gear %s)" % Rudy.Gear.keys()[rudy().gear])
		return
	var hearts0 := rudy().hearts
	var hurt0 := sfx(&"hurt")
	var caught := await until(func() -> bool: return rudy().gear != Rudy.Gear.SWORD, 300)
	var r := rudy()
	check("R4.5", caught and r.gear == Rudy.Gear.NONE and r.hearts == hearts0 and sfx(&"hurt") == hurt0 + 1,
			"B catches Rudy with the sword: he loses his gear, not a heart",
			"gear %s, hearts %d -> %d, hurt +%d, B %s, scorpion C %s" % [Rudy.Gear.keys()[r.gear], hearts0, r.hearts,
				sfx(&"hurt") - hurt0, s_name(b), s_name(scorpion("ScorpionC"))],
			"take_hit() takes his gear first; the scorpion only calls it")


func _cut() -> void:
	await fresh_main(DUNES, false)
	var b := scorpion("ScorpionB")
	if not await sword_and_wake_b():
		abort("Rudy did not wake B with the sword (B %s, gear %s)" % [s_name(b), Rudy.Gear.keys()[rudy().gear]])
		return
	var hearts0 := rudy().hearts
	var hurt0 := sfx(&"hurt")
	var stomp0 := sfx(&"stomp")
	var slash0 := sfx(&"slash")
	var dx := await swing_when_near(b, 100.0, 120)
	if dx < 0.0:
		abort("B did not chase within 100 px of Rudy (B %s, %.1f px away)" % [s_name(b), dist(b)])
		return
	var ticks := 0
	for i in 30:
		if b.state == Scorpion.State.DEFEATED:
			break
		await wait(1)
		ticks += 1
	var r := rudy()
	check("R4.7", b.state == Scorpion.State.DEFEATED and sfx(&"slash") == slash0 + 1 and sfx(&"stomp") == stomp0
			and sfx(&"hurt") == hurt0 and r.hearts == hearts0 and r.gear == Rudy.Gear.SWORD,
			"one swing of the sword at a chasing B, %.0f px away, defeats it: no stomp, no hit, the sword kept" % dx,
			"B %s %s ticks after the press, slash +%d, stomp +%d, hurt +%d, hearts %d -> %d, gear %s" % [s_name(b),
				str(ticks) if b.state == Scorpion.State.DEFEATED else "still not after 30", sfx(&"slash") - slash0,
				sfx(&"stomp") - stomp0, sfx(&"hurt") - hurt0, hearts0, r.hearts, Rudy.Gear.keys()[r.gear]],
			"Rudy's swing must call defeat(&\"slash\") on a Scorpion as on a Goblin, and its live box must reach the scorpion's shape")
