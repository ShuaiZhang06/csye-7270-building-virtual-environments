extends "res://tests/scorpion_rule_test.gd"
## R9 (CHANGE-BRIEF.md section 4.2): DEFEATED, it shows squashed for 24 ticks
## (0.4 s), then hides. It ignores every later hit, and its stomp plays one
## stomp sound. The cut after a defeat comes with step 5.
##   scripts/run-test.sh test_scorpion_r09_defeated.tscn 60
##
## Rudy wakes scorpion A by walking, then stomps it by jumping straight up as
## it comes within 150 px. Once he has landed, he is placed 200 px above its
## spot (a fixture) and falls onto it again.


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
	finish()
