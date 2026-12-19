extends "res://tests/scorpion_rule_test.gd"
## Rudy's block (CHANGE-BRIEF.md Revision 15; GDD M-05 and F-04): its state and
## its edges, on Level 1 run by the real Main, which has no shots. The shots it
## stops are checked where they fly: MU11 and MU12 in test_giant_wood, AR14 and
## AR15 in test_level_4.
##   HOME=../scratch-home ./scripts/run-test.sh test_rudy_block.tscn 60
##
## BL1 No gear, no block: K held for 30 ticks standing, then with D for 40:
##     never blocking, never the block pose, and he runs at the full 560 px/s.
## BL2 The pickup with K held: walking into the sword pickup with K and D held,
##     the shield is up on the tick the sword is his, and from then on he walks
##     at 280 px/s.
## BL3 K and C raise it: standing with the sword, the shield is up (is_blocking,
##     pose CHAR-SWORD-BLOCK, clip block) on the tick K is read, on every tick
##     while it is held, with vx 0 and his x unchanged, and down (pose
##     CHAR-SWORD-IDLE) on the tick its release is read. C does the same.
## BL4 Half speed: K held, then D: vx rises by 93.3 px/s a tick to exactly 280
##     and stays there, the block pose on every tick; K let go with D held: 560
##     within 3 ticks; K again: 280 within 3 ticks.
## BL5 A turn while blocking: one tick of A turns him (facing -1) with the
##     shield up and no step; A held, he walks left at 280 px/s with it up.
## BL6 No swing while blocking: J pressed with the shield up starts no swing and
##     plays no slash sound for 20 ticks; K's release and J read on the same
##     tick start a swing on that tick (slash +1, shield down).
## BL7 K and J read on the same tick from standing: the shield wins: up, no
##     swing, no slash sound.
## BL8 No block during a swing: K held from swing tick 1: the shield is down on
##     swing ticks 1 to 17 and up from tick 18, the first tick a new swing could
##     start (the pin's T5).
## BL9 A jump lowers it: Space with the shield up: on the takeoff tick it is
##     down, vy -1500 and the pose CHAR-SWORD-RISE; down on every tick in the
##     air with K held; up again on the tick after he lands.
## BL10 Not in the air (GDD Q-07, decided): K first pressed 5 ticks into a jump
##     raises nothing in the air; it is up on the tick after he lands.
## BL11 A touch is never blocked: blocking, facing goblin A as it walks into
##     him: HURT, gear NONE, hearts 3, one more hurt sound.
## BL12 The shield goes with the sword: K still held through the hurt and 60
##     ticks after it: never up again, and the plain pose.
##
## Rules it keeps (the rule tests' base, and the state test's): it drives Rudy
## only with key events carrying both codes (the base's key()), every
## placement of Rudy is a printed FIXTURE, and it reads his position,
## velocity, facing, mode, hearts, gear, pose, is_on_floor(), is_slashing(),
## is_blocking(), his AnimationPlayer's current_animation, and Sfx counts. It
## never sets his state. Expected values come from Revision 15 and the GDD,
## not from rudy.gd's constants. Tick 0 is the tick that reads a key sent
## before the frame's await.

const SWORD_X := 2500.0 ## Level 1's SwordPickup
const GOBLIN_A_TURN := 1900.0 ## goblin A walks from x 1500 to here and back (level_1.tscn; goblin.gd patrol_distance 400)
const RUN_SPEED := 560.0 ## GDD M-01
const BLOCK_SPEED := 280.0 ## Revision 15: half of it (GDD M-05)
const ACCEL_STEP := 5600.0 / 60.0 ## GDD M-01: full speed in 0.1 s
const JUMP_VY := -1500.0 ## GDD M-02
const FIRST_BLOCK_AFTER_SWING := 18 ## Revision 15: the first tick a new swing could start (the pin's T5 + 1)
const BLOCK_POSE := &"CHAR-SWORD-BLOCK"
const EPS := 0.001


func _ready() -> void:
	await start_main(LEVEL_1, false)
	await wait(10)

	# --- BL1: no gear, no block ---
	print("INPUT: K held 30 ticks standing, then D with it for 40")
	key(KEY_K, true)
	var up_ticks := 0
	for i in 30:
		await wait(1)
		if rudy().is_blocking() or rudy().pose == BLOCK_POSE:
			up_ticks += 1
	key(KEY_D, true)
	var vmax := 0.0
	for i in 40:
		await wait(1)
		vmax = maxf(vmax, absf(rudy().velocity.x))
		if rudy().is_blocking() or rudy().pose == BLOCK_POSE:
			up_ticks += 1
	key(KEY_D, false)
	key(KEY_K, false)
	check("BL1", up_ticks == 0 and absf(vmax - RUN_SPEED) < EPS and rudy().gear == Rudy.Gear.NONE,
			"with no gear, K raises nothing and he runs at full speed",
			"ticks blocking or in the block pose %d of 70; fastest %.2f px/s; gear %s" % [up_ticks, vmax, Rudy.Gear.keys()[rudy().gear]],
			"Revision 15: the block needs the sword and shield (GDD :198, M-05)")
	await until(func() -> bool: return rudy().velocity.x == 0.0 and rudy().is_on_floor(), 30)

	# --- BL2: the pickup with K held ---
	place(Vector2(SWORD_X - 100.0, GROUND_Y), "100 px left of the sword pickup, with no gear")
	await wait(5)
	print("INPUT: K and D held into the pickup")
	key(KEY_K, true)
	key(KEY_D, true)
	var got := -1
	var up := -1
	var t := 0
	var speeds: Array[float] = []
	while t < 60:
		await wait(1)
		if got < 0 and rudy().gear == Rudy.Gear.SWORD:
			got = t
		if up < 0 and rudy().is_blocking():
			up = t
		if up >= 0:
			speeds.append(rudy().velocity.x)
		t += 1
		if up >= 0 and speeds.size() >= 20:
			break
	key(KEY_D, false)
	var settled := speeds.size() >= 20 and speeds.slice(5).all(func(v: float) -> bool: return absf(v - BLOCK_SPEED) < EPS)
	check("BL2", got >= 0 and up == got and settled,
			"walking into the pickup with K held, the shield is up on the tick the sword is his, and he slows to half speed",
			"sword on tick %d, shield up on tick %d; vx then %s" % [got, up, _fmt(speeds.slice(0, 6))],
			"Revision 15: held, not pressed; it rises once he has the shield")
	key(KEY_K, false)
	await until(func() -> bool: return rudy().velocity.x == 0.0 and not rudy().is_blocking(), 30)
	await wait(5)

	# --- BL3: K and C raise it ---
	var x0 := rudy().global_position.x
	print("INPUT: K held 30 ticks, released; then C held 10, released")
	key(KEY_K, true)
	await wait(1)
	var k_first := _shield_up()
	var held_ok := true
	for i in 30:
		await wait(1)
		held_ok = held_ok and _shield_up() and rudy().velocity.x == 0.0 and absf(rudy().global_position.x - x0) < EPS
	key(KEY_K, false)
	await wait(1)
	var k_down := not rudy().is_blocking() and rudy().pose == &"CHAR-SWORD-IDLE"
	key(KEY_C, true)
	await wait(1)
	var c_first := _shield_up()
	for i in 10:
		await wait(1)
		held_ok = held_ok and _shield_up()
	key(KEY_C, false)
	await wait(1)
	var c_down := not rudy().is_blocking() and rudy().pose == &"CHAR-SWORD-IDLE"
	check("BL3", k_first and held_ok and k_down and c_first and c_down,
			"K or C held raises the shield on the tick it is read and holds it, still; its release lowers it on its tick",
			"K: up on tick 0 %s, down on its release's tick %s; C: up %s, down %s; up, still and in place while held %s" % [
				k_first, k_down, c_first, c_down, held_ok],
			"Revision 15: the block action on K and C; the block clip shows cell 11, CHAR-SWORD-BLOCK")

	# --- BL4: half speed ---
	print("INPUT: K held, then D held 40 ticks; K released for 10; K again for 10")
	key(KEY_K, true)
	await wait(1)
	key(KEY_D, true)
	var vx: Array[float] = []
	var pose_ok := true
	for i in 40:
		await wait(1)
		vx.append(rudy().velocity.x)
		pose_ok = pose_ok and _shield_up()
	var step_ok := absf(vx[0] - ACCEL_STEP) < EPS and absf(vx[1] - 2.0 * ACCEL_STEP) < EPS \
			and vx.slice(2).all(func(v: float) -> bool: return absf(v - BLOCK_SPEED) < EPS)
	key(KEY_K, false)
	var to_full := -1
	for i in 10:
		await wait(1)
		if to_full < 0 and absf(rudy().velocity.x - RUN_SPEED) < EPS:
			to_full = i + 1
	key(KEY_K, true)
	var to_half := -1
	for i in 10:
		await wait(1)
		if to_half < 0 and absf(rudy().velocity.x - BLOCK_SPEED) < EPS:
			to_half = i + 1
	key(KEY_D, false)
	check("BL4", step_ok and pose_ok and to_full == 3 and to_half == 3,
			"blocking he walks at exactly 280 px/s, reached and left at the run's 93.3 px/s a tick",
			"vx %s ... %s; block pose every tick %s; 560 again %d ticks after K's release, 280 %d ticks after K again" % [
				_fmt(vx.slice(0, 4)), _fmt(vx.slice(-2)), pose_ok, to_full, to_half],
			"Revision 15: half speed (GDD M-05), at the run's acceleration (M-01)")
	await until(func() -> bool: return rudy().velocity.x == 0.0, 30)
	await wait(5)

	# --- BL5: a turn while blocking ---
	x0 = rudy().global_position.x
	print("INPUT: K held; A for one frame; then A held 30 ticks")
	await press_once(KEY_A)
	var turned := rudy().facing == -1 and _shield_up()
	await wait(9)
	var no_step := absf(rudy().global_position.x - x0) < EPS and rudy().facing == -1 and _shield_up()
	key(KEY_A, true)
	var vmin := 0.0
	var up_left := true
	for i in 30:
		await wait(1)
		vmin = minf(vmin, rudy().velocity.x)
		up_left = up_left and _shield_up() and rudy().facing == -1
	key(KEY_A, false)
	check("BL5", turned and no_step and up_left and absf(vmin + BLOCK_SPEED) < EPS,
			"one tick of A turns him with the shield up and no step; A held, he walks left at 280 px/s with it up",
			"turned with the shield up %s; no step in 10 ticks %s; walking left: up every tick %s, fastest %.2f px/s" % [
				turned, no_step, up_left, vmin],
			"Revision 15: the shield faces the way he faces; a ground turn as M-01")
	await until(func() -> bool: return rudy().velocity.x == 0.0, 30)
	await press_once(KEY_D)
	await wait(10)

	# --- BL6: no swing while blocking ---
	var n0 := sfx(&"slash")
	print("INPUT: K held; J for one frame; 20 ticks later K up and J down on the same frame")
	await press_once(KEY_J)
	var swung := rudy().is_slashing()
	var still_up := _shield_up()
	for i in 20:
		await wait(1)
		swung = swung or rudy().is_slashing()
		still_up = still_up and _shield_up()
	var quiet := sfx(&"slash") == n0
	key(KEY_K, false)
	key(KEY_J, true)
	await wait(1)
	key(KEY_J, false)
	var swing_now := rudy().is_slashing() and not rudy().is_blocking() and sfx(&"slash") == n0 + 1
	check("BL6", not swung and still_up and quiet and swing_now,
			"J with the shield up starts no swing; K's release with J on one tick swings on that tick",
			"swing while up %s, up throughout %s, slash sounds while up +%d; release + J: slashing %s, up %s, slash sounds +%d" % [
				swung, still_up, 0 if quiet else 1, rudy().is_slashing(), rudy().is_blocking(), sfx(&"slash") - n0],
			"Revision 15: he cannot attack while blocking (GDD M-05)")
	await until(func() -> bool: return not rudy().is_slashing(), 30)
	await wait(5)

	# --- BL7: K and J on the same tick ---
	n0 = sfx(&"slash")
	print("INPUT: K and J down on the same frame")
	key(KEY_K, true)
	key(KEY_J, true)
	await wait(1)
	key(KEY_J, false)
	var first7 := _shield_up() and not rudy().is_slashing()
	swung = false
	for i in 20:
		await wait(1)
		swung = swung or rudy().is_slashing()
	check("BL7", first7 and not swung and sfx(&"slash") == n0,
			"K and J read on one tick: the shield wins and no swing starts",
			"up and not slashing on that tick %s; a swing in 20 ticks %s; slash sounds +%d" % [first7, swung, sfx(&"slash") - n0],
			"Revision 15: the block is decided before the slash in a tick")
	key(KEY_K, false)
	await wait(5)

	# --- BL8: no block during a swing ---
	print("INPUT: J for one frame; K held from swing tick 1")
	await press_once(KEY_J)
	key(KEY_K, true)
	var first_up := -1
	var slash_ticks := 1 # tick 0 is the press
	for k in range(1, 30):
		await wait(1)
		if rudy().is_slashing():
			slash_ticks = k + 1
		if first_up < 0 and rudy().is_blocking():
			first_up = k
	key(KEY_K, false)
	check("BL8", first_up == FIRST_BLOCK_AFTER_SWING,
			"K held from swing tick 1: no block until the swing is over, up on tick 18",
			"slashing on ticks 0-%d; first up on swing tick %d" % [slash_ticks - 1, first_up],
			"Revision 15: a block cannot start during a swing, and rises on the first tick a new swing could start")
	await wait(5)

	# --- BL9: a jump lowers it ---
	print("INPUT: K held; Space for one frame")
	key(KEY_K, true)
	await wait(2)
	await press_once(KEY_SPACE)
	var takeoff := not rudy().is_blocking() and absf(rudy().velocity.y - JUMP_VY) < EPS and rudy().pose == &"CHAR-SWORD-RISE"
	var r9 := await _air_then_land()
	key(KEY_K, false)
	check("BL9", takeoff and r9.air_up == 0 and r9.up == r9.land + 1,
			"a jump lowers the shield; it stays down in the air with K held and is up again on the tick after he lands",
			"takeoff: down, vy -1500, rise pose %s; ticks up in the air %d; landed on tick %d, up on tick %d" % [
				takeoff, r9.air_up, r9.land, r9.up],
			"Revision 15: no block in the air (Q-07); a jump is allowed and lowers it")
	await wait(5)

	# --- BL10: K first pressed in the air ---
	print("INPUT: Space for one frame; K held from 5 ticks into the jump")
	await press_once(KEY_SPACE)
	await wait(4)
	key(KEY_K, true)
	var r10 := await _air_then_land()
	key(KEY_K, false)
	check("BL10", r10.air_up == 0 and r10.up == r10.land + 1,
			"K pressed in the air raises nothing until he lands; it is up on the tick after",
			"ticks up in the air %d; landed on tick %d, up on tick %d" % [r10.air_up, r10.land, r10.up],
			"Revision 15: Q-07 answered: no block in the air")
	await wait(5)

	# --- BL11, BL12: a touch is never blocked; the shield goes with the sword ---
	print("INPUT: A for one frame, so he faces left")
	await press_once(KEY_A)
	await wait(10)
	place(Vector2(GOBLIN_A_TURN + 20.0, GROUND_Y), "20 px right of goblin A's turning point, facing left toward it, with the sword")
	await wait(2)
	var hurt0 := sfx(&"hurt")
	print("INPUT: K held until goblin A walks into him, and on")
	key(KEY_K, true)
	await wait(1)
	var seen := {"up_before": true, "ups": 0} # a lambda cannot assign an outer local
	# Goblin A walks 100 px/s between x 1500 and 1900, so it reaches him within
	# 480 ticks wherever it is; a touch the shield stopped would leave him in PLAY.
	var gob := main.get_node("Level1/Enemies/GoblinA") as Goblin
	var hurt := await until(func() -> bool:
			if rudy().mode == Rudy.Mode.PLAY:
				seen.up_before = seen.up_before and rudy().is_blocking()
			return rudy().mode == Rudy.Mode.HURT, 600)
	var up_before: bool = seen.up_before
	check("BL11", hurt and up_before and rudy().gear == Rudy.Gear.NONE and rudy().hearts == 3 and sfx(&"hurt") - hurt0 == 1,
			"blocking, facing goblin A as it walks into him: the touch is not blocked, and takes the sword",
			"hurt within 600 ticks %s (goblin A at x %.1f, Rudy at x %.1f); shield up until the touch %s; gear %s, hearts %d, hurt sounds +%d" % [
				hurt, gob.global_position.x, rudy().global_position.x, up_before, Rudy.Gear.keys()[rudy().gear], rudy().hearts, sfx(&"hurt") - hurt0],
			"Revision 15: touching an enemy is not blocked (GDD M-05); M-09")
	if not hurt:
		key(KEY_K, false)
		abort("BL12 needs the touch BL11 waited for")
		return
	await until(func() -> bool:
			if rudy().is_blocking():
				seen.ups += 1
			return rudy().mode == Rudy.Mode.PLAY, 60)
	var ups: int = seen.ups
	for i in 60:
		await wait(1)
		if rudy().is_blocking() or rudy().pose == BLOCK_POSE:
			ups += 1
	key(KEY_K, false)
	check("BL12", ups == 0 and rudy().pose == &"CHAR-IDLE",
			"with K still held through the hurt and after, the shield never rises again: it went with the sword",
			"ticks up %d; pose %s" % [ups, rudy().pose],
			"Revision 15: the block needs the gear; a hit knocks it off (M-09)")
	finish()


func _shield_up() -> bool:
	var player := rudy().get_node("Look/AnimationPlayer") as AnimationPlayer
	return rudy().is_blocking() and rudy().pose == BLOCK_POSE and StringName(player.current_animation) == &"block"


## Follows a jump already under way to its landing: the ticks the shield was
## up in the air, the landing tick (the first on the floor) and the first tick
## it is up after, counted from the first tick watched (1).
func _air_then_land() -> Dictionary:
	var air_up := 0
	var land := -1
	var up := -1
	for k in range(1, 90):
		await wait(1)
		var on_floor := rudy().is_on_floor()
		if land < 0:
			if on_floor:
				land = k
			elif rudy().is_blocking():
				air_up += 1
		elif up < 0 and rudy().is_blocking():
			up = k
			break
	return {"air_up": air_up, "land": land, "up": up}


func _fmt(values: Array) -> String:
	return "[" + ", ".join(values.map(func(v: float) -> String: return "%.2f" % v)) + "]"
