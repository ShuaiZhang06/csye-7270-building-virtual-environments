extends "res://tests/menu_test.gd"
## The level walk (CHANGE-BRIEF.md Revision 5, R5.3 and R5.4): every level in
## the level list, walked in the real game, in list order, as the real chain
## a player meets: the title over Level 1, New journey, then Enter on each
## level's end card. Run 6b.
##   HOME=../scratch-home ./scripts/run-test.sh test_level_walk.tscn 60 300
##
## For every id in game/app/levels.gd's list:
## LW0 the list is not empty, and every id has a valid route file,
##     res://tests/level_routes/<id>.json (one check for the whole list);
## LW1.<id> the level's scene has the nodes Main reads, of the types Main casts
##     them to: StartPoint (Marker2D), Bounds/Right (Node2D), Enemies (every
##     child has reset()), Waystone, Portal and SwordPickup (main.gd:95-97,
##     :117-120, :264, :281);
## LW2.<id> the route takes Rudy from the opening (its StartPoint, 3 hearts, in
##     play) to the teleport circle (Main COMPLETE) with no death, within the
##     route's max_ticks. Hits are printed (HITS:), never asserted;
## LW3.<id> the saved best_seconds equals this test's own ticks / 60, and the
##     card's time line is "Time X s · Best X s · New best" (Revision 2, F).
##     The two times are compared with is_equal_approx (Revision 18, X27):
##     Godot 4.7.2's JSON parser reads some saved values back a little off
##     (168 of the tick counts from 300 to 3000, 1211 among them). At 20 s it
##     allows about 0.0002 s, while one tick is 0.0167 s, so it still tells
##     every tick count apart;
## LW4.<id> the card's lines are exactly "Level complete", that time line, and
##     "Press Enter to go on", or on the last id "Press Enter to return to the
##     title" (F);
## LW5.<id> Enter on the card leads to the next id's scene, in play, with 3
##     hearts and no title; after the last id, to the title over Level 1 with
##     New journey focused (D4).
## A level whose LW1 fails, or that has no valid route, is not played: its
## LW2-LW5 fail, naming the id. A level that fails is followed by a fresh Main
## on the next id, printed as a FIXTURE:, so each level gets its own verdict.
##
## A route (decision 5): {"level", "about", "max_ticks", "steps"}. Each step is
## {"keys": [...], "until": {...}, "limit": n}: it holds exactly its keys
## (pressing new ones, releasing dropped ones) until every condition in
## `until` holds, or fails after `limit` frames (600 if absent). Keys: A, D, W,
## SPACE, J, X, LEFT, RIGHT, UP, each sent with keycode and physical_keycode.
## Conditions: x_at_least, x_at_most (Rudy's x), ticks (frames since the step
## began), on_floor (Rudy's is_on_floor()), complete (Main COMPLETE). A key
## held from one step into the next is not pressed again, so a second jump
## needs a step without SPACE between. The walk succeeds the moment Main is
## COMPLETE, whatever step it is on.
##
## It reads only the test contract's rows (section 2), plus Rudy's
## is_on_floor() (R5.3): Main.state, the HUD's visible labels and the focus
## owner, the file of the level running, the save file, Rudy's position, hearts
## and mode, Sfx counts, enemies' positions (and a scorpion's state, printed on
## a failure). It never calls a handler and never reads a member whose name
## starts with "_". Expected values come from the brief and the level list.
## LW3's comparison was changed by Claude Code (Claude Opus 5.5) in the Level 5
## session, 2026-12-19 (CHANGE-BRIEF.md Revision 18, X27).

const ROUTES_DIR := "res://tests/level_routes/"
const ROUTE_KEYS := ["about", "level", "max_ticks", "steps"]
const STEP_KEYS := ["keys", "limit", "until"]
const CONDITIONS := ["complete", "on_floor", "ticks", "x_at_least", "x_at_most"]
const DEFAULT_LIMIT := 600
const KEYS := {"A": KEY_A, "D": KEY_D, "W": KEY_W, "SPACE": KEY_SPACE, "J": KEY_J, "X": KEY_X,
	"LEFT": KEY_LEFT, "RIGHT": KEY_RIGHT, "UP": KEY_UP}
const GO_ON_LINE := "Press Enter to go on" ## Revision 2, F, line 3
const TO_TITLE_LINE := "Press Enter to return to the title" ## F, line 3 on the last level
const NEW_JOURNEY := "New journey" ## M1: the title's first button
const NODE_TYPES := {"StartPoint": "Marker2D", "Bounds/Right": "Node2D", "Enemies": "Node",
	"Waystone": "Waystone", "Portal": "Portal", "SwordPickup": "SwordPickup"}

var _ticks_of := {} ## physics ticks in play (PLAYING or DYING, S10), per Main instance id
var _early_of := {} ## of those, the ticks before that Main became current_scene, per id
var _held: Array[String] = []


## Counts each tick a Main is in play, under that Main's id, so a reload never
## mixes two levels' counts (as R14 does). It only reads.
##
## It counts every Main in the tree, not only current_scene. A reload sets
## current_scene as it adds the new Main, but start_main() (behind fresh_main)
## adds Main with a deferred add_child and sets current_scene only after the
## next process_frame. Main counts its own ticks from its first physics tick in
## the tree, which comes before that, so a counter that waited for
## current_scene missed it: one tick short on a fresh Main (Run 6b's gate). This
## node is the root's child before any Main, so its _physics_process runs
## before Main's in every tick and sees the state Main counts on.
func _physics_process(_delta: float) -> void:
	var tree := get_tree()
	for n: Node in tree.root.get_children():
		if n is Main and n.is_inside_tree() and n.is_node_ready() \
				and ((n as Main).state == Main.State.PLAYING or (n as Main).state == Main.State.DYING):
			var id := n.get_instance_id()
			_ticks_of[id] = _ticks_of.get(id, 0) + 1
			if n != tree.current_scene:
				_early_of[id] = _early_of.get(id, 0) + 1


func _ready() -> void:
	var save_path := setup_dir("level-walk") + "/progress.json"
	use_save(save_path)
	var ids := Levels.ids()

	# LW0: the list and its routes.
	var routes := {}
	var route_problems: PackedStringArray = []
	for id: String in ids:
		var got: Variant = _load_route(id)
		if got is String:
			route_problems.append("%s: %s" % [id, got])
		else:
			routes[id] = got
	check("LW0", not ids.is_empty() and route_problems.is_empty(),
			"the level list is not empty, and every id has a valid route file",
			"ids %s; problems %s" % [str(ids), str(route_problems)],
			"R5.3 decision 5: one res://tests/level_routes/<id>.json per id, never skipped")

	# LW1, for every id before any is played: a level without Main's nodes
	# cannot be run in Main.
	var nodes_ok := {}
	for id: String in ids:
		var problems := _node_problems(Levels.path_of(id))
		nodes_ok[id] = problems.is_empty()
		check("LW1.%s" % id, problems.is_empty(),
				"%s's scene has StartPoint, Bounds/Right, Enemies, Waystone, Portal and SwordPickup, of the types Main casts them to" % id,
				"%s: %s" % [Levels.path_of(id), "all present" if problems.is_empty() else ", ".join(problems)],
				"main.gd reads these nodes from every level")

	# The chain starts on the title over Level 1.
	await start_main(LEVEL_1, true)
	print("FIXTURE: Main on the title over Level 1 (Main.level_path \"\", title_shown false)")
	var on_track := false # true while the running Main is the next id's, reached by the chain
	if main.state == Main.State.TITLE and await accept(KEY_ENTER, NEW_JOURNEY):
		on_track = await until(func() -> bool: return main.state == Main.State.PLAYING, 30)
	if not on_track:
		print("NOTE: New journey did not start play (state %s, focus %s)" % [state_name(), focus_text()])

	for i in ids.size():
		var id: String = ids[i]
		var last := i == ids.size() - 1
		var path := Levels.path_of(id)
		if not nodes_ok[id] or not routes.has(id):
			var why := "not played: %s" % ("its scene lacks Main's nodes (LW1)" if not nodes_ok[id] else "no valid route (LW0)")
			for lw in ["LW2", "LW3", "LW4", "LW5"]:
				check("%s.%s" % [lw, id], false, "%s: walked, carded and chained" % id, why, "fix LW0 or LW1 first")
			on_track = false
			continue
		if not on_track or level_file() != path or main.state != Main.State.PLAYING:
			await fresh_main(path, false)
			print("FIXTURE: a fresh Main on %s (%s), in play at its start, since the chain did not bring it" % [id, path])

		# LW2: the walk.
		var walk := await _walk(id, routes[id])
		check("LW2.%s" % id, walk["ok"],
				"%s: the route reaches the teleport circle from the opening with 3 hearts, with no death" % id,
				walk["what"], "R5.3 decision 6; tune the route, never the level's rules")
		if not walk["ok"]:
			for lw in ["LW3", "LW4", "LW5"]:
				check("%s.%s" % [lw, id], false, "%s: card and chain" % id, "not reached: the walk failed (LW2)", "fix LW2 first")
			_release_all()
			on_track = false
			continue

		# LW3 and LW4: the card.
		if not await until(func() -> bool: return hud().is_showing_end_card(), 300):
			for lw in ["LW3", "LW4", "LW5"]:
				check("%s.%s" % [lw, id], false, "%s: card and chain" % id, "the end card did not show within 300 frames", "M6")
			on_track = false
			continue
		await wait(2)
		var t: int = _ticks_of.get(main.get_instance_id(), 0)
		var lines := card_lines()
		var expected_time := _time_line(t)
		var best: Variant = file_best(save_path, id)
		print("COUNTED: %s: %d ticks in play" % [id, t])
		print("EARLY: %s: %d of them before this Main was current_scene" % [id, _early_of.get(main.get_instance_id(), 0)])
		check("LW3.%s" % id, best is float and is_equal_approx(best, t / 60.0) and lines.size() > 1 and lines[1] == expected_time,
				"%s: the saved best equals this test's ticks / 60, and the card's time line is Time X s · Best X s · New best" % id,
				"%d ticks; file best %s, ticks / 60 = %s; time line %s, expected %s" % [t, str(best), str(t / 60.0),
					str(lines[1]) if lines.size() > 1 else "(none)", expected_time],
				"S10: best_seconds is the ticks in play / 60; F: a first completion writes, with New best")
		var expected_lines := ["Level complete", expected_time, TO_TITLE_LINE if last else GO_ON_LINE]
		check("LW4.%s" % id, lines == expected_lines,
				"%s: the card's lines are Level complete, the time line, and %s" % [id, "the return-to-title line" if last else "the go-on line"],
				"lines %s; expected %s" % [str(lines), str(expected_lines)],
				"F: line 3 is Press Enter to go on, or on the last level Press Enter to return to the title")

		# LW5: Enter on the card.
		var old_id := main.get_instance_id()
		var reloaded := false
		if await accept(KEY_ENTER, "(none)"):
			reloaded = await follow_reload(old_id, 30)
		if not reloaded:
			check("LW5.%s" % id, false, "%s: Enter on the card leads on" % id, "no new Main within 30 frames (focus %s)" % focus_text(), "D4")
			on_track = false
			continue
		await wait(2)
		if last:
			var first_path := Levels.path_of(ids[0])
			var ok_title := level_file() == first_path and main.state == Main.State.TITLE and hud().is_showing_title() \
					and focus_text() == NEW_JOURNEY
			check("LW5.%s" % id, ok_title,
					"%s, the last level: Enter on its card returns to the title over Level 1, New journey focused" % id,
					"level %s, state %s, title %s, focus %s" % [level_file(), state_name(), hud().is_showing_title(), focus_text()],
					"D4: after the last level, the title")
		else:
			var next_path := Levels.path_of(ids[i + 1])
			var ok_next := level_file() == next_path and main.state == Main.State.PLAYING and not hud().is_showing_title() \
					and rudy().hearts == 3
			check("LW5.%s" % id, ok_next,
					"%s: Enter on its card leads to %s, in play, with 3 hearts and no title" % [id, ids[i + 1]],
					"level %s (expected %s), state %s, title %s, hearts %d" % [level_file(), next_path, state_name(),
						hud().is_showing_title(), rudy().hearts],
					"D4: Enter goes to the next level in the list")
			on_track = ok_next
	finish()


# --- Routes ---

## The route for an id as a Dictionary, or a String saying what is wrong.
func _load_route(id: String) -> Variant:
	var path := ROUTES_DIR + id + ".json"
	if not FileAccess.file_exists(path):
		return "no route file %s" % path
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return "%s is not JSON: %s (line %d)" % [path, json.get_error_message(), json.get_error_line()]
	var r: Variant = json.data
	if not r is Dictionary:
		return "%s is not a JSON object" % path
	var keys: Array = (r as Dictionary).keys()
	keys.sort()
	if keys != ROUTE_KEYS:
		return "keys %s, expected exactly %s" % [str(keys), str(ROUTE_KEYS)]
	if r["level"] != id:
		return "level %s, expected %s" % [str(r["level"]), id]
	if not _whole(r["max_ticks"]) or r["max_ticks"] <= 0:
		return "max_ticks %s is not a positive whole number" % str(r["max_ticks"])
	if not r["steps"] is Array or (r["steps"] as Array).is_empty():
		return "steps is not a non-empty list"
	var n := 0
	for s: Variant in r["steps"]:
		var why := _step_problem(s)
		if why != "":
			return "step %d: %s" % [n, why]
		n += 1
	return r


func _step_problem(s: Variant) -> String:
	if not s is Dictionary:
		return "not an object"
	for k: String in (s as Dictionary).keys():
		if not k in STEP_KEYS:
			return "unknown key %s" % k
	if not s.has("keys") or not s.has("until"):
		return "keys and until are required"
	if not s["keys"] is Array:
		return "keys is not a list"
	for k: Variant in s["keys"]:
		if not k is String or not KEYS.has(k):
			return "key %s is not one of %s" % [str(k), str(KEYS.keys())]
	if s.has("limit") and (not _whole(s["limit"]) or s["limit"] <= 0):
		return "limit %s is not a positive whole number" % str(s["limit"])
	var u: Variant = s["until"]
	if not u is Dictionary or (u as Dictionary).is_empty():
		return "until is not a non-empty object"
	for c: String in (u as Dictionary).keys():
		if not c in CONDITIONS:
			return "condition %s is not one of %s" % [c, str(CONDITIONS)]
		var v: Variant = u[c]
		match c:
			"x_at_least", "x_at_most":
				if not (v is float or v is int):
					return "%s %s is not a number" % [c, str(v)]
			"ticks":
				if not _whole(v) or v <= 0:
					return "ticks %s is not a positive whole number" % str(v)
			"on_floor":
				if not v is bool:
					return "on_floor %s is not true or false" % str(v)
			"complete":
				if v != true:
					return "complete must be true"
	return ""


func _whole(v: Variant) -> bool:
	return (v is int) or (v is float and is_equal_approx(v, roundf(v)))


## Holds exactly these keys: releases the dropped ones, presses the new ones.
func _hold(keys: Array) -> void:
	for k: String in _held.duplicate():
		if not k in keys:
			key(KEYS[k], false)
			_held.erase(k)
	for k: String in keys:
		if not k in _held:
			key(KEYS[k], true)
			_held.append(k)


func _release_all() -> void:
	_hold([])


func _met(u: Dictionary, frames: int) -> bool:
	var r := rudy()
	for c: String in u.keys():
		var v: Variant = u[c]
		match c:
			"x_at_least":
				if r.global_position.x < float(v):
					return false
			"x_at_most":
				if r.global_position.x > float(v):
					return false
			"ticks":
				if frames < int(v):
					return false
			"on_floor":
				if r.is_on_floor() != bool(v):
					return false
			"complete":
				if main.state != Main.State.COMPLETE:
					return false
	return true


## Walks a route in the running Main. Returns {"ok": bool, "what": String}.
func _walk(id: String, route: Dictionary) -> Dictionary:
	var r := rudy()
	var start := (main.get_child(0).get_node("StartPoint") as Marker2D).global_position
	if not (main.state == Main.State.PLAYING and r.hearts == 3 and r.global_position.distance_to(start) < 1.0):
		return {"ok": false, "what": "not at the opening: state %s, hearts %d, Rudy at %s, StartPoint %s" % [
				state_name(), r.hearts, r.global_position, start]}
	var hurt0 := sfx(&"hurt")
	var total := 0
	var max_ticks := int(route["max_ticks"])
	var steps: Array = route["steps"]
	for n in steps.size():
		var s: Dictionary = steps[n]
		var limit := int(s.get("limit", DEFAULT_LIMIT))
		_hold(s["keys"])
		var frames := 0
		while not _met(s["until"], frames):
			if main.state == Main.State.COMPLETE:
				break
			if main.state == Main.State.DYING:
				_release_all()
				return {"ok": false, "what": "a death on step %d (%s): %s" % [n, JSON.stringify(s), _where()]}
			if frames >= limit:
				_release_all()
				return {"ok": false, "what": "step %d (%s) did not finish within its limit %d: %s" % [n, JSON.stringify(s), limit, _where()]}
			if total >= max_ticks:
				_release_all()
				return {"ok": false, "what": "max_ticks %d reached on step %d: %s" % [max_ticks, n, _where()]}
			await wait(1)
			frames += 1
			total += 1
		print("STEP %s %d: %s done after %d frames (%d in all): %s" % [id, n, JSON.stringify(s["until"]), frames, total, _where()])
		if main.state == Main.State.COMPLETE:
			_release_all()
			var hits := sfx(&"hurt") - hurt0
			print("HITS: %s: %d hurt sounds; hearts at the circle %d" % [id, hits, rudy().hearts])
			return {"ok": true, "what": "COMPLETE after %d frames of the route (max %d), on step %d of %d; %d hits, hearts %d" % [
					total, max_ticks, n, steps.size(), hits, rudy().hearts]}
	_release_all()
	return {"ok": false, "what": "the route ended before the circle: %s" % _where()}


## Rudy and the level's enemies, for the log.
func _where() -> String:
	var r := rudy()
	var out := "Rudy at (%.1f, %.1f), hearts %d, %s, on floor %s, state %s" % [r.global_position.x, r.global_position.y,
			r.hearts, mode_name(), r.is_on_floor(), state_name()]
	var enemies: PackedStringArray = []
	for e in main.get_child(0).get_node("Enemies").get_children():
		var line := "%s x %.0f" % [e.name, (e as Node2D).global_position.x]
		if e is Scorpion:
			line += " " + s_name(e)
		enemies.append(line)
	return out + "; enemies: " + ", ".join(enemies)


# --- Nodes and card ---

## What a level's scene lacks of the nodes Main reads; empty when nothing.
func _node_problems(path: String) -> PackedStringArray:
	var out: PackedStringArray = []
	if path == "" or not ResourceLoader.exists(path):
		out.append("no scene at %s" % path)
		return out
	var packed := load(path) as PackedScene
	if packed == null:
		out.append("%s is not a scene" % path)
		return out
	var root := packed.instantiate()
	for node_path: String in NODE_TYPES:
		var want: String = NODE_TYPES[node_path]
		if not root.has_node(node_path):
			out.append("no %s" % node_path)
			continue
		var n := root.get_node(node_path)
		var ok := false
		match want:
			"Marker2D": ok = n is Marker2D
			"Node2D": ok = n is Node2D
			"Node": ok = n is Node
			"Waystone": ok = n is Waystone
			"Portal": ok = n is Portal
			"SwordPickup": ok = n is SwordPickup
		if not ok:
			out.append("%s is %s, not %s" % [node_path, n.get_class(), want])
	if root.has_node("Enemies"):
		for e in root.get_node("Enemies").get_children():
			if not e.has_method("reset"):
				out.append("Enemies/%s has no reset()" % e.name)
	root.free()
	return out


## F's time line for a first completion: the time, the same best, New best.
func _time_line(t: int) -> String:
	return "Time %.2f s · Best %.2f s · New best" % [t / 60.0, t / 60.0]
