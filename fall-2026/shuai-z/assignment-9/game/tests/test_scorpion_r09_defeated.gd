extends "res://tests/scorpion_rule_test.gd"
## R9 (CHANGE-BRIEF.md section 4.2): DEFEATED, it shows squashed for 24 ticks
## (0.4 s), then hides. It ignores every later hit, and its stomp plays one
## stomp sound; a cut after the defeat changes nothing (step 5).
##   scripts/run-test.sh test_scorpion_r09_defeated.tscn 60
##
## Rudy wakes scorpion A by walking, then stomps it by jumping straight up as
## it comes within 150 px. Once he has landed, he is placed 200 px above its
## spot (a fixture) and falls onto it again.
##
## Part 2 (step 5): from a fixture left of the sword, Rudy picks it up, wakes B
## and cuts it once it chases within 100 px. 16 ticks into its squash, after
## his first swing has ended, he swings again over the defeated B: it stays
## DEFEATED and hides on the same tick, 24, as without the second cut (R9.3).


func _ready() -> void:
	await start_main(DUNES, false)
	var a := scorpion("ScorpionA")
	if not await wake_by_walking(a, 240):
		abort("A did not wake (state %s)" % s_name(a))
		return
	var stomp0 := sfx(&"stomp")
	if not await stomp_by_jumping(a):
		abort("the jump did not stomp A (state %s, %.1f px away)" % [s_name(a), dist(a)])
		return
	# This sample is its first DEFEATED tick.
	var squashed := 0
	var hidden_at := -1
	for i in 40:
		if a.visible and a.get_node("Look/Squash").visible and not a.get_node("Look/Body").visible:
			squashed += 1
		elif not a.visible:
			hidden_at = i
			break
		await wait(1)
	check("R9.1", squashed == SQUASH_TICKS and hidden_at == SQUASH_TICKS
			and a.state == Scorpion.State.DEFEATED and sfx(&"stomp") == stomp0 + 1,
			"stomped, A shows squashed for 24 ticks, then hides, still DEFEATED, after one stomp sound",
			"squashed on %d ticks, hidden from tick %d, %s, stomp +%d" % [squashed, hidden_at, s_name(a),
				sfx(&"stomp") - stomp0],
			"_enter(DEFEATED) shows the squash; DEFEATED's action hides it once 24 ticks have passed")

	# A second fall onto its spot.
	if not await until(func() -> bool: return rudy().is_on_floor() and rudy().mode == Rudy.Mode.PLAY, 120):
		abort("Rudy did not land after the bounce")
		return
	place(Vector2(a.global_position.x, GROUND_Y - 200.0), "200 px above the defeated scorpion's spot")
	var hearts0 := rudy().hearts
	var hurt0 := sfx(&"hurt")
	var lowest_vy := INF
	var states := {}
	for i in 40:
		await wait(1)
		lowest_vy = minf(lowest_vy, rudy().velocity.y)
		states[s_name(a)] = true
	check("R9.2", sfx(&"stomp") == stomp0 + 1 and lowest_vy >= 0.0 and rudy().hearts == hearts0
			and sfx(&"hurt") == hurt0 and states.keys() == ["DEFEATED"] and rudy().is_on_floor(),
			"a second fall onto the defeated scorpion does nothing: no stomp, no bounce, no hit",
			"stomp +%d in all, Rudy's lowest velocity.y %.1f, hearts %d -> %d, hurt +%d, states seen %s, Rudy on the floor %s" % [
				sfx(&"stomp") - stomp0, lowest_vy, hearts0, rudy().hearts, sfx(&"hurt") - hurt0, states.keys(),
				rudy().is_on_floor()],
			"DEFEATED has no way out but reset(), and only CHASING reacts to a touch")
	await _cut_twice()
	if aborted:
		return
	finish()


func _cut_twice() -> void:
	await fresh_main(DUNES, false)
	var b := scorpion("ScorpionB")
	if not await sword_and_wake_b():
		abort("Rudy did not wake B with the sword (B %s, gear %s)" % [s_name(b), Rudy.Gear.keys()[rudy().gear]])
		return
	var slash0 := sfx(&"slash")
	var stomp0 := sfx(&"stomp")
	var hurt0 := sfx(&"hurt")
	if await swing_when_near(b, 100.0, 120) < 0.0 \
			or not await until(func() -> bool: return b.state == Scorpion.State.DEFEATED, 30):
		abort("the first swing did not defeat B (B %s, %.1f px away)" % [s_name(b), dist(b)])
		return
	# This sample is its first DEFEATED tick. The second swing: J on sample 16.
	print("INPUT: J again on the 16th tick of B's squash")
	var squashed := 0
	var hidden_at := -1
	var states := {}
	for i in 40:
		if i == 16:
			key(KEY_J, true)
		elif i == 17:
			key(KEY_J, false)
		states[s_name(b)] = true
		if b.visible and b.get_node("Look/Squash").visible and not b.get_node("Look/Body").visible:
			squashed += 1
		elif not b.visible and hidden_at < 0:
			hidden_at = i
		await wait(1)
	check("R9.3", squashed == SQUASH_TICKS and hidden_at == SQUASH_TICKS and states.keys() == ["DEFEATED"]
			and sfx(&"slash") == slash0 + 2 and sfx(&"stomp") == stomp0 and sfx(&"hurt") == hurt0,
			"a second swing over the cut B changes nothing: it hides on tick 24 of its squash, still DEFEATED",
			"squashed on %d ticks, %s, states seen %s, slash +%d, stomp +%d, hurt +%d" % [squashed,
				"hidden from tick %d" % hidden_at if hidden_at >= 0 else "not hidden within 40 ticks", states.keys(), sfx(&"slash") - slash0, sfx(&"stomp") - stomp0, sfx(&"hurt") - hurt0],
			"a cut counts only in CHASING: DEFEATED must not enter DEFEATED again, which would restart its squash")
