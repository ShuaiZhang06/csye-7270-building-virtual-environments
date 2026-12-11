extends SceneTree
## The headless CPU price of the scorpion's state machine (CHANGE-BRIEF.md
## section 4.5), by Assignment 6's cost-script method (`cost_effects.gd`).
## Run from this folder, at a fixed rate, once in each of three fresh processes:
##   scripts/run-test.sh cost_scorpions.gd 60 300
## Without --fixed-fps, headless frames sleep toward a target and every case
## reads the same (Assignment 6, failure 13).
##
## The budget: at most 0.05 ms of CPU per scorpion per frame, with 8 scorpions,
## the most the design allows in one level, all CHASING (the worst case), the
## debug view off.
##
## It times whole frames in three cases:
## - empty: an empty Node2D, the control;
## - arena_0: cost_scorpions_arena.tscn with its 8 scorpions removed before it
##   enters the tree: three blocks of ground, two pits, Rudy idle in play on the
##   middle block;
## - arena_8: the arena as it is, 8 scorpions, 4 on each outer block, each set
##   to start CHASING in the scene file, within 450 px of Rudy. They chase him
##   to the pits' edges and stop there. On every tick each one senses (a
##   distance and a shape query for touching Rudy), decides, and casts its
##   ground ray for the step it cannot take, which is the most it ever does.
## The cost per scorpion is (arena_8 - arena_0) / 8.
##
## Each round builds every case afresh and times it, so drift over the run falls
## on every case alike. It reports each case's per-frame mean and spread over
## all rounds and the spread of the round means. For arena_8 it counts, on the
## timed frames, how many scorpion-frames were CHASING and how many cast the
## ray: if any scorpion left the worst case, the measurement does not count and
## the script exits 1. It writes no game state: the arena's scorpions and Rudy
## run on their own. The debug views are off, as each scorpion's scene has them.
## Headless Godot uses a dummy renderer, so drawing is not measured.

const WARM_UP_FRAMES := 60
const TIMED_FRAMES := 300
const ROUNDS := 5
const SCORPIONS := 8
const BUDGET_MS := 0.05 ## per scorpion per frame (CHANGE-BRIEF.md 4.5)
const CASES := ["empty", "arena_0", "arena_8"]
const LABELS := {
	"empty": "Empty scene",
	"arena_0": "Arena, no scorpions, Rudy idle",
	"arena_8": "Arena, 8 scorpions CHASING, view off",
}

## A --script run compiles this file before the autoloads exist, so it names no
## game class: scorpion.gd and rudy.gd use Sfx and would not compile. It reads
## their enums from the loaded scripts instead.
var _arena_scene: PackedScene
var _chasing: int ## Scorpion.State.CHASING
var _play: int ## Rudy.Mode.PLAY
var _times := {} ## case -> every timed frame's ms
var _round_means := {} ## case -> each round's mean ms
var _chasing_frames := 0 ## scorpion-frames CHASING, on arena_8's timed frames, all rounds
var _probed_frames := 0 ## scorpion-frames whose ground ray was cast that tick
var _scorpion_frames := 0
var _rudy_play_frames := 0 ## arena_8 timed frames with Rudy in play, 3 hearts
var _arena_frames := 0
var _views_shown := 0
var _scorpions_seen := -1


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	print("Rendering method: ", RenderingServer.get_current_rendering_method())
	print("Video adapter: ", RenderingServer.get_video_adapter_name())
	print("Command line: ", " ".join(OS.get_cmdline_args()))
	print("Physics ticks per second: %d" % Engine.physics_ticks_per_second)
	print("Headless Godot uses a dummy renderer, so drawing is not measured.")
	print("%d rounds; each case per round: %d warm-up frames, then %d timed frames." % [
		ROUNDS, WARM_UP_FRAMES, TIMED_FRAMES])
	_arena_scene = load("res://tests/cost_scorpions_arena.tscn")
	_chasing = (load("res://content/scorpion/scorpion.gd") as GDScript).get("State")["CHASING"]
	_play = (load("res://content/rudy/rudy.gd") as GDScript).get("Mode")["PLAY"]
	for name in CASES:
		_times[name] = []
		_round_means[name] = []

	for round_index in ROUNDS:
		for name in CASES:
			var node := _build(name)
			for _frame in WARM_UP_FRAMES:
				await process_frame
			var started_usec := Time.get_ticks_usec()
			var last_usec := started_usec
			for _frame in TIMED_FRAMES:
				await process_frame
				var now_usec := Time.get_ticks_usec()
				_times[name].append((now_usec - last_usec) / 1000.0)
				last_usec = now_usec
				if name == "arena_8":
					_count(node)
			_round_means[name].append((last_usec - started_usec) / 1000.0 / TIMED_FRAMES)
			node.queue_free()
			for _frame in 3:
				await process_frame
		print("round %d of %d done" % [round_index + 1, ROUNDS])

	print("")
	print("Per frame, over %d timed frames in %d rounds:" % [ROUNDS * TIMED_FRAMES, ROUNDS])
	for name in CASES:
		_report(name)
	print("")
	print("What arena_8 did on its timed frames (all rounds):")
	print("  scorpions in the arena: %d; debug views shown: %d" % [_scorpions_seen, _views_shown])
	print("  CHASING on %d of %d scorpion-frames; ground ray cast on %d of %d" % [
		_chasing_frames, _scorpion_frames, _probed_frames, _scorpion_frames])
	print("  Rudy in play with 3 hearts on %d of %d frames" % [_rudy_play_frames, _arena_frames])
	print("")
	print("Differences of the mean, with the round means' ranges:")
	_compare("arena_0", "empty", true)
	_compare("arena_8", "arena_0", false)
	var per_scorpion := (_mean(_times["arena_8"]) - _mean(_times["arena_0"])) / SCORPIONS
	var rounds_8: Array = _round_means["arena_8"]
	var rounds_0: Array = _round_means["arena_0"]
	var worst: float = (rounds_8.max() - rounds_0.min()) / SCORPIONS
	print("")
	print("Per scorpion: %.4f ms per frame (mean difference / %d); at most %.4f ms from the round means (highest arena_8 - lowest arena_0) / %d" % [
		per_scorpion, SCORPIONS, worst, SCORPIONS])
	var means: Array[float] = []
	for name in CASES:
		means.append(_mean(_times[name]))
	if means.max() - means.min() <= 0.05 * means.max():
		print("WARNING: every case reads within 5 % of the others, the empty scene included: the script may be measuring itself.")
	var worst_case := _scorpions_seen == SCORPIONS and _views_shown == 0 \
			and _chasing_frames == _scorpion_frames and _probed_frames == _scorpion_frames \
			and _rudy_play_frames == _arena_frames and _scorpion_frames == SCORPIONS * TIMED_FRAMES * ROUNDS
	if not worst_case:
		print("FAIL  worst case not held: the scorpions were not all CHASING and casting their ray on every timed frame, or Rudy left play, or a view was on; the timing does not count")
		quit(1)
		return
	if worst <= BUDGET_MS:
		print("PASS  budget: %.4f ms per scorpion per frame (at most %.4f) <= %.2f ms, at %d scorpions CHASING, view off" % [
			per_scorpion, worst, BUDGET_MS, SCORPIONS])
		quit(0)
	else:
		print("FAIL  budget: at most %.4f ms per scorpion per frame > %.2f ms (mean %.4f)" % [worst, BUDGET_MS, per_scorpion])
		quit(1)


func _build(name: String) -> Node:
	if name == "empty":
		var empty := Node2D.new()
		root.add_child(empty)
		return empty
	var arena: Node2D = _arena_scene.instantiate()
	if name == "arena_0":
		for s in arena.get_node("Enemies").get_children():
			arena.get_node("Enemies").remove_child(s)
			s.free()
	root.add_child(arena)
	return arena


func _count(arena: Node) -> void:
	var scorpions := arena.get_node("Enemies").get_children()
	_scorpions_seen = scorpions.size()
	_arena_frames += 1
	var rudy := arena.get_node("Rudy")
	if rudy.get("mode") == _play and rudy.get("hearts") == 3:
		_rudy_play_frames += 1
	for s in scorpions:
		_scorpion_frames += 1
		if s.get("state") == _chasing:
			_chasing_frames += 1
		if s.get("probe_fresh"):
			_probed_frames += 1
		if s.get_node("AiDebug").visible:
			_views_shown += 1


func _report(name: String) -> void:
	var times: Array = _times[name]
	var sorted := times.duplicate()
	sorted.sort()
	var rounds: Array = _round_means[name]
	print("  %-40s mean %.4f ms, sd %.4f, median %.4f, p95 %.4f, max %.4f; round means %.4f-%.4f ms" % [
		LABELS[name], _mean(times), _sd(times), sorted[sorted.size() / 2],
		sorted[int(sorted.size() * 0.95)], sorted[-1], rounds.min(), rounds.max()])


func _compare(a: String, b: String, should_differ: bool) -> void:
	var diff := _mean(_times[a]) - _mean(_times[b])
	var ra: Array = _round_means[a]
	var rb: Array = _round_means[b]
	var overlap: bool = ra.min() <= rb.max() and rb.min() <= ra.max()
	var verdict := "round-mean ranges overlap: not told apart" if overlap else "round-mean ranges apart"
	if overlap and should_differ:
		verdict += "  WARNING: these should differ; the script may be measuring itself"
	print("  %-8s - %-8s %+.4f ms  (%s)" % [a, b, diff, verdict])


func _mean(values: Array) -> float:
	var total := 0.0
	for v: float in values:
		total += v
	return total / values.size()


func _sd(values: Array) -> float:
	var m := _mean(values)
	var total := 0.0
	for v: float in values:
		total += (v - m) * (v - m)
	return sqrt(total / values.size())
