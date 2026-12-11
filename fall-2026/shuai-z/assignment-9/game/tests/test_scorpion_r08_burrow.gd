extends "res://tests/scorpion_rule_test.gd"
## R8 (CHANGE-BRIEF.md section 4.2): BURROWING lasts 0.4 s, 24 ticks, harmless
## and untouchable, then it is BURIED where it is. From there R2 applies again.
##   scripts/run-test.sh test_scorpion_r08_burrow.tscn 60
##
## Rudy wakes A and runs left until it gives up (R7), at its territory's left
## edge, x 1000. On its first BURROWING tick he is placed 150 px above it and
## 30 px to its right (a fixture), toward the inside of its territory, and
## falls onto it while it burrows: no hit, no stomp, no bounce (R8.2). A
## scorpion that went on chasing while it burrowed would step toward him. It
## burrows for exactly 24 ticks without moving, then is BURIED at that x
## (R8.1). Rudy is standing on it, in play, so on the next tick it is EMERGING
## again (R8.3).
## The sword's cut on a burrowing scorpion comes with step 5.

const DROP := 150.0 ## px above the scorpion's feet where Rudy is placed
const OFFSET := 30.0 ## px to its right, still over its box (half width 36, his radius 20)


func _ready() -> void:
	await start_main(DUNES, false)
	var a := scorpion("ScorpionA")
	if not await wake_by_walking(a, 240) or not await until(func() -> bool: return a.state == Scorpion.State.CHASING, 40):
		abort("A did not wake and start chasing (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return
	var x_last := a.global_position.x
	print("INPUT: A held until A burrows")
	key(KEY_A, true)
	var gave_up := false
	for i in 300:
		x_last = a.global_position.x
		await wait(1)
		if a.state == Scorpion.State.BURROWING:
			gave_up = true
			break
	key(KEY_A, false)
	if not gave_up:
		abort("A did not give up and burrow (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return

	var bx := a.global_position.x
	place(Vector2(bx + OFFSET, GROUND_Y - DROP), "%.0f px above A and %.0f px to its right, on its first BURROWING tick" % [
			DROP, OFFSET])
	var hearts0 := rudy().hearts
	var hurt0 := sfx(&"hurt")
	var stomp0 := sfx(&"stomp")
	var burrowing := 1 # the tick seen above
	var moved := absf(bx - x_last) > 0.001
	var on_it := 0
	var rose := false
	var after := ""
	for i in 60:
		if absf(rudy().global_position.x - a.global_position.x) < box_half_width(a) + 20.0 \
				and rudy().global_position.y >= box_top(a):
			on_it += 1
		var vy_before := rudy().velocity.y
		await wait(1)
		if rudy().velocity.y < 0.0 and vy_before >= 0.0:
			rose = true
		if absf(a.global_position.x - bx) > 0.001:
			moved = true
		if a.state == Scorpion.State.BURROWING:
			burrowing += 1
		else:
			after = s_name(a)
			break
	var buried_x := a.global_position.x
	check("R8.1", burrowing == BURROW_TICKS and after == "BURIED" and not moved and absf(buried_x - bx) < 0.001,
			"A burrows for exactly 24 ticks without moving, then is BURIED where it gave up",
			"BURROWING on %d ticks, then %s; x %.2f before, %.2f while burrowing, %.2f buried%s" % [burrowing, after,
				x_last, bx, buried_x, ", it moved" if moved else ""],
			"BURROWING counts its own 24 ticks and moves nothing; BURIED starts where it is, not at its start")
	check("R8.2", on_it > 0 and rudy().hearts == hearts0 and sfx(&"hurt") == hurt0 and sfx(&"stomp") == stomp0
			and not rose,
			"Rudy falling onto a burrowing A takes no hit, makes no stomp and does not bounce",
			"his feet in its box on %d ticks, hearts %d -> %d, hurt +%d, stomp +%d, bounced %s" % [on_it, hearts0,
				rudy().hearts, sfx(&"hurt") - hurt0, sfx(&"stomp") - stomp0, rose],
			"only a CHASING scorpion hurts Rudy or can be stomped; outside CHASING the touch it senses changes nothing")

	# R8.3 Buried again, with Rudy on it in play: it wakes on the next tick.
	await wait(1)
	check("R8.3", after == "BURIED" and a.state == Scorpion.State.EMERGING and dist(a) <= WAKE_RADIUS
			and rudy().mode == Rudy.Mode.PLAY,
			"buried again, with Rudy in play within 250 px, A is EMERGING on the next tick",
			"%s, then %s, Rudy %.1f px away, Rudy %s" % [after, s_name(a), dist(a), mode_name()],
			"after BURROWING it is an ordinary BURIED scorpion: the wake rule (R2) applies from its next tick")
	finish()
