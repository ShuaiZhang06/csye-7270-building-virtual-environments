extends "res://tests/scorpion_rule_test.gd"
## R12 (CHANGE-BRIEF.md section 4.2): the debug view. toggle_ai_debug (F3)
## shows or hides every scorpion's view; it is off at start; turning it on
## changes no decision.
##   scripts/run-test.sh test_scorpion_r12_debug.tscn 60
##
## Part 1: on a fresh stretch, all four views are hidden; F3 shows all four and
## F3 again hides them; the same while the game is paused (Esc) (R12.1).
## Part 2: one scripted run, twice from a fresh stretch, with the view off and
## then on. Rudy runs right past A's wake radius, turns and runs left until A
## gives up and burrows, then is placed between D and the gap (a fixture) and
## jumps it, and D waits at the edge. Every tick's trace (Rudy's x, y, mode and
## hearts; each scorpion's state, x and facing) must be the same in both runs
## (R12.2, brief F9). In the run with the view on, the first line of each view's
## label names its scorpion's state on every tick (R12.3).
##
## What only a human can check: whether what the view draws (the circles, the
## territory, the line to Rudy, the countdown, the ground ray) matches what
## the scorpion visibly does. That is the step 6 window check.


func _ready() -> void:
	await _toggle()
	if aborted:
		return
	await _same_decisions()
	if aborted:
		return
	finish()


func _views() -> Array[ScorpionDebug]:
	var out: Array[ScorpionDebug] = []
	for s in scorpions():
		out.append(s.get_node("AiDebug") as ScorpionDebug)
	return out


func _shown() -> int:
	var n := 0
	for v in _views():
		if v.visible:
			n += 1
	return n


func _toggle() -> void:
	await start_main(DUNES, false)
	var seen := []
	seen.append(_shown())
	print("INPUT: F3")
	await press_once(KEY_F3)
	await wait(1)
	seen.append(_shown())
	print("INPUT: F3")
	await press_once(KEY_F3)
	await wait(1)
	seen.append(_shown())
	print("INPUT: Esc, then F3, F3 while paused, then Esc")
	await press_once(KEY_ESCAPE)
	await wait(1)
	var paused := main.is_paused()
	await press_once(KEY_F3)
	await wait(1)
	seen.append(_shown())
	await press_once(KEY_F3)
	await wait(1)
	seen.append(_shown())
	await press_once(KEY_ESCAPE)
	await wait(1)
	check("R12.1", seen == [0, 4, 0, 4, 0] and paused and not main.is_paused(),
			"the four views start hidden; each F3 shows or hides all four, in play and while paused",
			"views shown: %d at start, %d after F3, %d after F3 again, %d after F3 while paused, %d after F3 again; paused %s" % (seen + [paused]),
			"every AiDebug starts with visible = false and flips its own visible on toggle_ai_debug, without marking the event handled (or only one view gets it), with process_mode ALWAYS so it hears F3 while paused")


## One scripted run from a fresh stretch: returns its trace, one line a tick.
## With view_on, F3 is pressed first, and each tick checks the views' labels;
## the first tick a label does not name its state is kept in _label_miss.
var _label_miss := ""
var _label_ticks := 0


func _run(view_on: bool) -> PackedStringArray:
	await fresh_main(DUNES, false)
	if view_on:
		await press_once(KEY_F3)
		await wait(1)
		if _shown() != 4:
			abort("F3 did not show the four views (%d shown)" % _shown())
			return PackedStringArray()
	var trace := PackedStringArray()
	var a := scorpion("ScorpionA")
	var phase := 0 # 0 run right, 1 run left, 2 wait for A to burrow, 3 the gap, 4 wait at the edge
	var tick := 0
	key(KEY_D, true)
	while tick < 900:
		await wait(1)
		tick += 1
		var r := rudy()
		var line := "%d rudy %.3f %.3f %s %d" % [tick, r.global_position.x, r.global_position.y, mode_name(), r.hearts]
		for s in scorpions():
			line += " | %s %s %.3f %d" % [s.name, s_name(s), s.global_position.x, s.facing]
			if view_on:
				_label_ticks += 1
				var first := (s.get_node("AiDebug") as ScorpionDebug).label()[0]
				if not first.begins_with(s_name(s)) and _label_miss == "":
					_label_miss = "tick %d, %s %s, label \"%s\"" % [tick, s.name, s_name(s), first]
		trace.append(line)
		match phase:
			0:
				if a.state == Scorpion.State.CHASING:
					key(KEY_D, false)
					key(KEY_A, true)
					phase = 1
			1:
				if r.global_position.x <= 450.0:
					key(KEY_A, false)
					phase = 2
			2:
				if a.state == Scorpion.State.BURIED and tick > 60:
					place(Vector2(4000, GROUND_Y), "between scorpion D and the gap, 150 px from D")
					key(KEY_D, true)
					phase = 3
			3:
				if r.global_position.x >= 4030.0 and r.is_on_floor() and not Input.is_physical_key_pressed(KEY_SPACE):
					key(KEY_SPACE, true)
				elif r.global_position.x > 4300.0 and r.is_on_floor():
					key(KEY_D, false)
					key(KEY_SPACE, false)
					phase = 4
			4:
				pass # Rudy stands across the gap; D waits at the edge
	key(KEY_D, false)
	key(KEY_A, false)
	key(KEY_SPACE, false)
	print("TRACE: %s, %d ticks, phase %d at the end, sha1 %s; last: %s" % ["view on" if view_on else "view off",
			trace.size(), phase, "\n".join(trace).sha1_text(), trace[trace.size() - 1]])
	# The run with the view off is the reference: it must reach the far side.
	# The run with the view on is compared tick by tick in R12.2, however far
	# it got.
	if phase != 4 and not view_on:
		abort("the scripted run did not reach the far side of the gap (phase %d, Rudy at %s)" % [phase, rudy().global_position])
	return trace


func _same_decisions() -> void:
	var off := await _run(false)
	if aborted:
		return
	var on := await _run(true)
	if aborted:
		return
	var first_diff := -1
	for i in mini(off.size(), on.size()):
		if off[i] != on[i]:
			first_diff = i
			break
	var states := {}
	for line in off:
		for part in line.split(" | ").slice(1):
			states[part.split(" ")[1]] = true
	check("R12.2", off.size() == on.size() and first_diff < 0,
			"with the view on, every tick is the same as with it off: Rudy, and each scorpion's state, x and facing",
			"%d ticks off, %d on, %s; states seen %s" % [off.size(), on.size(),
				"no tick differs" if first_diff < 0 else "first difference at tick %d:\n  off: %s\n  on:  %s" % [first_diff + 1, off[first_diff], on[first_diff]],
				states.keys()],
			"the view may only read the scorpion's fields: it must not change them, make a query, or be read by the scorpion")
	check("R12.3", _label_miss == "" and _label_ticks > 0,
			"with the view on, each view's first line names its scorpion's state on every tick",
			"%d scorpion-ticks read, %s" % [_label_ticks, "every label right" if _label_miss == "" else "first wrong at " + _label_miss],
			"label() must read the scorpion's state as it is now, not a copy kept from an earlier tick or its start state")
