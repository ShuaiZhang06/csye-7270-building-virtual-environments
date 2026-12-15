extends "res://tests/scorpion_rule_test.gd"
## R1 (CHANGE-BRIEF.md section 4.2): a buried scorpion is harmless and cannot
## be hurt, and its ripple shows where it is. R2's "it never wakes while the
## title shows" is checked here too, because it is the same setup.
##   scripts/run-test.sh test_scorpion_r01_buried.tscn 60
##
## In play, Rudy wakes a scorpion as soon as he is within 250 px, so he can
## never stand on, stomp or cut a buried one. The test therefore opens the
## stretch with Main's title up (a fixture: in the game the title shows only
## over Level 1) and places Rudy on scorpion A's spot while he waits.

const TITLE_TICKS := 120


func _ready() -> void:
	await start_main(DUNES, true)
	print("FIXTURE: the stretch opens with Main's title up; in the game the title shows only over Level 1")
	var a := scorpion("ScorpionA")
	place(Vector2(a.global_position.x, GROUND_Y), "on scorpion A's spot, while the title shows")
	var hearts0 := rudy().hearts
	var hurt0 := sfx(&"hurt")
	var stomp0 := sfx(&"stomp")
	var buried := 0
	var shows_ripple := 0
	var hides_body := 0
	for i in TITLE_TICKS:
		# W (jump) and J on the title: Rudy is WAITING, so neither does anything.
		# Run 4: W in place of Space, which now activates New journey (M2);
		# W is jump but no ui_* key (CHANGE-BRIEF.md R2.3).
		if i == 20 or i == 60:
			key(KEY_W if i == 20 else KEY_J, true)
		elif i == 23 or i == 63:
			key(KEY_W if i == 23 else KEY_J, false)
		await wait(1)
		if a.state == Scorpion.State.BURIED:
			buried += 1
		if a.get_node("Ripple").visible:
			shows_ripple += 1
		if not a.get_node("Look/Body").visible:
			hides_body += 1
	var r := rudy()
	check("R1.1", buried == TITLE_TICKS and r.hearts == hearts0 and sfx(&"hurt") == hurt0 and sfx(&"stomp") == stomp0,
			"with Rudy on its spot while the title shows, A stays BURIED and nothing hurts anyone",
			"BURIED on %d of %d ticks, title %s, Rudy %s %.1f px away, hearts %d -> %d, hurt +%d, stomp +%d, W and J pressed" % [
				buried, TITLE_TICKS, hud().is_showing_title(), mode_name(), dist(a), hearts0, r.hearts,
				sfx(&"hurt") - hurt0, sfx(&"stomp") - stomp0],
			"a buried scorpion wakes only for Rudy in play (PLAY or HURT), and touches nothing while buried")
	check("R1.2", shows_ripple == TITLE_TICKS and hides_body == TITLE_TICKS,
			"while BURIED, its ripple shows and its body is hidden",
			"ripple shown on %d, body hidden on %d of %d ticks" % [shows_ripple, hides_body, TITLE_TICKS],
			"_enter(BURIED) shows the Ripple and hides Body and Squash")

	# Enter starts play. The first sample that sees Rudy in play is also the
	# scorpion's first tick with him in play: Main sets his mode in _process,
	# after this frame's sample, and the scorpion reads it on the next tick.
	press_once(KEY_ENTER)
	var seen_at := -1
	var state_then := ""
	for i in 10:
		await wait(1)
		if rudy().mode == Rudy.Mode.PLAY:
			seen_at = i + 1
			state_then = s_name(a)
			break
	check("R1.3", seen_at > 0 and state_then == "EMERGING",
			"once play starts, A wakes on the first tick it sees Rudy in play, 0 px away",
			"Rudy in play from sample %d after Enter; A then %s" % [seen_at, state_then],
			"BURIED -> EMERGING needs both conditions on the same tick: Rudy in play, and within 250 px")
	print("NOTE: a stomp or a cut on a BURIED scorpion cannot happen in play, since Rudy within 250 px wakes it first. R3 (EMERGING) and R9 (DEFEATED) check that it is untouchable while it shows; step 5 adds the cut.")
	finish()
