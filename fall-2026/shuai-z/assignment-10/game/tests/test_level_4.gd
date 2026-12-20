extends "res://tests/scorpion_rule_test.gd"
## Level 4's things (CHANGE-BRIEF.md Revision 11, R11.2 and R11.4; Revision 12,
## R12.3; Revision 13, R13.3; Revision 15, AR14 and AR15, the shield against
## an arrow; Revision 17, OB1-OB3, the goal line; Revision 18, Archer D's new
## place and AR16): the goblin archer, its aim and its arrow, the
## pirate goblin, the gated teleport circle and the two swords, each in the real
## Level 4 run by the real Main.
##   HOME=../scratch-home ./scripts/run-test.sh test_level_4.tscn 60 300
##
## AR1 With Rudy more than 900 px from Archer B (at (3800, 840)), it stays IDLE
##     and its arrow stays hidden for 300 ticks.
## AR2 Rudy at (2100, 840), below and right of Archer A: DRAWING lasts exactly
##     36 ticks, then SHOOTING, with the arrow shown on SHOOTING's first tick at
##     (1930, 488); each DRAWING starts exactly 120 ticks after the one before,
##     over three cycles.
## AR3 Aimed at release: Rudy at (4300, 840) when Archer B starts DRAWING, moved
##     by a fixture to (4500, 840) during the draw (when its ticks_in_state
##     reads 19). The arrow's line from the bow passes within 1 px of (4500,
##     776); after its launch tick it moves exactly 9 px a tick; it passes
##     through yard A (its line crosses y 560 at x 4778); on the tick it reaches
##     him, hearts 3 -> 2, one more hurt sound, and the arrow is hidden.
## AR4 Running dodges it: Rudy at (4300, 840), holding A from the release tick
##     on. The arrow's line crosses yard A and ratline A (at x 4728 and 4450)
##     and it passes both; hearts stay 3, no hurt sound, and it is hidden at the
##     deck's top (its last y at least 830) within 100 ticks of its launch.
## AR5 Arrows burst on solid timber: over AR2's three shots, each arrow's line
##     meets the roof at about x 1972; no arrow's centre passes x 2000 or goes
##     more than 12 px below the roof's top (y 560), and each is hidden on the
##     tick its box first reaches the roof (worked out from its own line).
## AR6 Arrows cannot be cut: Rudy with the sword, facing Archer B's arrow,
##     swings so that the live hitbox overlaps it; the arrow still reaches him
##     and takes the sword (gear NONE, hearts 3, one more hurt sound).
## AR7 Rudy falling onto Archer B defeats it: dead, one more stomp sound, hearts
##     3, and he rises (velocity.y < 0) within 2 ticks.
## AR8 With the sword, one cut defeats Archer B; its texture is then
##     ENEMY-ARCHER-SQUASH.
## AR9 Its tell: its Art texture is ENEMY-ARCHER-IDLE in IDLE, -DRAW on every
##     tick of DRAWING and -SHOOT in SHOOTING, under res://content/level_4/art/
##     (read on every tick of AR2's watch).
## AR10 After a fall into the water between the ships, Archer B, defeated
##     before it, is back: alive, visible, IDLE, at (4900, 560), its arrow
##     hidden.
## AR11 Rudy above its aim (Revision 13): with Archers C and E stomped first, Rudy on
##     yard B2 at (8420, 380), about 42 degrees above Archer D's bow's level:
##     for 300 ticks D stays IDLE, faces him and its arrow stays hidden. Then on
##     deck B at (8580, 840), about 40 degrees below: D enters DRAWING within 1
##     tick.
## AR12 On D's draw's 12th tick, Rudy moved up onto yard B2 at (8420, 380): the
##     arrow leaves from the bow (8230, 488) at 15 degrees above level (within
##     0.1 degree), toward the right, and flies straight at 9 px a tick; it
##     passes under him (hearts 3, no hurt sound).
## AR13 Rudy below its aim: on deck B at (8240, 840), just right of Archer D's
##     bow and 288 px under it (about 88 degrees below level): for 300 ticks D
##     stays IDLE, faces him and its arrow stays hidden. (AR13, AR11 and AR12
##     run in that order on one fresh Main.) Archer D stands at x 8200 since
##     Revision 18, and these fixtures moved with it, at the same offsets from
##     its bow but IN_AIM_D (R18.5). BELOW_D is then within 900 px of Archer
##     C, which would wake and shoot, so C is stomped first too; Rudy then
##     waits on deck A, out of D's range, until D is IDLE with its arrow gone.
## AR14 The shield (Revision 15): Rudy with the sword at (4300, 840), facing
##     Archer B, K held from before its arrow leaves: the shield is up on every
##     tick; the arrow, coming down and to the left, is hidden within 60 px of
##     his chest, and he keeps the sword, every heart and the shield, with no
##     hurt sound.
## AR15 The same with his back to it (A for one frame, then K held): the arrow
##     reaches him and takes the sword (gear NONE, hearts 3, one more hurt
##     sound): a shot from behind is not blocked.
## AR16 Archer D can be stomped (Revision 18): on a fresh Main, Rudy without
##     the sword on ratline B at (7965, 700); D and Space pressed on one frame,
##     Space released 3 frames later and D 24 frames after the press, then no
##     key. Within 40 ticks of the press Archer D is dead, and on that tick
##     there is one more stomp sound, hearts 3 and gear NONE.
## PG1 A pirate goblin shows its own frames: ENEMY-GOBLIN-PIRATE-WALK-A or
##     -WALK-B under res://content/level_4/art/ while it walks (both seen), and
##     -SQUASH once defeated.
## SW1 The sword at the start (Revision 12): Rudy at the start (300, 840) with
##     no input for 30 ticks: gear NONE and SwordPickup not taken. Then D held:
##     he has the sword before x 600, with one more pickup sound.
## SW2 The second stand (Revision 12): after a fixture walks Rudy past the
##     waystone, lighting it, a fall into the water: he gets up at x 3820 with
##     gear NONE, the stand not taken and visible. D held: he takes the stand's
##     sword before x 4050, with one more pickup sound. After a second fall the
##     stand is back: not taken, visible, at (3950, 840). SW1 and SW2 run
##     first, before any fixture that takes the sword.
## GC1 Locked: Rudy placed on the circle with every archer alive; for 120 ticks
##     Main stays PLAYING and unlocked is false; LockHint shows within 2 ticks
##     reading "3 archers left" and is hidden exactly 60 ticks after it
##     appeared; the circle's Art modulate is the dimmed colour.
## GC2 Archers C and D defeated through play from fixtures (a stomp on C, a cut
##     on D); Rudy placed on the circle: still locked, no COMPLETE, the hint
##     reads "1 archer left". Archer E defeated (a stomp): unlocked within 1
##     tick, Art modulate white, Ring shown; on a fresh Main where all three are
##     defeated the same way, Rudy placed on the circle: Main COMPLETE within 5
##     ticks. (Main ends the level on COMPLETE, so GC3's fall, which needs the
##     circle unlocked and untouched, comes between the two parts.)
## GC3 After GC2's unlocking, a fall into the water: Archers C, D and E are
##     back, unlocked is false, the Art dim again; a touch shows "3 archers
##     left" and Main stays PLAYING.
## OB1 The goal line (Revision 17, R17.3): on a fresh Main, timed in physics
##     ticks from Main's ready, the strip shows from Level 4's first tick
##     reading "Defeat the 3 archers on the pirate ship to light the teleport
##     circle"; its alpha is 1 through tick 240, falls on every tick after, and
##     it is hidden exactly 270 ticks after it appeared.
## OB2 Boarding: Rudy placed on deck A, then on deck B right of the cargo,
##     every guard alive: within 2 ticks the line reads "3 archers left on this
##     ship", and it is hidden exactly 210 ticks after it appeared.
## OB3 The count: with Archer C defeated (a stomp), a new boarding reads "2
##     archers left on this ship". On a fresh Main with Archers C, D and E
##     defeated, once the line has hidden, a boarding shows nothing for 60
##     ticks.
##
## Rules it keeps (R11.4): it drives Rudy only with key events carrying both
## codes (the base's key()), and every placement of Rudy is a printed FIXTURE.
## It reads an archer's or pirate goblin's dead, facing, visible, position and
## Art texture path; an archer's state and ticks_in_state; its Arrow's visible,
## position and rotation; the gated circle's unlocked, its Art's modulate, its
## LockHint's visible and text and its Ring's visible; the goal line's
## Objective/Band visible and modulate.a and its Text's text (Revision 17);
## Engine.get_physics_frames(), to time the line from Main's ready; Rudy's
## hearts, gear,
## mode, position, velocity and is_on_floor(); Main's state; Sfx counts. It
## never calls _touch(), defeat(), reset() or any handler, never sets a state,
## never emits reached, and never reads a member whose name starts with _.
## Every frame of this test is one physics tick (--fixed-fps 60), and it reads
## once a frame, always at the same point, so the gaps it measures between two
## changes are exact. Each part that needs fresh things starts a fresh Main,
## printed as a FIXTURE. Expected values come from Revisions 11, 12, 13, 17 and
## 18, never from the scripts' constants.
## Written by Claude Code (Claude Opus 5.5) in the Level 4 session, 2026-12-18;
## OB1-OB3 added in the Level 5 session, 2026-12-19 (Revision 17, X23); there
## too, Archer D's fixtures moved and AR16 added (Revision 18, X25).

const ART := "res://content/level_4/art/" ## R11.2, Art
const TEX_IDLE := "ENEMY-ARCHER-IDLE.png"
const TEX_DRAW := "ENEMY-ARCHER-DRAW.png"
const TEX_SHOOT := "ENEMY-ARCHER-SHOOT.png"
const TEX_SQUASH := "ENEMY-ARCHER-SQUASH.png"
const PIRATE_WALK := ["ENEMY-GOBLIN-PIRATE-WALK-A.png", "ENEMY-GOBLIN-PIRATE-WALK-B.png"]
const PIRATE_SQUASH := "ENEMY-GOBLIN-PIRATE-SQUASH.png"
const ARCHER_A := Vector2(1900, 560) ## R11.2
const ARCHER_B := Vector2(4900, 560) ## R11.2
const ARCHER_C := Vector2(7400, 720) ## R11.2: on the cargo
const ARCHER_D := Vector2(8200, 560) ## R18.3: on yard B1, out from under yard B2 (R11.2 had x 8380)
const ARCHER_E := Vector2(8600, 380) ## R11.2: on yard B2
const WAKE := 900.0 ## R11.2: awake while Rudy is within this in x
const DRAW_TICKS := 36 ## R11.2: 0.6 s
const CYCLE_TICKS := 120 ## R11.2: an arrow every 2 s
const BOW_AHEAD := 30.0 ## R11.2: in front of the archer's centre
const BOW_HEIGHT := 72.0 ## R11.2: above its feet
const CHEST := 64.0 ## R11.2: above Rudy's feet
const ARROW_STEP := 9.0 ## R11.2: px a tick
const ARROW_HALF := Vector2(12, 6) ## R11.2: its box is 24 x 12, turned with it
const ARCHER_TOP := 118.0 ## R11.2: its box is the goblin's, 40 x 118
const ROOF_Y := 560.0 ## R11.2: Ground/Warehouse, x 1400 to 2000, roof y 560
const ROOF_RIGHT := 2000.0
const YARD_A_Y := 560.0 ## R11.2: Ground/YardA, x 4620 to 4980
const RATLINE_A_Y := 700.0 ## R11.2: Ground/RatlineA, x 4420 to 4580
const SWORD_X := 500.0 ## R12.3: SwordPickup, moved from R11.2's x 2300
const SW1_BEFORE_X := 600.0 ## R12.3: SW1, he has the sword before this x
const STAND := Vector2(3950, 840) ## R12.3: Enemies/SwordStand
const SPAWN_X := 3820.0 ## R12.1: the waystone's SpawnPoint, where he gets up after a fall
const SW2_BEFORE_X := 4050.0 ## R12.3: SW2, he has the stand's sword before this x
const AIM_UP := 15.0 ## R13: degrees above level, at most
const BOW_D_RIGHT := Vector2(8230, 488) ## R11.2, R18.5: Archer D's bow when it faces right
const ABOVE_D := Vector2(8420, 380) ## R13, R18.5: on yard B2, about 42 degrees above Archer D's bow's level
const BELOW_D := Vector2(8240, 840) ## R13, R18.5: on deck B just right of Archer D's bow, about 88 degrees below its level
const IN_AIM_D := Vector2(8580, 840) ## R18.5: on deck B, about 40 degrees below Archer D's bow's level, clear of pirate goblin D (8700-8960)
const RATLINE_B_SPOT := Vector2(7965, 698) ## R11.2: on ratline B (x 7880 to 8040, walk line 700), 2 px above it; R18.5, AR16
const WATER_FALL := Vector2(6650, 600) ## R11.2: over the gap (6200-7100), clear of both ropes' sweeps (6310-6530, 6770-6990)
const CIRCLE := Vector2(9600, 840) ## R11.2: Portal, a GatedPortal
const DIM := Color(0.45, 0.45, 0.5) ## R11.2: the circle's art while locked
const HINT_TICKS := 60 ## R11.2: LockHint is hidden 60 ticks after it appeared
const START_LINE := "Defeat the 3 archers on the pirate ship to light the teleport circle" ## R17.3
const BOARD_AT := Vector2(7600, 840) ## R11.2: on deck B, right of the cargo (7100-7460); a boarding (R17.3)
const EPS := 0.01 ## px


func _ready() -> void:
	# --- SW1: the sword at the start (Revision 12). First, so that no fixture
	# that takes the sword (AR6 and on) runs before it ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var first := main.get_child(0).get_node("SwordPickup") as SwordPickup
	await wait(30)
	var start_x := rudy().global_position.x
	var idle_gear := rudy().gear
	var idle_taken := first.taken
	var pick1 := sfx(&"pickup")
	print("INPUT: D held until he has the sword or reaches x %.0f" % SW1_BEFORE_X)
	await hold_until(KEY_D, func() -> bool: return rudy().gear != Rudy.Gear.NONE or rudy().global_position.x >= SW1_BEFORE_X, 90)
	var got_x := rudy().global_position.x
	check("SW1", absf(start_x - 300.0) <= 1.0 and idle_gear == Rudy.Gear.NONE and not idle_taken
			and rudy().gear == Rudy.Gear.SWORD and got_x < SW1_BEFORE_X and first.taken and sfx(&"pickup") == pick1 + 1,
			"with no input at the start he has no sword; walking right he takes it before x 600",
			"after 30 ticks at x %.0f: gear %s, taken %s; D held: gear %s at x %.0f, taken %s, pickup sounds +%d" % [
				start_x, Rudy.Gear.keys()[idle_gear], idle_taken, Rudy.Gear.keys()[rudy().gear], got_x, first.taken, sfx(&"pickup") - pick1],
			"R12.3: SwordPickup at x 500, 200 px right of the start")

	# --- SW2: the second stand, after falls past the waystone (Revision 12) ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	# Found by name wherever it is, so a stand moved out of Enemies fails SW2 on its reset, not on a missing node.
	var stand := main.get_child(0).find_child("SwordStand", true, false) as SwordPickup
	if stand == null:
		abort("Level 4 has no SwordStand")
		return
	place(Vector2(3500, GROUND_Y), "on deck A, 200 px left of the waystone, with no gear")
	await wait(2)
	print("INPUT: D held to x 3790, past the waystone (x 3700), which lights it; he gets up by it after the fall")
	if not await hold_until(KEY_D, func() -> bool: return rudy().global_position.x >= 3790.0, 60):
		abort("Rudy did not walk past the waystone")
		return
	await wait(20)
	var lit_ok := not stand.taken and rudy().gear == Rudy.Gear.NONE
	if not await _fall_once():
		return
	await wait(2)
	var up_x := rudy().global_position.x
	var up_gear := rudy().gear
	var up_taken := stand.taken
	var up_visible := stand.visible
	var pick2 := sfx(&"pickup")
	print("INPUT: D held until he has the sword or reaches x %.0f" % SW2_BEFORE_X)
	await hold_until(KEY_D, func() -> bool: return rudy().gear != Rudy.Gear.NONE or rudy().global_position.x >= SW2_BEFORE_X, 60)
	var took_x := rudy().global_position.x
	var took_ok := rudy().gear == Rudy.Gear.SWORD and took_x < SW2_BEFORE_X and stand.taken and sfx(&"pickup") == pick2 + 1
	if not await _fall_once():
		return
	await wait(2)
	check("SW2", lit_ok and absf(up_x - SPAWN_X) <= 1.0 and up_gear == Rudy.Gear.NONE and not up_taken and up_visible
			and took_ok and not stand.taken and stand.visible and stand.global_position.distance_to(STAND) <= EPS,
			"after a fall past the waystone he gets up without gear by the second stand and takes its sword; after another fall it is back",
			"stand untouched on the first pass %s; up at x %.0f, gear %s, stand taken %s, visible %s; D held: sword %s at x %.0f, pickup sounds +%d; after the second fall: taken %s, visible %s, at %s" % [
				lit_ok, up_x, Rudy.Gear.keys()[up_gear], up_taken, up_visible, took_ok, took_x, sfx(&"pickup") - pick2,
				stand.taken, stand.visible, stand.global_position],
			"R12.3: Enemies/SwordStand at x 3950, under Enemies, so Main's reset brings it back")

	# --- AR1: far from Archer B ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var b := archer("ArcherB")
	place(Vector2(3800, GROUND_Y), "1100 px left of Archer B, on deck A, with no input")
	var b_states := {}
	var b_arrow_seen := false
	for i in 300:
		await wait(1)
		b_states[b.state] = true
		b_arrow_seen = b_arrow_seen or arrow_of(b).visible
	var far := absf(rudy().global_position.x - ARCHER_B.x)
	check("AR1", far > WAKE and b_states.keys() == [Archer.State.IDLE] and not b_arrow_seen,
			"with Rudy more than 900 px from Archer B, it stays IDLE and its arrow stays hidden",
			"300 frames, Rudy %.0f px away: states %s, arrow shown %s" % [far, _state_names(b_states.keys()), b_arrow_seen],
			"R11.2: awake only within 900 px of Rudy in x")

	# --- AR2, AR5, AR9: Rudy below Archer A, its arrows bursting on the roof ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var a := archer("ArcherA")
	var ar := arrow_of(a)
	var stand_a := Vector2(2100, GROUND_Y)
	place(stand_a, "on the wharf 100 px right of the warehouse, below and right of Archer A, with no input")
	var hurt0 := sfx(&"hurt")
	var draw_starts: Array[int] = []
	var draw_lengths: Array[int] = []
	var shot_spots: PackedStringArray = []
	var after_draw_ok := true
	var tells_ok := true
	var bad_tells: PackedStringArray = []
	var flights: Array = [] # one per flight: [positions while visible, launch rotation]
	var cur: Array[Vector2] = []
	var cur_rot := 0.0
	var last := a.state
	var run := 0
	var arrow_was := false
	for i in 600:
		await wait(1)
		var s := a.state
		if s == Archer.State.DRAWING and last != Archer.State.DRAWING:
			draw_starts.append(i)
			run = 0
		if s == Archer.State.DRAWING:
			run += 1
		if last == Archer.State.DRAWING and s != Archer.State.DRAWING:
			draw_lengths.append(run)
			after_draw_ok = after_draw_ok and s == Archer.State.SHOOTING
			shot_spots.append("%s at (%.2f, %.2f)" % [ar.visible, ar.global_position.x, ar.global_position.y])
		var want: String = ART + (TEX_DRAW if s == Archer.State.DRAWING else (TEX_SHOOT if s == Archer.State.SHOOTING else TEX_IDLE))
		if texture_of(a) != want:
			tells_ok = false
			if bad_tells.size() < 4:
				bad_tells.append("frame %d %s: %s" % [i, Archer.State.keys()[s], texture_of(a)])
		if ar.visible:
			if not arrow_was:
				cur = []
				cur_rot = ar.rotation
			cur.append(ar.global_position)
		elif arrow_was:
			flights.append([cur.duplicate(), cur_rot])
		arrow_was = ar.visible
		last = s
		if draw_starts.size() >= 4 and flights.size() >= 3 and s == Archer.State.IDLE:
			break
	var gaps: Array[int] = []
	for k in range(1, draw_starts.size()):
		gaps.append(draw_starts[k] - draw_starts[k - 1])
	var bow_a := Vector2(ARCHER_A.x + BOW_AHEAD, ARCHER_A.y - BOW_HEIGHT) # facing right, toward Rudy
	var spots_ok := shot_spots.size() >= 3
	for line in shot_spots:
		spots_ok = spots_ok and line == "true at (%.2f, %.2f)" % [bow_a.x, bow_a.y]
	check("AR2", draw_starts.size() >= 4 and gaps.slice(0, 3) == [CYCLE_TICKS, CYCLE_TICKS, CYCLE_TICKS]
			and draw_lengths.size() >= 3 and draw_lengths.all(func(n: int) -> bool: return n == DRAW_TICKS)
			and after_draw_ok and spots_ok,
			"DRAWING lasts exactly 36 ticks, then SHOOTING with the arrow shown at the bow (1930, 488); a draw every 120 ticks",
			"draws start at frames %s (gaps %s), last %s ticks, then SHOOTING %s; arrow on SHOOTING's first tick %s, expected (%.0f, %.0f)" % [
				str(draw_starts), str(gaps), str(draw_lengths), after_draw_ok, str(shot_spots), bow_a.x, bow_a.y],
			"R11.2: 36 ticks of DRAWING, the arrow on SHOOTING's first tick, 120 ticks a cycle")
	# AR5: each flight against the roof, from its own line.
	var roof_notes: PackedStringArray = []
	var roof_ok := flights.size() >= 3
	for f: Array in flights:
		var pts: Array = f[0]
		var rot: float = f[1]
		var dir := Vector2.from_angle(rot)
		var low := _lowest(rot) # how far its box reaches below its centre
		var line_x := bow_a.x + (ROOF_Y - bow_a.y) * dir.x / dir.y
		var max_x := -INF
		var max_y := -INF
		for p: Vector2 in pts:
			max_x = maxf(max_x, p.x)
			max_y = maxf(max_y, p.y)
		var last_p: Vector2 = pts[pts.size() - 1]
		# The last visible centre's box is clear of the roof, and the next step would reach it: hidden on the first tick it touches.
		var on_time := last_p.y + low < ROOF_Y + EPS and last_p.y + ARROW_STEP * dir.y + low >= ROOF_Y - EPS
		var ok := absf(line_x - 1972.0) <= 2.0 and max_x < ROOF_RIGHT and max_y <= ROOF_Y + 12.0 and on_time
		roof_ok = roof_ok and ok
		roof_notes.append("line meets y 560 at x %.1f, %d ticks seen, max x %.1f, max y %.1f, last (%.1f, %.1f), hidden on time %s" % [
			line_x, pts.size(), max_x, max_y, last_p.x, last_p.y, on_time])
	check("AR5", roof_ok and rudy().hearts == 3 and sfx(&"hurt") == hurt0,
			"Archer A's arrows burst on the warehouse roof, none passing its edge (x 2000)",
			"%d flights: %s; Rudy hearts %d, hurt sounds +%d" % [flights.size(), "; ".join(roof_notes), rudy().hearts, sfx(&"hurt") - hurt0],
			"R11.2: an arrow bursts on the first tick it touches solid terrain")
	check("AR9", tells_ok and draw_starts.size() >= 3,
			"its texture is -IDLE in IDLE, -DRAW on every tick of DRAWING, -SHOOT in SHOOTING",
			"%d draws watched; mismatches %s" % [draw_starts.size(), str(bad_tells)],
			"R11.2: the draw is its tell")

	# --- AR3: aimed at release ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	b = archer("ArcherB")
	var bar := arrow_of(b)
	place(Vector2(4300, GROUND_Y), "on deck A, 600 px left of Archer B, with no input")
	if not await until(func() -> bool: return b.state == Archer.State.DRAWING, 200):
		abort("Archer B did not start drawing within 200 frames of Rudy coming in range")
		return
	if not await until(func() -> bool: return b.state == Archer.State.DRAWING and b.ticks_in_state >= 19, 40):
		abort("Archer B's draw did not reach its 20th tick")
		return
	var moved_to := Vector2(4500, GROUND_Y)
	place(moved_to, "200 px right, during Archer B's draw (ticks_in_state %d), with no input" % b.ticks_in_state)
	hurt0 = sfx(&"hurt")
	if not await until(func() -> bool: return bar.visible, 40):
		abort("Archer B released no arrow")
		return
	var launch := bar.global_position
	var dir3 := Vector2.from_angle(bar.rotation)
	var chest := moved_to + Vector2(0, -CHEST)
	var miss := absf((chest - launch).cross(dir3))
	var steps_bad: PackedStringArray = []
	var prev := launch
	var below_yard := false
	var hidden_at := -1
	var hearts_at_hide := -1
	var hearts_before_ok := true
	for k in range(1, 120):
		await wait(1)
		if not bar.visible:
			hidden_at = k
			hearts_at_hide = rudy().hearts
			break
		if rudy().hearts != 3:
			hearts_before_ok = false
		var step := bar.global_position.distance_to(prev)
		if absf(step - ARROW_STEP) > EPS and steps_bad.size() < 4:
			steps_bad.append("tick %d: %.3f px" % [k, step])
		below_yard = below_yard or bar.global_position.y > YARD_A_Y + 24.0 + ARROW_HALF.x
		prev = bar.global_position
	var yard_x := launch.x + (YARD_A_Y - launch.y) * dir3.x / dir3.y
	check("AR3", miss <= 1.0 and steps_bad.is_empty() and absf(yard_x - 4778.0) <= 2.0 and below_yard
			and hidden_at > 0 and hearts_before_ok and hearts_at_hide == 2 and sfx(&"hurt") - hurt0 == 1,
			"aimed at release: its line passes Rudy's chest where he was then, 9 px a tick, through yard A, and on reaching him he loses a heart",
			"launched at (%.2f, %.2f); its line passes %.3f px from (4500, 776); bad steps %s; crosses y 560 at x %.1f; seen below yard A %s; hidden on tick %d after launch, hearts then %d; hurt sounds +%d" % [
				launch.x, launch.y, miss, str(steps_bad), yard_x, below_yard, hidden_at, hearts_at_hide, sfx(&"hurt") - hurt0],
			"R11.2: aimed once, at release; straight at 9 px a tick; passes one-way shapes; take_hit() on touch")

	# --- AR4: running dodges it ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	b = archer("ArcherB")
	bar = arrow_of(b)
	place(Vector2(4300, GROUND_Y), "on deck A, 600 px left of Archer B")
	hurt0 = sfx(&"hurt")
	if not await until(func() -> bool: return bar.visible, 200):
		abort("Archer B released no arrow within 200 frames of Rudy coming in range")
		return
	print("INPUT: A held from the release tick on")
	key(KEY_A, true)
	launch = bar.global_position
	var dir4 := Vector2.from_angle(bar.rotation)
	var pts4: Array[Vector2] = [launch]
	var gone_after := -1
	for k in range(1, 120):
		await wait(1)
		if not bar.visible:
			gone_after = k
			break
		pts4.append(bar.global_position)
	key(KEY_A, false)
	var burst_y := bar.global_position.y # where it burst: it is hidden where it last moved to
	var yard4 := launch.x + (YARD_A_Y - launch.y) * dir4.x / dir4.y
	var rat4 := launch.x + (RATLINE_A_Y - launch.y) * dir4.x / dir4.y
	var past_rat := pts4.any(func(p: Vector2) -> bool: return p.y > RATLINE_A_Y + 24.0 + ARROW_HALF.x)
	check("AR4", absf(yard4 - 4728.0) <= 2.0 and absf(rat4 - 4450.0) <= 2.0 and past_rat and gone_after > 0
			and gone_after <= 100 and burst_y >= 830.0 and rudy().hearts == 3 and sfx(&"hurt") == hurt0,
			"running dodges an arrow: it flies on through yard A and ratline A and bursts on the deck",
			"its line crosses y 560 at x %.1f and y 700 at x %.1f; seen past the ratline %s; hidden %d ticks after launch at y %.1f; Rudy at x %.0f, hearts %d, hurt sounds +%d" % [
				yard4, rat4, past_rat, gone_after, burst_y, rudy().global_position.x, rudy().hearts, sfx(&"hurt") - hurt0],
			"R11.2: aimed once, at release; it does not follow him")

	# --- AR6: an arrow cannot be cut ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	b = archer("ArcherB")
	bar = arrow_of(b)
	if not await _take_sword_facing_right():
		return
	place(Vector2(4300, GROUND_Y), "on deck A, 600 px left of Archer B, facing right, with the sword and no input")
	hurt0 = sfx(&"hurt")
	# The sword's live box reaches 22-78 px in front of him; the arrow comes down
	# at about 8 px a tick in x, and its line passes through the box's height
	# there (rudy.tscn: SwordHitbox, a fixture). J at 90 px ahead of his centre
	# puts it in the live box for several ticks before it reaches him.
	if not await until(func() -> bool: return bar.visible and bar.global_position.x - rudy().global_position.x <= 90.0, 300):
		abort("Archer B's arrow never came within 90 px of Rudy")
		return
	print("INPUT: J, with the arrow %.1f px ahead of his centre" % (bar.global_position.x - rudy().global_position.x))
	await press_once(KEY_J)
	var gone_on := -1
	var gear_lost_on := -1
	for i in 40:
		await wait(1)
		if gone_on < 0 and not bar.visible:
			gone_on = i
		if gear_lost_on < 0 and rudy().gear == Rudy.Gear.NONE:
			gear_lost_on = i
		if gone_on >= 0 and gear_lost_on >= 0:
			break
	check("AR6", gone_on >= 0 and gone_on == gear_lost_on and rudy().gear == Rudy.Gear.NONE and rudy().hearts == 3
			and sfx(&"hurt") - hurt0 == 1,
			"a swing through an arrow does not cut it: it reaches Rudy and takes the sword",
			"arrow hidden on frame %d after the press, sword lost on frame %d; gear %s, hearts %d, hurt sounds +%d" % [
				gone_on, gear_lost_on, Rudy.Gear.keys()[rudy().gear], rudy().hearts, sfx(&"hurt") - hurt0],
			"R11.2: it is not a Goblin, so the swing ignores it; the sword goes first (M-09)")

	# --- AR14, AR15: the shield (Revision 15) ---
	for behind in [false, true]:
		await _fresh("Rudy at its start")
		if aborted:
			return
		b = archer("ArcherB")
		bar = arrow_of(b)
		if not await _take_sword_facing_right():
			return
		if behind:
			print("INPUT: A for one frame, so he faces left, away from Archer B")
			await press_once(KEY_A)
			await wait(10)
		place(Vector2(4300, GROUND_Y), "on deck A, 600 px left of Archer B, facing %s, with the sword" % ("left" if behind else "right"))
		await wait(1)
		print("INPUT: K held from before the arrow leaves")
		key(KEY_K, true)
		await wait(1)
		hurt0 = sfx(&"hurt")
		if not await until(func() -> bool: return bar.visible, 200):
			key(KEY_K, false)
			abort("Archer B released no arrow within 200 frames")
			return
		var dir14 := Vector2.from_angle(bar.rotation)
		var up_all := true
		var hid := -1
		for k14 in range(1, 150):
			await wait(1)
			if rudy().mode == Rudy.Mode.PLAY:
				up_all = up_all and rudy().is_blocking()
			if not bar.visible:
				hid = k14
				break
		key(KEY_K, false)
		var near_him := bar.global_position.distance_to(rudy().global_position + Vector2(0, -CHEST)) <= 60.0
		if not behind:
			check("AR14", up_all and hid > 0 and near_him and dir14.x < 0.0 and dir14.y > 0.0 and rudy().is_blocking()
					and rudy().gear == Rudy.Gear.SWORD and rudy().hearts == 3 and sfx(&"hurt") == hurt0,
					"blocking, facing Archer B: its arrow, coming down toward him, bursts at him, and he keeps the sword and every heart",
					"arrow along (%.3f, %.3f); shield up throughout %s; hidden on tick %d after launch at (%.1f, %.1f), by him %s; still up %s, gear %s, hearts %d, hurt sounds +%d" % [
						dir14.x, dir14.y, up_all, hid, bar.global_position.x, bar.global_position.y, near_him, rudy().is_blocking(),
						Rudy.Gear.keys()[rudy().gear], rudy().hearts, sfx(&"hurt") - hurt0],
					"Revision 15: block_shot() stops a shot that comes toward his front, from above too")
		else:
			check("AR15", up_all and hid > 0 and near_him and rudy().gear == Rudy.Gear.NONE and rudy().hearts == 3 and sfx(&"hurt") - hurt0 == 1,
					"blocking with his back to Archer B: its arrow reaches him and takes the sword",
					"arrow along (%.3f, %.3f); shield up until the hit %s; hidden on tick %d after launch, by him %s; gear %s, hearts %d, hurt sounds +%d" % [
						dir14.x, dir14.y, up_all, hid, near_him, Rudy.Gear.keys()[rudy().gear], rudy().hearts, sfx(&"hurt") - hurt0],
					"Revision 15: a shot from behind is not blocked (GDD M-05)")

	# --- AR7: a stomp on Archer B ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	b = archer("ArcherB")
	var stomps := sfx(&"stomp")
	place(Vector2(ARCHER_B.x + 10.0, ARCHER_B.y - ARCHER_TOP - 150.0),
			"150 px above Archer B's top, 10 px right of its centre, falling with no input")
	var dead_on := -1
	var rose_on := -1
	for i in 60:
		await wait(1)
		if dead_on < 0 and b.dead:
			dead_on = i
		if dead_on >= 0 and rudy().velocity.y < 0.0:
			rose_on = i
			break
	check("AR7", dead_on >= 0 and rose_on >= 0 and rose_on - dead_on <= 2 and sfx(&"stomp") - stomps == 1
			and rudy().hearts == 3,
			"Rudy falling onto Archer B defeats it with one stomp sound, keeps 3 hearts and rises",
			"dead on frame %d, rising on frame %d; stomp sounds +%d; hearts %d" % [dead_on, rose_on, sfx(&"stomp") - stomps, rudy().hearts],
			"R11.2: the goblin's box and _touch(): stomp yes")

	# --- AR8, then AR10: a cut, then a fall ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	b = archer("ArcherB")
	if not await _take_sword_facing_right():
		return
	place(Vector2(ARCHER_B.x - 70.0, YARD_A_Y - 10.0), "10 px above yard A, 70 px left of Archer B, facing right, with the sword")
	if not await _landed():
		abort("Rudy did not land on yard A")
		return
	print("INPUT: J")
	await press_once(KEY_J)
	await until(func() -> bool: return b.dead, 20)
	check("AR8", b.dead and texture_of(b) == ART + TEX_SQUASH,
			"one cut defeats Archer B, which then shows ENEMY-ARCHER-SQUASH",
			"dead %s, texture %s" % [b.dead, texture_of(b)],
			"R11.2: Rudy's swing defeats every Goblin, and an archer is one")
	if not await _fall_once():
		return
	check("AR10", not b.dead and b.visible and b.state == Archer.State.IDLE
			and b.global_position.distance_to(ARCHER_B) < EPS and not arrow_of(b).visible,
			"after a death, Archer B is back: alive, visible, IDLE, at (4900, 560), its arrow hidden",
			"dead %s, visible %s, %s, at %s, arrow shown %s" % [b.dead, b.visible, Archer.State.keys()[b.state],
				b.global_position, arrow_of(b).visible],
			"R11.2: Main resets Enemies' children after a death")

	# --- PG1: a pirate goblin's frames ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var pg := main.get_child(0).get_node("Enemies/PirateGoblinA") as Goblin
	var seen := {}
	var walk_ok := true
	for i in 60:
		await wait(1)
		var t := texture_of(pg)
		seen[t] = true
		walk_ok = walk_ok and PIRATE_WALK.any(func(n: String) -> bool: return t == ART + n)
	place(Vector2(pg.global_position.x + 30.0, GROUND_Y - ARCHER_TOP - 150.0),
			"150 px above pirate goblin A's top, 30 px ahead of it, falling with no input")
	await until(func() -> bool: return pg.dead, 60)
	check("PG1", walk_ok and seen.size() == 2 and pg.dead and texture_of(pg) == ART + PIRATE_SQUASH,
			"a pirate goblin walks with its own two frames and shows its own squashed frame once defeated",
			"60 frames walking: textures %s; then dead %s, texture %s" % [str(seen.keys()), pg.dead, texture_of(pg)],
			"R11.2: it replaces only _show_frame(), with ENEMY-GOBLIN-PIRATE-*")

	# --- AR13, AR11, AR12: where Archer D will aim (Revision 13) ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var d := archer("ArcherD")
	var dar := arrow_of(d)
	# Revision 18: BELOW_D is now within 900 px of Archer C, which would wake
	# and shoot at him there, so C is stomped first. Archer D may draw at him
	# by C, so he then stands on deck A, out of D's range, until D is IDLE
	# with its arrow gone.
	if not await _stomp(archer("ArcherC"), "Archer C"):
		return
	place(Vector2(6100, GROUND_Y), "on deck A, out of Archer D's range, while it settles")
	if not await until(func() -> bool: return d.state == Archer.State.IDLE and not dar.visible, 200):
		abort("Archer D did not settle in IDLE with its arrow gone")
		return
	if not await _stomp(archer("ArcherE"), "Archer E"):
		return
	await wait(30) # E's squashed frame for 0.4 s, then hidden, its arrow with it
	place(BELOW_D, "on deck B just right of Archer D's bow, 88 degrees below its level, with no input")
	await wait(2)
	var watch := func(n: int) -> Dictionary:
		var states_seen := {}
		var shown := false
		var faced := true
		for i in n:
			await wait(1)
			states_seen[Archer.State.keys()[d.state]] = true
			shown = shown or dar.visible
			faced = faced and d.facing == 1
		return {"states": states_seen.keys(), "shown": shown, "faced": faced}
	var below: Dictionary = await watch.call(300)
	check("AR13", below.states == ["IDLE"] and not below.shown and below.faced,
			"Rudy below the aim: Archer D, awake and facing him, never draws",
			"300 frames with Rudy at %s: states %s, arrow shown %s, faced him throughout %s" % [BELOW_D, below.states, below.shown, below.faced],
			"R13: it aims at most 75 degrees below level")
	place(ABOVE_D, "on yard B2, 42 degrees above Archer D's bow's level, with no input")
	if not await _landed():
		abort("Rudy did not land on yard B2")
		return
	var above: Dictionary = await watch.call(300)
	place(IN_AIM_D, "on deck B, 40 degrees below Archer D's bow's level, with no input")
	var drew_on := -1
	for i in 10:
		await wait(1)
		if d.state == Archer.State.DRAWING:
			drew_on = i
			break
	check("AR11", above.states == ["IDLE"] and not above.shown and above.faced and drew_on >= 0 and drew_on <= 1,
			"Rudy above the aim: Archer D, awake and facing him, never draws; inside it, it draws at once",
			"300 frames with Rudy at %s: states %s, arrow shown %s, faced him throughout %s; then at %s: DRAWING on frame %d" % [
				ABOVE_D, above.states, above.shown, above.faced, IN_AIM_D, drew_on],
			"R13: it aims at most 15 degrees above level, and starts a draw only at a Rudy inside its aim")
	if drew_on < 0:
		abort("Archer D did not draw at Rudy inside its aim")
		return
	await until(func() -> bool: return d.ticks_in_state >= 12, 20)
	place(ABOVE_D, "on yard B2, 42 degrees above Archer D's bow's level, on its draw's tick %d" % d.ticks_in_state)
	var hurt12 := sfx(&"hurt")
	if not await until(func() -> bool: return dar.visible, 40):
		abort("Archer D's draw did not end in a shot")
		return
	var launch12 := dar.global_position
	var rot12 := dar.rotation
	var dir12 := Vector2.from_angle(rot12)
	var off_line := 0.0
	var steps_ok := true
	var last12 := launch12
	for k in range(1, 60):
		await wait(1)
		if not dar.visible:
			break
		var p := dar.global_position
		off_line = maxf(off_line, absf((p - launch12).cross(dir12)))
		if k > 1:
			steps_ok = steps_ok and absf(p.distance_to(last12) - ARROW_STEP) <= 0.01
		last12 = p
	await wait(20)
	check("AR12", launch12.distance_to(BOW_D_RIGHT) <= 0.01 and absf(rad_to_deg(rot12) + AIM_UP) <= 0.1
			and off_line <= 0.01 and steps_ok and rudy().hearts == 3 and sfx(&"hurt") == hurt12,
			"Rudy gone above the aim during the draw: the arrow leaves along its upper edge, 15 degrees above level, and flies straight",
			"launched at %s, %.3f degrees from level; off its line at most %.4f px; 9 px a tick %s; Rudy at %s, hearts %d, hurt sounds +%d" % [
				launch12, rad_to_deg(rot12), off_line, steps_ok, rudy().global_position, rudy().hearts, sfx(&"hurt") - hurt12],
			"R13: at release it aims at his chest, held inside its aim")

	# --- AR16: Archer D stomped by input (Revision 18) ---
	await _fresh("Rudy without the sword")
	if aborted:
		return
	var d16 := archer("ArcherD")
	place(RATLINE_B_SPOT, "on ratline B, without the sword, with no input")
	if not await _landed():
		abort("Rudy did not land on ratline B")
		return
	var stomp16 := sfx(&"stomp")
	var from16 := rudy().global_position
	print("INPUT: D and SPACE pressed together; SPACE released after 3 frames, D after 24; then no key")
	key(KEY_D, true)
	key(KEY_SPACE, true)
	var dead16 := -1
	var at16 := {}
	for i in range(1, 41):
		await wait(1)
		if i == 3:
			key(KEY_SPACE, false)
		if i == 24:
			key(KEY_D, false)
		if d16.dead:
			dead16 = i
			at16 = {"stomps": sfx(&"stomp") - stomp16, "hearts": rudy().hearts, "gear": rudy().gear,
					"at": rudy().global_position}
			break
	key(KEY_SPACE, false)
	key(KEY_D, false)
	check("AR16", dead16 > 0 and at16["stomps"] == 1 and at16["hearts"] == 3 and at16["gear"] == Rudy.Gear.NONE,
			"Archer D can be stomped: a running jump from ratline B, without the sword, comes down on it",
			"from %s: Archer D dead on frame %d after the press%s" % [from16, dead16,
				"" if dead16 < 0 else "; then stomp sounds +%d, hearts %d, gear %s, Rudy at %s" % [
					at16["stomps"], at16["hearts"], Rudy.Gear.keys()[at16["gear"]], at16["at"]]],
			"R18.2 V1, H1: an archer is defeated by one stomp or one cut, and nothing is above Archer D now")

	# --- GC1: the circle, locked ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	var c := circle()
	var hint := c.get_node("LockHint") as Label
	var c_art := c.get_node("Art") as Sprite2D
	place(Vector2(CIRCLE.x, GROUND_Y - 10.0), "10 px above the middle of the circle, every archer alive, with no input")
	var shown_on := -1
	var hidden_on := -1
	var text1 := ""
	var stayed := true
	var stayed_locked := true
	for i in 120:
		await wait(1)
		if main.state != Main.State.PLAYING:
			stayed = false
		if c.unlocked:
			stayed_locked = false
		if shown_on < 0 and hint.visible:
			shown_on = i
			text1 = hint.text
		if shown_on >= 0 and hidden_on < 0 and not hint.visible:
			hidden_on = i
	check("GC1", stayed and stayed_locked and shown_on >= 0 and shown_on <= 1 and text1 == "3 archers left"
			and hidden_on - shown_on == HINT_TICKS and c_art.modulate.is_equal_approx(DIM),
			"locked, the circle ignores Rudy, shows 3 archers left for 60 ticks, and is dim",
			"120 frames: Main PLAYING throughout %s, locked throughout %s; hint shown on frame %d reading %s, hidden on frame %d; Art modulate %s" % [
				stayed, stayed_locked, shown_on, text1, hidden_on, c_art.modulate],
			"R11.2: no reached while any guard lives; LockHint 60 ticks")

	# --- GC2 (part 1), then GC3: C and D down, a touch, E down; then a fall ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	c = circle()
	hint = c.get_node("LockHint") as Label
	c_art = c.get_node("Art") as Sprite2D
	var ring := c.get_node("Ring") as Node2D
	if not await _defeat_c_and_d():
		return
	place(Vector2(CIRCLE.x, GROUND_Y - 10.0), "10 px above the middle of the circle, Archers C and D defeated")
	var text2 := ""
	var stayed2 := true
	for i in 30:
		await wait(1)
		if hint.visible and text2 == "":
			text2 = hint.text
		if main.state != Main.State.PLAYING or c.unlocked:
			stayed2 = false
	if main.state != Main.State.PLAYING:
		# The level ended with a guard alive, so neither the rest of GC2 nor GC3 can run.
		check("GC2", false, "with two guards down the circle says 1 archer left and stays shut",
				"C, D down, on the circle: Main %s, unlocked %s, hint %s" % [state_name(), c.unlocked, text2],
				"R11.2: unlocked exactly when every guard is dead; no reached while one lives")
		finish()
		return
	var e := archer("ArcherE")
	if not await _stomp(e, "Archer E"):
		return
	var unlocked_on := -1
	for i in 3:
		if c.unlocked and unlocked_on < 0:
			unlocked_on = i
		if unlocked_on >= 0:
			break
		await wait(1)
	var white_after := c_art.modulate.is_equal_approx(Color.WHITE)
	var ring_after := ring.visible
	var part1 := stayed2 and text2 == "1 archer left" and unlocked_on >= 0 and unlocked_on <= 1 and white_after and ring_after
	var part1_note := "C, D down, on the circle 30 frames: PLAYING and locked %s, hint %s; E down: unlocked after %d frames, Art white %s, Ring shown %s" % [
		stayed2, text2, unlocked_on, white_after, ring_after]
	# GC3: a fall into the water, the circle never touched since it unlocked.
	if not await _fall_once():
		return
	var c_back := archer("ArcherC")
	var d_back := archer("ArcherD")
	var e_back := archer("ArcherE")
	var guards_back := [c_back, d_back, e_back].all(func(g: Archer) -> bool: return not g.dead and g.visible)
	var relocked := not c.unlocked and c_art.modulate.is_equal_approx(DIM)
	place(Vector2(CIRCLE.x, GROUND_Y - 10.0), "10 px above the middle of the circle, after the fall")
	var text3 := ""
	var stayed3 := true
	for i in 30:
		await wait(1)
		if hint.visible and text3 == "":
			text3 = hint.text
		if main.state != Main.State.PLAYING:
			stayed3 = false
	check("GC3", guards_back and relocked and text3 == "3 archers left" and stayed3,
			"after a fall the guards are back and the circle is locked and dim again",
			"guards alive and visible %s; locked %s, Art modulate %s; a touch: hint %s, Main PLAYING throughout %s" % [
				guards_back, not c.unlocked, c_art.modulate, text3, stayed3],
			"R11.2: Main's reset brings the guards back, so it is locked again")

	# --- GC2 (part 2): all three down on a fresh Main, then the circle ---
	await _fresh("Rudy at its start")
	if aborted:
		return
	c = circle()
	if not await _defeat_c_and_d():
		return
	if not await _stomp(archer("ArcherE"), "Archer E"):
		return
	await wait(2)
	place(Vector2(CIRCLE.x, GROUND_Y - 10.0), "10 px above the middle of the circle, every guard defeated")
	var complete_on := -1
	for i in 30:
		await wait(1)
		if main.state == Main.State.COMPLETE:
			complete_on = i
			break
	check("GC2", part1 and c.unlocked and complete_on >= 0 and complete_on <= 4,
			"with two guards down the circle says 1 archer left and stays shut; the last one down lights it, and then it ends the level",
			"%s; on a fresh Main with all three down: unlocked %s, COMPLETE on frame %d after the placement" % [part1_note, c.unlocked, complete_on],
			"R11.2: unlocked exactly when every guard is dead; reached on the first tick Rudy is in it")

	# --- OB1: the start line, timed from the new Main's ready ---
	if main != null and is_instance_valid(main):
		main.queue_free()
		await wait(1)
	Main.level_path = LEVEL_4
	Main.title_shown = true
	main = (load(MAIN_SCENE) as PackedScene).instantiate()
	var born := {"frame": -1}
	main.ready.connect(func() -> void: born["frame"] = Engine.get_physics_frames())
	get_tree().root.add_child.call_deferred(main)
	print("FIXTURE: a fresh Main on Level 4, in play at its start (Main.level_path %s); the goal line's age is counted in physics ticks from Main's ready" % Main.level_path)
	await get_tree().process_frame
	get_tree().current_scene = main
	var band := banner()
	var first_age := -1
	var first_text := ""
	var full_notes: PackedStringArray = []
	var fade_notes: PackedStringArray = []
	var hidden_age := -1
	var prev_alpha := 1.0
	for i in 320:
		var age := Engine.get_physics_frames() - int(born["frame"])
		if band.visible:
			if first_age < 0:
				first_age = age
				first_text = banner_text()
			if age <= 240 and not is_equal_approx(band.modulate.a, 1.0):
				full_notes.append("age %d: alpha %.3f" % [age, band.modulate.a])
			if age > 240 and not band.modulate.a < prev_alpha:
				fade_notes.append("age %d: alpha %.3f did not fall from %.3f" % [age, band.modulate.a, prev_alpha])
			prev_alpha = band.modulate.a
		elif first_age >= 0 and hidden_age < 0:
			hidden_age = age
		await wait(1)
	check("OB1", born["frame"] >= 0 and first_age >= 0 and first_age <= 1 and first_text == START_LINE
			and full_notes.is_empty() and fade_notes.is_empty() and hidden_age == 270,
			"Level 4 says its goal from its first tick: fully shown through tick 240, fading after, hidden exactly 270 ticks after it appeared",
			"first seen at age %d reading \"%s\"; %s; %s; hidden at age %d" % [first_age, first_text,
				"alpha 1 through 240" if full_notes.is_empty() else "; ".join(full_notes.slice(0, 4)),
				"alpha falling after 240" if fade_notes.is_empty() else "; ".join(fade_notes.slice(0, 4)), hidden_age],
			"R17.3: START_TICKS 240 then a 30-tick fade, from the level's first physics tick")

	# --- OB2: boarding the pirates' ship with every guard alive ---
	var b2 := await _board("every guard alive")
	check("OB2", b2["on"] >= 0 and b2["on"] <= 2 and b2["text"] == "3 archers left on this ship" and b2["hidden"] == 210,
			"boarding the pirates' ship with every guard alive: \"3 archers left on this ship\" within 2 ticks, hidden exactly 210 ticks after it appeared",
			"shown on frame %d after the placement, reading \"%s\"; hidden %d frames after it appeared" % [b2["on"], b2["text"], b2["hidden"]],
			"R17.3: on the tick his x goes from below 7100 to 7100 or more; BOARD_TICKS 180 then a 30-tick fade")

	# --- OB3: the count, then every guard down ---
	var c3 := archer("ArcherC")
	if not await _stomp(c3, "Archer C"):
		return
	var b3 := await _board("Archer C defeated")
	var part1_ok: bool = b3["on"] >= 0 and b3["on"] <= 2 and b3["text"] == "2 archers left on this ship"
	await _fresh("Rudy at its start, for OB3 with every guard down")
	if aborted:
		return
	if not await _defeat_c_and_d():
		return
	if not await _stomp(archer("ArcherE"), "Archer E"):
		return
	band = banner()
	if not await until(func() -> bool: return not band.visible, 300):
		abort("the goal line did not hide before OB3's last boarding (text \"%s\")" % banner_text())
		return
	place(Vector2(6100, GROUND_Y), "on deck A, every guard defeated")
	await wait(3)
	place(BOARD_AT, "on deck B, right of the cargo, every guard defeated")
	var shown_after := false
	for i in 60:
		await wait(1)
		shown_after = shown_after or band.visible
	check("OB3", part1_ok and not shown_after,
			"the count: with Archer C down a boarding reads \"2 archers left on this ship\"; with all three down a boarding shows nothing for 60 ticks",
			"with C down: shown on frame %d, \"%s\"; with all three down: shown in 60 frames %s" % [b3["on"], b3["text"], shown_after],
			"R17.3: counted from the circle's guards; only while any of them lives")
	finish()


## A fixture onto the sword, then D for one frame so he faces right.
func _take_sword_facing_right() -> bool:
	place(Vector2(SWORD_X, GROUND_Y), "on the sword pickup")
	if not await until(func() -> bool: return rudy().gear == Rudy.Gear.SWORD, 30):
		abort("Rudy did not take the sword")
		return false
	print("INPUT: D for one frame, so he faces right")
	await press_once(KEY_D)
	await wait(10)
	return true


## Archer C by a stomp (no other archer is awake there), then Archer D by a cut
## from yard B1, 70 px left of it. (AR16 checks that D can be stomped.)
func _defeat_c_and_d() -> bool:
	if not await _stomp(archer("ArcherC"), "Archer C"):
		return false
	if not await _take_sword_facing_right():
		return false
	var d := archer("ArcherD")
	place(Vector2(ARCHER_D.x - 70.0, ARCHER_D.y - 10.0), "10 px above yard B1, 70 px left of Archer D, facing right, with the sword")
	if not await _landed():
		abort("Rudy did not land on yard B1")
		return false
	print("INPUT: J")
	await press_once(KEY_J)
	if not await until(func() -> bool: return d.dead, 20):
		abort("one cut did not defeat Archer D")
		return false
	return true


## A fixture 150 px above an archer's top, 10 px right of its centre, then the
## fall onto it with no input.
func _stomp(g: Archer, what: String) -> bool:
	place(Vector2(g.global_position.x + 10.0, g.global_position.y - ARCHER_TOP - 150.0),
			"150 px above %s's top, 10 px right of its centre, falling with no input" % what)
	if not await until(func() -> bool: return g.dead, 60):
		abort("Rudy's fall did not defeat %s" % what)
		return false
	return true


## After a placement in the air: whether he lands within 30 frames. It waits a
## frame first, since is_on_floor() still tells of the frame before the
## placement.
func _landed() -> bool:
	await wait(1)
	return await until(func() -> bool: return rudy().is_on_floor(), 30)


## A fresh Main on Level 4, in play at its start.
func _fresh(why: String) -> void:
	await fresh_main(LEVEL_4, false)
	print("FIXTURE: a fresh Main on Level 4, in play at its start (Main.level_path %s): %s" % [Main.level_path, why])
	if level_file() != LEVEL_4:
		abort("Main did not run Level 4 (%s)" % level_file())


## A fixture over the water between the ships, then the fall, until he is back
## in play.
func _fall_once() -> bool:
	place(WATER_FALL, "over the water between the ships, clear of both ropes, with no input")
	if not await until(func() -> bool: return main.state == Main.State.DYING, 120):
		abort("Rudy did not fall out of the level")
		return false
	if not await until(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 300):
		abort("Rudy did not get back up after the fall (state %s, %s)" % [state_name(), mode_name()])
		return false
	return true


## How far an arrow's 24 x 12 box, turned by `rot`, reaches below its centre.
func _lowest(rot: float) -> float:
	return ARROW_HALF.x * absf(sin(rot)) + ARROW_HALF.y * absf(cos(rot))


## A fixture on deck A, then one onto deck B right of the cargo: a boarding.
## Returns the frame after the second placement on which the goal line showed
## (-1 if it did not within 260), its text then, and how many frames after it
## appeared it was hidden (-1 if not within those 260).
func _board(why: String) -> Dictionary:
	var band := banner()
	var out := {"on": -1, "text": "", "hidden": -1}
	if band.visible:
		print("NOTE: the goal line was already showing before this boarding (\"%s\")" % banner_text())
	place(Vector2(6100, GROUND_Y), "on deck A, %s" % why)
	await wait(3)
	place(BOARD_AT, "on deck B, right of the cargo, %s" % why)
	for i in range(1, 261):
		await wait(1)
		if out["on"] < 0 and band.visible:
			out["on"] = i
			out["text"] = banner_text()
		elif out["on"] >= 0 and not band.visible:
			out["hidden"] = i - int(out["on"])
			break
	return out


## The goal line's strip and its text (Revision 17).
func banner() -> Control:
	return main.get_child(0).get_node("Objective/Band") as Control


func banner_text() -> String:
	return (banner().get_node("Text") as Label).text


func archer(node_name: String) -> Archer:
	return main.get_child(0).get_node("Enemies/" + node_name) as Archer


func arrow_of(a: Archer) -> Node2D:
	return a.get_node("Arrow") as Node2D


## The level's circle, as Main takes it.
func circle() -> GatedPortal:
	return main.get_child(0).get_node("Portal") as GatedPortal


func texture_of(e: Node) -> String:
	var art := e.get_node("Art") as Sprite2D
	return art.texture.resource_path if art.texture else ""


func _state_names(states: Array) -> String:
	return str(states.map(func(s: int) -> String: return Archer.State.keys()[s]))
