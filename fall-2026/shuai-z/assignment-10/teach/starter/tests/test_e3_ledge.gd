extends "res://tests/exercise_check.gd"
## E3 · Stop before the gap (objective O3; CHANGE-BRIEF.md section 6).
##
## E3.1 Scene scenes/e3_flat.tscn: the scorpion starts CHASING at x 1000 on
##      flat ground, Rudy stands 300 px to its right. In 30 ticks it moves
##      toward him at 260 px/s (about 130 px), facing him.
## Scene scenes/e3_gap.tscn: ground ends at x 1000 and starts again at 1200.
## The scorpion starts CHASING at x 820, Rudy in play at 930. Rudy runs right
## (D held), jumps the gap (Space at the edge), lands, and stops; the check
## then watches 60 more ticks.
## E3.2 On every tick, the scorpion's front (its origin plus half its box, in
##      the direction it faces) stays on its side of the edge, and its feet
##      stay on the ground line.
## E3.3 At the end, its front is within 10 px of the edge, it is still
##      CHASING, and it faces Rudy across the gap.


func _ready() -> void:
	header("E3 - stop before the gap (O3)", "test_e3_ledge.tscn")
	if not await start("res://scenes/e3_flat.tscn"):
		return
	if not await _flat():
		return
	if not await start("res://scenes/e3_gap.tscn"):
		return
	await _gap()
	finish()


## E3.1. Returns false if the check cannot go on.
func _flat() -> bool:
	var s := scorpion()
	var r := rudy()
	if s.state != Scorpion.State.CHASING or not r.is_in_play() or r.global_position.x <= s.global_position.x:
		abort("e3_flat.tscn should start with the scorpion CHASING and Rudy in play to its right")
		return false
	var x0 := s.global_position.x
	var away := ""
	for i in 30:
		var before := s.global_position.x
		await step()
		if away == "" and s.global_position.x < before - 0.001:
			away = ", and on tick %d it moved away from him" % tick
	var moved := s.global_position.x - x0
	var expected := 30 * CHASE_STEP
	var ok := away == "" and absf(moved - expected) <= 1.0 and s.facing == 1
	var hint := ""
	if absf(moved) < 0.001:
		hint = "On flat ground the scorpion did not move at all, so it found no ground ahead where there is ground. Does the ray cross the ground line, from above it to below it, and does it look for the World layer (WORLD_LAYER)?"
	elif s.facing != 1:
		hint = "It does not face Rudy, who stands to its right."
	else:
		hint = "On flat ground the scorpion should take a full step toward Rudy on every tick (260 px/s, about 4.33 px a tick), but it moved %.1f px in 30 ticks instead of about %.0f. Does the probe find the ground under the scorpion's front wherever there is some?" % [moved, expected]
	check("E3.1", ok, "on flat ground it moves toward Rudy at 260 px/s, facing him",
			"moved %+.1f px in 30 ticks (expected %+.1f +- 1), facing %s%s" % [moved, expected, "right" if s.facing == 1 else "left", away], hint)
	return true


## E3.2 and E3.3.
func _gap() -> void:
	var s := scorpion()
	var r := rudy()
	var west := scene.get_node("WestGround") as GroundBlock
	var east := scene.get_node("EastGround") as GroundBlock
	var edge := west.position.x + west.size.x
	var far_side := east.position.x
	if s.state != Scorpion.State.CHASING or not r.is_in_play() or r.global_position.x >= edge:
		abort("e3_gap.tscn should start with the scorpion CHASING and Rudy in play, both west of the gap")
		return
	var half := half_width(s)
	var start_front := s.global_position.x + s.facing * half
	print("GAP: the ground ends at x %.0f and starts again at x %.0f; the scorpion's front is %.0f px ahead of its origin" % [edge, far_side, half])
	print("INPUT: D held; Space when Rudy is within 40 px of the edge; D released once he has landed past the gap")
	key(KEY_D, true)
	var jumped := false
	var space_down := false
	var land_tick := -1
	var max_front := -INF
	var first_past := ""
	var off_ground := ""
	for i in 300:
		if not jumped and r.is_on_floor() and r.global_position.x >= edge - 40.0:
			key(KEY_SPACE, true)
			space_down = true
			jumped = true
			print("INPUT: Space on tick %d, Rudy at x %.1f" % [tick + 1, r.global_position.x])
		elif space_down and not r.is_on_floor():
			key(KEY_SPACE, false)
			space_down = false
		await step()
		var front := s.global_position.x + s.facing * half
		max_front = maxf(max_front, front)
		if first_past == "" and front > edge + 0.001:
			first_past = "on tick %d its front was at x %.1f, %.1f px past the edge" % [tick, front, front - edge]
		if off_ground == "" and absf(s.global_position.y - GROUND_Y) > 0.001:
			off_ground = "on tick %d its feet were at y %.1f" % [tick, s.global_position.y]
		if land_tick < 0 and jumped and r.is_on_floor() and r.global_position.x > far_side:
			land_tick = tick
			key(KEY_D, false)
			print("INPUT: D released on tick %d, Rudy landed at x %.1f" % [tick, r.global_position.x])
		if land_tick >= 0 and tick >= land_tick + 60:
			break
	key(KEY_D, false)
	if space_down:
		key(KEY_SPACE, false)
	if land_tick < 0:
		abort("Rudy did not land past the gap, so the check could not watch the scorpion at the edge")
		return
	var end_front := s.global_position.x + s.facing * half
	var ok2 := first_past == "" and off_ground == ""
	var measured2 := "front at most x %.2f, edge at x %.0f; feet on the ground line (y %.0f) on every tick" % [max_front, edge, GROUND_Y]
	var hint2 := ""
	if first_past != "":
		measured2 = "%s; it went on to x %.1f" % [first_past, max_front]
		hint2 = "The scorpion chased past the edge of the gap. Check whether the ray probes in front of the character, and whether its result is read before this tick's horizontal move is applied."
	elif off_ground != "":
		measured2 = off_ground
		hint2 = "The scorpion left the ground line; the ground is at y %.0f. It only ever moves along x: at a gap it stops." % GROUND_Y
	check("E3.2", ok2, "while Rudy jumps the gap, its front never passes the edge and its feet stay on the ground line", measured2, hint2)

	var near := end_front <= edge + 0.001 and end_front >= edge - LEDGE_SLACK
	var faces := s.facing == (1 if r.global_position.x > s.global_position.x else -1)
	var chasing := s.state == Scorpion.State.CHASING
	var where := "%.2f px before the edge" % (edge - end_front) if end_front <= edge else "%.2f px past the edge" % (end_front - edge)
	var measured3 := "60 ticks after Rudy landed: front at x %.2f, %s; %s, facing %s; Rudy at x %.0f, %.0f px away" % [
			end_front, where, state_name(s), "right" if s.facing == 1 else "left", r.global_position.x,
			s.global_position.distance_to(r.global_position)]
	var hint3 := ""
	if end_front > edge + 0.001:
		hint3 = "It did not stop at the edge: its front ended past it (see E3.2)."
	elif absf(end_front - start_front) < 0.001:
		hint3 = "It never moved in the gap scene, so it never reached the edge; see E3.1."
	elif not near:
		hint3 = "It stopped %.1f px short of the edge; its front should stop within %.0f px of it. Is the probe looking farther ahead than where this tick's step would put the front?" % [edge - end_front, LEDGE_SLACK]
	elif not faces:
		hint3 = "It does not face Rudy, who is across the gap. While it waits at the edge it should still face him."
	elif not chasing:
		hint3 = "It is %s. Rudy is within 450 px across the gap, so it should still be CHASING, waiting at the edge." % state_name(s)
	check("E3.3", near and faces and chasing, "it waits at the edge: front within 10 px of it, still CHASING, facing Rudy", measured3, hint3)
