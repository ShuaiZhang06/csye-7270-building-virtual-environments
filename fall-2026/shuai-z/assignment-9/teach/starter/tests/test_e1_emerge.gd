extends "res://tests/exercise_check.gd"
## E1 · Wake and emerge (objective O1; CHANGE-BRIEF.md section 6).
##
## Scene: scenes/e1_wake.tscn. The scorpion is BURIED at x 1500 and Rudy waits
## on the title (not in play) until Enter.
## E1.1 While the title shows, Rudy is placed 400, 300, 200, 100 and 0 px from
##      the scorpion (fixtures), 15 ticks each: it stays BURIED.
## E1.2 After Enter, Rudy walks toward it (D held): it enters EMERGING on the
##      first tick it senses him within 250 px, not before and not after.
## E1.3 It stays EMERGING for exactly 24 ticks, then enters CHASING.

const WHAT_2 := "enters EMERGING on the first tick it senses Rudy in play within 250 px"
const WHAT_3 := "stays EMERGING for exactly 24 ticks, then enters CHASING"


func _ready() -> void:
	header("E1 - wake and emerge (O1)", "test_e1_emerge.tscn")
	if not await start("res://scenes/e1_wake.tscn"):
		return
	var s := scorpion()
	var r := rudy()
	if s.state != Scorpion.State.BURIED or r.is_in_play():
		abort("e1_wake.tscn should start with the scorpion BURIED and Rudy on the title; it starts %s, Rudy %s" % [state_name(s), "in play" if r.is_in_play() else "waiting"])
		return
	if not await _on_the_title(s):
		return
	if s.state != Scorpion.State.BURIED:
		for id: String in ["E1.2", "E1.3"]:
			check(id, false, WHAT_2 if id == "E1.2" else WHAT_3, "not measured: the scorpion woke on the title",
					"Make E1.1 pass first: E1.2 and E1.3 start from a buried scorpion.")
		finish()
		return
	await _in_play(s, r)
	finish()


## E1.1. Returns false if the check cannot go on.
func _on_the_title(s: Scorpion) -> bool:
	var sx := s.global_position.x
	var woke := ""
	for d in [400.0, 300.0, 200.0, 100.0, 0.0]:
		place(Vector2(sx - d, GROUND_Y), "on the title, %.0f px left of the scorpion" % d)
		for i in 15:
			await step()
			if woke == "" and s.state != Scorpion.State.BURIED:
				woke = "%s on tick %d, with Rudy %.0f px away and not in play" % [state_name(s), tick, sensed()]
		if woke != "":
			break
	check("E1.1", woke == "", "stays BURIED while the title shows, with Rudy 400 px down to 0 px away",
			"BURIED on all 75 ticks" if woke == "" else woke,
			"The scorpion woke while the title was showing. Rudy is not in play there (his is_in_play() is false), so the wake condition must check his mode as well as his distance.")
	return true


## E1.2 and E1.3, from one walk: the state on every tick from Enter on.
func _in_play(s: Scorpion, r: StandIn) -> void:
	var sx := s.global_position.x
	place(Vector2(sx - 400.0, GROUND_Y), "back 400 px left of the scorpion, still on the title")
	await step()
	print("INPUT: Enter, play starts")
	await press_once(KEY_ENTER)
	if not await until(func() -> bool: return r.is_in_play(), 5):
		abort("Rudy did not go into play after Enter")
		return
	print("INPUT: D held, Rudy walks right toward the scorpion")
	key(KEY_D, true)
	var holding := true
	var ticks: Array[int] = []
	var dists: Array[float] = []
	var states: Array[int] = []
	var first_in := -1 ## index in the arrays of the first tick Rudy was within 250 px
	for i in 200:
		await step()
		var d := sensed()
		ticks.append(tick)
		dists.append(d)
		states.append(s.state)
		if first_in < 0 and d <= WAKE_RADIUS:
			first_in = ticks.size() - 1
		if holding and d <= WAKE_RADIUS:
			key(KEY_D, false)
			holding = false
			print("INPUT: D released on tick %d, Rudy %.1f px away" % [tick, d])
		if s.state == Scorpion.State.CHASING or (first_in >= 0 and ticks.size() - 1 - first_in >= 90):
			break
	if holding:
		key(KEY_D, false)
	if first_in < 0:
		abort("Rudy never came within 250 px of the scorpion")
		return
	var emerge := states.find(Scorpion.State.EMERGING)
	_e1_2(ticks, dists, states, first_in, emerge)
	_e1_3(ticks, states, emerge)


func _e1_2(ticks: Array[int], dists: Array[float], states: Array[int], first_in: int, emerge: int) -> void:
	var woke := emerge if emerge >= 0 else states.find(Scorpion.State.CHASING)
	var measured := "Rudy first within 250 px on tick %d (%.1f px); the scorpion %s on that tick" % [
			ticks[first_in], dists[first_in], Scorpion.State.keys()[states[first_in]]]
	if emerge >= 0:
		measured += ", EMERGING from tick %d (Rudy %.1f px)" % [ticks[emerge], dists[emerge]]
	elif woke < 0:
		var last := ticks.size() - 1
		measured += "; still BURIED on tick %d, %s later, with Rudy %.1f px away" % [ticks[last], plural(ticks[last] - ticks[first_in]), dists[last]]
	var hint := ""
	if woke >= 0 and woke < first_in:
		hint = "The scorpion woke on tick %d with Rudy %.1f px away, before he was within 250 px. Check the wake distance: 250 px, from the scorpion's feet to Rudy's." % [ticks[woke], dists[woke]]
	elif emerge < 0 and woke >= 0:
		hint = "The scorpion went from BURIED straight to %s; it must enter EMERGING first." % Scorpion.State.keys()[states[woke]]
	else:
		hint = "Rudy is within 250 px, but the scorpion is still BURIED. Check whether the player's mode and the wake distance are judged in the same physics tick."
		if emerge > first_in:
			hint += " (It entered EMERGING %s later.)" % plural(ticks[emerge] - ticks[first_in])
	check("E1.2", emerge == first_in, WHAT_2, measured, hint)


func _e1_3(ticks: Array[int], states: Array[int], emerge: int) -> void:
	if emerge < 0:
		check("E1.3", false, WHAT_3, "never EMERGING",
				"The scorpion never entered EMERGING, so the emerge time could not be measured. Make E1.2 pass first.")
		return
	var after := emerge
	while after < states.size() and states[after] == Scorpion.State.EMERGING:
		after += 1
	var n := after - emerge
	if after >= states.size():
		check("E1.3", false, WHAT_3,
				"EMERGING from tick %d, still EMERGING on tick %d (%s)" % [ticks[emerge], ticks[after - 1], plural(n)],
				"EMERGING never ended. After 24 ticks in EMERGING the scorpion must enter CHASING.")
		return
	var next: String = Scorpion.State.keys()[states[after]]
	var measured := "EMERGING on ticks %d-%d (%s), then %s on tick %d" % [ticks[emerge], ticks[after - 1], plural(n), next, ticks[after]]
	var hint := ""
	if next != "CHASING":
		hint = "After EMERGING the scorpion entered %s; it must enter CHASING." % next
	else:
		hint = "EMERGING lasted %s; it must last exactly 24 (0.4 s at 60 ticks/s), and CHASING begins on the 25th. Look at the ticks above, and at what _ticks_in_state is on the tick the scorpion enters a state: 0." % plural(n)
	check("E1.3", n == EMERGE_TICKS and next == "CHASING", WHAT_3, measured, hint)
