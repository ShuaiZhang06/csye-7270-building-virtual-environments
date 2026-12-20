extends "res://tests/scorpion_rule_test.gd"
## Level 6's things (CHANGE-BRIEF.md Revision 19, R19.2 and R19.4): Aldric Voss
## and his three phases, the crystal gate, the outer floors, the arena stand,
## the bar, the circle that shows when he falls; the dig ledges and the pack on
## the approach; and X28's camera lock, each in the real Level 6 run by the
## real Main.
##   HOME=../scratch-home ./scripts/run-test.sh test_level_6.tscn 60 300
##
## VS1 Asleep. With Rudy at the start for 300 ticks, and then placed at
##     (5850, 840), past the gate, for 120 more: Voss HOVER at home, not
##     awake, health 24; the gate open; the bar hidden; no bolt shown.
## VS2 The wake. From (5850, 840) Rudy walks right: Voss is awake within 1
##     tick of his x reaching 5920; the gate is closed; the bar shows 12 lit
##     pips; Voss flies toward (7120, 320) at 12 px a tick.
## VS3 Phase 1's rhythm, from the wake: each TELEGRAPH lasts exactly 36 ticks,
##     with the CAST frame on every tick; each VOLLEY starts exactly 150 ticks
##     after the last; after the third he is LAND at (6560, 960) for exactly
##     120 ticks; then HOVER.
## VS4 A volley. On VOLLEY's first tick three bolts show at his position +
##     (0, -110). The middle one points at Rudy's position - (0, 64) on that
##     tick, within 0.5 degrees, and the others 14 degrees either side; each
##     moves exactly 8 px a tick. Rudy, without gear and standing still, is
##     hit by the middle one: hearts 3 -> 2, one more hurt sound, the bolt
##     hidden.
## VS5 Blocked. Rudy with the sword, on the floor, holding K toward Voss: the
##     bolt that reaches him bursts; hearts 3, gear SWORD, no hurt sound.
## VS6 The cut. While he descends to kneel (HOVER), a swing that overlaps him
##     is refused: health 24, Ward shown for exactly 18 ticks. In LAND, one
##     swing takes exactly 2, though its live box overlaps him for several
##     ticks; the next swing 2 more.
## VS7 His touch. Rudy placed overlapping Voss while he hovers is hit (hearts
##     or gear lost, one more hurt sound). Rudy falling onto him while he
##     kneels: no stomp sound, no hit, health unchanged.
## VS8 The first threshold. The swing that brings him to 16 makes him HURT for
##     exactly 30 ticks; a swing during it leaves 16; then phase 2, and his
##     next TELEGRAPH is for SHARDS.
## VS9 Shards. On SHARDS's tell the three spots are at Rudy's x and 220 px
##     either side, glowing for exactly 48 ticks before the drop. A Rudy on the
##     middle spot holding K is hit (gear lost); a Rudy 80 px off every spot is
##     not.
## VS10 Spikes. The crater glows for exactly 48 ticks, then the spikes rise. A
##     Rudy in the crater holding K is hit; a Rudy on PlatformA is not.
## VS11 Phase 2's rhythm: SHARDS, VOLLEY, SPIKES, VOLLEY, each tell 150 ticks
##     after the last; then LAND for exactly 90 ticks.
## VS12 The second threshold and the floor. The swing that brings him to 8
##     makes him HURT for 30 ticks; then phase 3, his next TELEGRAPH is for
##     BEAM, and both outer floors shake for 36 ticks and lose their
##     collision: a Rudy placed on FloorR falls. The crater and the platforms
##     still hold him.
## VS13 The beam. On its tell's first tick beam_y is Rudy's feet - 100. The bar
##     moves 18 px a tick. A Rudy standing still is hit. A Rudy who jumps when
##     the bar is 150 px from him is not. A Rudy blocking toward it: it
##     bursts, hearts and gear unchanged, and his x moves no more than his own
##     walking.
## VS14 The end. The swing that brings him to 0 makes him DEFEATED; every bolt,
##     shard and the beam is hidden; exactly 90 ticks later he is dead and
##     hidden, and on that tick the circle shows and the bar hides. Rudy
##     walking into the circle: COMPLETE.
## VS15 A fall carries on. In phase 3, with the waystone lit, Rudy walks off
##     the crater's edge into the right pit: hearts down by 1; he gets up at
##     (5840, 840); Voss's health and phase are unchanged, he is awake, nothing
##     amber is shown, and he starts a new cycle; both floors are still
##     crumbled and the gate closed.
## VS16 The last heart starts over. Then Rudy falls until his last heart goes:
##     he is back at (300, 840), the waystone dark, and level_6_fresh() holds.
## AS1 The arena stand. Rudy takes it; it is back exactly 180 ticks later; a
##     Rudy without gear standing in it then has the sword. Passed with the
##     sword, it stays.
## BB1 The bar. While he is awake and alive, its lit pips equal his health / 2
##     on every tick, through a phase of cuts.
## DL1 A dig ledge: Rudy placed on DigLedgeA, TOUCHED, CRACKED 36 ticks later
##     and FALLEN 24 after that; its Art texture is ENV-DIG-LEDGE, then
##     -CRACKED, under res://content/level_6/art/.
## LP1 The health pack on the mound: at 2 hearts, touching it gives one back
##     and it is taken. After a death it is back at (4020, 720), not taken and
##     visible.
## CM1 The camera (X28). Rudy placed at (5000, 840) walks right: below x 5600
##     the view's centre follows him; within 60 ticks of his x reaching 5600
##     the view's left edge (centre - 960) is 5600 +- 2, and it stays so for
##     600 ticks while he moves about the arena (hits there are printed, not
##     asserted). Revision 20 widened the tolerance from R19.4's 0.5 px: the
##     camera eases in and is 1.9 px off at tick 60.
## CM2 Back at the opening. After VS16's start over, on the first tick he is
##     back at (300, 840), the view's left edge is 0.
##
## How it runs. Four parts, each on a fresh Main, printed as a FIXTURE:
## - Part 1 checks AS1, then fights Voss to his end with real cuts, for BB1 and
##   VS14. It runs first, so that a stand that never fills again fails AS1
##   before part 2 needs the stand.
## - Part 2 fights Voss through his three phases for VS1-VS13, VS15, VS16 and
##   CM2. Between the moments a check needs, Rudy waits at PARK, behind the
##   closed gate, where nothing of Voss's reaches him (bolts burst on the gate,
##   the shards' spots stay 40 px inside the arena, the beam bursts 200 px
##   outside it); before a moment, a fixture puts him where the check says.
##   His sword is lost to the hits VS7, VS9, VS10 and VS13 call for, and taken
##   again at the arena stand, by fixture, when a check needs it.
## - Part 3 checks DL1 and LP1; part 4 checks CM1.
## Health is lowered only by real swings (J). Hits that a check does not
## measure are printed (HIT lines), not asserted.
##
## Rules it keeps (R19.4): it drives Rudy only with key events carrying both
## codes (the base's key()), and every placement of Rudy is a printed FIXTURE.
## It reads Voss's state, ticks_in_state, health, phase, awake, move, landing,
## spots, beam_y, dead, visible, position and Art texture path; his Ward's
## visible; each bolt's, shard's and the beam's visible, position, direction,
## marked, falling and aiming; the gate's closed and each floor's state and
## their collision shapes' disabled; the spikes' state and height; the
## circle's visible and unlocked; the bar's visible and lit_pips; a guard's
## dead, state and position; a dig ledge's state and Art texture path; the
## swords' and the pack's taken and visible; the waystone's lit; Rudy's
## hearts, gear, mode, position, velocity, is_on_floor(), is_blocking() and
## is_slashing(); Main.state, Main.checkpoint_name, Sfx counts and the
## viewport's Camera2D. It never calls _touch(), defeat(), reset(), crumble(),
## mend(), close(), open(), glow(), rise(), launch() or any handler, never
## sets a state, and never reads a member whose name starts with _. Every
## frame is one physics tick (--fixed-fps 60), and every wait goes through
## step(), which records one snapshot a frame, always at the same point, so
## the gaps it measures are exact. Expected values come from Revision 19,
## never from the scripts' constants.
## Written by Claude Code (Claude Opus 5.5) in the Level 6 session, 2026-12-19.

const ART := "res://content/level_6/art/" ## R19.2, Art
const LEDGE_ART := "ENV-DIG-LEDGE.png"
const LEDGE_CRACKED_ART := "ENV-DIG-LEDGE-CRACKED.png"
const CAST_ART := "ENEMY-VOSS-CAST.png"
const GATE_X := 5600.0 ## R19.2: the crystal gate, and the arena's left edge
const WAKE_X := 5920.0 ## R19.2: he wakes when Rudy's x reaches this
const PAST_GATE := Vector2(5850, 840) ## R19.4, VS1
const WAYSTONE := Vector2(5720, 840) ## R19.2: the level's Waystone
const SPAWN := Vector2(5840, 840) ## R19.2, Y7: its SpawnPoint, inside the gate
const STAND := Vector2(5840, 840) ## R19.2: Enemies/ArenaStand
## Outside the gate on the Middle ground, 200 px right of GuardC's beat
## (4700-5000): out of reach of everything Voss does (see the header).
const PARK := Vector2(5200, 840)
const SIDE_R := Vector2(7120, 320) ## R19.2: his right side point
const KNEEL := Vector2(6560, 960) ## R19.2: where he kneels in LAND
const FLY := 12.0 ## R19.2: px a tick
const TELL := {"VOLLEY": 36, "SHARDS": 48, "SPIKES": 48, "BEAM": 36} ## R19.2, Y3
const SLOT := 150 ## R19.2: one attack's tell starts 150 ticks after the last one's
const LAND_TICKS := [120, 90, 90] ## R19.2: his kneel, by phase
const HURT_TICKS := 30 ## R19.2
const DEFEAT_TICKS := 90 ## R19.2
const WARD_TICKS := 18 ## R19.2
const HAND := Vector2(0, -110) ## R19.2: his bolts leave 110 px above his feet
const CHEST := 64.0 ## R19.2: aimed at Rudy's chest, 64 px above his feet
const FAN_DEG := 14.0 ## R19.2
const BOLT_STEP := 8.0 ## R19.2: px a tick
const SPREAD := 220.0 ## R19.2: the shards' spots, either side of Rudy's x
const BEAM_HEAD := 100.0 ## R19.2: the beam at Rudy's feet - 100
const BEAM_STEP := 18.0 ## R19.2: px a tick
const BEAM_HALF := 100.0 ## R19.2: the bar is 200 px long
const CUT := 2 ## R19.2: a cut takes 2
const STAND_BACK := 180 ## R19.2, Y9
const SHAKE_TICKS := 36 ## R19.2: the outer floors shake for 0.6 s
const CRACK_TICKS := 36 ## R19.2: a dig ledge, as Level 2's crumbling ledge
const FALL_TICKS := 24 ## R19.2
## In the crater, 80 px left of where he kneels: facing right, his swing's box
## (56 px wide, 22-78 px in front of him) reaches Voss's 72 px box there, and
## Voss's box never reaches him while he comes down from the right.
const CUT_SPOT := Vector2(6480, 960)
const CRATER_Y := 960.0 ## R19.2: the crater's floor
const PLATFORM_A := Vector2(6240, 700) ## R19.2: the middle of PlatformA (6120-6360), its walk line
const SPIKE_SPOT := Vector2(6400, 960) ## in the crater, clear of where he kneels
const OFF_SPOT := 80.0 ## R19.4, VS9
const JUMP_AT := 150.0 ## R19.4, VS13: the bar's near end this far from his centre
const RIGHT_EDGE := Vector2(6700, 960) ## in the crater, right of where he kneels (6524-6596)
const LEDGE_A := Vector2(2296, 780) ## above the middle of DigLedgeA (2200-2392, walk line 840)
const DIG_GAP := Vector2(2490, 700) ## over the dig's gap (2392-2588)
const MOUND := Vector2(3940, 720) ## on the mound (3900-4140, top 720), left of the pack
const PACK := Vector2(4020, 720) ## R19.2: Enemies/HealthPack
const CAM_FROM := Vector2(5000, 840) ## R19.4, CM1
## CM1's "follows him", as this test reads it: on each of the 20 ticks before
## he reaches x 5600 the view's centre moves right, is not ahead of him, and is
## at most a quarter of the view (480 px) behind him. A lock that came early
## would put the centre ahead of him; a camera left behind would fall back.
const FOLLOW_GAP := 480.0
const EPS := 0.01 ## px
const CAM_TOL := 2.0 ## px, CM1 (Revision 20, R20.1; R19.4 had 0.5)

var _log: Array[Dictionary] = []
var _lag := 1 ## frames from a key's press to its first effect, measured in part 1
var _hits_seen := 0


func _ready() -> void:
	await _part_1()
	if aborted:
		return
	await _part_2()
	if aborted:
		return
	await _part_3()
	if aborted:
		return
	await _part_4()
	if aborted:
		return
	finish()


# --- Part 2: three phases, for VS1-VS13, VS15, VS16 and CM2 ---

func _part_2() -> void:
	await _fresh("part 2: Voss through his three phases")
	if aborted:
		return
	var v := voss()
	# VS1
	var f0 := _log.size()
	await step(300)
	place(WAYSTONE, "over the waystone, left of the wake line, to light it for the falls of VS12 and VS15")
	await step(10)
	var lit := (level().get_node("Waystone") as Waystone).lit
	place(PAST_GATE, "past the gate, 70 px left of the wake line (he takes the arena stand's sword there)")
	await step(120)
	var bad := _frames_where(f0, _log.size(), func(s: Dictionary) -> bool:
		return s.vs != Voss.State.HOVER or s.pos.distance_to(LEVEL_6_HOME) > EPS or s.awake or s.hp != 24 \
				or s.gate or not s.gshape or s.bar or s.bv.has(true))
	check("VS1", bad.is_empty(),
			"asleep: with Rudy at the start for 300 ticks, then past the gate for 120, Voss HOVER at home, not awake, health 24; the gate open; the bar hidden; no bolt shown",
			"%d frames; %s; waystone lit %s, checkpoint %s, gear %s" % [_log.size() - f0, "all as expected" if bad.is_empty() else "wrong on frames %s: %s" % [str(bad.slice(0, 4)), _say(_log[bad[0]])],
				lit, main.checkpoint_name, _gear()],
			"R19.2: asleep until Rudy's x reaches 5920; the gate open and the bar hidden while he sleeps")

	# VS2
	print("INPUT: D held until Voss wakes")
	var w0 := _log.size()
	key(KEY_D, true)
	var woke := await til(func() -> bool: return v.awake, 60)
	key(KEY_D, false)
	var reach := _first(w0, _log.size(), func(s: Dictionary) -> bool: return s.rx.x >= WAKE_X)
	var awake_on := _first(w0, _log.size(), func(s: Dictionary) -> bool: return s.awake)
	if not woke or awake_on < 0:
		abort("Voss did not wake (Rudy at %s)" % rudy().global_position)
		return
	var sw: Dictionary = _log[awake_on]
	await til(func() -> bool: return v.global_position.distance_to(SIDE_R) <= EPS, 80)
	var steps: Array[float] = []
	for i in range(awake_on + 1, _log.size()):
		steps.append(_log[i].pos.x - _log[i - 1].pos.x)
	var fly_ok: bool = steps.size() >= 2 and _log[_log.size() - 1].pos.distance_to(SIDE_R) <= EPS
	for i in steps.size():
		var y_same: bool = absf(_log[awake_on + 1 + i].pos.y - SIDE_R.y) <= EPS
		if not y_same or steps[i] <= 0.0 or steps[i] > FLY + EPS or (i < steps.size() - 1 and absf(steps[i] - FLY) > EPS):
			fly_ok = false
	check("VS2", reach >= 0 and awake_on - reach >= 0 and awake_on - reach <= 1 and sw.gate and not sw.gshape and sw.bar and sw.lit_pips == 12 and fly_ok,
			"the wake: awake within 1 tick of Rudy's x reaching 5920; the gate closed; the bar shows 12 lit pips; he flies toward (7120, 320) at 12 px a tick",
			"x reached 5920 on frame %d, awake on frame %d; gate closed %s (shape disabled %s); bar shown %s, %d lit; %d steps %s, then at %s" % [
				reach - w0, awake_on - w0, sw.gate, sw.gshape, sw.bar, sw.lit_pips, steps.size(), str(steps.slice(0, 5)), v.global_position],
			"R19.2: awake on the first tick Rudy's x is 5920 or more (he reads it a tick late); the gate closes; 12 px a tick to the side point")

	# VS3 and VS5: phase 1's first cycle, Rudy blocking on FloorL.
	var hurt0 := sfx(&"hurt")
	print("INPUT: K held, facing right, through phase 1's first cycle")
	key(KEY_K, true)
	var land_seen := [false]
	var done := await til(func() -> bool:
		if v.state == Voss.State.LAND:
			land_seen[0] = true
		return land_seen[0] and v.state == Voss.State.HOVER, 900)
	key(KEY_K, false)
	if not done:
		abort("phase 1's first cycle did not end (Voss %s)" % _voss_say())
		return
	var e3 := _log.size()
	var tells := _runs(awake_on, e3, Voss.State.TELEGRAPH)
	var volleys := _runs(awake_on, e3, Voss.State.VOLLEY)
	var lands := _runs(awake_on, e3, Voss.State.LAND)
	var cast_ok := true
	for t in tells:
		for i in range(t[0], t[0] + t[1]):
			cast_ok = cast_ok and _log[i].tex == CAST_ART
	var lens := tells.map(func(t: Array) -> int: return t[1])
	var gaps := _gaps(volleys)
	var land_ok: bool = lands.size() == 1 and volleys.size() == 3 and lands[0][0] > volleys[2][0] and lands[0][1] == LAND_TICKS[0]
	if land_ok:
		for i in range(lands[0][0], lands[0][0] + lands[0][1]):
			land_ok = land_ok and _log[i].pos.distance_to(KNEEL) <= EPS
	check("VS3", tells.size() == 3 and lens == [36, 36, 36] and cast_ok and gaps == [SLOT, SLOT] and land_ok and _log[e3 - 1].vs == Voss.State.HOVER,
			"phase 1's rhythm: each TELEGRAPH 36 ticks with the CAST frame throughout; VOLLEY every 150 ticks; after the third, LAND at (6560, 960) for exactly 120 ticks; then HOVER",
			"tells %s (CAST throughout %s); volleys at %s, gaps %s; LAND runs %s; then %s" % [str(lens), cast_ok, str(volleys.map(func(r: Array) -> int: return r[0] - awake_on)),
				str(gaps), str(lands.map(func(r: Array) -> Array: return [r[0] - awake_on, r[1]])), Voss.State.keys()[_log[e3 - 1].vs]],
			"R19.2: TELEGRAPH 36 (0.6 s GDD), slots of 150 ticks (2.5 s GDD), phase 1 kneels 120 (2 s GDD)")
	var blocked := 0
	var near_miss: PackedStringArray = []
	for r in volleys:
		var gone := _first(r[0], e3, func(s: Dictionary) -> bool: return not s.bv[0])
		if gone > 0:
			var last: Dictionary = _log[gone - 1]
			var d: float = last.bp[0].distance_to(_log[gone].rx - Vector2(0, CHEST))
			near_miss.append("%.0f" % d)
			if d <= 60.0 and _log[gone].block:
				blocked += 1
	check("VS5", blocked >= 1 and sfx(&"hurt") == hurt0 and rudy().hearts == 3 and rudy().gear == Rudy.Gear.SWORD,
			"blocked: Rudy with the sword, on the floor, holding K toward Voss: the bolt that reaches him bursts; hearts 3, gear SWORD, no hurt sound",
			"%d of 3 middle bolts burst at his shield (last seen %s px from his chest); hurt sounds +%d; hearts %d, gear %s" % [blocked, ", ".join(near_miss), sfx(&"hurt") - hurt0, rudy().hearts, _gear()],
			"R19.2, Y3: bolts ask block_shot() first")

	# VS7, his touch while he hovers: at his side point, phase 1's second cycle.
	if not await til(func() -> bool: return v.state == Voss.State.HOVER and v.global_position.distance_to(SIDE_R) <= EPS, 120):
		abort("Voss did not reach his side point (%s)" % _voss_say())
		return
	var t_hurt := sfx(&"hurt")
	var t_hearts := rudy().hearts
	var t_gear := rudy().gear
	place(SIDE_R + Vector2(0, 80), "overlapping Voss as he hovers at his side point (7120, 320), feet 80 px below his")
	await til(func() -> bool: return sfx(&"hurt") > t_hurt, 5)
	var touch_hit := sfx(&"hurt") - t_hurt == 1 and (rudy().hearts < t_hearts or (t_gear == Rudy.Gear.SWORD and rudy().gear == Rudy.Gear.NONE))
	var touch_said := "hurt sounds +%d, hearts %d -> %d, gear %s -> %s" % [sfx(&"hurt") - t_hurt, t_hearts, rudy().hearts, Rudy.Gear.keys()[t_gear], _gear()]
	if not await til(func() -> bool: return rudy().mode == Rudy.Mode.PLAY and rudy().is_on_floor() and absf(rudy().velocity.x) < EPS, 120):
		abort("Rudy did not come to a stand after Voss's touch (%s)" % _rudy_say())
		return

	# VS4: the next volley, Rudy without gear, standing still.
	if not await til(func() -> bool: return v.state == Voss.State.VOLLEY, 240):
		abort("no volley came (%s)" % _voss_say())
		return
	var vf: Dictionary = _log[_log.size() - 1]
	var hand: Vector2 = vf.pos + HAND
	var aim: Vector2 = (vf.rx - Vector2(0, CHEST)) - hand
	var at_hand: bool = vf.bv == [true, true, true] and vf.bp.all(func(p: Vector2) -> bool: return p.distance_to(hand) <= EPS)
	var a_mid := rad_to_deg(absf(angle_difference(vf.bd[0].angle(), aim.angle())))
	var a_b := rad_to_deg(angle_difference(vf.bd[0].angle(), vf.bd[1].angle()))
	var a_c := rad_to_deg(angle_difference(vf.bd[0].angle(), vf.bd[2].angle()))
	var fan_ok := absf(absf(a_b) - FAN_DEG) <= 0.01 and absf(absf(a_c) - FAN_DEG) <= 0.01 and signf(a_b) != signf(a_c)
	var still: bool = vf.floor and absf(rudy().velocity.x) < EPS and vf.gear == Rudy.Gear.NONE
	await step()
	var nf: Dictionary = _log[_log.size() - 1]
	var step_ok := true
	var moved: PackedStringArray = []
	for i in 3:
		if nf.bv[i]:
			var d: float = nf.bp[i].distance_to(vf.bp[i])
			moved.append("%.3f" % d)
			step_ok = step_ok and absf(d - BOLT_STEP) <= EPS
	var h_hurt := sfx(&"hurt")
	var h_hearts := rudy().hearts
	var hit_on := -1
	var mid_gone := false
	for i in 200:
		await step()
		if sfx(&"hurt") > h_hurt:
			hit_on = i
			mid_gone = not _log[_log.size() - 1].bv[0] and _log[_log.size() - 2].bv[0]
			break
	check("VS4", at_hand and a_mid <= 0.5 and fan_ok and step_ok and moved.size() >= 1 and still and hit_on >= 0 and mid_gone
			and h_hearts == 3 and rudy().hearts == 2 and sfx(&"hurt") - h_hurt == 1,
			"a volley: three bolts at his hand on VOLLEY's first tick, the middle aimed at Rudy's chest (within 0.5 degrees), the others 14 degrees either side, 8 px a tick; Rudy without gear, standing still, is hit by the middle one",
			"at his hand %s; middle off by %.3f degrees; the others at %.3f and %.3f; steps %s; Rudy standing still %s (gear %s); hit %d frames later, the middle bolt hidden on that frame %s; hearts %d -> %d, hurt sounds +%d" % [
				at_hand, a_mid, a_b, a_c, ", ".join(moved), still, Rudy.Gear.keys()[vf.gear], hit_on, mid_gone, h_hearts, rudy().hearts, sfx(&"hurt") - h_hurt],
			"R19.2: VOLLEY's first tick, from 110 px above his feet, aimed at Rudy's chest, a fan of 14 degrees, 8 px a tick")
	# The sword again, and the measured lag of a key.
	if not await _arm("for the cuts of VS6 and VS8"):
		return
	place(PARK, "behind the gate, where nothing of Voss's reaches, until he comes down to kneel")
	await step(5)
	var lag_from := _log.size()
	await tap(KEY_J)
	await til(func() -> bool: return rudy().is_slashing(), 5)
	_lag = _log.size() - lag_from
	print("NOTE: a swing starts %d frame(s) after J is sent" % _lag)
	await til(func() -> bool: return not rudy().is_slashing(), 30)

	# VS6 and VS8: his second landing.
	if not await til(func() -> bool: return v.landing, 500):
		abort("Voss did not come down to kneel (%s)" % _voss_say())
		return
	place(CUT_SPOT, "in the crater, 80 px left of where he kneels, as he starts down")
	await step(2)
	await tap(KEY_D)
	await til(func() -> bool: return rudy().is_on_floor() and absf(rudy().velocity.x) < EPS, 20)
	# A swing whose last live tick is the one before he kneels (see _ticks_to_kneel()).
	if not await til(func() -> bool: return _ticks_to_kneel() <= 11 + _lag, 80):
		abort("could not time the swing on his way down")
		return
	var r_at := _ticks_to_kneel()
	var d0 := _log.size()
	print("INPUT: J with Voss %d ticks from kneeling" % r_at)
	await tap(KEY_J)
	await til(func() -> bool: return v.state == Voss.State.LAND, 30)
	var land_on := _log.size() - 1
	await til(func() -> bool: return not rudy().is_slashing(), 30)
	await step(WARD_TICKS + 2)
	var ward_runs := _runs_of(d0, _log.size(), func(s: Dictionary) -> bool: return s.ward)
	var ward_on: int = ward_runs[0][0] if not ward_runs.is_empty() else -1
	var hp_flat := _frames_where(d0, _log.size(), func(s: Dictionary) -> bool: return s.hp != 24).is_empty()
	var refused: bool = r_at == 11 + _lag and ward_runs.size() == 1 and ward_runs[0][1] == WARD_TICKS and _log[ward_on].vs == Voss.State.HOVER and _log[ward_on].land and hp_flat
	var refused_said := "swing sent %d ticks before he knelt; ward runs %s (on frame %d, Voss %s, landing %s); health stayed 24 %s" % [r_at,
			str(ward_runs.map(func(r: Array) -> Array: return [r[0] - d0, r[1]])), ward_on - d0,
			Voss.State.keys()[_log[ward_on].vs] if ward_on >= 0 else "-", _log[ward_on].land if ward_on >= 0 else false, hp_flat]
	# In LAND: one swing, then the next.
	var cut1 := await _swing_in_land()
	var cut2 := await _swing_in_land()
	check("VS6", refused and cut1[0] == [24, 22] and cut1[1] >= 2 and cut2[0] == [22, 20],
			"the cut: a swing on his way down is refused (health 24, the Ward shown exactly 18 ticks); in LAND one swing takes exactly 2 over several live ticks, the next 2 more",
			"%s; in LAND (from frame %d): first swing health %s over %d live ticks in LAND, second %s" % [refused_said, land_on - d0, str(cut1[0]), cut1[1], str(cut2[0])],
			"R19.2: only a cut in LAND counts, once per swing; awake at other times his ward flashes 18 ticks")
	var h0 := _log.size()
	var cut3 := await _swing_in_land()
	var cut4 := await _swing_in_land()
	var cut5 := await _swing_in_land(true)
	await til(func() -> bool: return v.state != Voss.State.HURT, 40)
	var hurt_runs := _runs(cut4[2], _log.size(), Voss.State.HURT)
	if not await til(func() -> bool: return v.state == Voss.State.TELEGRAPH, 200):
		abort("no tell after the first threshold (%s)" % _voss_say())
		return
	var t2: Dictionary = _log[_log.size() - 1]
	check("VS8", cut3[0] == [20, 18] and cut4[0] == [18, 16] and hurt_runs.size() == 1 and hurt_runs[0][1] == HURT_TICKS and hurt_runs[0][0] == cut4[2]
			and cut5[1] >= 1 and cut5[0] == [16, 16] and t2.ph == 2 and t2.mv == Voss.Move.SHARDS and t2.hp == 16,
			"the first threshold: the swing to 16 makes him HURT for exactly 30 ticks; a swing during it leaves 16; then phase 2, its first tell for SHARDS",
			"swings %s, %s; HURT runs %s from the cut's frame (%d); a swing in HURT, %d live ticks, health %s; then phase %d, tell for %s, health %d" % [
				str(cut3[0]), str(cut4[0]), str(hurt_runs.map(func(r: Array) -> Array: return [r[0] - h0, r[1]])), cut4[2] - h0, cut5[1], str(cut5[0]),
				t2.ph, Voss.Move.keys()[t2.mv], t2.hp],
			"R19.2: at 16 he is HURT 30 ticks and no cut counts; then phase 2: SHARDS, VOLLEY, SPIKES, VOLLEY, LAND")
	_touch_hit = touch_hit
	_touch_said = touch_said
	await _phases_2_and_3()


## Part 2 goes on here at phase 2's first tell. VS7 is checked in it, once his
## first kneel in phase 2 has let Rudy fall onto him.
var _touch_hit := false
var _touch_said := ""
var _p2_tell := -1


func _phases_2_and_3() -> void:
	var v := voss()
	# Phase 2, first cycle. VS9's first half: Rudy on the middle spot, holding K.
	_p2_tell = _log.size() - 1
	var sh := _log[_p2_tell]
	var rx: float = sh.rx.x
	var spots_ok: bool = sh.spots.size() == 3 and absf(sh.spots[1] - rx) <= 0.5 and absf(sh.spots[0] - (rx - SPREAD)) <= 0.5 and absf(sh.spots[2] - (rx + SPREAD)) <= 0.5
	print("INPUT: K held, facing right, on the middle spot")
	key(KEY_K, true)
	var g_hurt := sfx(&"hurt")
	var g_hearts := rudy().hearts
	var g_gear := rudy().gear
	await til(func() -> bool: return sfx(&"hurt") > g_hurt or v.state == Voss.State.HOVER, 120)
	await step(2)
	key(KEY_K, false)
	var glow := _runs_of(_p2_tell, _log.size(), func(s: Dictionary) -> bool: return s.shm == [true, true, true] and s.shf == [false, false, false])
	var shard_hit := sfx(&"hurt") - g_hurt == 1 and g_gear == Rudy.Gear.SWORD and rudy().gear == Rudy.Gear.NONE and rudy().hearts == g_hearts
	var vs9a := "spots %s around x %.1f (ok %s); glow runs %s; on the middle spot holding K (blocking %s): hurt +%d, gear %s -> %s, hearts %d -> %d" % [
			str(sh.spots), rx, spots_ok, str(glow.map(func(r: Array) -> Array: return [r[0] - _p2_tell, r[1]])), sh.block, sfx(&"hurt") - g_hurt,
			Rudy.Gear.keys()[g_gear], _gear(), g_hearts, rudy().hearts]
	var vs9a_ok: bool = spots_ok and glow.size() == 1 and glow[0][0] == _p2_tell and glow[0][1] == TELL.SHARDS and shard_hit
	# The sword again, then away for the volley.
	if not await _arm("for VS10's spikes"):
		return
	place(PARK, "behind the gate for phase 2's first volley")
	if not await til(func() -> bool: return v.state == Voss.State.VOLLEY, 200):
		abort("no volley after the shards (%s)" % _voss_say())
		return
	await til(func() -> bool: return v.state == Voss.State.HOVER, 20)
	# VS10's first half: in the crater, holding K, when the spikes rise.
	place(SPIKE_SPOT, "in the crater, clear of where he kneels, before the spikes' tell")
	await step(2)
	await tap(KEY_D)
	print("INPUT: K held, facing right, in the crater")
	key(KEY_K, true)
	var p_hurt := sfx(&"hurt")
	var p_hearts := rudy().hearts
	var sp0 := _log.size()
	var sp := level().get_node("Hazards/Spikes") as CrystalSpikes
	await til(func() -> bool: return sfx(&"hurt") > p_hurt, 160)
	var blocking_then: bool = rudy().is_blocking() or _log[_log.size() - 2].block
	key(KEY_K, false)
	var glow_s := _runs_of(sp0, _log.size(), func(s: Dictionary) -> bool: return s.sp == CrystalSpikes.State.GLOW)
	var rise_on := _first(sp0, _log.size(), func(s: Dictionary) -> bool: return s.sp == CrystalSpikes.State.RISING)
	var spikes_hit := sfx(&"hurt") - p_hurt == 1 and rudy().gear == Rudy.Gear.NONE and rudy().hearts == p_hearts
	var vs10a := "glow runs %s, rising on frame %d; in the crater holding K (blocking %s): hurt +%d, gear %s, hearts %d -> %d" % [
			str(glow_s.map(func(r: Array) -> Array: return [r[0] - sp0, r[1]])), rise_on - sp0, blocking_then, sfx(&"hurt") - p_hurt, _gear(), p_hearts, rudy().hearts]
	var vs10a_ok: bool = glow_s.size() == 1 and glow_s[0][1] == TELL.SPIKES and rise_on == glow_s[0][0] + glow_s[0][1] and spikes_hit
	if not await til(func() -> bool: return rudy().mode == Rudy.Mode.PLAY, 90):
		abort("Rudy did not get up after the spikes (%s)" % _rudy_say())
		return
	place(PARK, "behind the gate for phase 2's second volley")
	# His first landing in phase 2: two cuts, then VS7's fall onto him.
	if not await til(func() -> bool: return v.landing, 400):
		abort("Voss did not come down in phase 2 (%s)" % _voss_say())
		return
	if not await _arm("for phase 2's cuts"):
		return
	place(CUT_SPOT, "in the crater, 80 px left of where he kneels, as he starts down")
	await step(2)
	await tap(KEY_D)
	if not await til(func() -> bool: return v.state == Voss.State.LAND, 120):
		abort("Voss did not kneel in phase 2 (%s)" % _voss_say())
		return
	var l2 := _log.size() - 1
	var c1 := await _swing_in_land()
	var c2 := await _swing_in_land()
	await til(func() -> bool: return not rudy().is_slashing(), 30)
	var f_stomp := sfx(&"stomp")
	var f_hurt := sfx(&"hurt")
	var f_hearts := rudy().hearts
	var f_gear := rudy().gear
	var f_hp := v.health
	place(KNEEL + Vector2(0, -200), "200 px above where he kneels (his head at 780), falling onto him with no input")
	await step(1)
	await til(func() -> bool: return rudy().is_on_floor(), 40)
	await step(4)
	var landed_y := rudy().global_position.y
	var left := LAND_TICKS[1] - (_log.size() - 1 - l2)
	var fell_ok := sfx(&"stomp") == f_stomp and sfx(&"hurt") == f_hurt and rudy().hearts == f_hearts and rudy().gear == f_gear and v.health == f_hp \
			and v.state == Voss.State.LAND and absf(landed_y - CRATER_Y) <= 0.5
	var fall_said := "falling onto him while he kneels: stomp +%d, hurt +%d, hearts %d -> %d, gear %s -> %s, health %d -> %d, landed at y %.1f, %d ticks of LAND left" % [
			sfx(&"stomp") - f_stomp, sfx(&"hurt") - f_hurt, f_hearts, rudy().hearts, Rudy.Gear.keys()[f_gear], _gear(), f_hp, v.health, landed_y, left]
	check("VS7", _touch_hit and fell_ok, "his touch: Rudy overlapping him while he hovers is hit; falling onto him while he kneels does nothing",
			"%s; %s" % [_touch_said, fall_said], "R19.2: his touch is take_hit() while awake and not in LAND, HURT or DEFEATED; landing on him is never a stomp")
	place(CUT_SPOT, "back in the crater, clear of him, before he rises")
	await til(func() -> bool: return v.state != Voss.State.LAND, 100)
	var e11 := _log.size()
	var tells := _runs(_p2_tell, e11, Voss.State.TELEGRAPH)
	var moves := tells.map(func(r: Array) -> String: return Voss.Move.keys()[_log[r[0]].mv])
	var lands := _runs(_p2_tell, e11, Voss.State.LAND)
	check("VS11", moves == ["SHARDS", "VOLLEY", "SPIKES", "VOLLEY"] and _gaps(tells) == [SLOT, SLOT, SLOT] and lands.size() == 1 and lands[0][1] == LAND_TICKS[1]
			and c1[0] == [16, 14] and c2[0] == [14, 12],
			"phase 2's rhythm: SHARDS, VOLLEY, SPIKES, VOLLEY, each tell 150 ticks after the last; then LAND for exactly 90 ticks (two cuts in it)",
			"tells %s at %s; LAND runs %s; cuts %s, %s" % [str(moves), str(tells.map(func(r: Array) -> int: return r[0] - _p2_tell)),
				str(lands.map(func(r: Array) -> int: return r[1])), str(c1[0]), str(c2[0])],
			"R19.2: phase 2's list, slots of 150 ticks, kneels 90 (1.5 s GDD)")

	# Phase 2, second cycle. VS9's second half: 80 px off every spot.
	if not await til(func() -> bool: return v.state == Voss.State.TELEGRAPH, 200):
		abort("no tell in phase 2's second cycle (%s)" % _voss_say())
		return
	var spots: Array = v.spots
	var n_hurt := sfx(&"hurt")
	var n_gear := rudy().gear
	var n_hearts := rudy().hearts
	var off := Vector2(spots[1] + OFF_SPOT, CRATER_Y)
	place(off, "80 px right of the middle spot (%.1f) and 140 px left of the right one (%.1f)" % [spots[1], spots[2]])
	await til(func() -> bool: return v.state == Voss.State.HOVER, 80)
	await step(40)
	var missed := sfx(&"hurt") == n_hurt and rudy().gear == n_gear and rudy().hearts == n_hearts
	check("VS9", vs9a_ok and missed,
			"shards: three spots at Rudy's x and 220 px either side, glowing 48 ticks before the drop; on the middle spot holding K he is hit (gear lost); 80 px off every spot he is not",
			"%s; then, in the next cycle, at x %.1f with spots %s: hurt +%d, gear %s -> %s, hearts %d -> %d" % [vs9a, off.x, str(spots), sfx(&"hurt") - n_hurt,
				Rudy.Gear.keys()[n_gear], _gear(), n_hearts, rudy().hearts],
			"R19.2, Y3: the spots fixed on the tell's first tick around Rudy's x; shards never ask block_shot()")
	# The volley: K held, facing right, where he stands.
	print("INPUT: K held, facing right, through the volley")
	key(KEY_K, true)
	await til(func() -> bool: return v.state == Voss.State.VOLLEY, 200)
	await til(func() -> bool: return v.state == Voss.State.HOVER, 20)
	key(KEY_K, false)
	# VS10's second half: on PlatformA when the spikes rise.
	place(PLATFORM_A + Vector2(0, -10), "10 px above the middle of PlatformA, before the spikes' tell")
	await step(3)
	await tap(KEY_D)
	print("INPUT: K held, facing right, on PlatformA")
	key(KEY_K, true)
	var q_hurt := sfx(&"hurt")
	var q_gear := rudy().gear
	var q_hearts := rudy().hearts
	var sq0 := _log.size()
	await til(func() -> bool: return sp.state == CrystalSpikes.State.RISING, 200)
	await til(func() -> bool: return sp.state == CrystalSpikes.State.DOWN, 100)
	var platform_ok := sfx(&"hurt") == q_hurt and rudy().gear == q_gear and rudy().hearts == q_hearts and absf(rudy().global_position.y - PLATFORM_A.y) <= 0.5
	var peak := 0.0
	for i in range(sq0, _log.size()):
		peak = maxf(peak, _log[i].sph)
	check("VS10", vs10a_ok and platform_ok,
			"spikes: the crater glows exactly 48 ticks, then they rise; in the crater holding K he is hit; on PlatformA he is not",
			"%s; on PlatformA (y %.1f) while they rose to %.1f px and sank: hurt +%d, gear %s -> %s, hearts %d -> %d" % [vs10a, rudy().global_position.y, peak,
				sfx(&"hurt") - q_hurt, Rudy.Gear.keys()[q_gear], _gear(), q_hearts, rudy().hearts],
			"R19.2, Y3: the spikes never ask block_shot(); they rise 110 px out of the crater's floor")
	# The second volley, still on PlatformA, K held.
	await til(func() -> bool: return v.state == Voss.State.VOLLEY, 200)
	await til(func() -> bool: return v.landing, 200)
	key(KEY_K, false)

	# VS12: his second landing in phase 2, the cuts to 8.
	place(CUT_SPOT, "in the crater, 80 px left of where he kneels, as he starts down")
	await step(2)
	await tap(KEY_D)
	if not await til(func() -> bool: return v.state == Voss.State.LAND, 120):
		abort("Voss did not kneel in phase 2's second cycle (%s)" % _voss_say())
		return
	var k1 := await _swing_in_land()
	var k2 := await _swing_in_land()
	await til(func() -> bool: return v.state != Voss.State.HURT, 40)
	var hurt_end := _log.size() - 1
	var hr := _runs(k2[2], hurt_end + 1, Voss.State.HURT)
	await til(func() -> bool: return _floor("FloorL").state == ArenaFloor.State.FALLEN and _floor("FloorR").state == ArenaFloor.State.FALLEN, 60)
	await step(1)
	var shake_l := _runs_of(hurt_end, _log.size(), func(s: Dictionary) -> bool: return s.fl == ArenaFloor.State.SHAKING)
	var shake_r := _runs_of(hurt_end, _log.size(), func(s: Dictionary) -> bool: return s.fr == ArenaFloor.State.SHAKING)
	var gone_l := _first(hurt_end, _log.size(), func(s: Dictionary) -> bool: return s.fl == ArenaFloor.State.FALLEN)
	var shapes_off: bool = _log[_log.size() - 1].fls and _log[_log.size() - 1].frs
	place(Vector2(7200, 800), "40 px above FloorR's walk line, after it crumbled")
	await step(1)
	var through := await til(func() -> bool: return rudy().global_position.y > 880.0 and not rudy().is_on_floor(), 15)
	var fell_y := rudy().global_position.y
	place(Vector2(6480, 900), "60 px above the crater's floor, before he fell further")
	var on_crater := await _landed_at(CRATER_Y)
	place(PLATFORM_A + Vector2(0, -60), "60 px above PlatformA")
	var on_platform := await _landed_at(PLATFORM_A.y)
	place(CUT_SPOT, "in the crater, to stand for the beam")
	await step(2)
	await tap(KEY_D)
	if not await til(func() -> bool: return v.state == Voss.State.TELEGRAPH, 200):
		abort("no tell in phase 3 (%s)" % _voss_say())
		return
	var b0 := _log.size() - 1
	var bt: Dictionary = _log[b0]
	check("VS12", k1[0] == [12, 10] and k2[0] == [10, 8] and hr.size() == 1 and hr[0][1] == HURT_TICKS and bt.ph == 3 and bt.mv == Voss.Move.BEAM
			and shake_l.size() == 1 and shake_l[0][0] == hurt_end and shake_l[0][1] == SHAKE_TICKS and shake_r.size() == 1 and shake_r[0][1] == SHAKE_TICKS
			and gone_l == hurt_end + SHAKE_TICKS and shapes_off and through and on_crater and on_platform,
			"the second threshold: the swing to 8 makes him HURT 30 ticks; then phase 3, its tell for BEAM; both outer floors shake 36 ticks and lose their collision (a Rudy on FloorR falls); the crater and the platforms still hold him",
			"swings %s, %s; HURT %s; phase %d, tell for %s; FloorL shook %s, FloorR %s, FloorL FALLEN on frame %d after HURT ended; shapes disabled %s; placed on FloorR he fell to y %.1f (%s); crater held %s, PlatformA held %s" % [
				str(k1[0]), str(k2[0]), str(hr.map(func(r: Array) -> int: return r[1])), bt.ph, Voss.Move.keys()[bt.mv],
				str(shake_l.map(func(r: Array) -> Array: return [r[0] - hurt_end, r[1]])), str(shake_r.map(func(r: Array) -> int: return r[1])),
				gone_l - hurt_end, shapes_off, fell_y, through, on_crater, on_platform],
			"R19.2: at 8, HURT 30, then phase 3 and both outer floors crumble: 36 ticks of shaking, then no collision")

	# VS13: three beams, blocked, jumped, and taken standing.
	var beam := v.get_node("Beam") as AmberBeam
	var feet := rudy().global_position.y
	var aim_ok: bool = absf(bt.beam_y - (bt.rx.y - BEAM_HEAD)) <= EPS and bt.beam_v and bt.beam_aim
	print("INPUT: K held, facing right, for the first beam")
	key(KEY_K, true)
	var x_before := rudy().global_position.x
	var m_hurt := sfx(&"hurt")
	var m_gear := rudy().gear
	var m_hearts := rudy().hearts
	await til(func() -> bool: return v.state == Voss.State.BEAM, 60)
	var bs0 := _log.size() - 1
	await til(func() -> bool: return not beam.visible, 200)
	key(KEY_K, false)
	var bar_steps: Array[float] = []
	for i in range(bs0 + 1, _log.size()):
		if _log[i].beam_v and _log[i - 1].beam_v and not _log[i - 1].beam_aim:
			bar_steps.append(_log[i].beam_x - _log[i - 1].beam_x)
	var speed_ok := bar_steps.size() >= 5 and bar_steps.all(func(d: float) -> bool: return absf(absf(d) - BEAM_STEP) <= EPS)
	var block_ok := sfx(&"hurt") == m_hurt and rudy().gear == m_gear and rudy().hearts == m_hearts and absf(rudy().global_position.x - x_before) <= 0.5
	var burst_near: float = absf(_log[_log.size() - 2].beam_x - rudy().global_position.x)
	var vs13d := "blocking: hurt +%d, gear %s -> %s, hearts %d -> %d, x %.1f -> %.1f, the bar last %.0f px from him" % [sfx(&"hurt") - m_hurt,
			Rudy.Gear.keys()[m_gear], _gear(), m_hearts, rudy().hearts, x_before, rudy().global_position.x, burst_near]
	block_ok = block_ok and burst_near <= BEAM_HALF + 40.0
	# The second beam (after his kneel): a jump with the bar 150 px away.
	if not await _next_beam(v, beam, "second"):
		return
	var j_hurt := sfx(&"hurt")
	var j_gear := rudy().gear
	var near := await til(func() -> bool:
		return beam.visible and not beam.aiming and absf(beam.global_position.x - rudy().global_position.x) - BEAM_HALF <= JUMP_AT, 120)
	var gap_at := absf(beam.global_position.x - rudy().global_position.x) - BEAM_HALF
	print("INPUT: Space held 20 frames, the bar's near end %.1f px from him" % gap_at)
	key(KEY_SPACE, true)
	await step(20)
	key(KEY_SPACE, false)
	await til(func() -> bool: return not beam.visible, 200)
	await til(func() -> bool: return rudy().is_on_floor(), 60)
	var jump_ok := near and sfx(&"hurt") == j_hurt and rudy().gear == j_gear
	var vs13c := "a jump with the bar's near end %.1f px away: hurt +%d, gear %s -> %s" % [gap_at, sfx(&"hurt") - j_hurt, Rudy.Gear.keys()[j_gear], _gear()]
	# The third beam, standing still.
	if not await _next_beam(v, beam, "third"):
		return
	var s_hurt := sfx(&"hurt")
	var s_gear := rudy().gear
	await til(func() -> bool: return sfx(&"hurt") > s_hurt or not beam.visible, 200)
	var stand_hit := sfx(&"hurt") - s_hurt == 1 and s_gear == Rudy.Gear.SWORD and rudy().gear == Rudy.Gear.NONE
	check("VS13", aim_ok and speed_ok and block_ok and jump_ok and stand_hit,
			"the beam: at Rudy's feet - 100 on its tell's first tick, 18 px a tick; blocked, it bursts with nothing lost and no push; jumped at 150 px, it misses; standing still, he is hit",
			"beam_y %.1f, his feet %.1f (aiming %s); bar steps %s; %s; %s; standing: hurt +%d, gear %s -> %s" % [bt.beam_y, feet, bt.beam_aim,
				str(bar_steps.slice(0, 4)), vs13d, vs13c, sfx(&"hurt") - s_hurt, Rudy.Gear.keys()[s_gear], _gear()],
			"R19.2, Y3, Y4: the beam's height fixed on its tell's first tick; it asks block_shot() first; no push-back")

	# VS15: off the crater's right edge, while he kneels.
	if not await til(func() -> bool: return v.state == Voss.State.LAND, 200):
		abort("Voss did not kneel after the third beam (%s)" % _voss_say())
		return
	if not await til(func() -> bool: return rudy().mode == Rudy.Mode.PLAY, 60):
		abort("Rudy did not get up after the beam (%s)" % _rudy_say())
		return
	var hp3 := v.health
	var hearts_before := rudy().hearts
	place(RIGHT_EDGE, "in the crater, right of where he kneels, to walk off its right edge")
	await step(2)
	print("INPUT: D held off the crater's right edge")
	key(KEY_D, true)
	var dying := await til(func() -> bool: return main.state == Main.State.DYING, 90)
	key(KEY_D, false)
	if not dying:
		abort("Rudy did not fall off the crater's edge (%s)" % _rudy_say())
		return
	var r0 := _log.size()
	if not await til(func() -> bool: return rudy().global_position.distance_to(SPAWN) <= 1.0, 300):
		abort("Rudy was not put back at the waystone after the fall (%s)" % _rudy_say())
		return
	# Main puts Rudy back and resets Enemies in one step, so this is the frame
	# of Voss's reset. He may already have taken the first 12 px step of his
	# new cycle on it, toward (7120, 320), the side point farther from Rudy.
	var back_on := _log.size() - 1
	await step(2)
	var at_back: Dictionary = _log[back_on]
	var off_home: float = at_back.pos.x - LEVEL_6_HOME.x
	var flies: bool = (absf(off_home) <= EPS or absf(off_home - FLY) <= EPS) and absf(at_back.pos.y - LEVEL_6_HOME.y) <= EPS \
			and absf(_log[back_on + 1].pos.x - at_back.pos.x - FLY) <= EPS and absf(_log[back_on + 1].pos.y - LEVEL_6_HOME.y) <= EPS
	var rudy_back := true
	if not await til(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 200):
		abort("Rudy did not get back up (%s)" % _rudy_say())
		return
	var now: Dictionary = _log[_log.size() - 1]
	var amber_none: bool = not now.bv.has(true) and not now.shv.has(true) and not now.beam_v
	check("VS15", hearts_before == 2 and rudy().hearts == 1 and rudy().global_position.distance_to(SPAWN) <= 1.0 and v.health == hp3 and v.phase == 3 and v.awake
			and rudy_back and flies and at_back.vs == Voss.State.HOVER and at_back.tis <= 1 and at_back.hp == hp3 and at_back.ph == 3 and at_back.awake and amber_none and now.fl == ArenaFloor.State.FALLEN and now.fr == ArenaFloor.State.FALLEN and now.gate,
			"a fall carries on: off the crater's edge, a heart lost; up at (5840, 840); his health and phase kept, awake, nothing amber shown, a new cycle; both floors still crumbled, the gate closed",
			"hearts %d -> %d; up at %s; Voss health %d -> %d, phase %d, awake %s; on the frame Rudy was back (%d after the fall, Rudy at %s), Voss %s tick %d at %s, then at %s; then bolts %s, shards %s, beam %s; floors %s, %s; gate closed %s" % [
				hearts_before, rudy().hearts, rudy().global_position, hp3, v.health, v.phase, v.awake, back_on - r0, at_back.rx, Voss.State.keys()[at_back.vs], at_back.tis, at_back.pos, _log[back_on + 1].pos,
				str(now.bv), str(now.shv), now.beam_v, ArenaFloor.State.keys()[now.fl], ArenaFloor.State.keys()[now.fr], now.gate],
			"R19.2, Y7: a fall with hearts left, the waystone lit, carries on (M-10 GDD)")

	# VS16 and CM2: off the entrance ledge into the left pit, the last heart.
	print("INPUT: D held off the entrance ledge into the left pit")
	key(KEY_D, true)
	var dying2 := await til(func() -> bool: return main.state == Main.State.DYING, 90)
	key(KEY_D, false)
	if not dying2:
		abort("Rudy did not fall into the left pit (%s)" % _rudy_say())
		return
	var s0 := _log.size()
	await til(func() -> bool: return rudy().global_position.distance_to(LEVEL_6_START) <= 1.0, 400)
	var first_back := _log.size() - 1
	var read_left: float = _log[first_back].cam - 960.0
	# The view drawn on that frame: read after the frame's process step, at the
	# start of the next physics step, before anything of it runs.
	await get_tree().physics_frame
	var cam_left := get_viewport().get_camera_2d().get_screen_center_position().x - 960.0
	await step(1)
	var fresh := level_6_fresh()
	var dark := not (level().get_node("Waystone") as Waystone).lit
	check("VS16", rudy().hearts == 3 and dark and fresh == LEVEL_6_FRESH and main.checkpoint_name == "start",
			"the last heart starts over: back at (300, 840), the waystone dark, and Level 6 as it arrives",
			"%d frames after the fall he was at %s; hearts %d; waystone dark %s, checkpoint %s; a frame later: %s" % [first_back - s0, _log[first_back].rx, rudy().hearts, dark, main.checkpoint_name, fresh],
			"R19.2, Y7: the last heart (M-11 GDD) starts the level over and Voss's reset is whole")
	check("CM2", absf(cam_left) <= 0.5, "back at the opening: on the first tick he is at (300, 840), the view's left edge is 0",
			"view's left edge %.2f as drawn on that frame (read at its start, during Main's reset, %.2f)" % [cam_left, read_left], "X28: outside the arena the camera's left limit is 0 again, and Main snaps it")


# --- Part 1: the arena stand, then Voss to his end, for AS1, BB1 and VS14 ---

func _part_1() -> void:
	await _fresh("part 1: the arena stand, then the fight to its end")
	if aborted:
		return
	var v := voss()
	var stand := level().get_node("Enemies/ArenaStand") as SwordPickup
	# AS1
	place(STAND, "in the arena stand, without gear")
	await til(func() -> bool: return stand.taken, 10)
	var took := _log.size() - 1
	var armed := rudy().gear == Rudy.Gear.SWORD
	var guard := level().get_node("Enemies/GuardC") as ShieldGuard
	var g_hurt := sfx(&"hurt")
	place(guard.global_position, "overlapping GuardC, to lose the sword")
	await til(func() -> bool: return sfx(&"hurt") > g_hurt, 10)
	var lost := rudy().gear == Rudy.Gear.NONE
	await til(func() -> bool: return rudy().mode == Rudy.Mode.PLAY and rudy().is_on_floor(), 90)
	place(STAND, "in the empty arena stand, without gear, standing")
	await til(func() -> bool: return not stand.taken, STAND_BACK + 10)
	var back := _log.size() - 1
	await til(func() -> bool: return rudy().gear == Rudy.Gear.SWORD, 5)
	var rearmed := _log.size() - 1
	var got := rudy().gear == Rudy.Gear.SWORD
	var retaken := stand.taken
	place(Vector2(5700, 840), "left of the stand, with the sword, while the stand fills again")
	var refilled := await til(func() -> bool: return not stand.taken, STAND_BACK + 10)
	await step(2)
	print("INPUT: D held through the stand to x 5880")
	await hold_til(KEY_D, func() -> bool: return rudy().global_position.x >= 5880.0, 60)
	await step(10)
	var stays := refilled and not stand.taken and stand.visible and rudy().gear == Rudy.Gear.SWORD
	check("AS1", armed and lost and back - took == STAND_BACK and got and rearmed - back <= 2 and retaken and stays,
			"the arena stand: taken, back exactly 180 ticks later, then gives the sword to a Rudy without gear standing in it; passed with the sword, it stays",
			"took the sword %s; lost it to GuardC %s; back %d ticks after it was taken; the sword again %d tick(s) later %s (taken again %s); filled again %s, then passed with the sword: taken %s, visible %s, gear %s" % [
				armed, lost, back - took, rearmed - back, got, retaken, refilled, stand.taken, stand.visible, _gear()],
			"R19.2, Y9: it fills again 180 ticks (3 s) after it is taken")
	# The fight.
	if not v.awake:
		print("INPUT: D held until Voss wakes")
		await hold_til(KEY_D, func() -> bool: return v.awake, 60)
	var wake := _log.size() - 1
	place(PARK, "behind the gate until he comes down to kneel")
	var targets := [16, 8, 0]
	for target: int in targets:
		if not await til(func() -> bool: return v.landing, 1500):
			abort("Voss did not come down (%s)" % _voss_say())
			return
		place(CUT_SPOT, "in the crater, 80 px left of where he kneels, as he starts down")
		await step(2)
		await tap(KEY_D)
		if not await til(func() -> bool: return v.state == Voss.State.LAND, 120):
			abort("Voss did not kneel (%s)" % _voss_say())
			return
		while v.health > target and v.state == Voss.State.LAND:
			await _swing_in_land()
		if v.health > target:
			abort("only down to %d in one landing (target %d)" % [v.health, target])
			return
		if target > 0:
			await til(func() -> bool: return v.state != Voss.State.HURT, 40)
			place(PARK, "behind the gate until he comes down again")
	var d0 := _first(wake, _log.size(), func(s: Dictionary) -> bool: return s.vs == Voss.State.DEFEATED)
	var on_defeat: Dictionary = _log[d0]
	await til(func() -> bool: return v.dead, DEFEAT_TICKS + 10)
	var dead_on := _log.size() - 1
	var at_dead: Dictionary = _log[dead_on]
	var bars := _frames_where(wake, dead_on + 1, func(s: Dictionary) -> bool:
		return (s.awake and not s.dead) and (not s.bar or s.lit_pips != s.hp / 2))
	var hp_changes := 0
	for i in range(wake + 1, dead_on):
		if _log[i].hp != _log[i - 1].hp:
			hp_changes += 1
	check("BB1", bars.is_empty() and hp_changes == 12,
			"the bar: while he is awake and alive, its lit pips equal his health / 2 on every tick, through every cut",
			"%d frames from the wake to his death, %d changes of health; %s" % [dead_on - wake, hp_changes,
				"lit pips = health / 2 on every one" if bars.is_empty() else "wrong on frames %s: %s" % [str(bars.slice(0, 4)), _say(_log[bars[0]])]],
			"R19.2, Y5: 12 pips, lit pips = health / 2, shown while he is awake and alive")
	print("INPUT: D held into the circle")
	key(KEY_D, true)
	var complete := await til(func() -> bool: return main.state == Main.State.COMPLETE, 120)
	key(KEY_D, false)
	check("VS14", d0 >= 0 and on_defeat.hp == 0 and not on_defeat.bv.has(true) and not on_defeat.shv.has(true) and not on_defeat.beam_v
			and dead_on - d0 == DEFEAT_TICKS and at_dead.dead and not at_dead.vis and at_dead.pv and at_dead.pu and not at_dead.bar
			and not _log[dead_on - 1].pv and complete,
			"the end: the swing to 0 makes him DEFEATED with nothing amber shown; 90 ticks later he is dead and hidden, and on that tick the circle shows and the bar hides; Rudy walks into the circle: COMPLETE",
			"DEFEATED at health %d, bolts %s, shards %s, beam %s; dead %d ticks later (dead %s, visible %s); circle shown %s (the frame before %s), unlocked %s; bar shown %s; Main %s" % [
				on_defeat.hp, str(on_defeat.bv), str(on_defeat.shv), on_defeat.beam_v, dead_on - d0, at_dead.dead, at_dead.vis, at_dead.pv, _log[dead_on - 1].pv,
				at_dead.pu, at_dead.bar, state_name()],
			"R19.2, Y6: DEFEATED 90 ticks, then dead; the circle (VossPortal) shows when he is dead")


# --- Part 3: the dig ledge and the pack, for DL1 and LP1 ---

func _part_3() -> void:
	await _fresh("part 3: the dig ledge and the pack on the mound")
	if aborted:
		return
	var ledge := level().get_node("Hazards/DigLedgeA") as CrumblingLedge
	var art := ledge.get_node("Art") as Sprite2D
	place(LEDGE_A, "60 px above the middle of DigLedgeA, with no input")
	var seen := {}
	var touched_on := -1
	var cracked_on := -1
	var fallen_on := -1
	var tex_notes: PackedStringArray = []
	for i in 140:
		await step()
		var st := ledge.state
		var tex := art.texture.resource_path
		if touched_on < 0 and st == CrumblingLedge.State.TOUCHED:
			touched_on = i
		if cracked_on < 0 and st == CrumblingLedge.State.CRACKED:
			cracked_on = i
		if fallen_on < 0 and st == CrumblingLedge.State.FALLEN:
			fallen_on = i
		var want := ART + (LEDGE_CRACKED_ART if st == CrumblingLedge.State.CRACKED else LEDGE_ART)
		if st != CrumblingLedge.State.FALLEN and tex != want:
			tex_notes.append("frame %d %s: %s" % [i, CrumblingLedge.State.keys()[st], tex])
		seen[tex.get_file()] = true
		if fallen_on >= 0:
			break
	check("DL1", touched_on >= 0 and cracked_on - touched_on == CRACK_TICKS and fallen_on - cracked_on == FALL_TICKS and tex_notes.is_empty()
			and seen.has(LEDGE_ART) and seen.has(LEDGE_CRACKED_ART),
			"a dig ledge: TOUCHED, CRACKED 36 ticks later, FALLEN 24 after that; its art ENV-DIG-LEDGE, then -CRACKED, under res://content/level_6/art/",
			"TOUCHED on frame %d, CRACKED on %d, FALLEN on %d; textures seen %s; %s" % [touched_on, cracked_on, fallen_on, str(seen.keys()),
				"each as its state" if tex_notes.is_empty() else "; ".join(tex_notes.slice(0, 3))],
			"R19.2: Level 2's crumbling ledge with Level 6's art")
	# He falls into the dig: a heart lost.
	if not await til(func() -> bool: return main.state == Main.State.DYING, 120):
		abort("Rudy did not fall when DigLedgeA fell (%s)" % _rudy_say())
		return
	if not await _respawned_6():
		return
	var pack := level().find_child("HealthPack", true, false) as HealthPack
	if pack == null:
		abort("no HealthPack in Level 6")
		return
	var two := rudy().hearts
	place(MOUND, "on the mound, 80 px left of the pack")
	await step(2)
	print("INPUT: D held into the pack")
	var took := await hold_til(KEY_D, func() -> bool: return pack.taken, 60)
	var healed := rudy().hearts
	place(DIG_GAP, "over the dig's gap, with no input")
	if not await til(func() -> bool: return main.state == Main.State.DYING, 120):
		abort("Rudy did not fall into the dig")
		return
	if not await _respawned_6():
		return
	check("LP1", two == 2 and took and healed == 3 and not pack.taken and pack.visible and pack.global_position.distance_to(PACK) <= EPS,
			"the pack on the mound: at 2 hearts it gives one back and is taken; after a death it is back at (4020, 720)",
			"hearts %d, taken %s, hearts then %d; after a fall: taken %s, visible %s, at %s, under %s" % [two, took, healed, pack.taken, pack.visible, pack.global_position, pack.get_parent().name],
			"R19.2: Level 2's health pack under Enemies, on the mound")


# --- Part 4: the camera, for CM1 ---

func _part_4() -> void:
	await _fresh("part 4: the camera")
	if aborted:
		return
	place(CAM_FROM, "on the Middle ground, 600 px left of the gate (GuardC at x %.0f)" % (level().get_node("Enemies/GuardC") as Node2D).global_position.x)
	await step(1)
	var c0 := _log.size()
	print("INPUT: D held to x 6000, then K and D to x 6150, then K")
	key(KEY_D, true)
	await til(func() -> bool: return rudy().global_position.x >= 6000.0, 200)
	key(KEY_K, true)
	await til(func() -> bool: return rudy().global_position.x >= 6150.0, 60)
	key(KEY_D, false)
	var reach := _first(c0, _log.size(), func(s: Dictionary) -> bool: return s.rx.x >= GATE_X)
	if reach < 0:
		key(KEY_K, false)
		abort("Rudy did not reach the gate")
		return
	var follow: PackedStringArray = []
	for i in range(maxi(c0 + 1, reach - 20), reach):
		var lag: float = _log[i].rx.x - _log[i].cam
		if lag < -EPS or lag > FOLLOW_GAP or _log[i].cam <= _log[i - 1].cam + EPS:
			follow.append("frame %d: Rudy %.1f, centre %.1f" % [i - c0, _log[i].rx.x, _log[i].cam])
	var hurt0 := sfx(&"hurt")
	await til(func() -> bool: return _log.size() - reach >= 120 + 600, 760)
	key(KEY_K, false)
	var settle := _first(reach, reach + 61, func(s: Dictionary) -> bool: return absf(s.cam - 960.0 - GATE_X) <= CAM_TOL)
	var settled_at := _first(reach, mini(reach + 200, _log.size()), func(s: Dictionary) -> bool: return absf(s.cam - 960.0 - GATE_X) <= CAM_TOL)
	var at_60: float = _log[reach + 60].cam - 960.0
	var off: Array[int] = []
	var xs: Array[float] = []
	var hold_from := settle if settle >= 0 else settled_at
	if hold_from >= 0:
		off = _frames_where(hold_from, mini(hold_from + 600, _log.size()), func(s: Dictionary) -> bool: return absf(s.cam - 960.0 - GATE_X) > CAM_TOL)
		for i in range(hold_from, mini(hold_from + 600, _log.size())):
			xs.append(_log[i].rx.x)
	var x_lo: float = xs.min() if not xs.is_empty() else 0.0
	var x_hi: float = xs.max() if not xs.is_empty() else 0.0
	check("CM1", follow.is_empty() and settle >= 0 and settle - reach <= 60 and off.is_empty() and xs.size() == 600,
			"the camera: below x 5600 it follows him; within 60 ticks of x 5600 the view's left edge is 5600 +- 2 and stays so for 600 ticks in the arena",
			"following %s; left edge %.2f 60 ticks after he reached x 5600, within 2 px of 5600 from %d ticks after; then %d of 600 frames off; Rudy between x %.0f and %.0f; hurt sounds there +%d" % [
				"ok" if follow.is_empty() else "; ".join(follow.slice(0, 3)), at_60, settled_at - reach if settled_at >= 0 else -1, off.size(), x_lo, x_hi, sfx(&"hurt") - hurt0],
			"X28: inside the arena (x 5600 on) the camera's left limit is 5600, smoothed in; Revision 20: +- 2 px by tick 60")


# --- Helpers ---

## A fresh Main on Level 6, in play at its start.
func _fresh(why: String) -> void:
	await fresh_main(LEVEL_6, false)
	print("FIXTURE: a fresh Main on Level 6, in play at its start (Main.level_path %s): %s" % [Main.level_path, why])
	if level_file() != LEVEL_6:
		abort("Main did not run Level 6 (%s)" % level_file())
		return
	var f := level_6_fresh()
	print("NOTE: on arrival, %s" % f)


func level() -> Node:
	return main.get_child(0)


func voss() -> Voss:
	return level().get_node("Enemies/Voss") as Voss


func _floor(n: String) -> ArenaFloor:
	return level().get_node("Ground/" + n) as ArenaFloor


## One frame (one physics tick), and the snapshot of it.
func step(n := 1) -> void:
	for i in n:
		await wait(1)
		_snap()


func til(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await step()
	return cond.call()


func hold_til(code: Key, cond: Callable, limit: int) -> bool:
	key(code, true)
	var ok := await til(cond, limit)
	key(code, false)
	return ok


## A press read on the next frame, released on that frame.
func tap(code: Key) -> void:
	key(code, true)
	await step()
	key(code, false)


func _snap() -> void:
	var lv := level()
	if lv == null or lv.scene_file_path != LEVEL_6:
		_log.append({})
		return
	var v := voss()
	var r := rudy()
	var bolts: Array = [v.get_node("BoltA"), v.get_node("BoltB"), v.get_node("BoltC")]
	var shards: Array = [v.get_node("ShardA"), v.get_node("ShardB"), v.get_node("ShardC")]
	var beam := v.get_node("Beam") as AmberBeam
	var gate := lv.get_node("Ground/Gate") as ArenaGate
	var bar := lv.get_node("VossBar") as VossBar
	var portal := lv.get_node("Portal") as VossPortal
	var sp := lv.get_node("Hazards/Spikes") as CrystalSpikes
	var fl := _floor("FloorL")
	var fr := _floor("FloorR")
	var art := v.get_node("Art") as Sprite2D
	var s := {
		"vs": v.state, "tis": v.ticks_in_state, "mv": v.move, "land": v.landing, "ph": v.phase, "hp": v.health,
		"awake": v.awake, "dead": v.dead, "vis": v.visible, "pos": v.global_position,
		"tex": art.texture.resource_path.get_file() if art.texture else "", "ward": (v.get_node("Ward") as Sprite2D).visible,
		"spots": v.spots, "beam_y": v.beam_y,
		"bv": bolts.map(func(b: Node2D) -> bool: return b.visible), "bp": bolts.map(func(b: Node2D) -> Vector2: return b.global_position),
		"bd": bolts.map(func(b: AmberBolt) -> Vector2: return b.direction),
		"shv": shards.map(func(x: Node2D) -> bool: return x.visible), "shm": shards.map(func(x: AmberShard) -> bool: return x.marked),
		"shf": shards.map(func(x: AmberShard) -> bool: return x.falling),
		"beam_v": beam.visible, "beam_aim": beam.aiming, "beam_x": beam.global_position.x,
		"gate": gate.closed, "gshape": (gate.get_node("Shape") as CollisionShape2D).disabled,
		"fl": fl.state, "fr": fr.state, "fls": (fl.get_node("Shape") as CollisionShape2D).disabled, "frs": (fr.get_node("Shape") as CollisionShape2D).disabled,
		"sp": sp.state, "sph": sp.height,
		"bar": bar.visible, "lit_pips": bar.lit_pips, "pv": portal.visible, "pu": portal.unlocked,
		"rx": r.global_position, "floor": r.is_on_floor(), "block": r.is_blocking(), "slash": r.is_slashing(),
		"hearts": r.hearts, "gear": r.gear, "mode": r.mode, "main": main.state,
		"cam": get_viewport().get_camera_2d().get_screen_center_position().x,
	}
	_log.append(s)
	var h := sfx(&"hurt")
	if h != _hits_seen:
		if _hits_seen != 0:
			print("HIT: frame %d, %s" % [_log.size() - 1, _say(s)])
		_hits_seen = h


## The sword from the arena stand, by fixture: Rudy placed in it, without gear.
func _arm(why: String) -> bool:
	var stand := level().get_node("Enemies/ArenaStand") as SwordPickup
	if not await til(func() -> bool: return rudy().mode == Rudy.Mode.PLAY, 120):
		abort("Rudy did not get up to take the sword (%s)" % _rudy_say())
		return false
	if stand.taken:
		abort("the arena stand was empty when Rudy needed it (%s)" % why)
		return false
	place(STAND, "in the arena stand, without gear, %s" % why)
	if not await til(func() -> bool: return rudy().gear == Rudy.Gear.SWORD, 10):
		abort("Rudy did not take the arena stand's sword")
		return false
	return true


## How many more of Voss's ticks until he kneels: he flies 12 px a tick and
## kneels on the tick he reaches (6560, 960). A swing sent now starts `_lag`
## ticks later and is live on its 3rd to 11th tick (Rudy's slash_live_from
## 0.03 s and slash_live_to 0.18 s, at 60 ticks/s), so sent 11 + _lag ticks
## before he kneels its last live tick is the one before.
func _ticks_to_kneel() -> int:
	var d := voss().global_position.distance_to(KNEEL)
	return ceili(d / FLY - 0.0001)


## One swing in LAND (or, with in_hurt, in HURT), sent as soon as he is not
## swinging. Returns [[health before, health after], live ticks of the swing
## inside that state, the frame his health changed (or -1)].
func _swing_in_land(in_hurt := false) -> Array:
	await til(func() -> bool: return not rudy().is_slashing(), 30)
	var want := Voss.State.HURT if in_hurt else Voss.State.LAND
	var before := voss().health
	var p0 := _log.size()
	print("INPUT: J, Voss %s, health %d" % [Voss.State.keys()[voss().state], before])
	await tap(KEY_J)
	await til(func() -> bool: return not rudy().is_slashing(), 30)
	var start := _first(p0, _log.size(), func(s: Dictionary) -> bool: return s.slash)
	var live := 0
	if start >= 0:
		for i in range(start + 2, mini(start + 11, _log.size())):
			if _log[i].vs == want:
				live += 1
	var changed := _first(p0, _log.size(), func(s: Dictionary) -> bool: return s.hp != before)
	return [[before, voss().health], live, changed]


## Past the beam he is on (its state lasts until the bar has crossed), to the
## next beam in flight.
func _next_beam(v: Voss, beam: AmberBeam, which: String) -> bool:
	await til(func() -> bool: return v.state != Voss.State.BEAM, 200)
	if not await til(func() -> bool: return v.state == Voss.State.BEAM and beam.visible and not beam.aiming, 700):
		abort("no %s beam (%s)" % [which, _voss_say()])
		return false
	return true


func _landed_at(y: float) -> bool:
	await step(1)
	var ok := await til(func() -> bool: return rudy().is_on_floor(), 40)
	return ok and absf(rudy().global_position.y - y) <= 0.5


func _respawned_6() -> bool:
	if not await til(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 400):
		abort("Rudy did not get back up (%s, %s)" % [state_name(), mode_name()])
		return false
	return true


## Runs of frames in [a, b) where Voss is in `st`: [[start, length], ...].
func _runs(a: int, b: int, st: Voss.State) -> Array:
	return _runs_of(a, b, func(s: Dictionary) -> bool: return s.vs == st)


func _runs_of(a: int, b: int, pred: Callable) -> Array:
	var out: Array = []
	var start := -1
	for i in range(a, b):
		var on: bool = pred.call(_log[i])
		if on and start < 0:
			start = i
		elif not on and start >= 0:
			out.append([start, i - start])
			start = -1
	if start >= 0:
		out.append([start, b - start])
	return out


func _gaps(runs: Array) -> Array:
	var out: Array = []
	for i in range(1, runs.size()):
		out.append(runs[i][0] - runs[i - 1][0])
	return out


func _first(a: int, b: int, pred: Callable) -> int:
	for i in range(a, b):
		if pred.call(_log[i]):
			return i
	return -1


func _frames_where(a: int, b: int, pred: Callable) -> Array[int]:
	var out: Array[int] = []
	for i in range(a, b):
		if pred.call(_log[i]):
			out.append(i)
	return out


func _gear() -> String:
	return Rudy.Gear.keys()[rudy().gear]


func _say(s: Dictionary) -> String:
	if s.is_empty():
		return "(not Level 6)"
	return "Voss %s tick %d ph%d hp%d at (%.0f, %.0f), awake %s; bar %s %d; gate %s; Rudy (%.0f, %.0f) %s hearts %d gear %s" % [Voss.State.keys()[s.vs], s.tis,
			s.ph, s.hp, s.pos.x, s.pos.y, s.awake, s.bar, s.lit_pips, s.gate, s.rx.x, s.rx.y, Rudy.Mode.keys()[s.mode], s.hearts, Rudy.Gear.keys()[s.gear]]


func _voss_say() -> String:
	return _say(_log[_log.size() - 1]) if not _log.is_empty() else "no frames"


func _rudy_say() -> String:
	return "Rudy at %s, %s, hearts %d, gear %s, Main %s" % [rudy().global_position, mode_name(), rudy().hearts, _gear(), state_name()]
