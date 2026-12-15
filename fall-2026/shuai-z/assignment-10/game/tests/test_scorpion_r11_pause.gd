extends "res://tests/scorpion_rule_test.gd"
## R11 (CHANGE-BRIEF.md section 4.2): while the game is paused, nothing about
## a scorpion advances: not its state, not its timer, not its position.
##   scripts/run-test.sh test_scorpion_r11_pause.tscn 60
##
## Esc is the game's own pause key (SystemKeys reads it in _process, also while
## paused). A press sent after one sample is read in the next frame's _process,
## after that frame's physics tick and sample; so a pause holds from the second
## sample after the press, and the press that resumes is sent on the 59th
## paused sample to hold for 60. A frame sampled while the tree is paused ran
## no physics tick, so the test counts EMERGING ticks only on unpaused samples:
## they must still add up to exactly 24.

const PAUSED_TICKS := 60


func _ready() -> void:
	await start_main(DUNES, false)
	var a := scorpion("ScorpionA")
	if not await wake_by_walking(a, 240) or a.state != Scorpion.State.EMERGING:
		abort("A did not wake into EMERGING (state %s)" % s_name(a))
		return

	# R11.1 and R11.2: Esc on A's 10th EMERGING tick, 60 paused ticks, Esc again.
	var emerging := 1
	var pressed := false
	var before_pause := -1
	var frozen := 0
	var paused_samples := 0
	var held := {}
	var pressed_again := false
	var next := ""
	for i in 200:
		if emerging == 10 and not pressed:
			pressed = true
			press_once(KEY_ESCAPE)
		await wait(1)
		if main.is_paused():
			paused_samples += 1
			if held.is_empty():
				before_pause = emerging
				held = {"state": a.state, "pos": a.global_position}
			if a.state == held.state and a.global_position == held.pos:
				frozen += 1
			if paused_samples == PAUSED_TICKS - 1 and not pressed_again:
				pressed_again = true
				press_once(KEY_ESCAPE)
			continue
		if a.state == Scorpion.State.EMERGING:
			emerging += 1
		else:
			next = s_name(a)
			break
	check("R11.1", paused_samples == PAUSED_TICKS and frozen == PAUSED_TICKS,
			"paused while EMERGING, A's state and position hold still on every paused tick",
			"paused for %d ticks, unchanged on %d" % [paused_samples, frozen],
			"the scorpion ticks in _physics_process, which a paused tree skips; nothing of it may run while paused")
	check("R11.2", emerging == EMERGE_TICKS and next == "CHASING",
			"the pause does not count toward emerging: EMERGING on exactly 24 unpaused ticks, then CHASING",
			"EMERGING on %d unpaused ticks (%d before the pause, %d after), then %s" % [emerging, before_pause,
				emerging - before_pause, next],
			"count the timer in physics ticks the scorpion actually ran, not in frames or wall time")

	# R11.3: Esc while CHASING; A's x holds for 60 ticks, then it moves on.
	await wait(5)
	press_once(KEY_ESCAPE)
	paused_samples = 0
	frozen = 0
	held = {}
	var moved_after := 0.0
	for i in 200:
		await wait(1)
		if main.is_paused():
			paused_samples += 1
			if held.is_empty():
				held = {"state": a.state, "x": a.global_position.x}
			if a.state == held.state and a.global_position.x == held.x:
				frozen += 1
			if paused_samples == PAUSED_TICKS - 1:
				press_once(KEY_ESCAPE)
		elif paused_samples > 0:
			moved_after = a.global_position.x - held.x
			break
	check("R11.3", paused_samples == PAUSED_TICKS and frozen == PAUSED_TICKS
			and absf(absf(moved_after) - CHASE_STEP) <= 1.0,
			"paused while CHASING, A's x holds still for 60 ticks, and it steps on once play resumes",
			"paused for %d ticks, unchanged on %d, then a step of %.3f px" % [paused_samples, frozen, moved_after],
			"a chase that moves while paused is reading another clock than the physics tick")
	finish()
