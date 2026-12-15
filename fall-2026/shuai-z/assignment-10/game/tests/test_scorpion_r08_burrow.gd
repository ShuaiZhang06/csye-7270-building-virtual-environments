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
##
## Part 2 (step 5): from a fixture left of the sword, Rudy picks it up, wakes B
## and runs left until it gives up at its territory's edge. On its first
## BURROWING tick he is placed 90 px to its right, facing it, standing (a
## fixture), and swings once: B burrows on to its 24th tick and is BURIED,
## never DEFEATED (R8.4). R4.7 cuts a chasing B from about the same distance.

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
	await _cut_while_burrowing()
	if aborted:
		return
	finish()


func _cut_while_burrowing() -> void:
	await fresh_main(DUNES, false)
	var b := scorpion("ScorpionB")
	if not await sword_and_wake_b():
		abort("Rudy did not wake B with the sword (B %s, gear %s)" % [s_name(b), Rudy.Gear.keys()[rudy().gear]])
		return
	print("INPUT: A held until Rudy is left of x 2100")
	if not await hold_until(KEY_A, func() -> bool: return rudy().global_position.x <= 2100.0, 120):
		abort("Rudy did not run left past x 2100 (at %.1f)" % rudy().global_position.x)
		return
	if not await until(func() -> bool: return b.state == Scorpion.State.BURROWING, 240):
		abort("B did not give up and burrow (B %s, %.1f px away)" % [s_name(b), dist(b)])
		return
	var bx := b.global_position.x
	place(Vector2(bx + 90.0, GROUND_Y), "90 px right of the burrowing B, facing it, on its first BURROWING tick")
	if rudy().facing != -1:
		abort("Rudy does not face B (facing %d)" % rudy().facing)
		return
	var slash0 := sfx(&"slash")
	var hurt0 := sfx(&"hurt")
	print("INPUT: J at once")
	key(KEY_J, true)
	var burrowing := 1 # the tick seen above
	var after := ""
	var squash := false
	for i in 40:
		if i == 1:
			key(KEY_J, false)
		await wait(1)
		squash = squash or b.get_node("Look/Squash").visible
		if b.state == Scorpion.State.BURROWING:
			burrowing += 1
		else:
			after = s_name(b)
			break
	key(KEY_J, false)
	check("R8.4", burrowing == BURROW_TICKS and after == "BURIED" and not squash and sfx(&"slash") == slash0 + 1
			and sfx(&"hurt") == hurt0,
			"a swing at a burrowing B, 90 px away, does nothing: it burrows on to its 24th tick and is BURIED",
			"BURROWING on %d ticks, then %s, squash shown %s, slash +%d, hurt +%d, B at x %.1f" % [burrowing, after,
				squash, sfx(&"slash") - slash0, sfx(&"hurt") - hurt0, b.global_position.x],
			"a cut counts only in CHASING: while it burrows it is harmless and untouchable")
