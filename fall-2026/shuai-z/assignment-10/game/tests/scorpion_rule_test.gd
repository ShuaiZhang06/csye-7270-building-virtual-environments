extends Node
## The shared base of the scorpion's rule tests, test_scorpion_rNN_*.tscn
## (CHANGE-BRIEF.md sections 4.2 and 4.4; the accepted plan,
## sessions/plan-2-review.md). A rule test extends this file and runs as a
## scene at --fixed-fps 60:
##   scripts/run-test.sh test_scorpion_r14_flow.tscn 60
##
## Rules every rule test keeps:
## - It runs the real Main: main.tscn is added under root and made the current
##   scene, so Enter on an end card takes the real reload_current_scene() path
##   (evidence/step-0-probe/README.md, fact 1).
## - Rudy moves only through InputEventKey events for the project's physical
##   keys, sent with Input.parse_input_event. A placement of Rudy is a fixture,
##   and place() prints "FIXTURE:".
## - It reads only Main's public state, the HUD's is_showing_* methods and the
##   end card's labels, Rudy's position, velocity, mode, hearts and gear,
##   Sfx's play counts, and (from step 4a) each scorpion's state, position and
##   facing, and (R1, R9 only) whether its Ripple, Body and Squash show; and
##   (from step 4b) its exported rng_seed, a scene setting, from which the test
##   works out the give-up tick itself. It never calls a decision function and
##   never sets a state.
## - One PASS/FAIL line per assertion, with what it measured; on a FAIL, a hint.
##   Then a RESULT line, and exit 1 on any failure.

const MAIN_SCENE := "res://app/main.tscn"
const DUNES := "res://content/dunes/dunes.tscn"
const LEVEL_1 := "res://content/level_1/level_1.tscn"
## Where dunes.tscn puts the scorpions (CHANGE-BRIEF.md section 1, the layout).
const SCORPION_STARTS := {"ScorpionA": 1300.0, "ScorpionB": 2900.0, "ScorpionC": 3200.0, "ScorpionD": 3850.0}
const GROUND_Y := 840.0 ## the stretch's ground line, where every scorpion's feet are
## Level 2, The Ashen Reach (CHANGE-BRIEF.md Revision 6, R6.3 X3), from R6.2's layout.
const LEVEL_2 := "res://content/level_2/level_2.tscn"
const LEVEL_2_START := Vector2(300, 840) ## its StartPoint
const NEAR_PORTAL_2 := Vector2(8700, 840) ## 300 px left of its teleport circle at x 9000
## Where level_2.tscn puts its grey goblins and beetles; each walks right from there.
const LEVEL_2_STARTS := {"GreyGoblinA": 1100.0, "GreyGoblinB": 1900.0, "BeetleA": 2800.0, "BeetleB": 3900.0,
		"BeetleC": 4250.0, "BeetleD": 7160.0, "BeetleE": 7808.0}
const LEVEL_2_PACK := Vector2(7396, 620) ## its health pack, on LedgeD
const LEVEL_2_FRESH := "every grey goblin and beetle alive at its start, the health pack in place"
## Level 3's Giant Wood half (CHANGE-BRIEF.md Revision 9, R9.3 X6), from R9.2's layout.
const GIANT_WOOD := "res://content/giant_wood/giant_wood.tscn"
## Revision 14, X12: 300 px left of Level 3's teleport circle, now at x 12460,
## on flat sand past the gap (SandE). Before, (8400, 840), when the circle was
## at 8700.
const NEAR_PORTAL_GW := Vector2(12160, 840)
## Level 3's desert half (CHANGE-BRIEF.md Revision 14, R14.4 X12), from R14.3's
## layout: the dunes' four scorpions in giant_wood.tscn, moved 7660 px right.
const LEVEL_3_SCORPIONS := {"ScorpionA": 8960.0, "ScorpionB": 10560.0, "ScorpionC": 10860.0, "ScorpionD": 11510.0}
## Level 4, The port and the crossing (CHANGE-BRIEF.md Revision 11, R11.3 X8), from R11.2's layout.
const LEVEL_4 := "res://content/level_4/level_4.tscn"
## Where level_4.tscn puts its archers (each rooted, at its feet) and its
## pirate goblins (each walks right from its start, on a deck at y 840).
## Archer D is at x 8200 since Revision 18 (R18.3, X25), out from under yard B2.
const LEVEL_4_STARTS := {"PirateGoblinA": Vector2(700, 840), "PirateGoblinB": Vector2(2550, 840),
		"PirateGoblinC": Vector2(5200, 840), "PirateGoblinD": Vector2(8700, 840),
		"ArcherA": Vector2(1900, 560), "ArcherB": Vector2(4900, 560), "ArcherC": Vector2(7400, 720),
		"ArcherD": Vector2(8200, 560), "ArcherE": Vector2(8600, 380)}
## Where level_4.tscn puts its two swords (Revision 12, R12.3): the level's
## SwordPickup, and a second stand under Enemies.
const LEVEL_4_SWORDS := {"SwordPickup": Vector2(500, 840), "Enemies/SwordStand": Vector2(3950, 840)}
const LEVEL_4_FRESH := "every archer alive and IDLE at its place, every pirate goblin alive at its start, both swords in place, the circle locked"
## Level 5, The border mountains (CHANGE-BRIEF.md Revision 16, R16.3 X21), from R16.2's layout.
const LEVEL_5 := "res://content/level_5/level_5.tscn"
const LEVEL_5_START := Vector2(300, 560) ## its StartPoint, the top of the pass
## Where level_5.tscn puts its goblins and shield guards; each walks right from
## its start, on its walk line.
const LEVEL_5_STARTS := {"GoblinA": Vector2(2600, 700), "GoblinB": Vector2(4500, 840),
		"GuardA": Vector2(7060, 560), "GuardB": Vector2(7700, 840), "GuardC": Vector2(9020, 560),
		"GuardD": Vector2(10000, 840), "GuardE": Vector2(10800, 840)}
## Its two swords (R16.2, K4): the level's SwordPickup at the top of the pass,
## and a second stand under Enemies at the outer wall.
const LEVEL_5_SWORDS := {"SwordPickup": Vector2(500, 560), "Enemies/SwordStand": Vector2(6650, 840)}
const LEVEL_5_PACK := Vector2(9700, 380) ## its health pack, on the tower
const LEVEL_5_FRONT := 60.0 ## R16.2: the snow wall's front while it waits
const LEVEL_5_FRESH := "the snow wall waiting, hidden, at x 60, the pass whole, every goblin and guard alive at its start, every guard marching, both swords and the health pack in place"
## Level 6, Ambervale, after (CHANGE-BRIEF.md Revision 19, R19.3 X30), from R19.2's layout.
const LEVEL_6 := "res://content/level_6/level_6.tscn"
const LEVEL_6_START := Vector2(300, 840) ## its StartPoint
## Where level_6.tscn puts its shield guards; each walks right from its start,
## on the walk line.
const LEVEL_6_STARTS := {"GuardA": Vector2(1200, 840), "GuardB": Vector2(3300, 840), "GuardC": Vector2(4700, 840)}
## Its two swords (R19.2, Y8 and Y9): the level's SwordPickup near the start,
## and the arena stand under Enemies, inside the gate.
const LEVEL_6_SWORDS := {"SwordPickup": Vector2(500, 840), "Enemies/ArenaStand": Vector2(5840, 840)}
const LEVEL_6_PACK := Vector2(4020, 720) ## its health pack, on the mound
const LEVEL_6_HOME := Vector2(6560, 320) ## R19.2: Voss's home, where he sleeps
const LEVEL_6_FRESH := "Voss asleep at home, the arena whole and open, nothing amber shown, the circle hidden and locked, the bar hidden, every guard alive and marching at its start, both swords and the health pack in place"

# The rules' numbers, from CHANGE-BRIEF.md section 4.2. They are written here
# and never read from scorpion.gd: a test that took its expected value from the
# code under test followed a broken value and passed (step 4a, mutation m3 in
# evidence/step-4a-mutations/README.md).
const WAKE_RADIUS := 250.0 ## R2: px
const EMERGE_TICKS := 24 ## R3: 0.4 s at 60 ticks/s
const CHASE_STEP := 260.0 / 60.0 ## R4: 260 px/s, in px per tick
const LEDGE_SLACK := 10.0 ## R5: its front stops within this many px of the edge
const SQUASH_TICKS := 24 ## R9: 0.4 s
const LOSE_RADIUS := 450.0 ## R6, R7: px
const BURROW_TICKS := 24 ## R8: 0.4 s
const GIVE_UP_S := 1.0 ## R7: s beyond LOSE_RADIUS, before the random part
const GIVE_UP_SPREAD_S := 0.5 ## R7: s, the most the random part adds
const TICKS_PER_S := 60

var main: Main
var aborted := false ## a setup step failed; a test with several parts stops after the current one
var _failures := 0
var _checks := 0
var _frames := 0


## Starts Main on a level, as the game would: with the title, or straight into
## play, as after Enter on an end card or go_on.
func start_main(level_path: String, with_title: bool) -> void:
	Main.level_path = "" if level_path == LEVEL_1 else level_path
	Main.title_shown = not with_title
	main = (load(MAIN_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().process_frame
	get_tree().current_scene = main
	await wait(2)


## Frees the running Main and starts a new one: a fresh stretch for the next
## part of a test. Sfx's counts carry on, so compare them as differences.
func fresh_main(level_path: String, with_title: bool) -> void:
	if main != null and is_instance_valid(main):
		main.queue_free()
		await wait(1)
	await start_main(level_path, with_title)


## After a reload: the new Main.
func follow_reload(old_id: int, limit: int) -> bool:
	if not await until(func() -> bool: return not same_main(old_id), limit):
		return false
	await wait(3)
	main = get_tree().current_scene
	return true


# --- Reading ---

func rudy() -> Rudy:
	return main.get_node("Rudy")


func hud() -> Hud:
	return main.get_node("Hud")


func same_main(id: int) -> bool:
	var cs := get_tree().current_scene
	return cs != null and cs.get_instance_id() == id


## The level Main runs, by its scene file.
func level_file() -> String:
	var level := main.get_child(0)
	return level.scene_file_path if level else ""


func card_lines() -> Array[String]:
	var out: Array[String] = []
	for child in main.get_node("Hud/EndCard/Lines").get_children():
		if child is Label and child.visible:
			out.append(child.text)
	return out


## A scorpion of the running level, by its node name in dunes.tscn.
func scorpion(node_name: String) -> Scorpion:
	return main.get_child(0).get_node("Enemies/" + node_name)


func scorpions() -> Array[Scorpion]:
	var out: Array[Scorpion] = []
	for child in main.get_child(0).get_node("Enemies").get_children():
		out.append(child as Scorpion)
	return out


## Revision 14, X12: the Scorpion children of the running level's Enemies. In
## Level 3 they sit beside mushrooms, a health pack and a sword stand, which
## scorpions() would cast to Scorpion as nulls.
func level_3_scorpions() -> Array[Scorpion]:
	var out: Array[Scorpion] = []
	for child in main.get_child(0).get_node("Enemies").get_children():
		if child is Scorpion:
			out.append(child as Scorpion)
	return out


## R6.5: Level 2 as it arrives. Every grey goblin and beetle alive and visible,
## no more than 20 px right of its start (each walks right from it, and this is
## read within a few ticks of arrival), and the health pack at its place, not
## taken and visible; nothing else under Enemies. Returns LEVEL_2_FRESH, or
## what is wrong.
func level_2_fresh() -> String:
	var wrong: PackedStringArray = []
	var enemies := main.get_child(0).get_node("Enemies")
	for n: String in LEVEL_2_STARTS:
		var e := enemies.get_node_or_null(n) as Goblin
		if e == null:
			wrong.append("%s missing" % n)
			continue
		var start: float = LEVEL_2_STARTS[n]
		var x := e.global_position.x
		if e.dead or not e.visible or x < start - 0.01 or x > start + 20.0 or not is_equal_approx(e.global_position.y, GROUND_Y):
			wrong.append("%s dead %s, visible %s, at %s" % [n, e.dead, e.visible, e.global_position])
	var pack := enemies.get_node_or_null("HealthPack") as HealthPack
	if pack == null:
		wrong.append("HealthPack missing")
	elif pack.taken or not pack.visible or pack.global_position.distance_to(LEVEL_2_PACK) > 0.01:
		wrong.append("HealthPack taken %s, visible %s, at %s" % [pack.taken, pack.visible, pack.global_position])
	if enemies.get_child_count() != LEVEL_2_STARTS.size() + 1:
		wrong.append("%d nodes under Enemies, expected %d" % [enemies.get_child_count(), LEVEL_2_STARTS.size() + 1])
	return LEVEL_2_FRESH if wrong.is_empty() else "; ".join(wrong)


## R11.4: Level 4 as it arrives. Every archer alive, visible, IDLE, at its place;
## every pirate goblin alive and visible, no more than 20 px right of its start
## (each walks right from it, and this is read within a few ticks of arrival);
## both swords in place, not taken and visible (Revision 12); the circle not
## unlocked; nothing else under Enemies but the sword stand. Returns
## LEVEL_4_FRESH, or what is wrong.
func level_4_fresh() -> String:
	var wrong: PackedStringArray = []
	var level := main.get_child(0)
	var enemies := level.get_node("Enemies")
	for n: String in LEVEL_4_STARTS:
		var start: Vector2 = LEVEL_4_STARTS[n]
		var e := enemies.get_node_or_null(n) as Goblin
		if e == null:
			wrong.append("%s missing" % n)
			continue
		var at := e.global_position
		if n.begins_with("Archer"):
			var a := e as Archer
			if a == null or a.dead or not a.visible or a.state != Archer.State.IDLE or at.distance_to(start) > 0.01:
				wrong.append("%s dead %s, visible %s, state %s, at %s" % [n, e.dead, e.visible,
						Archer.State.keys()[a.state] if a else "not an Archer", at])
		elif e.dead or not e.visible or at.x < start.x - 0.01 or at.x > start.x + 20.0 or not is_equal_approx(at.y, start.y):
			wrong.append("%s dead %s, visible %s, at %s" % [n, e.dead, e.visible, at])
	for path: String in LEVEL_4_SWORDS:
		var sword := level.get_node_or_null(path) as SwordPickup
		if sword == null:
			wrong.append("%s missing" % path)
		elif sword.taken or not sword.visible or sword.global_position.distance_to(LEVEL_4_SWORDS[path]) > 0.01:
			wrong.append("%s taken %s, visible %s, at %s" % [path, sword.taken, sword.visible, sword.global_position])
	var circle := level.get_node_or_null("Portal") as GatedPortal
	if circle == null:
		wrong.append("Portal is not a GatedPortal")
	elif circle.unlocked:
		wrong.append("the circle is unlocked")
	if enemies.get_child_count() != LEVEL_4_STARTS.size() + 1: # and the sword stand
		wrong.append("%d nodes under Enemies, expected %d" % [enemies.get_child_count(), LEVEL_4_STARTS.size() + 1])
	return LEVEL_4_FRESH if wrong.is_empty() else "; ".join(wrong)


## R16.4: Level 5 as it arrives. The snow wall WAITING and hidden, its front at
## x 60, and every block of the pass with cut 0; every goblin and guard alive,
## visible, on its walk line, no more than 20 px right of its start (each walks
## right from it, and this is read within a few ticks of arrival); every guard
## MARCHING; both swords and the health pack in place, not taken and visible;
## nothing else under Enemies (10 nodes). Returns LEVEL_5_FRESH, or what is
## wrong.
func level_5_fresh() -> String:
	var wrong: PackedStringArray = []
	var level := main.get_child(0)
	var enemies := level.get_node("Enemies")
	var wall := enemies.get_node_or_null("Avalanche") as Avalanche
	if wall == null:
		wrong.append("Enemies/Avalanche missing")
	elif wall.state != Avalanche.State.WAITING or wall.visible or not is_equal_approx(wall.front, LEVEL_5_FRONT):
		wrong.append("the snow wall %s, visible %s, front %.1f" % [Avalanche.State.keys()[wall.state], wall.visible, wall.front])
	var blocks := level.get_node("Ground/Pass").get_children()
	if blocks.size() != 6:
		wrong.append("%d blocks under Ground/Pass, expected 6" % blocks.size())
	for block in blocks:
		var g := block as PassGround
		if g == null or g.cut != 0.0:
			wrong.append("%s cut %s" % [block.name, g.cut if g else "not a PassGround"])
	for n: String in LEVEL_5_STARTS:
		var start: Vector2 = LEVEL_5_STARTS[n]
		var e := enemies.get_node_or_null(n) as Goblin
		if e == null:
			wrong.append("%s missing" % n)
			continue
		var at := e.global_position
		if e.dead or not e.visible or at.x < start.x - 0.01 or at.x > start.x + 20.0 or not is_equal_approx(at.y, start.y):
			wrong.append("%s dead %s, visible %s, at %s" % [n, e.dead, e.visible, at])
		if n.begins_with("Guard"):
			var g := e as ShieldGuard
			if g == null or g.state != ShieldGuard.State.MARCHING:
				wrong.append("%s %s" % [n, ShieldGuard.State.keys()[g.state] if g else "is not a ShieldGuard"])
	for path: String in LEVEL_5_SWORDS:
		var sword := level.get_node_or_null(path) as SwordPickup
		if sword == null:
			wrong.append("%s missing" % path)
		elif sword.taken or not sword.visible or sword.global_position.distance_to(LEVEL_5_SWORDS[path]) > 0.01:
			wrong.append("%s taken %s, visible %s, at %s" % [path, sword.taken, sword.visible, sword.global_position])
	var pack := enemies.get_node_or_null("HealthPack") as HealthPack
	if pack == null:
		wrong.append("HealthPack missing")
	elif pack.taken or not pack.visible or pack.global_position.distance_to(LEVEL_5_PACK) > 0.01:
		wrong.append("HealthPack taken %s, visible %s, at %s" % [pack.taken, pack.visible, pack.global_position])
	if enemies.get_child_count() != 10:
		wrong.append("%d nodes under Enemies, expected 10" % enemies.get_child_count())
	return LEVEL_5_FRESH if wrong.is_empty() else "; ".join(wrong)


## R19.4: Level 6 as it arrives. Voss asleep at home: HOVER, health 24, phase
## 1, not awake, visible, not dead; no bolt, shard or beam shown; the spikes
## down. The gate open and both outer floors whole (their shapes enabled, the
## gate's disabled); the circle hidden and not unlocked; the bar hidden. Every
## shield guard alive, visible, MARCHING, on its walk line, no more than 20 px
## right of its start (each walks right from it, and this is read within a few
## ticks of arrival); both swords and the health pack in place, not taken and
## visible; nothing else under Enemies (6 nodes). Returns LEVEL_6_FRESH, or
## what is wrong.
func level_6_fresh() -> String:
	var wrong: PackedStringArray = []
	var level := main.get_child(0)
	var enemies := level.get_node("Enemies")
	var voss := enemies.get_node_or_null("Voss") as Voss
	if voss == null:
		wrong.append("Enemies/Voss missing")
	else:
		if voss.state != Voss.State.HOVER or voss.health != 24 or voss.phase != 1 or voss.awake or voss.dead \
				or not voss.visible or voss.global_position.distance_to(LEVEL_6_HOME) > 0.01:
			wrong.append("Voss %s, health %d, phase %d, awake %s, dead %s, visible %s, at %s" % [Voss.State.keys()[voss.state],
					voss.health, voss.phase, voss.awake, voss.dead, voss.visible, voss.global_position])
		for n in ["BoltA", "BoltB", "BoltC", "ShardA", "ShardB", "ShardC", "Beam"]:
			if (voss.get_node(n) as Node2D).visible:
				wrong.append("Voss's %s shown" % n)
	var spikes := level.get_node_or_null("Hazards/Spikes") as CrystalSpikes
	if spikes == null or spikes.state != CrystalSpikes.State.DOWN or spikes.height != 0.0:
		wrong.append("the spikes %s" % ("missing" if spikes == null else "%s, height %.1f" % [CrystalSpikes.State.keys()[spikes.state], spikes.height]))
	var gate := level.get_node_or_null("Ground/Gate") as ArenaGate
	if gate == null or gate.closed or not (gate.get_node("Shape") as CollisionShape2D).disabled:
		wrong.append("the gate %s" % ("missing" if gate == null else "closed %s" % gate.closed))
	for n in ["FloorL", "FloorR"]:
		var f := level.get_node_or_null("Ground/" + n) as ArenaFloor
		if f == null or f.state != ArenaFloor.State.SOLID or (f.get_node("Shape") as CollisionShape2D).disabled:
			wrong.append("%s %s" % [n, "missing" if f == null else ArenaFloor.State.keys()[f.state]])
	var portal := level.get_node_or_null("Portal") as VossPortal
	if portal == null or portal.visible or portal.unlocked:
		wrong.append("the circle %s" % ("missing" if portal == null else "visible %s, unlocked %s" % [portal.visible, portal.unlocked]))
	var bar := level.get_node_or_null("VossBar") as VossBar
	if bar == null or bar.visible:
		wrong.append("the bar %s" % ("missing" if bar == null else "visible"))
	for n: String in LEVEL_6_STARTS:
		var start: Vector2 = LEVEL_6_STARTS[n]
		var g := enemies.get_node_or_null(n) as ShieldGuard
		if g == null:
			wrong.append("%s missing" % n)
			continue
		var at := g.global_position
		if g.dead or not g.visible or g.state != ShieldGuard.State.MARCHING or at.x < start.x - 0.01 or at.x > start.x + 20.0 \
				or not is_equal_approx(at.y, start.y):
			wrong.append("%s dead %s, visible %s, %s, at %s" % [n, g.dead, g.visible, ShieldGuard.State.keys()[g.state], at])
	for path: String in LEVEL_6_SWORDS:
		var sword := level.get_node_or_null(path) as SwordPickup
		if sword == null:
			wrong.append("%s missing" % path)
		elif sword.taken or not sword.visible or sword.global_position.distance_to(LEVEL_6_SWORDS[path]) > 0.01:
			wrong.append("%s taken %s, visible %s, at %s" % [path, sword.taken, sword.visible, sword.global_position])
	var pack := enemies.get_node_or_null("HealthPack") as HealthPack
	if pack == null:
		wrong.append("HealthPack missing")
	elif pack.taken or not pack.visible or pack.global_position.distance_to(LEVEL_6_PACK) > 0.01:
		wrong.append("HealthPack taken %s, visible %s, at %s" % [pack.taken, pack.visible, pack.global_position])
	if enemies.get_child_count() != 6:
		wrong.append("%d nodes under Enemies, expected 6" % enemies.get_child_count())
	return LEVEL_6_FRESH if wrong.is_empty() else "; ".join(wrong)


func s_name(s: Scorpion) -> String:
	return Scorpion.State.keys()[s.state]


## Its box as the scene builds it, from its Shape's rectangle: what Rudy
## actually collides with.
func box_half_width(s: Scorpion) -> float:
	return ((s.get_node("Shape") as CollisionShape2D).shape as RectangleShape2D).size.x / 2.0


func box_top(s: Scorpion) -> float:
	var shape := s.get_node("Shape") as CollisionShape2D
	return shape.global_position.y - (shape.shape as RectangleShape2D).size.y / 2.0


## Feet to feet, as the scorpion measures it.
func dist(s: Scorpion) -> float:
	return s.global_position.distance_to(rudy().global_position)


func sfx(id: StringName) -> int:
	return Sfx.count(id)


func state_name() -> String:
	return Main.State.keys()[main.state]


func mode_name() -> String:
	return Rudy.Mode.keys()[rudy().mode]


# --- Driving ---

func key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)


func taps(code: Key, n: int) -> void:
	for i in n:
		key(code, true)
		await wait(3)
		key(code, false)
		await wait(3)


## A press read on the next frame, with its release sent on that frame, so the
## key is up again from the frame after (evidence/step-0-probe/README.md,
## fact 6). For a press that reloads the scene: a longer tap would still hold
## the key in the new scene's first frames.
func press_once(code: Key) -> void:
	key(code, true)
	await wait(1)
	key(code, false)


## R7: the give-up time, in ticks, of a scorpion's k-th chase since it was
## seeded (k from 1). Worked out here from the brief: 1.0 s plus 0-0.5 s, drawn
## once per chase from a RandomNumberGenerator seeded with the scorpion's
## rng_seed, in whole ticks rounded up (the accepted plan,
## sessions/session-2-answer.md, "The machine").
func expected_give_up(seed: int, k: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var n := 0
	for i in k:
		n = ceili((GIVE_UP_S + rng.randf_range(0.0, GIVE_UP_SPREAD_S)) * TICKS_PER_S)
	return n


## Holds a key until cond holds or limit frames pass; releases it either way.
func hold_until(code: Key, cond: Callable, limit: int) -> bool:
	key(code, true)
	var ok := await until(cond, limit)
	key(code, false)
	return ok


## Walks Rudy right until the scorpion leaves BURIED; on the sample where it
## does, D is released.
func wake_by_walking(s: Scorpion, limit: int) -> bool:
	return await hold_until(KEY_D, func() -> bool: return s.state != Scorpion.State.BURIED, limit)


## A stomp by input: waits for the chasing scorpion to come within 150 px of a
## standing Rudy, then jumps straight up, so it walks under him while he falls.
## Returns whether it was DEFEATED within 60 ticks of the jump.
func stomp_by_jumping(s: Scorpion) -> bool:
	var ready_to_jump := func() -> bool:
		var r := rudy()
		return s.state == Scorpion.State.CHASING and r.mode == Rudy.Mode.PLAY and r.is_on_floor() \
				and absf(r.velocity.x) < 1.0 and absf(s.global_position.x - r.global_position.x) <= 150.0
	if not await until(ready_to_jump, 240):
		return false
	print("INPUT: Space, with the scorpion %.1f px away in x" % absf(s.global_position.x - rudy().global_position.x))
	key(KEY_SPACE, true)
	var ok := await until(func() -> bool: return s.state == Scorpion.State.DEFEATED, 60)
	key(KEY_SPACE, false)
	return ok


## Step 5's cuts. A fixture left of the sword, then input: Rudy walks right,
## picks the sword up and wakes B, and stands facing right. Returns whether B
## woke while he held the sword.
func sword_and_wake_b() -> bool:
	var b := scorpion("ScorpionB")
	place(Vector2(1900, GROUND_Y), "left of the sword (2000), 600 px right of scorpion A, out of its reach")
	if not await wake_by_walking(b, 240):
		return false
	return rudy().gear == Rudy.Gear.SWORD


## One swing by input: waits until the scorpion is CHASING within `near` px in
## x of a standing Rudy, then one fresh press of J. Returns the x distance at
## the press, or -1.0 if it never came that close within `limit` ticks.
func swing_when_near(s: Scorpion, near: float, limit: int) -> float:
	var ready_to_swing := func() -> bool:
		var r := rudy()
		return s.state == Scorpion.State.CHASING and r.mode == Rudy.Mode.PLAY and r.is_on_floor() \
				and absf(s.global_position.x - r.global_position.x) <= near
	if not await until(ready_to_swing, limit):
		return -1.0
	var dx := absf(s.global_position.x - rudy().global_position.x)
	print("INPUT: J, with %s %.1f px away in x" % [s.name, dx])
	await press_once(KEY_J)
	return dx


func place(at: Vector2, why: String) -> void:
	rudy().global_position = at
	print("FIXTURE: Rudy placed at %s, %s" % [at, why])


func wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame
		_frames += 1


func until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await wait(1)
	return cond.call()


# --- Reporting ---

func check(id: String, ok: bool, what: String, measured: String, hint: String) -> void:
	_checks += 1
	if ok:
		print("PASS  %s %s  (%s)" % [id, what, measured])
	else:
		_failures += 1
		print("FAIL  %s %s  (%s) - %s" % [id, what, measured, hint])


## A setup step that did not happen: the remaining checks cannot run.
func abort(why: String) -> void:
	aborted = true
	_failures += 1
	print("FAIL  setup: %s" % why)
	finish()


func finish() -> void:
	print("RESULT %s: %d checks, %d failed, %d frames" % ["PASS" if _failures == 0 else "FAIL", _checks, _failures, _frames])
	get_tree().quit(1 if _failures > 0 else 0)
