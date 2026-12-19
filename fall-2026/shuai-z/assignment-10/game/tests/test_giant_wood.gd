extends "res://tests/scorpion_rule_test.gd"
## Giant Wood's things (CHANGE-BRIEF.md Revision 9, R9.2 and R9.4): the spore
## mushroom and its spore, the swaying vine plank, the quicksand and the health
## pack on the canopy branch, each in the real Giant Wood run by the real Main.
## Since Revision 14, giant_wood.tscn is all of Level 3, Giant Wood to the
## dunes, and DS1-DS3 check its desert half (R14.5). Revision 15 adds MU11 and
## MU12, the shield against a spore.
##   HOME=../scratch-home ./scripts/run-test.sh test_giant_wood.tscn 60
##
## MU1 With Rudy more than 900 px from Mushroom B, it stays IDLE and its spore
##     stays hidden for 300 ticks.
## MU2 Rudy on the log's top, in Mushroom A's range: SWELLING lasts exactly 30
##     ticks, then PUFFING, with the spore shown on PUFFING's first tick 40 px in
##     front of the mushroom and 64 px above its feet; each SWELLING starts
##     exactly 150 ticks after the one before, over three cycles.
## MU3 Rudy standing 600 px left of Mushroom B, no input: the spore's y never
##     changes and its x falls exactly 6 px a tick; on the tick it reaches him
##     (its box first overlaps his body, 20 px either side of his x), hearts
##     3 -> 2, one more hurt sound, and the spore is hidden.
## MU4 A jump clears a spore: Rudy jumps when it is 150 px from him; it passes
##     beneath him; hearts stay 3, no hurt sound, and it flies on past him.
## MU5 Mushroom A's spores burst on the log: over three puffs, no spore's left
##     edge ever passes the log's right face (x 1640), and each is hidden on the
##     tick its next step would reach it.
## MU6 Spores cannot be cut: Rudy with the sword, facing Mushroom B's spore,
##     swings so that the live hitbox overlaps it; the spore still reaches him
##     and takes the sword (gear NONE, hearts 3, one more hurt sound).
## MU7 Rudy falling onto Mushroom B defeats it: dead, one more stomp sound,
##     hearts 3, and he rises (velocity.y < 0) within 2 ticks.
## MU8 With the sword, one cut defeats Mushroom B; its texture is then
##     ENEMY-MUSHROOM-SQUASH.
## MU9 Its tell: its Art texture is ENEMY-MUSHROOM-IDLE in IDLE, -SWELL on every
##     tick of SWELLING and -PUFF in PUFFING, under res://content/giant_wood/art/
##     (read on every tick of MU2's watch).
## MU10 After a death (a fall into the chasm), Mushroom B, defeated before it,
##     is back: alive, visible, IDLE, at x 3100, its spore hidden.
## MU11 The shield (Revision 15): Rudy with the sword, facing Mushroom B, 600 px
##     left of it, K held from before its spore leaves: the shield is up on
##     every tick; the spore is hidden on the tick it reaches him (MU3's tick),
##     and he keeps the sword, every heart and the shield, with no hurt sound.
## MU12 The same with his back to it (A for one frame, then K held): the spore
##     reaches him on that tick and takes the sword (gear NONE, hearts 3, one
##     more hurt sound): a shot from behind is not blocked.
## VP1 Plank A over 360 ticks: its position repeats every 180 ticks (within
##     0.01 px); its x stays within 3720 +/- 109.9 px and comes within 1 px of
##     both ends; its rotation is always 0.
## VP2 Rudy placed on Plank A with no input rides it for 360 ticks: on the floor
##     every tick, his x minus the plank's x the same within 0.5 px, his soles
##     within 0.5 px of its top.
## QS1 Rudy placed on QuicksandA with no input: SINKING within 2 ticks of his
##     landing; 60 ticks later its depth is 40 +/- 0.7 px, his soles are at its
##     top, and he was on the floor every tick.
## QS2 A jump from 40 px down still clears the bank: his highest point is at
##     least 200 px above the walk line.
## QS3 After a fixture walks Rudy over the waystone, lighting it, he is placed
##     on QuicksandA with no input: it is SWALLOWED on the 180th tick of its
##     sinking (120 px at 40 px/s); within 60 more ticks Rudy is FALLEN, hearts
##     3 -> 2, and he gets back up at the waystone: at its SpawnPoint, x 5720,
##     120 px right of the stone at x 5600 (see WAYSTONE_SPAWN_X).
## QS4 Once he is off it, it rises back at 80 px/s: left 40 px down, it is
##     STILL with depth 0 within 31 ticks of his leaving. After a swallow it is
##     STILL at the walk line within 150 ticks, and a placement on it then holds
##     him.
## GP1 The health pack on the branch: at 2 hearts, touching it gives one back
##     and it is taken; after a death it is back, not taken and visible, at
##     (5180, 420).
## DS1 The desert half is the dunes' stretch, moved 7660 px (dunes.tscn loaded
##     beside giant_wood.tscn, 4000 px apart, with no Main): ScorpionA-D are
##     each at the dunes twin's x + 7660, on y 840, with the twin's rng_seed and
##     start_state. From the dunes' x 960 to 5100, every 2 px (2071 points), a
##     ray from 10 px above the walk line to 10 px below, on the world layer, as
##     the scorpion's own ground probe, finds ground in Level 3 exactly where it
##     does in the dunes. No quicksand pit overlaps any scorpion's start
##     +/- 336 px. The circle and the right bound are each at the dunes' + 7660.
## DS2 After a fall, Level 3 is fresh: Rudy walks to scorpion A until it is
##     CHASING; then a fixture puts him 100 px left of the gap and D held runs
##     him into it. Once he is up again, every scorpion is BURIED, visible and at
##     its start, every mushroom alive, visible and IDLE at its start, and the
##     pack and the stand in place, not taken and visible: Main's reset over an
##     Enemies that holds all four kinds.
## DS3 The second stand: a fixture walks Rudy past the waystone, lighting it,
##     and he falls into the gap. He gets up at x 5720 with no gear, and the
##     stand is not taken and visible. D held: he takes its sword before x 5950,
##     with one more pickup sound. After a second fall the stand is back: not
##     taken, visible, at (5850, 840).
##
## Rules it keeps (R9.4, and R14.5 for DS1-DS3): it drives Rudy only with key events carrying both
## codes (the base's key()), and every placement of Rudy is a printed FIXTURE.
## It reads a mushroom's dead, facing, visible, state, ticks_in_state and
## position and its Art texture path; its Spore's visible and position; a
## plank's position and rotation; a quicksand pit's state, depth and position;
## the health pack's taken and visible; Rudy's hearts, gear, mode, position,
## velocity and is_on_floor(); Sfx counts; Main's state. For DS1-DS3 also: a
## scorpion's state, position, visible and exported rng_seed and start_state; a
## quicksand pit's exported width; the stand's taken and visible; and ray
## queries against the world layer, as the scorpion's own probe makes them. It never calls
## _touch(), defeat(), reset(), heal() or any handler, never sets a state, and
## never reads a member whose name starts with _.
## Every frame of this test is one physics tick (--fixed-fps 60), and it reads
## once a frame, always at the same point, so the gaps it measures between two
## changes are exact. Each part that needs fresh things starts a fresh Main,
## printed as a FIXTURE. Expected values come from Revision 9, never from the
## scripts' constants.
## Written by Claude Code (Claude Opus 5.5) in the Level 3 session, 2026-12-18;
## DS1-DS3 added by Claude Code (Claude Opus 5.5) in the Revision 14 session,
## 2026-12-18. Their expected values come from Revision 14, R14.3 and R14.5.

const ART := "res://content/giant_wood/art/" ## R9.2, Art
const TEX_IDLE := "ENEMY-MUSHROOM-IDLE.png"
const TEX_SWELL := "ENEMY-MUSHROOM-SWELL.png"
const TEX_PUFF := "ENEMY-MUSHROOM-PUFF.png"
const TEX_SQUASH := "ENEMY-MUSHROOM-SQUASH.png"
const GW_START := Vector2(300, 840) ## R9.2: StartPoint
const MUSHROOM_A_X := 1840.0 ## R9.2
const MUSHROOM_B_X := 3100.0 ## R9.2
const WAKE := 900.0 ## R9.2: awake while Rudy is within this in x
const SWELL_TICKS := 30 ## R9.2: 0.5 s
const PUFF_TICKS := 12 ## R9.2
const CYCLE_TICKS := 150 ## R9.2: a spore every 2.5 s
const MUSHROOM_TOP := 104.0 ## R9.2: its box, 72 x 104
const SPORE_AHEAD := 40.0 ## R9.2: in front of the mushroom's centre
const SPORE_HEIGHT := 64.0 ## R9.2: above its feet
const SPORE_STEP := 6.0 ## R9.2: px a tick
const SPORE_HALF := 14.0 ## R9.2: its box is 28 x 28
const RUDY_HALF := 20.0 ## R9.2: his capsule's radius
const LOG_LEFT := 1400.0 ## R9.2: Ground/Log, x 1400 to 1640, top at y 660
const LOG_RIGHT := 1640.0
const LOG_TOP := 660.0
const SWORD_X := 2300.0 ## R9.2: SwordPickup
const CHASM_FALL := Vector2(3950, 600) ## R9.2: over the chasm (3500-4400), clear of every plank's sweep
const PLANK_A_PIVOT := Vector2(3720, 560) ## R9.2
const VINE := 260.0 ## R9.2
const SWING_DEG := 25.0 ## R9.2
const PERIOD := 180 ## R9.2: 3 s
const SAND_A := Vector2(6200, 6720) ## R9.2: Hazards/QuicksandA, x 6200 to 6720
const SAND_STEP := 40.0 / 60.0 ## R9.2: 40 px/s, in px a tick
const SWALLOW_TICK := 180 ## R9.2: 120 px at 40 px/s
const WAYSTONE_X := 5600.0 ## R9.2
## R9.4's QS3 says he gets up "at the waystone (x 5600)", the stone's own x. Main
## puts him back at the lit waystone's SpawnPoint (main.gd:314), which
## waystone.tscn, unchanged since Level 1, sets 120 px right of the stone; the
## Level 3 session found this while writing the test (HANDOFF.md).
const WAYSTONE_SPAWN_X := WAYSTONE_X + 120.0
const PACK_AT := Vector2(5180, 420) ## R9.2: on the branch
const EPS := 0.01 ## px
## Level 3's desert half (Revision 14, R14.3).
const DESERT_DX := 7660.0 ## the dunes' stretch, moved this far right
const STAND_AT := Vector2(5850, 840) ## Enemies/SwordStand
const STAND_TAKEN_BY := 5950.0 ## R14.5 DS3: he has its sword before this x
const GAP := Vector2(11760, 11960) ## no ground between SandD and SandE
const GAP_FALL := Vector2(11860, 600) ## over the gap's middle
const MUSHROOM_STARTS := {"MushroomA": Vector2(1840, 840), "MushroomB": Vector2(3100, 840), "MushroomC": Vector2(4980, 420)}
const LEVEL_3_ENEMIES := 9 ## three mushrooms, the pack, the stand and four scorpions
const STRETCH := Vector2(960, 5100) ## R14.5 DS1: the dunes' x, from A's territory to the right bound
const STRETCH_STEP := 2.0 ## px between rays
const RAY_REACH := 10.0 ## R14.5 DS1: above and below the walk line
const WORLD_MASK := 1 ## the world layer
const TERRITORY_WIDE := 336.0 ## R15's 300 px, widened by the scorpion's 36 px half-width
const SIDE_BY_SIDE_DY := 4000.0 ## DS1: giant_wood.tscn this far below dunes.tscn


func _ready() -> void:
	# --- MU1: far from Mushroom B ---
	await _fresh("Rudy at its start, 2800 px from Mushroom B")
	if aborted:
		return
	var b := mushroom("MushroomB")
	var b_states := {}
	var b_spore_seen := false
	for i in 300:
		await wait(1)
		b_states[b.state] = true
		b_spore_seen = b_spore_seen or spore_of(b).visible
	var far := absf(rudy().global_position.x - MUSHROOM_B_X)
	check("MU1", far > WAKE and b_states.keys() == [Mushroom.State.IDLE] and not b_spore_seen,
			"with Rudy more than 900 px from Mushroom B, it stays IDLE and its spore stays hidden",
			"300 frames, Rudy %.0f px away: states %s, spore shown %s" % [far, _state_names(b_states.keys()), b_spore_seen],
			"R9.2: awake only within 900 px of Rudy in x")

	# --- MU2, MU5, MU9: Rudy on the log, Mushroom A puffing at him ---
	var a := mushroom("MushroomA")
	var sp := spore_of(a)
	place(Vector2(LOG_LEFT + 120.0, LOG_TOP - 20.0), "20 px above the fallen log's top, 320 px left of Mushroom A, with no input")
	var hurt0 := sfx(&"hurt")
	var swell_starts: Array[int] = []
	var swell_lengths: Array[int] = []
	var puff_spores: PackedStringArray = []
	var after_swell_ok := true
	var tells_ok := true
	var bad_tells: PackedStringArray = []
	var flights: Array = [] # one entry per flight: [last visible left edge, hidden on the next tick]
	var past_face: PackedStringArray = []
	var last := a.state
	var run := 0
	var spore_was := false
	var spore_last := Vector2.ZERO
	for i in 700:
		await wait(1)
		var s := a.state
		if s == Mushroom.State.SWELLING and last != Mushroom.State.SWELLING:
			swell_starts.append(i)
			run = 0
		if s == Mushroom.State.SWELLING:
			run += 1
		if last == Mushroom.State.SWELLING and s != Mushroom.State.SWELLING:
			swell_lengths.append(run)
			after_swell_ok = after_swell_ok and s == Mushroom.State.PUFFING
		if s == Mushroom.State.PUFFING and last == Mushroom.State.SWELLING:
			puff_spores.append("%s at (%.2f, %.2f)" % [sp.visible, sp.global_position.x, sp.global_position.y])
		var want: String = ART + (TEX_SWELL if s == Mushroom.State.SWELLING else (TEX_PUFF if s == Mushroom.State.PUFFING else TEX_IDLE))
		if texture_of(a) != want:
			tells_ok = false
			if bad_tells.size() < 4:
				bad_tells.append("frame %d %s: %s" % [i, Mushroom.State.keys()[s], texture_of(a)])
		if sp.visible:
			if sp.global_position.x - SPORE_HALF < LOG_RIGHT - EPS and past_face.size() < 4:
				past_face.append("frame %d: left edge %.2f" % [i, sp.global_position.x - SPORE_HALF])
			spore_last = sp.global_position
		elif spore_was:
			flights.append([spore_last.x - SPORE_HALF, true])
		spore_was = sp.visible
		last = s
		if swell_starts.size() >= 4 and flights.size() >= 3 and s == Mushroom.State.IDLE:
			break
	var gaps: Array[int] = []
	for k in range(1, swell_starts.size()):
		gaps.append(swell_starts[k] - swell_starts[k - 1])
	var want_spore := Vector2(MUSHROOM_A_X - SPORE_AHEAD, GROUND_Y - SPORE_HEIGHT)
	var spores_ok := puff_spores.size() >= 3
	for line in puff_spores:
		spores_ok = spores_ok and line == "true at (%.2f, %.2f)" % [want_spore.x, want_spore.y]
	check("MU2", swell_starts.size() >= 4 and gaps.slice(0, 3) == [CYCLE_TICKS, CYCLE_TICKS, CYCLE_TICKS]
			and swell_lengths.size() >= 3 and swell_lengths.all(func(n: int) -> bool: return n == SWELL_TICKS)
			and after_swell_ok and spores_ok,
			"SWELLING lasts exactly 30 ticks, then PUFFING with the spore shown 40 px in front and 64 px above its feet; a swell every 150 ticks",
			"swells start at frames %s (gaps %s), last %s ticks, then PUFFING %s; spore on PUFFING's first tick %s, expected (%.0f, %.0f)" % [
				str(swell_starts), str(gaps), str(swell_lengths), after_swell_ok, str(puff_spores), want_spore.x, want_spore.y],
			"R9.2: 30 ticks of SWELLING, a spore on PUFFING's first tick, 150 ticks a cycle")
	var faces_ok := flights.size() >= 3 and past_face.is_empty()
	for f: Array in flights:
		var edge: float = f[0]
		faces_ok = faces_ok and edge >= LOG_RIGHT - EPS and edge - SPORE_STEP < LOG_RIGHT
	check("MU5", faces_ok and rudy().hearts == 3 and sfx(&"hurt") == hurt0,
			"Mushroom A's spores burst on the log's right face, and none passes it",
			"%d flights; last visible left edges %s; past the face %s; Rudy hearts %d, hurt sounds +%d" % [
				flights.size(), str(flights.map(func(f: Array) -> String: return "%.2f" % f[0])), str(past_face),
				rudy().hearts, sfx(&"hurt") - hurt0],
			"R9.2: a spore bursts on the first tick it touches terrain")
	check("MU9", tells_ok and swell_starts.size() >= 3,
			"its texture is -IDLE in IDLE, -SWELL on every tick of SWELLING, -PUFF in PUFFING",
			"%d swells watched; mismatches %s" % [swell_starts.size(), str(bad_tells)],
			"R9.2: the swell is its tell")

	# --- MU3: a spore reaches a Rudy who stands still ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	b = mushroom("MushroomB")
	var bsp := spore_of(b)
	var stand := Vector2(MUSHROOM_B_X - 600.0, GROUND_Y)
	place(stand, "600 px left of Mushroom B, on the ground, with no input")
	hurt0 = sfx(&"hurt")
	# In a fresh Main its IDLE has lasted only a few ticks, so its first swell
	# comes 108 ticks after the level loaded (R9.2), and its spore 30 later.
	if not await until(func() -> bool: return bsp.visible, 200):
		abort("Mushroom B sent no spore within 200 frames of Rudy coming in range")
		return
	var y0 := bsp.global_position.y
	var x_prev := bsp.global_position.x
	var steps_bad: PackedStringArray = []
	var k := 0
	var hidden_at := -1
	var hearts_at_hide := -1
	var hearts_before_ok := true
	while k < 200:
		await wait(1)
		k += 1
		if not bsp.visible:
			hidden_at = k
			hearts_at_hide = rudy().hearts
			break
		if rudy().hearts != 3:
			hearts_before_ok = false
		var step := x_prev - bsp.global_position.x
		if (absf(step - SPORE_STEP) > EPS or absf(bsp.global_position.y - y0) > EPS) and steps_bad.size() < 4:
			steps_bad.append("tick %d: x %.2f -> %.2f, y %.2f" % [k, x_prev, bsp.global_position.x, bsp.global_position.y])
		x_prev = bsp.global_position.x
	# The first tick its box overlaps his body: its left edge below his right edge.
	var start_x := MUSHROOM_B_X - SPORE_AHEAD
	var reach := int(floor((start_x - SPORE_HALF - (stand.x + RUDY_HALF)) / SPORE_STEP)) + 1
	check("MU3", steps_bad.is_empty() and absf(y0 - (GROUND_Y - SPORE_HEIGHT)) < EPS and hidden_at == reach
			and hearts_before_ok and hearts_at_hide == 2 and sfx(&"hurt") - hurt0 == 1,
			"a spore flies level, 6 px a tick, and on the tick it reaches Rudy he loses a heart and it is hidden",
			"y %.2f; bad steps %s; hidden on tick %d after launch (reaches him on tick %d); hearts then %d; hurt sounds +%d" % [
				y0, str(steps_bad), hidden_at, reach, hearts_at_hide, sfx(&"hurt") - hurt0],
			"R9.2: level flight at 6 px a tick; take_hit() on touch")

	# --- MU4: a jump clears a spore ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	b = mushroom("MushroomB")
	bsp = spore_of(b)
	place(stand, "600 px left of Mushroom B, on the ground, with no input")
	hurt0 = sfx(&"hurt")
	var gap_of := func() -> float: return bsp.global_position.x - SPORE_HALF - (rudy().global_position.x + RUDY_HALF)
	if not await until(func() -> bool: return bsp.visible and gap_of.call() <= 150.0, 300):
		abort("Mushroom B's spore never came within 150 px of Rudy")
		return
	print("INPUT: SPACE, with the spore %.1f px from him" % gap_of.call())
	await press_once(KEY_SPACE)
	var beneath_ok := true
	var passed_under := false
	var flew_past := false
	for i in 90:
		await wait(1)
		if not bsp.visible:
			break
		var r := rudy()
		if absf(bsp.global_position.x - r.global_position.x) < RUDY_HALF + SPORE_HALF:
			passed_under = true
			if r.global_position.y > bsp.global_position.y - SPORE_HALF:
				beneath_ok = false
		if bsp.global_position.x + SPORE_HALF < r.global_position.x - RUDY_HALF:
			flew_past = true
			break
	check("MU4", passed_under and beneath_ok and flew_past and rudy().hearts == 3 and sfx(&"hurt") == hurt0,
			"a jump clears a spore: it passes beneath him and flies on",
			"passed under him %s, his soles above it all the while %s, flew on past him %s; hearts %d, hurt sounds +%d" % [
				passed_under, beneath_ok, flew_past, rudy().hearts, sfx(&"hurt") - hurt0],
			"R9.2: the spore flies level at chest height, slowly enough to jump over")

	# --- MU6: a spore cannot be cut ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	b = mushroom("MushroomB")
	bsp = spore_of(b)
	place(Vector2(SWORD_X, GROUND_Y), "on the sword pickup")
	if not await until(func() -> bool: return rudy().gear == Rudy.Gear.SWORD, 30):
		abort("Rudy did not take the sword")
		return
	print("INPUT: D for one frame, so he faces right")
	await press_once(KEY_D)
	await wait(10)
	place(stand, "600 px left of Mushroom B, facing right, with the sword and no input")
	hurt0 = sfx(&"hurt")
	# The sword's live box reaches 22-78 px in front of him while the spore is
	# 92 px ahead or nearer, so J at 104 px puts it in the box from the swing's
	# third tick until it touches him (rudy.tscn: SwordHitbox, a fixture).
	if not await until(func() -> bool: return bsp.visible and bsp.global_position.x - rudy().global_position.x <= 104.0, 300):
		abort("Mushroom B's spore never came within 104 px of Rudy")
		return
	print("INPUT: J, with the spore %.1f px ahead of his centre" % (bsp.global_position.x - rudy().global_position.x))
	await press_once(KEY_J)
	var gone_on := -1
	var gear_lost_on := -1
	for i in 40:
		await wait(1)
		if gone_on < 0 and not bsp.visible:
			gone_on = i
		if gear_lost_on < 0 and rudy().gear == Rudy.Gear.NONE:
			gear_lost_on = i
		if gone_on >= 0 and gear_lost_on >= 0:
			break
	check("MU6", gone_on >= 0 and gone_on == gear_lost_on and rudy().gear == Rudy.Gear.NONE and rudy().hearts == 3
			and sfx(&"hurt") - hurt0 == 1,
			"a swing through a spore does not cut it: it reaches Rudy and takes the sword",
			"spore hidden on frame %d after the press, sword lost on frame %d; gear %s, hearts %d, hurt sounds +%d" % [
				gone_on, gear_lost_on, Rudy.Gear.keys()[rudy().gear], rudy().hearts, sfx(&"hurt") - hurt0],
			"R9.2: it is not a Goblin, so the swing ignores it; the sword goes first (M-09)")

	# --- MU11, MU12: the shield (Revision 15) ---
	for behind in [false, true]:
		await _fresh("Rudy at its start")
		if aborted:
			return
		b = mushroom("MushroomB")
		bsp = spore_of(b)
		place(Vector2(SWORD_X, GROUND_Y), "on the sword pickup")
		if not await until(func() -> bool: return rudy().gear == Rudy.Gear.SWORD, 30):
			abort("Rudy did not take the sword")
			return
		var turn_key := KEY_A if behind else KEY_D
		print("INPUT: %s for one frame, so he faces %s" % ["A" if behind else "D", "left, away from Mushroom B" if behind else "right, toward Mushroom B"])
		await press_once(turn_key)
		await wait(10)
		place(stand, "600 px left of Mushroom B, facing %s, with the sword" % ("left" if behind else "right"))
		await wait(1)
		print("INPUT: K held from before the spore leaves")
		key(KEY_K, true)
		await wait(1)
		hurt0 = sfx(&"hurt")
		if not await until(func() -> bool: return bsp.visible, 200):
			key(KEY_K, false)
			abort("Mushroom B sent no spore within 200 frames")
			return
		var up_all := true
		var hid := -1
		for k11 in range(1, 200):
			await wait(1)
			if rudy().mode == Rudy.Mode.PLAY:
				up_all = up_all and rudy().is_blocking()
			if not bsp.visible:
				hid = k11
				break
		key(KEY_K, false)
		var reach11 := int(floor((MUSHROOM_B_X - SPORE_AHEAD - SPORE_HALF - (stand.x + RUDY_HALF)) / SPORE_STEP)) + 1
		if not behind:
			check("MU11", up_all and hid == reach11 and rudy().is_blocking() and rudy().gear == Rudy.Gear.SWORD and rudy().hearts == 3
					and sfx(&"hurt") == hurt0 and rudy().mode == Rudy.Mode.PLAY,
					"blocking, facing Mushroom B: its spore bursts on the tick it reaches him, and he keeps the sword and every heart",
					"shield up throughout %s; spore hidden on tick %d after launch (reaches him on tick %d); still up %s, gear %s, hearts %d, hurt sounds +%d, mode %s" % [
						up_all, hid, reach11, rudy().is_blocking(), Rudy.Gear.keys()[rudy().gear], rudy().hearts, sfx(&"hurt") - hurt0, mode_name()],
					"Revision 15: block_shot() stops a shot that comes toward his front; it bursts")
		else:
			check("MU12", up_all and hid == reach11 and rudy().gear == Rudy.Gear.NONE and rudy().hearts == 3 and sfx(&"hurt") - hurt0 == 1,
					"blocking with his back to Mushroom B: its spore reaches him and takes the sword",
					"shield up until the hit %s; spore hidden on tick %d after launch (reaches him on tick %d); gear %s, hearts %d, hurt sounds +%d" % [
						up_all, hid, reach11, Rudy.Gear.keys()[rudy().gear], rudy().hearts, sfx(&"hurt") - hurt0],
					"Revision 15: a shot from behind is not blocked (GDD M-05)")

	# --- MU7, then VP1 and VP2: a stomp on Mushroom B, then the plank ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	b = mushroom("MushroomB")
	var stomps := sfx(&"stomp")
	place(Vector2(MUSHROOM_B_X + 10.0, GROUND_Y - MUSHROOM_TOP - 150.0),
			"150 px above Mushroom B's top, 10 px right of its centre, falling with no input")
	var dead_on := -1
	var rose_on := -1
	for i in 60:
		await wait(1)
		if dead_on < 0 and b.dead:
			dead_on = i
		if dead_on >= 0 and rudy().velocity.y < 0.0:
			rose_on = i
			break
	check("MU7", dead_on >= 0 and rose_on >= 0 and rose_on - dead_on <= 2 and sfx(&"stomp") - stomps == 1
			and rudy().hearts == 3,
			"Rudy falling onto Mushroom B defeats it with one stomp sound, keeps 3 hearts and rises",
			"dead on frame %d, rising on frame %d; stomp sounds +%d; hearts %d" % [dead_on, rose_on, sfx(&"stomp") - stomps, rudy().hearts],
			"R9.2: stomp yes (S-04), measured from its own 104 px top")

	var plank := plank_a()
	var pos: Array[Vector2] = []
	var rot_bad := 0
	for i in 360:
		await wait(1)
		pos.append(plank.global_position)
		if plank.rotation != 0.0:
			rot_bad += 1
	var reach_x := VINE * sin(deg_to_rad(SWING_DEG))
	var repeat_err := 0.0
	var lo := INF
	var hi := -INF
	for i in 360:
		lo = minf(lo, pos[i].x)
		hi = maxf(hi, pos[i].x)
		if i + PERIOD < 360:
			repeat_err = maxf(repeat_err, pos[i].distance_to(pos[i + PERIOD]))
	check("VP1", repeat_err <= EPS and lo >= PLANK_A_PIVOT.x - 109.9 and hi <= PLANK_A_PIVOT.x + 109.9
			and lo <= PLANK_A_PIVOT.x - reach_x + 1.0 and hi >= PLANK_A_PIVOT.x + reach_x - 1.0 and rot_bad == 0,
			"Plank A repeats every 180 ticks, swings 109.9 px either way of its pivot, and never turns",
			"360 frames: x from %.2f to %.2f (ends %.2f, %.2f); repeat error %.4f px; frames with rotation %d" % [
				lo, hi, PLANK_A_PIVOT.x - reach_x, PLANK_A_PIVOT.x + reach_x, repeat_err, rot_bad],
			"R9.2: 25 deg x sin(2 pi t / 180) on a 260 px vine, kept level")

	place(Vector2(plank.global_position.x, plank.global_position.y - 10.0), "10 px above the middle of Plank A, with no input")
	if not await _landed():
		abort("Rudy did not land on Plank A")
		return
	var offset0 := rudy().global_position.x - plank.global_position.x
	var off_floor := 0
	var drift := 0.0
	var soles := 0.0
	for i in 360:
		await wait(1)
		var r := rudy()
		if not r.is_on_floor():
			off_floor += 1
		drift = maxf(drift, absf(r.global_position.x - plank.global_position.x - offset0))
		soles = maxf(soles, absf(r.global_position.y - plank.global_position.y))
	check("VP2", off_floor == 0 and drift <= 0.5 and soles <= 0.5,
			"Rudy rides Plank A: on the floor every tick, no drift, his soles on its top",
			"360 frames: off the floor %d, drift %.3f px, soles off its top up to %.3f px" % [off_floor, drift, soles],
			"R9.2, G3: the engine carries him on the moving floor")

	# --- MU8, then MU10: a cut, then a fall ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	b = mushroom("MushroomB")
	place(Vector2(SWORD_X, GROUND_Y), "on the sword pickup")
	if not await until(func() -> bool: return rudy().gear == Rudy.Gear.SWORD, 30):
		abort("Rudy did not take the sword")
		return
	print("INPUT: D for one frame, so he faces right")
	await press_once(KEY_D)
	await wait(10)
	place(Vector2(MUSHROOM_B_X - 70.0, GROUND_Y), "70 px left of Mushroom B, facing right, with the sword")
	print("INPUT: J")
	await press_once(KEY_J)
	await until(func() -> bool: return b.dead, 20)
	check("MU8", b.dead and texture_of(b) == ART + TEX_SQUASH,
			"one cut defeats Mushroom B, which then shows ENEMY-MUSHROOM-SQUASH",
			"dead %s, texture %s" % [b.dead, texture_of(b)],
			"R9.2: Rudy's swing defeats every Goblin, and a mushroom is one")
	if not await _fall_once():
		return
	check("MU10", not b.dead and b.visible and b.state == Mushroom.State.IDLE
			and absf(b.global_position.x - MUSHROOM_B_X) < EPS and not spore_of(b).visible,
			"after a death, Mushroom B is back: alive, visible, IDLE, at x 3100, its spore hidden",
			"dead %s, visible %s, %s, x %.2f, spore shown %s" % [b.dead, b.visible, Mushroom.State.keys()[b.state],
				b.global_position.x, spore_of(b).visible],
			"R9.2: Main resets Enemies' children after a death")

	# --- QS1, QS2, QS4 (rise): sinking, and a jump out ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var sand := quicksand("QuicksandA")
	var on_sand := Vector2((SAND_A.x + SAND_A.y) / 2.0, GROUND_Y - 10.0)
	place(on_sand, "10 px above the middle of QuicksandA, with no input")
	if not await _landed():
		abort("Rudy did not land on QuicksandA")
		return
	var landed_sinking := await until(func() -> bool: return sand.state == Quicksand.State.SINKING, 2)
	var sink_off_floor := 0
	var sole_err := 0.0
	for i in 60:
		await wait(1)
		if not rudy().is_on_floor():
			sink_off_floor += 1
	sole_err = absf(rudy().global_position.y - sand.global_position.y)
	var depth60 := sand.depth
	check("QS1", landed_sinking and absf(depth60 - 40.0) <= 0.7 and sole_err <= 1.0 and sink_off_floor == 0,
			"standing on quicksand sinks it 40 px/s and carries him with it",
			"SINKING within 2 ticks of landing %s; depth 60 ticks later %.2f px; soles %.2f px off its top; off the floor %d" % [
				landed_sinking, depth60, sole_err, sink_off_floor],
			"R9.2: 2/3 px a tick while he stands on it")
	print("INPUT: SPACE, %.2f px down" % sand.depth)
	await press_once(KEY_SPACE)
	if not await until(func() -> bool: return not rudy().is_on_floor(), 5):
		abort("Rudy did not leave the sand")
		return
	var left_depth := sand.depth
	var top_y := rudy().global_position.y
	var still_after := -1
	for i in 120:
		await wait(1)
		top_y = minf(top_y, rudy().global_position.y)
		if still_after < 0 and sand.state == Quicksand.State.STILL and sand.depth == 0.0:
			still_after = i + 1
		if rudy().is_on_floor() and i > 5:
			break
	check("QS2", GROUND_Y - top_y >= 200.0,
			"a jump from about 40 px down still clears the bank",
			"jumped from %.2f px down; highest point %.1f px above the walk line" % [left_depth, GROUND_Y - top_y],
			"R9.2, G2: his jump stays full")
	var qs4_rise := left_depth >= 39.0 and still_after > 0 and still_after <= 31

	# --- QS3, QS4 (back): a swallow, and the sand back ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	sand = quicksand("QuicksandA")
	place(Vector2(WAYSTONE_X - 80.0, GROUND_Y), "80 px left of the waystone")
	print("INPUT: D held until 80 px past the waystone")
	if not await hold_until(KEY_D, func() -> bool: return rudy().global_position.x >= WAYSTONE_X + 80.0, 60):
		abort("Rudy did not walk over the waystone")
		return
	await wait(10)
	place(on_sand, "10 px above the middle of QuicksandA, with 3 hearts and no input, the waystone lit")
	if not await until(func() -> bool: return sand.state == Quicksand.State.SINKING, 40):
		abort("QuicksandA did not start sinking")
		return
	var sink_tick := 1
	while sand.state == Quicksand.State.SINKING and sink_tick < 400:
		await wait(1)
		sink_tick += 1
	var swallowed_on := sink_tick if sand.state == Quicksand.State.SWALLOWED else -1
	# From the swallow: when he is FALLEN, when he is back up, and when the sand
	# is STILL at the walk line again, each in frames after the swallow.
	var fallen_after := -1
	var hearts_fallen := -1
	var up_after := -1
	var still_after_swallow := -1
	for i in 400:
		await wait(1)
		if fallen_after < 0 and rudy().mode == Rudy.Mode.FALLEN:
			fallen_after = i + 1
			hearts_fallen = rudy().hearts
		if still_after_swallow < 0 and sand.state == Quicksand.State.STILL and sand.depth == 0.0:
			still_after_swallow = i + 1
		if up_after < 0 and fallen_after > 0 and main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY:
			up_after = i + 1
		if up_after > 0 and still_after_swallow > 0:
			break
	check("QS3", swallowed_on == SWALLOW_TICK and fallen_after > 0 and fallen_after <= 60 and hearts_fallen == 2
			and up_after > 0 and absf(rudy().global_position.x - WAYSTONE_SPAWN_X) < 1.0,
			"quicksand swallows Rudy on its 180th tick of sinking: a fall, a heart, and he gets up at the waystone",
			"SWALLOWED on sinking tick %d; FALLEN %d frames later, hearts %d; back up %d frames after the swallow at x %.1f" % [
				swallowed_on, fallen_after, hearts_fallen, up_after, rudy().global_position.x],
			"R9.2, M-10: sinking all the way in is a fall")
	var still_again := still_after_swallow > 0 and still_after_swallow <= 150
	place(on_sand, "10 px above the middle of QuicksandA again, after the swallow")
	var held := await _landed()
	var held_y := rudy().global_position.y
	check("QS4", qs4_rise and still_again and held and absf(held_y - GROUND_Y) <= 1.0,
			"quicksand rises back at 80 px/s once he is off it, and is solid again after a swallow",
			"left %.2f px down, STILL with depth 0 after %d ticks; STILL again %d ticks after the swallow; holds him %s at y %.1f" % [
				left_depth, still_after, still_after_swallow, held, held_y],
			"R9.2: 4/3 px a tick back up; back 90 ticks after a swallow")

	# --- GP1: the health pack on the branch ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	if not await _fall_once():
		return
	var pack := health_pack()
	var before := rudy().hearts
	place(Vector2(PACK_AT.x, PACK_AT.y - 20.0), "20 px above the branch, under the health pack, with %d hearts" % before)
	var taken := await until(func() -> bool: return pack.taken, 30)
	var hearts_after := rudy().hearts
	if not await _fall_once():
		return
	check("GP1", before == 2 and taken and hearts_after == 3 and not pack.taken and pack.visible
			and pack.global_position.distance_to(PACK_AT) < EPS,
			"the health pack on the branch heals at 2 hearts, and is back after a death",
			"hearts %d -> %d, taken %s; after a death: taken %s, visible %s, at %s" % [
				before, hearts_after, taken, pack.taken, pack.visible, pack.global_position],
			"R9.2, G4: Level 2's pack, under Enemies")

	# --- DS2: after a fall, Level 3 is fresh (Revision 14) ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var scorpion_a := main.get_child(0).get_node_or_null("Enemies/ScorpionA") as Scorpion
	if scorpion_a == null:
		abort("Level 3 has no Enemies/ScorpionA")
		return
	place(Vector2(float(LEVEL_3_SCORPIONS["ScorpionA"]) - 360.0, GROUND_Y), "360 px left of scorpion A, beyond its wake radius")
	print("INPUT: D held until scorpion A leaves BURIED")
	if not await wake_by_walking(scorpion_a, 120):
		abort("scorpion A did not wake")
		return
	if not await until(func() -> bool: return scorpion_a.state == Scorpion.State.CHASING, 60):
		abort("scorpion A did not start chasing (%s)" % s_name(scorpion_a))
		return
	var a_chasing_at := scorpion_a.global_position.x
	place(Vector2(GAP.x - 100.0, GROUND_Y), "100 px left of the gap, scorpion A CHASING at x %.1f" % a_chasing_at)
	await wait(1)
	print("INPUT: D held until Rudy is off the ground past the gap's edge")
	if not await hold_until(KEY_D, func() -> bool:
			return not rudy().is_on_floor() and rudy().global_position.x > GAP.x, 60):
		abort("Rudy did not run off into the gap")
		return
	if not await _back_up_after_fall():
		return
	var fresh_wrong := _level_3_wrong()
	check("DS2", fresh_wrong.is_empty(),
			"after a fall, every scorpion, mushroom, the pack and the stand in Level 3 are back as at its start",
			"scorpion A was CHASING at x %.1f before the fall; after it: %s" % [a_chasing_at,
				"all as at the start" if fresh_wrong.is_empty() else "; ".join(fresh_wrong)],
			"R14.3: every one is under Enemies, so Main's reset brings it back")

	# --- DS3: the second sword stand (Revision 14, J4) ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var second_stand := main.get_child(0).find_child("SwordStand", true, false) as SwordPickup
	if second_stand == null:
		check("DS3", false, "the second sword stand, by the waystone, gives the sword after a fall and is back after the next",
				"Level 3 has no SwordStand", "R14.3, J4: Enemies/SwordStand at x 5850")
	else:
		place(Vector2(WAYSTONE_X - 80.0, GROUND_Y), "80 px left of the waystone")
		print("INPUT: D held until 80 px past the waystone")
		if not await hold_until(KEY_D, func() -> bool: return rudy().global_position.x >= WAYSTONE_X + 80.0, 60):
			abort("Rudy did not walk over the waystone")
			return
		await wait(10)
		var taken_before := second_stand.taken
		if not await _fall_in_gap():
			return
		var up_x := rudy().global_position.x
		var up_gear := rudy().gear
		var up_taken := second_stand.taken
		var up_visible := second_stand.visible
		var pickups := sfx(&"pickup")
		print("INPUT: D held until Rudy carries a sword")
		var got := await hold_until(KEY_D, func() -> bool: return rudy().gear == Rudy.Gear.SWORD, 60)
		var got_x := rudy().global_position.x
		var picked := sfx(&"pickup") - pickups
		var taken_after := second_stand.taken
		await wait(10)
		if not await _fall_in_gap():
			return
		check("DS3", not taken_before and absf(up_x - WAYSTONE_SPAWN_X) <= 1.0 and up_gear == Rudy.Gear.NONE
				and not up_taken and up_visible and got and got_x < STAND_TAKEN_BY and picked == 1 and taken_after
				and not second_stand.taken and second_stand.visible and second_stand.global_position.distance_to(STAND_AT) < EPS,
				"the second sword stand, by the waystone, gives the sword after a fall and is back after the next",
				"up at x %.1f with gear %s, the stand taken %s, visible %s; D held: sword %s at x %.1f, %d pickup sound(s), the stand taken %s; after a second fall: taken %s, visible %s, at %s" % [
					up_x, Rudy.Gear.keys()[up_gear], up_taken, up_visible, got, got_x, picked, taken_after,
					second_stand.taken, second_stand.visible, second_stand.global_position],
				"R14.3, J4: Level 1's sword_pickup.tscn under Enemies at x 5850, so Main's reset brings it back")

	# --- DS1: the desert half is the dunes' stretch, moved 7660 px (Revision 14) ---
	main.queue_free()
	await wait(1)
	var dunes := (load(DUNES) as PackedScene).instantiate() as Node2D
	var level_3 := (load(GIANT_WOOD) as PackedScene).instantiate() as Node2D
	level_3.position = Vector2(0.0, SIDE_BY_SIDE_DY)
	add_child(dunes)
	add_child(level_3)
	print("FIXTURE: dunes.tscn at (0, 0) and giant_wood.tscn at (0, %.0f), side by side, with no Main and no Rudy" % SIDE_BY_SIDE_DY)
	await wait(3)
	var space := get_viewport().world_2d.direct_space_state
	var ds1_wrong: PackedStringArray = []
	var pits: Array[Vector2] = []
	for h in level_3.get_node("Hazards").get_children():
		var pit := h as Quicksand
		if pit != null:
			pits.append(Vector2(pit.position.x, pit.position.x + pit.width))
	for n: String in LEVEL_3_SCORPIONS:
		var twin := dunes.get_node_or_null("Enemies/" + n) as Scorpion
		var s3 := level_3.get_node_or_null("Enemies/" + n) as Scorpion
		if twin == null or s3 == null:
			ds1_wrong.append("%s missing (dunes %s, Level 3 %s)" % [n, twin != null, s3 != null])
			continue
		var at := s3.global_position - level_3.global_position
		if absf(at.x - (twin.global_position.x + DESERT_DX)) > EPS or absf(s3.position.x - (twin.position.x + DESERT_DX)) > EPS \
				or absf(at.y - GROUND_Y) > EPS or absf(twin.global_position.y - GROUND_Y) > EPS:
			ds1_wrong.append("%s at %s, its twin at %s" % [n, at, twin.global_position])
		if s3.rng_seed != twin.rng_seed or s3.start_state != twin.start_state:
			ds1_wrong.append("%s seed %d, start %d; its twin's %d, %d" % [n, s3.rng_seed, s3.start_state, twin.rng_seed, twin.start_state])
		for p in pits:
			if p.y > at.x - TERRITORY_WIDE and p.x < at.x + TERRITORY_WIDE:
				ds1_wrong.append("%s: a pit from %.0f to %.0f inside %.0f +/- %.0f" % [n, p.x, p.y, at.x, TERRITORY_WIDE])
	var points := 0
	var differs: Array[float] = []
	var x := STRETCH.x
	while x <= STRETCH.y + EPS:
		points += 1
		if _ground_at(space, Vector2(x, GROUND_Y)) != _ground_at(space, Vector2(x + DESERT_DX, GROUND_Y + SIDE_BY_SIDE_DY)):
			differs.append(x)
		x += STRETCH_STEP
	if not differs.is_empty():
		ds1_wrong.append("the ground differs at %d of %d points, from dunes x %s" % [differs.size(), points, str(differs.slice(0, 6))])
	for path in ["Portal", "Bounds/Right"]:
		var d_x := (dunes.get_node(path) as Node2D).position.x
		var l_x := (level_3.get_node(path) as Node2D).position.x
		if absf(l_x - (d_x + DESERT_DX)) > EPS:
			ds1_wrong.append("%s at %.0f, the dunes' at %.0f" % [path, l_x, d_x])
	check("DS1", ds1_wrong.is_empty() and points == 2071,
			"Level 3's desert half is the dunes' stretch moved 7660 px: the scorpions, their seeds, the ground and no pit in a territory",
			"4 scorpions; ground compared at %d points every %.0f px from dunes x %.0f to %.0f; %d pits; %s" % [
				points, STRETCH_STEP, STRETCH.x, STRETCH.y, pits.size(),
				"all the same" if ds1_wrong.is_empty() else "; ".join(ds1_wrong)],
			"R14.3, J3: what the rule tests, the audit and R15 measure on the dunes holds in Level 3 only if this does")
	dunes.queue_free()
	level_3.queue_free()
	await wait(1)
	finish()


## After a placement in the air: whether he lands within 30 frames. It waits a
## frame first, since is_on_floor() still tells of the frame before the
## placement.
func _landed() -> bool:
	await wait(1)
	return await until(func() -> bool: return rudy().is_on_floor(), 30)


## A fresh Main on Giant Wood, in play at its start.
func _fresh(why: String) -> void:
	await fresh_main(GIANT_WOOD, false)
	print("FIXTURE: a fresh Main on Giant Wood, in play at its start (Main.level_path %s): %s" % [Main.level_path, why])
	if level_file() != GIANT_WOOD:
		abort("Main did not run Giant Wood (%s)" % level_file())


## A fixture over the chasm, then the fall, until he is back in play.
func _fall_once() -> bool:
	place(CHASM_FALL, "over the chasm, clear of the planks, with no input")
	if not await until(func() -> bool: return main.state == Main.State.DYING, 120):
		abort("Rudy did not fall out of the level")
		return false
	if not await until(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 300):
		abort("Rudy did not get back up after the fall (state %s, %s)" % [state_name(), mode_name()])
		return false
	return true


## A fixture over the gap (R14.3), then the fall, until he is back in play.
func _fall_in_gap() -> bool:
	place(GAP_FALL, "over the gap's middle, with no input")
	return await _back_up_after_fall()


## Waits for the fall out of the level, then for Rudy back in play.
func _back_up_after_fall() -> bool:
	if not await until(func() -> bool: return main.state == Main.State.DYING, 120):
		abort("Rudy did not fall out of the level")
		return false
	if not await until(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 300):
		abort("Rudy did not get back up after the fall (state %s, %s)" % [state_name(), mode_name()])
		return false
	return true


## DS2: what in the running Level 3 is not as at its start (R14.3): every
## scorpion BURIED, visible, at its start on the ground line; every mushroom
## alive, visible, IDLE, at its start; the pack and the stand in place, not
## taken, visible; and nothing else under Enemies.
func _level_3_wrong() -> PackedStringArray:
	var wrong: PackedStringArray = []
	var level := main.get_child(0)
	var found := {}
	for s3 in level_3_scorpions():
		found[String(s3.name)] = s3
	for n: String in LEVEL_3_SCORPIONS:
		if not found.has(n):
			wrong.append("%s missing under Enemies" % n)
			continue
		var s3: Scorpion = found[n]
		if s3.state != Scorpion.State.BURIED or not s3.visible or absf(s3.global_position.x - float(LEVEL_3_SCORPIONS[n])) > EPS \
				or absf(s3.global_position.y - GROUND_Y) > EPS:
			wrong.append("%s %s, visible %s, at %s" % [n, s_name(s3), s3.visible, s3.global_position])
	for n: String in MUSHROOM_STARTS:
		var m := level.get_node_or_null("Enemies/" + n) as Mushroom
		if m == null:
			wrong.append("%s missing under Enemies" % n)
		elif m.dead or not m.visible or m.state != Mushroom.State.IDLE or m.global_position.distance_to(MUSHROOM_STARTS[n]) > EPS:
			wrong.append("%s dead %s, visible %s, %s, at %s" % [n, m.dead, m.visible, Mushroom.State.keys()[m.state], m.global_position])
	var pack := level.get_node_or_null("Enemies/HealthPack") as HealthPack
	if pack == null or pack.taken or not pack.visible or pack.global_position.distance_to(PACK_AT) > EPS:
		wrong.append("HealthPack %s" % ("missing under Enemies" if pack == null else "taken %s, visible %s, at %s" % [pack.taken, pack.visible, pack.global_position]))
	var stand := level.get_node_or_null("Enemies/SwordStand") as SwordPickup
	if stand == null or stand.taken or not stand.visible or stand.global_position.distance_to(STAND_AT) > EPS:
		wrong.append("SwordStand %s" % ("missing under Enemies" if stand == null else "taken %s, visible %s, at %s" % [stand.taken, stand.visible, stand.global_position]))
	var count := level.get_node("Enemies").get_child_count()
	if count != LEVEL_3_ENEMIES:
		wrong.append("%d nodes under Enemies, expected %d" % [count, LEVEL_3_ENEMIES])
	return wrong


## DS1: a ray from 10 px above `at` to 10 px below, on the world layer, as the
## scorpion's own ground probe casts it (R5).
func _ground_at(space: PhysicsDirectSpaceState2D, at: Vector2) -> bool:
	var q := PhysicsRayQueryParameters2D.create(at - Vector2(0.0, RAY_REACH), at + Vector2(0.0, RAY_REACH), WORLD_MASK)
	return not space.intersect_ray(q).is_empty()


func mushroom(node_name: String) -> Mushroom:
	return main.get_child(0).get_node("Enemies/" + node_name) as Mushroom


func spore_of(m: Mushroom) -> Node2D:
	return m.get_node("Spore") as Node2D


func plank_a() -> Node2D:
	return main.get_child(0).get_node("Swings/PlankA") as Node2D


func quicksand(node_name: String) -> Quicksand:
	return main.get_child(0).get_node("Hazards/" + node_name) as Quicksand


## Found wherever it is, so a pack outside Enemies fails GP1 on its assertion.
func health_pack() -> HealthPack:
	return main.get_child(0).find_child("HealthPack", true, false) as HealthPack


func texture_of(e: Node) -> String:
	var art := e.get_node("Art") as Sprite2D
	return art.texture.resource_path if art.texture else ""


func _state_names(states: Array) -> String:
	return str(states.map(func(s: int) -> String: return Mushroom.State.keys()[s]))
