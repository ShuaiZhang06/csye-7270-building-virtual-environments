extends "res://tests/scorpion_rule_test.gd"
## The audit of CHANGE-BRIEF.md section 6, P1: what happens after a scorpion's
## hit, which no rule test measures. It measures and prints; it asserts nothing
## about the outcome P1 predicts, since judging that is the author's.
##   scripts/run-test.sh audit_scorpion_after_hit.tscn 60 300
##
## Drafted by Claude Code (Run 1, 2026-12-14) from the plan the author approved.
##
## It runs the real Main on the real desert stretch, drives Rudy only with key
## events (or none), prints FIXTURE: for every placement, and reads only what
## the brief's section 2 lets a test read: each scorpion's state, position and
## facing; Rudy's hearts, gear, mode and position.
##
## A hit is a tick on which Rudy's gear goes from SWORD to NONE, or his hearts
## drop, while his mode becomes HURT or DEFEATED. A fall into the gap is his
## mode becoming FALLEN, which only Rudy.fall_out() sets, and which Main calls
## only once he has passed its kill line (y 1300); his y is printed with it.
## Positions are read after the tick, so Rudy's x on a hit tick already
## includes that tick's first knockback step.
##
## (a) A still Rudy after a hit, against scorpion A: on flat ground, 1600 px
##     from B, 2800 px from the gap, its territory (1000-1600) shared with no
##     other. Rudy walks left from x 1700 (no gear) or, with the sword picked
##     up, from about 2000, and stops once he is at x <= 1350, so that later
##     hits, each farther right, stay inside A's territory. After that, and
##     from the first hit at the latest, no input. One HIT line per hit.
## (b) The ledge, against scorpion D (3850; territory 3550-4150; the gap from
##     4100). Rudy is placed at x 3860, 3870, ... 4090, each in a fresh Main,
##     with no input. 3860 is the first 10 px step right of D's start (at 3850
##     the x offset is 0, and the knock would follow his facing, not D's side);
##     4090 is the last start whose rounded capsule (radius 20) has its lowest
##     point over the ground. One CASE line per start.
##
## It exits 1 only when its own setup fails, and says which; otherwise it
## prints AUDIT END and a SHA-1 of every HIT and CASE line, so two runs can be
## compared at a glance.

const A_STOP_X := 1350.0 ## Rudy releases A once he is at or left of this x
const QUIET_LIMIT := 600 ## ticks with no hit after which a case (a) ends
const LEDGE_WINDOW := 600 ## ticks a case (b) is watched
const LEDGE_FIRST := 3860
const LEDGE_LAST := 4090
const LEDGE_STEP := 10
const GAP_LEFT := 4100.0

var _lines: Array[String] = []


func _ready() -> void:
	await _still_case(false)
	if aborted:
		return
	await _still_case(true)
	if aborted:
		return
	await _ledge_cases()
	if aborted:
		return
	var digest := "\n".join(_lines).sha1_text()
	print("AUDIT END: setup ok, %d HIT/CASE lines, %d frames" % [_lines.size(), _frames])
	print("AUDIT DIGEST sha1 %s" % digest)
	get_tree().quit(0)


func _emit(line: String) -> void:
	_lines.append(line)
	print(line)


func _gear_name(g: int) -> String:
	return Rudy.Gear.keys()[g]


## Which side of Rudy the scorpion is on, after the tick. "same x" when the
## scorpion has stepped up to exactly his x (its chase step never passes him).
func _side(s: Scorpion) -> String:
	var sx := s.global_position.x
	var rx := rudy().global_position.x
	if sx == rx:
		return "same x"
	return "left" if sx < rx else "right"


## Whether this tick was a hit, given the hearts and gear before it.
func _was_hit(hearts_before: int, gear_before: int) -> bool:
	var r := rudy()
	var cost := r.hearts < hearts_before or (gear_before == Rudy.Gear.SWORD and r.gear == Rudy.Gear.NONE)
	return cost and (r.mode == Rudy.Mode.HURT or r.mode == Rudy.Mode.DEFEATED)


## Lets Main finish a death (the fade and the respawn) before the next fresh
## Main, so no coroutine of the old one is left waiting.
func _settle_after_death() -> void:
	var back := await until(func() -> bool: return rudy().mode == Rudy.Mode.PLAY, 300)
	if not back:
		print("NOTE: Rudy was not back in PLAY within 300 ticks of the case's end (mode %s)" % mode_name())
	await wait(2)


# --- (a) A still Rudy after a hit ---

func _still_case(with_sword: bool) -> void:
	var label := "a-sword" if with_sword else "a-no-gear"
	await fresh_main(DUNES, false)
	var a := scorpion("ScorpionA")
	if with_sword:
		place(Vector2(1900, GROUND_Y), "left of the sword (2000), 600 px right of scorpion A (1300), out of its reach")
		print("INPUT: D held until Rudy has the sword")
		if not await hold_until(KEY_D, func() -> bool: return rudy().gear == Rudy.Gear.SWORD, 120):
			abort("%s: Rudy did not pick up the sword within 120 ticks (at x %.1f)" % [label, rudy().global_position.x])
			return
	else:
		place(Vector2(1700, GROUND_Y), "400 px right of scorpion A (1300), out of its 250 px reach, 300 px left of the sword (2000)")
	print("INPUT: A held until Rudy is at x <= %.0f or is hit; no input after that" % A_STOP_X)
	key(KEY_A, true)
	var holding := true
	var tick := 0
	var chase_tick := -1
	var hits := 0
	var last_hit := -1
	var gaps: Array[int] = []
	var hearts_before := rudy().hearts
	var gear_before := rudy().gear
	var end := ""
	while true:
		await wait(1)
		tick += 1
		var r := rudy()
		if chase_tick < 0 and a.state == Scorpion.State.CHASING:
			chase_tick = tick
		var hit := _was_hit(hearts_before, gear_before)
		if holding and (hit or r.global_position.x <= A_STOP_X):
			key(KEY_A, false)
			holding = false
			print("INPUT: A released at tick %d, Rudy at x %.1f%s" % [tick, r.global_position.x, " (on a hit)" if hit else ""])
		if hit:
			hits += 1
			var gap := tick - last_hit if last_hit >= 0 else -1
			if gap >= 0:
				gaps.append(gap)
			var cost := "gear" if (gear_before == Rudy.Gear.SWORD and r.gear == Rudy.Gear.NONE) else "heart"
			_emit("HIT: %s #%d at tick %d, %s ticks after the previous hit, cost %s, hearts %d, gear %s, Rudy %s at x %.1f; A %s at x %.1f facing %d, on his %s" % [
					label, hits, tick, str(gap) if gap >= 0 else "-", cost, r.hearts, _gear_name(r.gear), mode_name(),
					r.global_position.x, s_name(a), a.global_position.x, a.facing, _side(a)])
			last_hit = tick
		hearts_before = r.hearts
		gear_before = r.gear
		if r.mode == Rudy.Mode.DEFEATED:
			end = "DEFEATED"
			break
		if holding and tick >= 120:
			key(KEY_A, false)
			abort("%s: Rudy did not reach x <= %.0f within 120 ticks (at x %.1f)" % [label, A_STOP_X, r.global_position.x])
			return
		if chase_tick < 0 and tick >= 240:
			abort("%s: A never reached CHASING within 240 ticks (state %s, %.1f px away)" % [label, s_name(a), dist(a)])
			return
		if hits == 0 and chase_tick >= 0 and tick - chase_tick >= 300:
			abort("%s: Rudy was never hit within 300 ticks of A's first CHASING tick (A at x %.1f, Rudy at x %.1f)" % [
					label, a.global_position.x, r.global_position.x])
			return
		if hits > 0 and tick - last_hit >= QUIET_LIMIT:
			end = "no further hit in %d ticks" % QUIET_LIMIT
			break
	_emit("CASE: %s: %d hits, ended %s; A first CHASING at tick %d; ticks between hits %s; at the end Rudy %s at x %.1f, hearts %d, gear %s; A %s at x %.1f" % [
			label, hits, end, chase_tick, str(gaps), mode_name(), rudy().global_position.x, rudy().hearts,
			_gear_name(rudy().gear), s_name(a), a.global_position.x])
	if end == "DEFEATED":
		await _settle_after_death()


# --- (b) The ledge ---

func _ledge_cases() -> void:
	var any_hit := false
	for x in range(LEDGE_FIRST, LEDGE_LAST + 1, LEDGE_STEP):
		await fresh_main(DUNES, false)
		var d := scorpion("ScorpionD")
		place(Vector2(x, GROUND_Y), "%d px right of scorpion D (3850), %d px left of the gap (4100); no input" % [
				x - 3850, 4100 - x])
		var hearts_start := rudy().hearts
		var hearts_before := hearts_start
		var gear_before := rudy().gear
		var chase_tick := -1
		var hits := 0
		var first_hit := ""
		var fell := ""
		var end := "window of %d ticks" % LEDGE_WINDOW
		var died := false
		for tick in range(1, LEDGE_WINDOW + 1):
			await wait(1)
			var r := rudy()
			if chase_tick < 0 and d.state == Scorpion.State.CHASING:
				chase_tick = tick
			if _was_hit(hearts_before, gear_before):
				hits += 1
				if first_hit == "":
					first_hit = "tick %d, Rudy x %.1f, D x %.1f, D on his %s" % [tick, r.global_position.x,
							d.global_position.x, _side(d)]
			hearts_before = r.hearts
			gear_before = r.gear
			if r.mode == Rudy.Mode.FALLEN:
				fell = "yes, at tick %d, %s, Rudy x %.1f y %.1f" % [tick,
						"before any hit" if hits == 0 else "after hit %d" % hits, r.global_position.x, r.global_position.y]
				end = "FALLEN"
				died = true
				break
			if r.mode == Rudy.Mode.DEFEATED:
				end = "DEFEATED"
				died = true
				break
		if chase_tick < 0 and fell == "":
			abort("ledge start %d: D never reached CHASING in %d ticks (state %s)" % [x, LEDGE_WINDOW, s_name(d)])
			return
		any_hit = any_hit or hits > 0
		_emit("CASE: ledge start %d: D first CHASING at tick %s; first hit %s; hits %d; fell into the gap: %s; hearts %d -> %d; ended %s; D %s at x %.1f" % [
				x, str(chase_tick) if chase_tick >= 0 else "never", first_hit if first_hit != "" else "none", hits,
				fell if fell != "" else "no", hearts_start, rudy().hearts, end, s_name(d), d.global_position.x])
		if died:
			await _settle_after_death()
	if not any_hit:
		abort("no ledge start recorded a hit")
