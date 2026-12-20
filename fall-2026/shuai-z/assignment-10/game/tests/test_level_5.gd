extends "res://tests/scorpion_rule_test.gd"
## Level 5's things (CHANGE-BRIEF.md Revision 16, R16.2 and R16.4; Revision 17,
## R17.3 and R17.5): the snow wall of the avalanche chase, how it settles, and
## the pass it cuts; the shield guard; and the health pack on the tower, each
## in the real Level 5 run by the real Main.
##   HOME=../scratch-home ./scripts/run-test.sh test_level_5.tscn 60 300
##
## AV1 With Rudy at the start and no input for 300 ticks, the wall stays
##     WAITING and hidden, its front at x 60.
## AV2 Rudy holds D from the start (taking the sword at 500 on the way). The
##     wall is RUNNING and shown within 1 tick of his x reaching 900. While he
##     runs at full speed (560 px/s), its front stays 840 px behind him, within
##     12 px. D is let go at x 1240, before rock A (1300).
## AV3 Standing still after the trigger, the front moves exactly 8 px on every
##     tick (480 px/s), over 30 ticks.
## AV4 Caught: within 1 tick of the front passing his x he is off the floor,
##     and FALLEN within 40 ticks; hearts 3 -> 2 and one more hurt sound (a
##     fall, though he had the sword); he gets up at the start (300, 560)
##     without gear, in play; the wall is WAITING, hidden, its front at x 60.
## AV5 The pass is mended: every block of it has cut 0, and Rudy placed over
##     the summit at x 1000, which the snow had taken, lands on it at y 560.
## AV6 The settle (Revision 17, R17.3; re-pinned from Revision 16's "SPENT at
##     x 6000"): with the wall running (D held from the start past x 900),
##     Rudy placed at (6400, 840). The front reaches x 6000 and stops: SETTLING
##     on that tick. Over its ticks 1-24 Art's x leaves 0, is never more than
##     18 px either way, and is 0 on tick 24, its alpha 1; its alpha then falls
##     on every tick of 25-72 and is 0 on tick 72; Art's y and scale never
##     change. The wall is hidden and SPENT exactly 96 ticks after SETTLING
##     began, then stays SPENT and hidden, front 6000, for 120 more ticks.
##     Hearts stay 3.
## AV7 After the waystone (re-pinned by Revision 17, R17.5): Rudy walks over
##     the waystone (checkpoint "waystone"), then left past x 6000 onto the
##     settled pass, on the floor at y 840 on every tick down to x 5600. Then a
##     fixture over the second gap, (3750, 600): he falls, hearts 3 -> 2, and
##     he gets up at the waystone's SpawnPoint, x 6420. The wall is WAITING,
##     and stays WAITING for 300 ticks while he walks the fortress (D held).
##     Before, his walk left past x 6000 fell where the spent snow had taken
##     the ground.
## AV8 The cut while it settles (Revision 17): slope 2's cut is 2100 on every
##     SETTLING tick, and every block of the pass has cut 0 on the tick the
##     wall is hidden.
## SH1 GuardB, with Rudy at the start, moves exactly 4/3 px a tick (80 px/s)
##     from x 7700, turns at 8500, and stays within 7700-8500 over 900 ticks,
##     MARCHING throughout. Like the goblin it turns on the first tick at or
##     past an end, so it may pass an end by less than one step (4/3 px).
## SH2 The turn: Rudy, without gear, in front of GuardB as it marches toward
##     him, jumps over it by input (A held, Space at 200 px). It is TURNING on
##     the tick after his x crosses its x; its x does not change over the next
##     48 ticks; on the 48th tick it faces him, MARCHING, and on the next it
##     moves toward him; hearts stay 3.
## SH3 A cut from its front is refused: Rudy with the sword, facing GuardB as
##     it marches at him, swings (J) when it is 75 px away. It stays alive;
##     Clank shows within 3 ticks and is hidden exactly 18 ticks after it
##     appeared; he keeps the sword, hearts 3, and no stomp sound plays.
## SH4 Its shield does not stop its touch: after SH3 it walks into him; the
##     sword is knocked off (gear NONE), hearts 3, one more hurt sound.
## SH5 A cut from behind defeats it: Rudy with the sword runs up (D) behind
##     GuardB as it marches away and cuts at 70 px. It is dead, it was never
##     TURNING, and its texture is ENEMY-GUARD-SQUASH.
## SH6 Over it and back, by input: Rudy with the sword jumps over GuardB (A
##     held, Space at 180 px), turns in the air (D for one frame once he is 70
##     px past it), and cuts on landing (D until he is within 85 px, then J).
##     It is dead while still TURNING, before its 48th tick.
## SH7 A stomp on the helmet: Rudy falling onto GuardB defeats it, one more
##     stomp sound, hearts 3, and he rises (velocity.y < 0) within 2 ticks.
## SH8 Its frames, under res://content/level_5/art/: ENEMY-GUARD-WALK-A and
##     -WALK-B while it marches (both seen, nothing else, over SH1's 900 ticks),
##     -TURN on every tick of TURNING (SH2), and -SQUASH once defeated (SH7).
## SH9 After a death (AV7's fall into the second gap), GuardA and GuardB, stomped before it, are
##     back: alive, visible, MARCHING, facing right, their Clank hidden, at
##     their starts. They are read on the first tick both are alive again, the
##     tick Main's reset() brought them back, and "at its start" is read as
##     level_5_fresh() reads it: no more than 20 px right of it. They march on
##     while Rudy gets up (about 42 ticks, some 56 px), as on any tick.
## FP1 The health pack on the tower: at 2 hearts, touching it gives one back
##     and it is taken. After a death it is back at (9700, 380), not taken and
##     visible.
##
## Rules it keeps (R16.4): it drives Rudy only with key events carrying both
## codes (the base's key()), and every placement of Rudy is a printed FIXTURE.
## It reads the snow wall's state, ticks_in_state, front and visible, and its
## Art's position, scale and modulate.a (Revision 17); a pass block's cut;
## a goblin's or guard's dead, facing, visible, position and Art texture
## path; a guard's state and ticks_in_state, and its Clank's visible;
## a sword's and the health pack's taken and visible; Rudy's hearts, gear,
## mode, position, velocity and is_on_floor(); Main.state,
## Main.checkpoint_name and Sfx counts. It never calls _touch(), defeat(),
## reset(), cut_to(), mend() or any handler, never sets a state, and never
## reads a member whose name starts with _. Every frame of this test is one
## physics tick (--fixed-fps 60), and it reads once a frame, always at the
## same point, so the gaps it measures between two changes are exact. Each part
## that needs fresh things starts a fresh Main, printed as a FIXTURE. Expected
## values come from Revisions 16 and 17, never from the scripts' constants.
## Written by Claude Code (Claude Opus 5.5) in the Level 5 session, 2026-12-19;
## AV6 and AV7 re-pinned, and AV8 added, for Revision 17 the same day.

const ART := "res://content/level_5/art/" ## R16.2, Art
const GUARD_WALK := ["ENEMY-GUARD-WALK-A.png", "ENEMY-GUARD-WALK-B.png"]
const GUARD_TURN := "ENEMY-GUARD-TURN.png"
const GUARD_SQUASH := "ENEMY-GUARD-SQUASH.png"
const TRIGGER_X := 900.0 ## R16.2: Rudy crossing this from its left starts the wall
const LEAD := 840.0 ## R16.2: the front is never further behind him than this
const LEAD_SLACK := 12.0 ## R16.4, AV2
const STEP := 8.0 ## R16.2: px a tick, 480 px/s (GDD)
const END_X := 6000.0 ## R16.2: the wall stops at the foot of the pass
const RUN_SPEED := 560.0 ## Rudy's run, px/s (GDD M-01)
const SUMMIT_Y := 560.0 ## R16.2: Ground/Pass/Summit's walk line
const ROCK_A_X := 1300.0 ## R16.2: Ground/Pass/RockA's left end
const LET_GO_X := 1240.0 ## AV2: D let go here, before rock A
const FIRST_GAP := Vector2(1925, 600) ## R16.2: over the first gap (1800-2050), falling
const SECOND_GAP := Vector2(3750, 600) ## R16.2: over the second gap (3600-3900), falling
const WALK_BACK_X := 5600.0 ## R17.5, AV7: he walks back onto the settled pass to here
const SPAWN_X := 6420.0 ## R16.2: the waystone (6300)'s SpawnPoint
const WAYSTONE_X := 6300.0 ## R16.2
const SWORD_STAND := Vector2(6650, 840) ## R16.2: Enemies/SwordStand
const COURT_Y := 840.0 ## R16.2: the courtyards' walk line
const GUARD_B := Vector2(7700, 840) ## R16.2: GuardB's start
const GUARD_B_END := 8500.0 ## R16.2: its beat is 800 px
const GUARD_STEP := 4.0 / 3.0 ## R16.2: 80 px/s, in px a tick
const TURN_TICKS := 48 ## R16.2: 0.8 s (GDD)
const CLANK_TICKS := 18 ## R16.2
const GUARD_TOP := 118.0 ## R16.2: its box is the goblin's, 40 x 118
const PACK := Vector2(9700, 380) ## R16.2: Enemies/HealthPack, on the tower
const EPS := 0.01 ## px


func _ready() -> void:
	# --- AV1: the wall waits ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var w := wall()
	var states := {}
	var shown := false
	var fronts := {}
	for i in 300:
		await wait(1)
		states[w.state] = true
		shown = shown or w.visible
		fronts[w.front] = true
	check("AV1", states.keys() == [Avalanche.State.WAITING] and not shown and fronts.keys() == [60.0],
			"with Rudy at the start and no input, the wall stays WAITING and hidden, its front at x 60",
			"300 frames, Rudy at x %.0f: states %s, shown %s, fronts %s" % [rudy().global_position.x, _wall_names(states.keys()), shown, str(fronts.keys())],
			"R16.2: it waits until Rudy first crosses x 900")

	# --- AV2, AV3, AV4, AV5: one run up the summit until the snow takes him ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	w = wall()
	print("INPUT: D held from the start until x %.0f" % LET_GO_X)
	key(KEY_D, true)
	var reach := -1
	var run_on := -1
	var lead_max := 0.0
	var lead_ticks := 0
	for i in 200:
		await wait(1)
		var x := rudy().global_position.x
		if reach < 0 and x >= TRIGGER_X:
			reach = i
		if run_on < 0 and w.state == Avalanche.State.RUNNING and w.visible:
			run_on = i
		if w.state == Avalanche.State.RUNNING and absf(rudy().velocity.x - RUN_SPEED) < EPS:
			lead_ticks += 1
			lead_max = maxf(lead_max, absf(x - w.front - LEAD))
		if x >= LET_GO_X:
			break
	key(KEY_D, false)
	var sword_on_run := rudy().gear == Rudy.Gear.SWORD
	check("AV2", reach >= 0 and run_on >= 0 and run_on - reach >= 0 and run_on - reach <= 1 and lead_ticks >= 20 and lead_max <= LEAD_SLACK,
			"the wall is RUNNING and shown within 1 tick of his x reaching 900; at full speed its front stays 840 px behind him",
			"x reached 900 on frame %d, RUNNING and shown on frame %d; over %d frames at 560 px/s, |x - front - 840| at most %.2f px" % [
				reach, run_on, lead_ticks, lead_max],
			"R16.2: RUNNING on the first tick after he crosses x 900; front = max(front + 8, x - 840)")
	if not await until(func() -> bool: return rudy().is_on_floor() and absf(rudy().velocity.x) < EPS, 60):
		abort("Rudy did not come to a stop after D was let go")
		return
	var steps: Array[float] = []
	var f_before := w.front
	for i in 30:
		await wait(1)
		steps.append(w.front - f_before)
		f_before = w.front
	var steps_ok := steps.all(func(d: float) -> bool: return absf(d - STEP) <= 0.001)
	check("AV3", steps_ok and w.state == Avalanche.State.RUNNING,
			"standing still after the trigger, the front moves exactly 8 px on every tick",
			"Rudy standing at x %.1f; 30 steps %s; front now %.1f" % [rudy().global_position.x, str(steps.slice(0, 6)) + "...", w.front],
			"R16.2: 480 px/s at 60 ticks/s")
	# AV4: he stands; the front reaches him.
	var hearts0 := rudy().hearts
	var hurt0 := sfx(&"hurt")
	var pass_on := -1
	var off_on := -1
	var fallen_on := -1
	for i in 400:
		await wait(1)
		var r := rudy()
		if pass_on < 0 and w.front > r.global_position.x:
			pass_on = i
		if pass_on >= 0 and off_on < 0 and not r.is_on_floor():
			off_on = i
		if fallen_on < 0 and r.mode == Rudy.Mode.FALLEN:
			fallen_on = i
			break
	if fallen_on < 0:
		check("AV4", false, "caught: off the floor within 1 tick of the front passing him, FALLEN within 40",
				"front passed on frame %d, off the floor on %d, never FALLEN in 400 frames; Rudy at %s, mode %s, gear %s, hearts %d" % [
					pass_on, off_on, rudy().global_position, mode_name(), Rudy.Gear.keys()[rudy().gear], rudy().hearts],
				"R16.2: where the front has passed, the pass's ground is gone; a fall below Main's kill line")
		check("AV5", false, "the pass is mended after AV4", "AV4 never caught him", "AV4 first")
	else:
		var hearts_fallen := rudy().hearts
		var hurt_fallen := sfx(&"hurt") - hurt0
		if not await _respawned():
			return
		var up := rudy().global_position
		check("AV4", sword_on_run and pass_on >= 0 and off_on - pass_on >= 0 and off_on - pass_on <= 1 and fallen_on - pass_on <= 40
				and hearts0 == 3 and hearts_fallen == 2 and hurt_fallen == 1
				and up.distance_to(LEVEL_5_START) <= 1.0 and rudy().gear == Rudy.Gear.NONE and main.state == Main.State.PLAYING
				and w.state == Avalanche.State.WAITING and not w.visible and is_equal_approx(w.front, LEVEL_5_FRONT),
				"caught with the sword: off the floor within 1 tick of the front passing him, FALLEN within 40, one heart lost; up at the start without gear; the wall waiting again",
				"sword before %s; front passed on frame %d, off the floor on %d, FALLEN on %d; hearts %d -> %d, hurt sounds +%d; up at %s, gear %s, Main %s; wall %s, shown %s, front %.1f" % [
					sword_on_run, pass_on, off_on, fallen_on, hearts0, hearts_fallen, hurt_fallen, up, Rudy.Gear.keys()[rudy().gear], state_name(),
					Avalanche.State.keys()[w.state], w.visible, w.front],
				"R16.2: caught is Main's fall (M-10 GDD), not a hit; reset() puts the wall back at x 60, WAITING, hidden")
		# AV5: the pass is whole again.
		var cuts: PackedStringArray = []
		var whole := true
		for g in pass_blocks():
			cuts.append("%s %.0f" % [g.name, g.cut])
			whole = whole and g.cut == 0.0
		place(Vector2(1000, SUMMIT_Y - 100.0), "100 px above the summit at x 1000, which the snow had taken")
		var landed := await _landed()
		var at := rudy().global_position
		check("AV5", whole and landed and absf(at.y - SUMMIT_Y) <= 0.5,
				"the pass is mended: every block has cut 0, and the summit at x 1000 holds him again",
				"cuts %s; landed %s at %s" % [", ".join(cuts), landed, at],
				"R16.2: reset() mends every block of the pass")

	# --- AV6 and AV8, then SH9's stomps, then AV7 and SH9 ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	w = wall()
	var art := w.get_node("Art") as Sprite2D
	var slope2 := level().get_node("Ground/Pass/Slope2") as PassGround
	print("INPUT: D held from the start until the wall runs")
	if not await hold_until(KEY_D, func() -> bool: return w.state == Avalanche.State.RUNNING, 120):
		abort("the wall did not start")
		return
	place(Vector2(6400, COURT_Y), "on the foot of the pass, 400 px past the wall's end, with the wall running")
	var settle_on := -1
	var states_before := {}
	for i in 120:
		await wait(1)
		if w.state == Avalanche.State.SETTLING:
			settle_on = i
			break
		states_before[w.state] = true
	var settle_front := w.front
	# From here, frame st is SETTLING's tick st, the brief's t (one frame, one tick).
	var shudder_max := 0.0
	var shudder_notes: PackedStringArray = []
	var fade_notes: PackedStringArray = []
	var steady_notes: PackedStringArray = []
	var cut_notes: PackedStringArray = []
	var wall_hidden_on := -1
	var prev_alpha := 1.0
	var st := 0
	while settle_on >= 0 and st < 120:
		await wait(1)
		st += 1
		if not w.visible:
			wall_hidden_on = st
			break
		if w.state != Avalanche.State.SETTLING or w.ticks_in_state != st:
			steady_notes.append("t %d: %s, ticks_in_state %d" % [st, Avalanche.State.keys()[w.state], w.ticks_in_state])
		if not is_equal_approx(w.front, END_X):
			steady_notes.append("t %d: front %.1f" % [st, w.front])
		if absf(art.position.y) > EPS or not art.scale.is_equal_approx(Vector2.ONE):
			steady_notes.append("t %d: Art y %.2f, scale %s" % [st, art.position.y, art.scale])
		if not is_equal_approx(slope2.cut, 2100.0):
			cut_notes.append("t %d: slope 2 cut %.0f" % [st, slope2.cut])
		var x := art.position.x
		var a := art.modulate.a
		if st <= 24:
			shudder_max = maxf(shudder_max, absf(x))
			if not is_equal_approx(a, 1.0):
				shudder_notes.append("t %d: alpha %.3f" % [st, a])
			if st == 24 and absf(x) > EPS:
				shudder_notes.append("t 24: Art x %.2f, not back at 0" % x)
		else:
			if absf(x) > EPS:
				fade_notes.append("t %d: Art x %.2f" % [st, x])
			if st <= 72 and not a < prev_alpha:
				fade_notes.append("t %d: alpha %.3f did not fall from %.3f" % [st, a, prev_alpha])
			if st >= 72 and a > EPS:
				fade_notes.append("t %d: alpha %.3f, not 0" % [st, a])
		prev_alpha = a
	var cuts_hidden: PackedStringArray = []
	var all_mended := true
	for b in pass_blocks():
		cuts_hidden.append("%s %.0f" % [b.name, b.cut])
		all_mended = all_mended and is_zero_approx(b.cut)
	var spent_on_hide := w.state == Avalanche.State.SPENT
	var after_states := {}
	var after_fronts := {}
	var after_shown := false
	for i in 120:
		await wait(1)
		after_states[w.state] = true
		after_fronts[w.front] = true
		after_shown = after_shown or w.visible
	if shudder_max <= 1.0 or shudder_max > 18.0 + EPS:
		shudder_notes.append("the largest swing was %.2f px" % shudder_max)
	var av6_ok := settle_on >= 0 and is_equal_approx(settle_front, END_X) and not states_before.has(Avalanche.State.SPENT) \
			and shudder_notes.is_empty() and fade_notes.is_empty() and steady_notes.is_empty() \
			and wall_hidden_on == 96 and spent_on_hide and after_states.keys() == [Avalanche.State.SPENT] \
			and after_fronts.keys() == [END_X] and not after_shown and rudy().hearts == 3
	check("AV6", av6_ok,
			"the front reaches x 6000 and settles there: two shudders (at most 18 px, back at 0 on tick 24), a fade over ticks 25-72, hidden and SPENT on tick 96, then SPENT and hidden for 120 ticks; hearts stay 3",
			"SETTLING %d frames after the placement, front %.1f (before it: %s); largest swing %.2f px; hidden on tick %d, %s; shudder %s; fade %s; steady %s; then 120 frames: states %s, fronts %s, shown %s; hearts %d" % [
				settle_on, settle_front, _wall_names(states_before.keys()), shudder_max, wall_hidden_on,
				Avalanche.State.keys()[w.state] if spent_on_hide else "not SPENT",
				"ok" if shudder_notes.is_empty() else "; ".join(shudder_notes.slice(0, 4)),
				"ok" if fade_notes.is_empty() else "; ".join(fade_notes.slice(0, 4)),
				"ok" if steady_notes.is_empty() else "; ".join(steady_notes.slice(0, 4)),
				_wall_names(after_states.keys()), str(after_fronts.keys()), after_shown, rudy().hearts],
			"R17.3: SETTLING when the front reaches 6000; Art's x 18 sin(2 pi t / 12), then 10 sin; alpha 1 - (t - 24) / 48; SPENT and hidden on t 96")
	check("AV8", settle_on >= 0 and wall_hidden_on > 0 and cut_notes.is_empty() and all_mended,
			"the cut while it settles: slope 2's cut is 2100 on every SETTLING tick, and every block's cut is 0 on the tick the wall is hidden",
			"%s; on the tick it was hidden (tick %d): %s" % [
				"slope 2 at 2100 on every SETTLING tick" if cut_notes.is_empty() else "; ".join(cut_notes.slice(0, 4)),
				wall_hidden_on, ", ".join(cuts_hidden)],
			"R17.3: the cut stays while it settles; SPENT mends every block of the pass")
	var ga := guard("GuardA")
	var gb := guard("GuardB")
	# A stomp that does not defeat its guard fails SH9 below, not the run, so
	# that SH7 still runs and names the stomp itself.
	var stomped_a := await _stomp(ga, "GuardA")
	var stomped_b := await _stomp(gb, "GuardB")
	place(Vector2(6200, COURT_Y), "on the foot, 100 px left of the waystone, the snow settled")
	await wait(2)
	print("INPUT: D held to x 6400, over the waystone")
	if not await hold_until(KEY_D, func() -> bool: return rudy().global_position.x >= 6400.0, 60):
		abort("Rudy did not walk over the waystone")
		return
	await wait(10)
	var lit := main.checkpoint_name
	var hearts_before := rudy().hearts
	var walk := {"floor": true, "low": INF, "note": ""}
	var on_pass := func() -> bool:
		var at := rudy().global_position
		walk["low"] = minf(walk["low"], at.x)
		if walk["floor"] and not (rudy().is_on_floor() and absf(at.y - COURT_Y) <= 1.0 and main.state == Main.State.PLAYING):
			walk["floor"] = false
			walk["note"] = "off the floor at %s, state %s" % [at, state_name()]
		return at.x <= WALK_BACK_X
	print("INPUT: A held to x 5600, onto the settled pass")
	var walked := await hold_until(KEY_A, on_pass, 180)
	await wait(5)
	place(SECOND_GAP, "over the second gap (3600-3900), with no input")
	if not await until(func() -> bool: return main.state == Main.State.DYING, 120):
		abort("Rudy did not fall into the second gap (at %s)" % rudy().global_position)
		return
	# SH9 reads the two guards on the first tick both are alive again, the tick
	# Main's reset() brought them back; from then on they march while he gets
	# up, as on any tick.
	var back := {"ok": false, "notes": PackedStringArray(["never alive again"]), "on": -1}
	var ticks := {"n": 0}
	var watch := func() -> bool:
		ticks["n"] += 1
		if back["on"] < 0 and not ga.dead and not gb.dead:
			var notes: PackedStringArray = []
			var ok := true
			for g: ShieldGuard in [ga, gb]:
				var start: Vector2 = LEVEL_5_STARTS[String(g.name)]
				var at := g.global_position
				var clank_on := (g.get_node("Clank") as Node2D).visible
				ok = ok and g.visible and g.state == ShieldGuard.State.MARCHING and g.facing == 1 and not clank_on \
						and at.x >= start.x - EPS and at.x <= start.x + 20.0 and is_equal_approx(at.y, start.y)
				notes.append("%s visible %s, %s, facing %d, Clank %s, at %s" % [g.name, g.visible,
						ShieldGuard.State.keys()[g.state], g.facing, clank_on, at])
			back["ok"] = ok
			back["notes"] = notes
			back["on"] = ticks["n"]
		return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY
	if not await until(watch, 300):
		abort("Rudy did not get back up after the death (state %s, %s)" % [state_name(), mode_name()])
		return
	var up7 := rudy().global_position
	var hearts_after := rudy().hearts
	var wall_back := w.state == Avalanche.State.WAITING and not w.visible
	var back_ok: bool = stomped_a and stomped_b and back["ok"] and back["on"] > 0
	var back_notes: PackedStringArray = ["defeated by the stomps before the death: GuardA %s, GuardB %s" % [stomped_a, stomped_b]]
	back_notes.append_array(back["notes"])
	back_notes.append("alive again on frame %d of %d after he fell" % [back["on"], ticks["n"]])
	print("INPUT: D held for 300 frames, into the fortress")
	key(KEY_D, true)
	var walk_states := {}
	for i in 300:
		await wait(1)
		walk_states[w.state] = true
	key(KEY_D, false)
	check("AV7", lit == "waystone" and walked and walk["floor"] and hearts_before == 3 and hearts_after == 2
			and absf(up7.x - SPAWN_X) <= 1.0 and absf(up7.y - COURT_Y) <= 1.0 and wall_back and walk_states.keys() == [Avalanche.State.WAITING],
			"after the waystone, onto the settled pass, on the floor at y 840 down to x 5600; then a fall into the second gap: one heart, up at x 6420; the wall waits while he walks the fortress",
			"checkpoint %s; walked left to x %.0f (5600 reached %s), on the floor every tick %s%s; hearts %d -> %d; up at %s; wall waiting and hidden %s; 300 frames of D: states %s, Rudy at x %.0f" % [
				lit, walk["low"], walked, walk["floor"], "" if walk["floor"] else " (%s)" % walk["note"], hearts_before, hearts_after,
				up7, wall_back, _wall_names(walk_states.keys()), rudy().global_position.x],
			"R17.3: SPENT mends the pass; R16.2: reset() after the death; Rudy never crosses x 900 from its left in the fortress")
	check("SH9", back_ok,
			"after a death, GuardA and GuardB, stomped before it, are back: alive, visible, MARCHING, facing right, at their starts",
			"; ".join(back_notes),
			"R16.2: reset(): alive, at its start, MARCHING, facing right, the Clank hidden")

	# --- SH1, and SH8's walking frames ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	gb = guard("GuardB")
	var bad_steps: PackedStringArray = []
	var lo := INF
	var hi := -INF
	var turned_at := -INF
	var sh1_states := {}
	var walk_seen := {}
	var walk_bad: PackedStringArray = []
	var x_before := gb.global_position.x
	var facing_before := gb.facing
	for i in 900:
		await wait(1)
		var x := gb.global_position.x
		if absf(absf(x - x_before) - GUARD_STEP) > EPS and bad_steps.size() < 4:
			bad_steps.append("frame %d: %.3f" % [i, x - x_before])
		if facing_before == 1 and gb.facing == -1 and turned_at == -INF:
			turned_at = x
		lo = minf(lo, x)
		hi = maxf(hi, x)
		sh1_states[gb.state] = true
		var t := texture_of(gb)
		if gb.state == ShieldGuard.State.MARCHING:
			if t.trim_prefix(ART) in GUARD_WALK and t.begins_with(ART):
				walk_seen[t] = true
			elif walk_bad.size() < 4:
				walk_bad.append("frame %d: %s" % [i, t])
		x_before = x
		facing_before = gb.facing
	check("SH1", bad_steps.is_empty() and lo >= GUARD_B.x - GUARD_STEP and hi <= GUARD_B_END + GUARD_STEP
			and turned_at >= GUARD_B_END - EPS and turned_at <= GUARD_B_END + GUARD_STEP and sh1_states.keys() == [ShieldGuard.State.MARCHING],
			"GuardB marches exactly 4/3 px a tick between x 7700 and 8500, turning at 8500",
			"900 frames: wrong steps %s; x from %.2f to %.2f; turned at x %.2f; states %s" % [
				str(bad_steps), lo, hi, turned_at, _guard_names(sh1_states.keys())],
			"R16.2: 80 px/s along its beat, start to start + 800, turning at each end at once")

	# --- SH2, and SH8's turning frames ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	gb = guard("GuardB")
	place(Vector2(8650, COURT_Y), "on courtyard 1, right of GuardB's beat, in front of it as it marches right, with no gear")
	if not await until(func() -> bool: return gb.global_position.x >= 8150.0 and gb.facing == 1, 400):
		abort("GuardB did not march toward Rudy")
		return
	print("INPUT: A held; Space when GuardB is 200 px away; A let go 30 frames after Space")
	key(KEY_A, true)
	if not await until(func() -> bool: return rudy().global_position.x - gb.global_position.x <= 200.0, 120):
		key(KEY_A, false)
		abort("Rudy did not come within 200 px of GuardB")
		return
	await press_once(KEY_SPACE)
	var cross := -1
	var turn_on := -1
	var flip_on := -1
	var x_turn := 0.0
	var still := true
	var turn_tex_ok := true
	var turn_tex_bad: PackedStringArray = []
	var faced_him := false
	var moved_toward := false
	var hearts_ok := true
	for i in 160:
		await wait(1)
		if i == 30:
			key(KEY_A, false)
		var gx := gb.global_position.x
		var rx := rudy().global_position.x
		if cross < 0 and rx < gx:
			cross = i
		if turn_on < 0 and gb.state == ShieldGuard.State.TURNING:
			turn_on = i
			x_turn = gx
		if gb.state == ShieldGuard.State.TURNING:
			if texture_of(gb) != ART + GUARD_TURN:
				turn_tex_ok = false
				if turn_tex_bad.size() < 3:
					turn_tex_bad.append("frame %d: %s" % [i, texture_of(gb)])
		if turn_on >= 0 and flip_on < 0:
			still = still and gx == x_turn
			if gb.state == ShieldGuard.State.MARCHING:
				flip_on = i
				faced_him = gb.facing == (1 if rx >= gx else -1)
		elif flip_on >= 0:
			moved_toward = absf((gx - x_turn) - GUARD_STEP * gb.facing) <= EPS and gb.facing == (1 if rx >= x_turn else -1)
			hearts_ok = hearts_ok and rudy().hearts == 3
			break
		hearts_ok = hearts_ok and rudy().hearts == 3
	key(KEY_A, false)
	check("SH2", key_turn_ok(cross, turn_on, flip_on) and still and faced_him and moved_toward and hearts_ok,
			"jumped over, it is TURNING the tick after he crosses it, stands still, and faces him on its 48th tick, then moves toward him",
			"crossed on frame %d, TURNING on %d, MARCHING again on %d (%d ticks); x unchanged %s (%.2f); faced him %s, moved toward him next %s; hearts 3 throughout %s" % [
				cross, turn_on, flip_on, flip_on - turn_on, still, x_turn, faced_him, moved_toward, hearts_ok],
			"R16.2: TURNING the tick after the crossing; still; on its 48th tick it faces the side Rudy is on")
	var turn_seen := turn_on >= 0

	# --- SH3, SH4: a cut from its front, then its touch ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	gb = guard("GuardB")
	if not await _take_sword_at_stand():
		return
	place(Vector2(8290, COURT_Y), "on courtyard 1 inside GuardB's beat, in front of it as it marches right, with the sword")
	print("INPUT: A for one frame, so he faces GuardB")
	await press_once(KEY_A)
	await wait(10)
	if not await until(func() -> bool: return rudy().global_position.x - gb.global_position.x <= 75.0, 500):
		abort("GuardB did not come within 75 px")
		return
	var clank := gb.get_node("Clank") as Node2D
	var stomp0 := sfx(&"stomp")
	var gap := rudy().global_position.x - gb.global_position.x
	print("INPUT: J, with GuardB %.1f px away" % gap)
	await press_once(KEY_J)
	var shown_on := -1
	var hidden_on := -1
	for i in 40:
		if clank.visible and shown_on < 0:
			shown_on = i
		if shown_on >= 0 and not clank.visible:
			hidden_on = i
			break
		await wait(1)
	check("SH3", not gb.dead and shown_on >= 0 and shown_on <= 3 and hidden_on - shown_on == CLANK_TICKS
			and rudy().gear == Rudy.Gear.SWORD and rudy().hearts == 3 and sfx(&"stomp") == stomp0,
			"a cut from its front is refused: it stays alive, sparks on its shield for 18 ticks, he keeps the sword",
			"J at %.1f px; dead %s; Clank shown %d frames after J, hidden %d frames after it appeared; gear %s, hearts %d, stomp sounds +%d" % [
				gap, gb.dead, shown_on, hidden_on - shown_on, Rudy.Gear.keys()[rudy().gear], rudy().hearts, sfx(&"stomp") - stomp0],
			"R16.2: while he is on the side it faces, a cut is refused: Clank for 18 ticks, nothing else")
	var hurt4 := sfx(&"hurt")
	var knocked := await until(func() -> bool: return rudy().gear == Rudy.Gear.NONE or rudy().hearts < 3, 120)
	check("SH4", knocked and rudy().gear == Rudy.Gear.NONE and rudy().hearts == 3 and sfx(&"hurt") == hurt4 + 1 and not gb.dead,
			"its shield does not stop its touch: walking into him it knocks the sword off",
			"gear %s, hearts %d, hurt sounds +%d, guard dead %s" % [Rudy.Gear.keys()[rudy().gear], rudy().hearts, sfx(&"hurt") - hurt4, gb.dead],
			"R16.2: any other touch is a hit, front or back (M-09 GDD: the sword goes first)")

	# --- SH5: a cut from behind ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	gb = guard("GuardB")
	if not await _take_sword_at_stand():
		return
	# Rudy, at the sword stand, is behind GuardB from the start: it must march
	# on regardless. If it does not reach x 7900, that fails SH5, not the run.
	if not await until(func() -> bool: return gb.global_position.x >= 7900.0, 300):
		check("SH5", false, "a cut from behind defeats it; it never turned, since he never passed it",
				"GuardB never marched to x 7900: at %s, %s, %d ticks in it, facing %d" % [gb.global_position,
					ShieldGuard.State.keys()[gb.state], gb.ticks_in_state, gb.facing],
				"R16.2: it turns only after Rudy crosses its x from its front, so Rudy behind it from the start does not stop it")
	else:
		place(Vector2(gb.global_position.x - 300.0, COURT_Y), "on courtyard 1, 300 px behind GuardB as it marches away, with the sword")
		await wait(1)
		print("INPUT: D held until GuardB is 70 px ahead, then J")
		var turning_seen := {"any": false}
		key(KEY_D, true)
		var near := await until(func() -> bool:
			turning_seen["any"] = turning_seen["any"] or gb.state == ShieldGuard.State.TURNING
			return gb.global_position.x - rudy().global_position.x <= 70.0, 120)
		key(KEY_D, false)
		await press_once(KEY_J)
		var dead5 := await until(func() -> bool:
			turning_seen["any"] = turning_seen["any"] or (not gb.dead and gb.state == ShieldGuard.State.TURNING)
			return gb.dead, 20)
		var ever_turning: bool = turning_seen["any"]
		check("SH5", near and dead5 and not ever_turning and texture_of(gb) == ART + GUARD_SQUASH,
				"a cut from behind defeats it; it never turned, since he never passed it",
				"reached 70 px %s; dead %s; ever TURNING %s; texture %s" % [near, gb.dead, ever_turning, texture_of(gb)],
				"R16.2: from behind, one cut defeats it")

	# --- SH6: over it, turn in the air, cut on landing ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	gb = guard("GuardB")
	if not await _take_sword_at_stand():
		return
	place(Vector2(8650, COURT_Y), "on courtyard 1, right of GuardB's beat, in front of it as it marches right, with the sword")
	if not await until(func() -> bool: return gb.global_position.x >= 8150.0 and gb.facing == 1, 400):
		abort("GuardB did not march toward Rudy")
		return
	print("INPUT: A held; Space at 180 px; once 70 px past it, A let go and D for one frame; on landing, D until within 85 px, then J")
	key(KEY_A, true)
	if not await until(func() -> bool: return rudy().global_position.x - gb.global_position.x <= 180.0, 120):
		key(KEY_A, false)
		abort("Rudy did not come within 180 px of GuardB")
		return
	await press_once(KEY_SPACE)
	var crossed6 := -1
	var phase := 0
	var landed6 := -1
	var dead_on := -1
	var dead_state := -1
	var dead_ticks := -1
	for i in 120:
		await wait(1)
		var r := rudy()
		var g_gap := gb.global_position.x - r.global_position.x
		if crossed6 < 0 and g_gap > 0.0:
			crossed6 = i
		if landed6 < 0 and i > 3 and r.is_on_floor():
			landed6 = i
		if gb.dead:
			dead_on = i
			break
		dead_state = gb.state
		dead_ticks = gb.ticks_in_state
		match phase:
			0:
				if crossed6 >= 0 and g_gap >= 70.0:
					key(KEY_A, false)
					key(KEY_D, true)
					phase = 1
			1:
				key(KEY_D, false)
				phase = 2
			2:
				if landed6 >= 0:
					if g_gap > 85.0:
						key(KEY_D, true)
					else:
						key(KEY_D, false)
						key(KEY_J, true)
						phase = 3
			3:
				key(KEY_J, false)
				phase = 4
	for k: Key in [KEY_A, KEY_D, KEY_J]:
		key(k, false)
	check("SH6", dead_on >= 0 and dead_state == ShieldGuard.State.TURNING and dead_ticks < TURN_TICKS,
			"over it and back by input: it is dead while still TURNING, before its 48th tick",
			"crossed on frame %d, landed on %d, dead on %d; on the frame before: %s, %d ticks in it; hearts %d, gear %s" % [
				crossed6, landed6, dead_on, ShieldGuard.State.keys()[dead_state] if dead_state >= 0 else "-", dead_ticks,
				rudy().hearts, Rudy.Gear.keys()[rudy().gear]],
			"R16.2, probe G4: over, turn, cut in 28-36 ticks, inside the 48-tick turn")

	# --- SH7, and SH8's squashed frame ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	gb = guard("GuardB")
	var stomp7 := sfx(&"stomp")
	place(Vector2(gb.global_position.x + 10.0, COURT_Y - GUARD_TOP - 150.0),
			"150 px above GuardB's helmet, 10 px right of its centre, falling with no input")
	var dead7 := await until(func() -> bool: return gb.dead or rudy().hearts < 3, 90)
	var rose := false
	for i in 3:
		if rudy().velocity.y < 0.0:
			rose = true
			break
		await wait(1)
	check("SH7", dead7 and gb.dead and sfx(&"stomp") == stomp7 + 1 and rudy().hearts == 3 and rose,
			"a stomp on the helmet defeats it, and he bounces",
			"dead %s, stomp sounds +%d, hearts %d, rising within 2 frames %s" % [gb.dead, sfx(&"stomp") - stomp7, rudy().hearts, rose],
			"R16.2: a stomp on its top, through the goblin's own _touch()")
	var squash := texture_of(gb)
	check("SH8", walk_seen.size() == 2 and walk_bad.is_empty() and turn_seen and turn_tex_ok and squash == ART + GUARD_SQUASH,
			"its frames: -WALK-A and -WALK-B while it marches, -TURN on every tick of TURNING, -SQUASH once defeated",
			"marching (SH1): seen %s, others %s; turning (SH2): watched %s, mismatches %s; defeated (SH7): %s" % [
				str(walk_seen.keys()), str(walk_bad), turn_seen, str(turn_tex_bad), squash],
			"R16.2: ENEMY-GUARD-* under res://content/level_5/art/")

	# --- FP1: the health pack on the tower ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var pack := level().get_node_or_null("Enemies/HealthPack") as HealthPack
	if pack == null:
		pack = level().find_child("HealthPack", true, false) as HealthPack
	if pack == null:
		abort("Level 5 has no HealthPack")
		return
	if not await _fall_once():
		return
	var two := rudy().hearts
	place(Vector2(PACK.x - 60.0, PACK.y), "on the tower, 60 px left of the health pack, at %d hearts" % two)
	await wait(2)
	print("INPUT: D held until the pack is taken")
	var took := await hold_until(KEY_D, func() -> bool: return pack.taken, 60)
	var healed := rudy().hearts
	if not await _fall_once():
		return
	check("FP1", two == 2 and took and healed == 3 and not pack.taken and pack.visible and pack.global_position.distance_to(PACK) <= EPS,
			"at 2 hearts the pack on the tower gives one back; after a death it is back on the tower",
			"hearts %d, taken %s, hearts then %d; after a fall: taken %s, visible %s, at %s" % [two, took, healed, pack.taken, pack.visible, pack.global_position],
			"R16.2: Level 2's health pack under Enemies, on the tower")
	finish()


## SH2's timing, from R16.2: TURNING on the tick after the crossing, and back
## to MARCHING on its 48th tick.
func key_turn_ok(cross: int, turn_on: int, flip_on: int) -> bool:
	return cross >= 0 and turn_on == cross + 1 and flip_on - turn_on == TURN_TICKS


## A fixture onto the sword stand at the outer wall, then D for one frame so
## he faces right.
func _take_sword_at_stand() -> bool:
	place(SWORD_STAND, "on the sword stand at the outer wall")
	if not await until(func() -> bool: return rudy().gear == Rudy.Gear.SWORD, 30):
		abort("Rudy did not take the sword at the stand")
		return false
	print("INPUT: D for one frame, so he faces right")
	await press_once(KEY_D)
	await wait(10)
	return true


## A fixture 150 px above a guard's top, 10 px right of its centre, then the
## fall onto it with no input. Whether it defeated the guard; the caller's check
## says so if not.
func _stomp(g: ShieldGuard, what: String) -> bool:
	place(Vector2(g.global_position.x + 10.0, g.global_position.y - GUARD_TOP - 150.0),
			"150 px above %s's helmet, 10 px right of its centre, falling with no input" % what)
	if not await until(func() -> bool: return g.dead, 60):
		print("NOTE: Rudy's fall did not defeat %s (dead %s, hearts %d)" % [what, g.dead, rudy().hearts])
		await wait(30)
		return false
	await wait(30)
	return true


## A fixture over the first gap, then the fall, until he is back in play.
func _fall_once() -> bool:
	place(FIRST_GAP, "over the first gap (1800-2050), with no input")
	if not await until(func() -> bool: return main.state == Main.State.DYING, 120):
		abort("Rudy did not fall out of the level")
		return false
	return await _respawned()


## Until Main is back in play after a death.
func _respawned() -> bool:
	if not await until(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 300):
		abort("Rudy did not get back up after the death (state %s, %s)" % [state_name(), mode_name()])
		return false
	return true


## After a placement in the air: whether he lands within 30 frames. It waits a
## frame first, since is_on_floor() still tells of the frame before the
## placement.
func _landed() -> bool:
	await wait(1)
	return await until(func() -> bool: return rudy().is_on_floor(), 30)


## A fresh Main on Level 5, in play at its start.
func _fresh(why: String) -> void:
	await fresh_main(LEVEL_5, false)
	print("FIXTURE: a fresh Main on Level 5, in play at its start (Main.level_path %s): %s" % [Main.level_path, why])
	if level_file() != LEVEL_5:
		abort("Main did not run Level 5 (%s)" % level_file())


func level() -> Node:
	return main.get_child(0)


func wall() -> Avalanche:
	return level().get_node("Enemies/Avalanche") as Avalanche


func guard(node_name: String) -> ShieldGuard:
	return level().get_node("Enemies/" + node_name) as ShieldGuard


func pass_blocks() -> Array[PassGround]:
	var blocks: Array[PassGround] = []
	for child in level().get_node("Ground/Pass").get_children():
		if child is PassGround:
			blocks.append(child)
	return blocks


func texture_of(e: Node) -> String:
	var art := e.get_node("Art") as Sprite2D
	return art.texture.resource_path if art.texture else ""


func _wall_names(states: Array) -> String:
	return str(states.map(func(s: int) -> String: return Avalanche.State.keys()[s]))


func _guard_names(states: Array) -> String:
	return str(states.map(func(s: int) -> String: return ShieldGuard.State.keys()[s]))
