extends "res://tests/scorpion_rule_test.gd"
## Level 2's things (CHANGE-BRIEF.md Revision 6, R6.2 and R6.4): the grey
## goblin, the beetle, the crumbling ledge and the health pack, each in the
## real Level 2 run by the real Main.
##   HOME=../scratch-home ./scripts/run-test.sh test_level_2.tscn 60
##
## GG1 Rudy falling onto a grey goblin defeats it: one more stomp sound,
##     hearts still 3, and he rises within 2 ticks.
## GG2 A grey goblin walking into Rudy from the side costs a heart, with one
##     more hurt sound; it is not defeated.
## GG3 With the sword, one cut defeats a grey goblin.
## GG4 A grey goblin shows its own frames: ENEMY-GOBLIN-GREY-WALK-A and -WALK-B
##     under res://content/level_2/art/ while it walks, -SQUASH once defeated.
## BT1 Rudy falling onto a beetle, with no gear, is hit: hearts 3 -> 2, HURT,
##     one more hurt sound, no stomp sound; the beetle is not defeated.
## BT2 With the sword, one cut defeats a beetle; it then shows
##     ENEMY-BEETLE-DEFEAT.
## BT3 BeetleD moves exactly 1 px a tick (60 px/s), turns at 7160 and 7488 and
##     never passes them, so its 96 px box stays on NarrowA (7100-7548). The
##     brief asks for 400 ticks; this test watches 700, one whole cycle, since
##     the turn at 7160 comes only at tick 656.
## CL1 A ledge nobody touches stays SOLID (LedgeA; 700 ticks, Rudy at the start;
##     the brief asks for 300).
## CL2 Rudy placed above LedgeA, with no input, lands on it; TOUCHED starts
##     within 1 tick of his landing, CRACKED exactly 36 ticks after TOUCHED,
##     FALLEN exactly 24 ticks after CRACKED.
## CL3 When it falls, Rudy standing on it falls too: off the floor within 2
##     ticks, and 10 px below its walk line within 10.
## CL4 SOLID exactly 180 ticks after FALLEN, and solid again: Rudy placed above
##     it lands on it, at its walk line.
## HP1 At 3 hearts, touching the pack changes nothing: no pickup or heal sound.
## HP2 At 2 hearts (after a fall), touching it gives one back: hearts 3, taken,
##     hidden, one heal sound and no pickup sound (Revision 22).
## HP3 After a death, it is back: not taken, visible.
## HP4 At 3 hearts, Rudy placed in the pack's circle, standing on LedgeD:
##     FullHint shows within 2 ticks, reading "Hearts full", and stays exactly
##     60 ticks although he is still in the circle for nearly all of them; Art's
##     x leaves 0, never passes 6 px either way, and is back at 0 18 ticks after
##     the line appeared; hearts 3, not taken, visible, no pickup or heal
##     sound.
## HP5 At 2 hearts (after a fall), the touch that takes the pack never shows the
##     line, from the placement to 10 ticks after it is taken; hearts 3, taken.
## HP6 At 3 hearts, after HP4's line is gone, Rudy placed away for 5 ticks and
##     then in the circle again: the line shows again within 2 ticks.
## HP4-HP6 are Revision 8's (R8.3).
## Revision 22 (Run 8, 2026-12-20; R22.4): the pack plays the heal sound
## (SFX-HEAL), not the pickup sound. HP2 is re-pinned from "one more pickup
## sound" to "one more heal sound and no more pickup sounds". HP1 and HP4
## (through _pack_kept()) still check no pickup sound at full hearts, and now
## also no heal sound, so they test the pack's own sound again.
##
## Rules it keeps (R6.4): it drives Rudy only with key events carrying both
## codes (the base's key()), and every placement of Rudy is a printed FIXTURE.
## It reads a grey goblin's or beetle's dead, facing, visible and position and
## its Art sprite's texture path; a ledge's state and ticks_in_state; the
## pack's taken and visible, and its FullHint label's visible and text and its
## Art sprite's position.x (Revision 8, R8.2); Rudy's hearts, gear, mode, position, velocity.y
## and is_on_floor(); Sfx counts; Main's state. It never calls _touch(),
## defeat(), heal(), reset() or any handler, never sets a ledge's state, and
## never reads a member whose name starts with _.
## Every frame of this test is one physics tick (--fixed-fps 60), and it reads
## once a frame, always at the same point, so the gaps it measures between two
## changes are exact. Expected values come from Revisions 6 and 8, never from
## the scripts' constants.
## Written by Claude Code (Claude Opus 5.5) in the Level 2 session, 2026-12-15;
## HP4-HP6 added on 2026-12-17.

const ART := "res://content/level_2/art/" ## R6.2, Art
const GREY_WALK := ["ENEMY-GOBLIN-GREY-WALK-A.png", "ENEMY-GOBLIN-GREY-WALK-B.png"]
const GREY_SQUASH := "ENEMY-GOBLIN-GREY-SQUASH.png"
const BEETLE_DEFEAT := "ENEMY-BEETLE-DEFEAT.png"
const GREY_BOX_HEIGHT := 118.0 ## the goblin's box (goblin.tscn), which a grey goblin keeps
const BEETLE_BOX := Vector2(96, 56) ## R6.2
const BEETLE_STEP := 60.0 / 60.0 ## R6.2: 60 px/s, in px a tick
const BEETLE_D_TURNS := Vector2(7160, 7488) ## R6.2: its start, and start + 328
const NARROW_A := Vector2(7100, 7548) ## R6.2
const LEDGE_A_X := 4880.0 ## R6.2: its left end; it is 192 px wide
const LEDGE_WIDTH := 192.0
const LEDGE_A_Y := 840.0 ## its walk line
const CRACK_AFTER := 36 ## R6.2: 0.6 s after the touch
const FALL_AFTER := 24 ## R6.2: 1.0 s after the touch
const BACK_AFTER := 180 ## R6.2: 3 s after the fall
const SWORD_X := 3500.0 ## R6.2: SwordPickup
const PIT_X := 4800.0 ## R6.2: between the west ground's end (4700) and LedgeA (4880)
const PACK_AT := Vector2(7396, 620) ## R6.2: on LedgeD
const PACK_TOUCH := Vector2(7396, 600) ## where Rudy's soles are put so his body is in the pack's circle
const EPS := 0.01 ## px
const HINT_TEXT := "Hearts full" ## R8.1
const HINT_TICKS := 60 ## R8.1: hidden exactly 60 ticks after it appeared
const SHAKE_TICKS := 18 ## R8.1: Art back at x 0 on the 18th tick
const SHAKE_PX := 6.0 ## R8.1: never further from its place, either way
const NEARLY_ALL := 50 ## of HINT_TICKS: "still in the circle for nearly all of them" (R8.3)
const UNDER_PACK := 25.0 ## px: Rudy within this of PACK_TOUCH is standing under the flask, in its circle
const AWAY := Vector2(6600, 840) ## on Ground/Middle (R6.2), far from the pack, the waystone and every enemy


func _ready() -> void:
	# --- BT3, CL1 and GG4's walk frames: Rudy idle at the start ---
	await start_main(LEVEL_2, false)
	print("FIXTURE: Main on Level 2, in play at its start (Main.level_path %s, title_shown true)" % Main.level_path)
	if level_file() != LEVEL_2:
		abort("Main did not run Level 2 (%s)" % level_file())
		return
	var d := enemy("BeetleD")
	var ledge_a := ledge("LedgeA")
	var grey_b := enemy("GreyGoblinB")
	var last_x := d.global_position.x
	var lo := last_x
	var hi := last_x
	var bad_steps: PackedStringArray = []
	var back_at_start := false
	var ledge_states := {}
	var walk_frames := {}
	for i in 700:
		await wait(1)
		var x := d.global_position.x
		if absf(absf(x - last_x) - BEETLE_STEP) > 0.001 and bad_steps.size() < 5:
			bad_steps.append("frame %d: %.3f -> %.3f" % [i + 1, last_x, x])
		if hi >= BEETLE_D_TURNS.y - EPS and x <= BEETLE_D_TURNS.x + EPS:
			back_at_start = true
		lo = minf(lo, x)
		hi = maxf(hi, x)
		last_x = x
		ledge_states[ledge_a.state] = true
		if i < 60:
			walk_frames[texture_of(grey_b)] = true
	check("BT3", bad_steps.is_empty() and lo >= BEETLE_D_TURNS.x - EPS and hi <= BEETLE_D_TURNS.y + EPS
			and hi >= BEETLE_D_TURNS.y - EPS and back_at_start
			and lo - BEETLE_BOX.x / 2.0 >= NARROW_A.x and hi + BEETLE_BOX.x / 2.0 <= NARROW_A.y,
			"BeetleD crawls 1 px a tick, turns at 7160 and 7488 and never passes them, so it stays on NarrowA",
			"700 frames: x from %.3f to %.3f, back at 7160 after 7488 %s, steps not 1 px %s" % [lo, hi, back_at_start, str(bad_steps)],
			"R6.2: 60 px/s between its start and start + 328")
	check("CL1", ledge_states.keys() == [CrumblingLedge.State.SOLID],
			"a ledge nobody touches stays SOLID",
			"LedgeA's states over 700 frames: %s" % str(ledge_states.keys().map(func(s: int) -> String: return CrumblingLedge.State.keys()[s])),
			"R6.2: a cycle starts only when Rudy stands on it")
	var expected_walk := GREY_WALK.map(func(f: String) -> String: return ART + f)
	var seen_walk := walk_frames.keys()
	seen_walk.sort()

	# --- GG1, GG4: a stomp on GreyGoblinA ---
	var grey_a := enemy("GreyGoblinA")
	var stomps := sfx(&"stomp")
	var ax := grey_a.global_position.x
	place(Vector2(ax + 30.0 * grey_a.facing, GROUND_Y - GREY_BOX_HEIGHT - 150.0),
			"150 px above GreyGoblinA's head, 30 px ahead of it, falling with no input")
	if not await until(func() -> bool: return grey_a.dead or rudy().hearts < 3, 90):
		abort("Rudy neither stomped GreyGoblinA nor was hit (Rudy at %s)" % rudy().global_position)
		return
	var squash := texture_of(grey_a)
	await wait(2)
	check("GG1", grey_a.dead and sfx(&"stomp") == stomps + 1 and rudy().hearts == 3 and rudy().velocity.y < 0.0,
			"Rudy falling onto a grey goblin defeats it with one stomp sound, keeps 3 hearts and rises",
			"dead %s, stomp sounds +%d, hearts %d, velocity.y %.1f two ticks later" % [grey_a.dead, sfx(&"stomp") - stomps,
				rudy().hearts, rudy().velocity.y],
			"R6.2: a grey goblin is Level 1's goblin")
	check("GG4", seen_walk == expected_walk and squash == ART + GREY_SQUASH,
			"a grey goblin shows its own frames: GREY-WALK-A and -WALK-B while it walks, GREY-SQUASH once defeated",
			"walking %s; defeated %s" % [str(seen_walk), squash],
			"R6.2: a grey goblin's script replaces _show_frame() alone")

	# --- GG2: GreyGoblinB walks into Rudy ---
	await fresh_main(LEVEL_2, false)
	print("FIXTURE: a fresh Main on Level 2, in play at its start")
	grey_b = enemy("GreyGoblinB")
	var hurts := sfx(&"hurt")
	stomps = sfx(&"stomp")
	place(Vector2(grey_b.global_position.x + 100.0, GROUND_Y), "on the ground 100 px ahead of GreyGoblinB, which walks right, with no input")
	await until(func() -> bool: return rudy().hearts < 3, 90)
	check("GG2", rudy().hearts == 2 and sfx(&"hurt") == hurts + 1 and not grey_b.dead and sfx(&"stomp") == stomps,
			"a grey goblin walking into Rudy from the side costs a heart, and is not defeated",
			"hearts %d, hurt sounds +%d, dead %s, stomp sounds +%d" % [rudy().hearts, sfx(&"hurt") - hurts, grey_b.dead, sfx(&"stomp") - stomps],
			"R6.2: any touch but a stomp is a hit")

	# --- BT1: a fall onto BeetleA ---
	await fresh_main(LEVEL_2, false)
	print("FIXTURE: a fresh Main on Level 2, in play at its start")
	var a := enemy("BeetleA")
	hurts = sfx(&"hurt")
	stomps = sfx(&"stomp")
	place(Vector2(a.global_position.x + 15.0 * a.facing, GROUND_Y - BEETLE_BOX.y - 150.0),
			"150 px above BeetleA's back, 15 px ahead of it, with no gear, falling with no input")
	await until(func() -> bool: return rudy().hearts < 3 or a.dead, 90)
	check("BT1", rudy().hearts == 2 and mode_name() == "HURT" and sfx(&"hurt") == hurts + 1 and sfx(&"stomp") == stomps and not a.dead,
			"Rudy falling onto a beetle is hit: a heart, HURT, one hurt sound, no stomp sound; the beetle is not defeated",
			"hearts %d, %s, hurt sounds +%d, stomp sounds +%d, dead %s" % [rudy().hearts, mode_name(), sfx(&"hurt") - hurts,
				sfx(&"stomp") - stomps, a.dead],
			"R6.2, M-03: the beetle cannot be stomped")

	# --- GG3, BT2: one cut each ---
	await fresh_main(LEVEL_2, false)
	print("FIXTURE: a fresh Main on Level 2, in play at its start")
	place(Vector2(SWORD_X - 100.0, GROUND_Y), "100 px left of the sword pickup")
	if not await hold_until(KEY_D, func() -> bool: return rudy().gear == Rudy.Gear.SWORD, 60):
		abort("Rudy did not pick up the sword")
		return
	await until(func() -> bool: return absf(rudy().velocity.x) < 1.0, 30)
	grey_b = enemy("GreyGoblinB")
	if not await _cut(grey_b, 70.0):
		return
	check("GG3", grey_b.dead and rudy().hearts == 3 and rudy().gear == Rudy.Gear.SWORD,
			"with the sword, one cut defeats a grey goblin",
			"dead %s, hearts %d, gear %s" % [grey_b.dead, rudy().hearts, Rudy.Gear.keys()[rudy().gear]],
			"R6.2: Rudy's swing defeats every Goblin")
	var b := enemy("BeetleB")
	if not await _cut(b, 90.0):
		return
	check("BT2", b.dead and texture_of(b) == ART + BEETLE_DEFEAT and rudy().hearts == 3,
			"with the sword, one cut defeats a beetle, which then shows ENEMY-BEETLE-DEFEAT",
			"dead %s, texture %s, hearts %d" % [b.dead, texture_of(b), rudy().hearts],
			"R6.2, S-04: one cut")

	# --- CL2, CL3, CL4: LedgeA's cycle under Rudy ---
	await fresh_main(LEVEL_2, false)
	print("FIXTURE: a fresh Main on Level 2, in play at its start")
	ledge_a = ledge("LedgeA")
	place(Vector2(LEDGE_A_X + LEDGE_WIDTH / 2.0, LEDGE_A_Y - 40.0), "40 px above the middle of LedgeA, with no input")
	var frame := 0
	var landed := -1
	var marks := {}
	var off_floor := -1
	var below := -1
	var prev: int = ledge_a.state
	while frame < 400 and not marks.has(CrumblingLedge.State.SOLID):
		await wait(1)
		frame += 1
		var r := rudy()
		if landed < 0 and r.is_on_floor() and absf(r.global_position.y - LEDGE_A_Y) < 1.0:
			landed = frame
		var s: int = ledge_a.state
		if s != prev:
			marks[s] = frame
			prev = s
		if marks.has(CrumblingLedge.State.FALLEN):
			if off_floor < 0 and not r.is_on_floor():
				off_floor = frame
			if below < 0 and r.global_position.y >= LEDGE_A_Y + 10.0:
				below = frame
	var t: int = marks.get(CrumblingLedge.State.TOUCHED, -1)
	var c: int = marks.get(CrumblingLedge.State.CRACKED, -1)
	var f: int = marks.get(CrumblingLedge.State.FALLEN, -1)
	var back: int = marks.get(CrumblingLedge.State.SOLID, -1)
	print("LEDGE: landed frame %d; TOUCHED %d, CRACKED %d, FALLEN %d, SOLID %d; Rudy off the floor %d, 10 px below %d" % [
			landed, t, c, f, back, off_floor, below])
	check("CL2", landed > 0 and t > 0 and absi(t - landed) <= 1 and c - t == CRACK_AFTER and f - c == FALL_AFTER,
			"Rudy lands on LedgeA; TOUCHED within 1 tick of it, CRACKED 36 ticks later, FALLEN 24 after that",
			"landed %d, TOUCHED %d, CRACKED %d (+%d), FALLEN %d (+%d)" % [landed, t, c, c - t, f, f - c],
			"R6.2: 0.6 s, then 1.0 s after the touch")
	check("CL3", f > 0 and off_floor > 0 and off_floor - f <= 2 and below > 0 and below - f <= 10,
			"when it falls, Rudy standing on it falls too",
			"FALLEN %d; off the floor %d, 10 px below its walk line %d" % [f, off_floor, below],
			"R6.2: FALLEN holds nothing")
	if back < 0:
		check("CL4", false, "LedgeA is SOLID again 180 ticks after it fell", "not SOLID within 400 frames (FALLEN %d)" % f, "R6.2: 3 s")
	else:
		if not await until(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 300):
			abort("Rudy did not get back up after the fall (state %s, %s)" % [state_name(), mode_name()])
			return
		place(Vector2(LEDGE_A_X + LEDGE_WIDTH / 2.0, LEDGE_A_Y - 40.0), "40 px above the middle of LedgeA again, with no input")
		await wait(1) # is_on_floor() reports his last move, which was on the ground at the start
		var held := await until(func() -> bool: return rudy().is_on_floor() and absf(rudy().global_position.y - LEDGE_A_Y) < 1.0, 60)
		await wait(2)
		var y := rudy().global_position.y
		check("CL4", back - f == BACK_AFTER and held and rudy().is_on_floor() and absf(y - LEDGE_A_Y) < 1.0,
				"LedgeA is SOLID again 180 ticks after it fell, and holds Rudy at its walk line",
				"SOLID %d (+%d after FALLEN); then Rudy on the floor %s at y %.1f" % [back, back - f, rudy().is_on_floor(), y],
				"R6.2: 3 s after the fall")

	# --- HP1: at 3 hearts ---
	await fresh_main(LEVEL_2, false)
	print("FIXTURE: a fresh Main on Level 2, in play at its start")
	var pack := health_pack()
	var pickups := sfx(&"pickup")
	var heals := sfx(&"heal")
	place(PACK_TOUCH, "in the health pack's circle, above LedgeD, with 3 hearts")
	await wait(10)
	check("HP1", rudy().hearts == 3 and not pack.taken and pack.visible and sfx(&"pickup") == pickups and sfx(&"heal") == heals,
			"at 3 hearts, touching the health pack changes nothing",
			"hearts %d, taken %s, visible %s, pickup sounds +%d, heal sounds +%d" % [rudy().hearts, pack.taken, pack.visible, sfx(&"pickup") - pickups, sfx(&"heal") - heals],
			"R6.2, S-02: nothing at full health")

	# --- HP2, HP3: after a fall, then after a death ---
	await fresh_main(LEVEL_2, false)
	print("FIXTURE: a fresh Main on Level 2, in play at its start")
	pack = health_pack()
	if not await _fall_once():
		return
	pickups = sfx(&"pickup")
	heals = sfx(&"heal")
	var before := rudy().hearts
	place(PACK_TOUCH, "in the health pack's circle, above LedgeD, with %d hearts" % before)
	await until(func() -> bool: return pack.taken, 10)
	check("HP2", before == 2 and rudy().hearts == 3 and pack.taken and not pack.visible
				and sfx(&"heal") == heals + 1 and sfx(&"pickup") == pickups,
			"at 2 hearts, touching the health pack gives one back, and it is taken, with one heal sound",
			"hearts %d -> %d, taken %s, visible %s, heal sounds +%d, pickup sounds +%d" % [before, rudy().hearts, pack.taken, pack.visible, sfx(&"heal") - heals, sfx(&"pickup") - pickups],
			"R6.2, S-02: one heart; R22.4: the heal sound, not the pickup sound")
	if not await _fall_once():
		return
	check("HP3", not pack.taken and pack.visible,
			"after a death, the health pack is back",
			"taken %s, visible %s, at %s" % [pack.taken, pack.visible, pack.global_position],
			"R6.2, M-10: Main resets Enemies' children after a death")

	# --- HP4, HP6: a touch at full hearts (Revision 8) ---
	await fresh_main(LEVEL_2, false)
	print("FIXTURE: a fresh Main on Level 2, in play at its start")
	pack = health_pack()
	var hint := pack.get_node("FullHint") as Label
	var art := pack.get_node("Art") as Sprite2D
	pickups = sfx(&"pickup")
	heals = sfx(&"heal")
	place(PACK_TOUCH, "in the health pack's circle, above LedgeD, with 3 hearts")
	var shown_at := await _hint_within(hint, 2)
	var xs: Array[float] = [art.position.x]
	var shown_ticks := 1 if shown_at > 0 else 0
	var under := 1 if _under_pack() else 0
	var kept := true # hearts 3, not taken, visible, no pickup or heal sound, on every tick
	var text := hint.text
	if shown_at > 0:
		while shown_ticks <= HINT_TICKS * 3:
			await wait(1)
			if xs.size() <= SHAKE_TICKS:
				xs.append(art.position.x)
			kept = kept and _pack_kept(pack, pickups, heals)
			if not hint.visible:
				break
			shown_ticks += 1
			if _under_pack():
				under += 1
		while xs.size() <= SHAKE_TICKS:
			await wait(1)
			xs.append(art.position.x)
	var widest := 0.0
	for x in xs:
		widest = maxf(widest, absf(x))
	var moved := widest > 0.5
	var settled := xs.size() > SHAKE_TICKS and absf(xs[SHAKE_TICKS]) < EPS
	kept = kept and _pack_kept(pack, pickups, heals)
	check("HP4", shown_at > 0 and text == HINT_TEXT and shown_ticks == HINT_TICKS and under >= NEARLY_ALL
			and moved and widest <= SHAKE_PX + EPS and settled and kept,
			"at 3 hearts, a touch shakes the flask and shows \"Hearts full\" for exactly 60 ticks, once, and nothing is taken",
			"shown after %d tick(s), text \"%s\", visible %d ticks, under the flask for %d of them; Art x widest %.2f px, at tick %d %.2f; hearts %d, taken %s, visible %s, pickup sounds +%d, heal sounds +%d"
				% [shown_at, text, shown_ticks, under, widest, SHAKE_TICKS, xs[SHAKE_TICKS] if xs.size() > SHAKE_TICKS else NAN,
				rudy().hearts, pack.taken, pack.visible, sfx(&"pickup") - pickups, sfx(&"heal") - heals],
			"R8.1: once per touch, 60 ticks, a shake of at most 6 px for 18 ticks; S-02: nothing at full health")
	place(AWAY, "away from the health pack, with %d hearts" % rudy().hearts)
	await wait(5)
	var hearts_back := rudy().hearts
	var gone := not hint.visible
	place(PACK_TOUCH, "in the health pack's circle again, with %d hearts" % hearts_back)
	var again_at := await _hint_within(hint, 2)
	check("HP6", hearts_back == 3 and gone and again_at > 0,
			"leaving and coming back at full hearts shows the line again",
			"hearts %d; line hidden before %s; shown again after %d tick(s)" % [hearts_back, gone, again_at],
			"R8.1: a new touch runs again from the start")

	# --- HP5: the touch that takes the pack shows no line (Revision 8) ---
	await fresh_main(LEVEL_2, false)
	print("FIXTURE: a fresh Main on Level 2, in play at its start")
	pack = health_pack()
	hint = pack.get_node("FullHint") as Label
	if not await _fall_once():
		return
	before = rudy().hearts
	place(PACK_TOUCH, "in the health pack's circle, above LedgeD, with %d hearts" % before)
	var seen := 0
	var after_taken := -1
	for tick in 40:
		await wait(1)
		if hint.visible:
			seen += 1
		if pack.taken:
			after_taken += 1
			if after_taken >= 10:
				break
	check("HP5", before == 2 and seen == 0 and pack.taken and rudy().hearts == 3,
			"at 2 hearts, the touch that takes the health pack never shows the line",
			"hearts %d -> %d, taken %s, line visible on %d tick(s)" % [before, rudy().hearts, pack.taken, seen],
			"R8.1: no shake and no line with fewer than 3 hearts")
	finish()


## The first tick, within `limit`, on which `hint` is visible; 0 if none.
func _hint_within(hint: Label, limit: int) -> int:
	for t in limit:
		await wait(1)
		if hint.visible:
			return t + 1
	return 0


func _under_pack() -> bool:
	return rudy().global_position.distance_to(PACK_TOUCH) <= UNDER_PACK


func _pack_kept(pack: HealthPack, pickups: int, heals: int) -> bool:
	return rudy().hearts == 3 and not pack.taken and pack.visible and sfx(&"pickup") == pickups and sfx(&"heal") == heals


# --- Level 2's nodes ---

func enemy(node_name: String) -> Goblin:
	return main.get_child(0).get_node("Enemies/" + node_name) as Goblin


func ledge(node_name: String) -> CrumblingLedge:
	return main.get_child(0).get_node("Hazards/" + node_name) as CrumblingLedge


## Found by name anywhere in the level, not only under Enemies, so a pack moved
## out of Enemies fails HP3 instead of breaking the test (mutation m5).
func health_pack() -> HealthPack:
	return main.get_child(0).find_child("HealthPack", true, false) as HealthPack


func texture_of(e: Node) -> String:
	var art := e.get_node("Art") as Sprite2D
	return art.texture.resource_path if art.texture else ""


## A fixture beside a goblin or beetle, `gap` px left of it, with Rudy facing
## right, then one fresh press of J. Returns whether it was defeated within 20
## ticks.
func _cut(target: Goblin, gap: float) -> bool:
	place(Vector2(target.global_position.x - gap, GROUND_Y), "%.0f px left of %s, facing right, with the sword" % [gap, target.name])
	print("INPUT: J")
	await press_once(KEY_J)
	if not await until(func() -> bool: return target.dead or rudy().hearts < 3 or rudy().gear != Rudy.Gear.SWORD, 20):
		check(str(target.name), false, "one cut defeats %s" % target.name,
				"not defeated within 20 frames (dead %s, hearts %d, gear %s)" % [target.dead, rudy().hearts, Rudy.Gear.keys()[rudy().gear]], "R6.2")
		finish()
		return false
	return true


## A fixture over the pit, then the fall, until he is back in play.
func _fall_once() -> bool:
	place(Vector2(PIT_X, GROUND_Y - 140.0), "over the pit between the west ground and LedgeA, with no input")
	if not await until(func() -> bool: return main.state == Main.State.DYING, 120):
		abort("Rudy did not fall out of the level")
		return false
	if not await until(func() -> bool: return main.state == Main.State.PLAYING and rudy().mode == Rudy.Mode.PLAY, 300):
		abort("Rudy did not get back up after the fall (state %s, %s)" % [state_name(), mode_name()])
		return false
	return true
