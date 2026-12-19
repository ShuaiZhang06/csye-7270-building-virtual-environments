extends "res://tests/menu_test.gd"
## The end-card chain (CHANGE-BRIEF.md D4, M6; Revision 2, decisions D, E and
## F). Run 3b.
##   HOME=../scratch-home ./scripts/run-test.sh test_menu_end_card.tscn 60
## EC2 M6, F: a first completion of Level 1 shows "Level complete", "Time T s ·
##     Best T s · New best" and "Press Enter to go on", T being the test's own
##     counted ticks / 60 with two decimals; the file holds that best;
## EC1 D4: Enter on Level 1's card goes on to Level 2, as R13.6 arrives after
##     go_on: a new Main in play, no title, 3 hearts, no gear, every enemy and
##     the health pack at its start (level_2_fresh());
## EC4 D4, M6: Level 3's card ends "Press Enter to go on" (Revisions 11 and
##     14), and Enter there goes on to Level 4: in play, no title, 3 hearts, no
##     gear, every archer and pirate goblin at its start (level_4_fresh());
## EC3 F: a slower second run of Level 1 shows "Time T2 s · Best T1 s", with
##     no "New best", and the file keeps T1;
## EC5 go_on: → on Level 1's card still goes on to Level 2, in play;
## EC6 F, the cases where Progress saved nothing:
##     EC6.1 no save path (S9): "Time T s" alone;
##     EC6.2 a newer file (S6): "Time T s" alone, the file unchanged;
##     EC6.3 a failed write over an older best (S7): "Time T s · Best 12.65 s",
##           no "New best", and S7's line last;
##     EC6.4 a failed write with no best (S7, S8): "Time T s", S7's line last.
## Expected strings are copied from Revision 2, decision F; every time comes
## from ticks this test counts itself (save_game_test.gd).
## The Level 2 session (CHANGE-BRIEF.md Revision 6, R6.5) re-pinned EC1 and EC5
## from the dunes to Level 2, which now follows Level 1 in the list. EC4 is
## unchanged: a fixture before it carries Rudy to Level 2's circle, resets the
## tick count, and Enter on Level 2's card goes on to the dunes.
## The Level 3 session (CHANGE-BRIEF.md Revision 9, R9.5) gave EC4's fixture
## one more card: Giant Wood now follows Level 2, so Enter on Level 2's card
## goes on to Giant Wood (the test aborts, named, if it does not), the fixture
## carries Rudy to Giant Wood's circle (NEAR_PORTAL_GW), resets the tick count,
## and Enter on Giant Wood's card goes on to the dunes. EC4, EC3, EC5 and
## EC6.1-EC6.4 are unchanged.
## The Level 4 session (CHANGE-BRIEF.md Revision 11, R11.5) re-pinned EC4:
## Level 4 now follows the dunes, so the dunes' card ends "Press Enter to go
## on", and Enter there goes on to Level 4, arriving fresh. Before, it ended
## "Press Enter to return to the title", and Enter gave the title over Level 1
## with both static variables reset and New journey focused; that rule is now
## checked on whichever level is last by the walk test's LW4 and LW5, and the
## static variables after Title by TP6 (R11.5, "What this gives up"). Since
## Enter no longer gives the title, a printed fixture after EC4 starts a fresh
## Main on the title over Level 1, as a new start of the game would, for EC3,
## EC5 and EC6.1-EC6.4, which are unchanged.
## The Revision 14 session (CHANGE-BRIEF.md Revision 14, R14.6) re-pinned EC4:
## Level 3 is one level now, Giant Wood to the dunes, and the dunes left the
## list. EC4 reads Level 3's card, reached from NEAR_PORTAL_GW, now 300 px left
## of its circle at 12460, and Enter there goes on to Level 4, as before. Its
## fixture is one card shorter: Level 2's card, then Level 3, with the tick
## count reset on that Enter. The expected values (a middle level's lines, and
## Level 4 arriving fresh) are unchanged. NEAR_PORTAL_DUNES is no longer used.

const GO_ON_LINE := "Press Enter to go on" ## F, line 3
const TO_TITLE_LINE := "Press Enter to return to the title" ## F, line 3 on the last level
const OLDER_BEST := 12.65 ## EC6.3's fixture best, written below
const V2 := "{\"version\": 2, \"format\": \"walker-rudy.progress.v2\", \"levels\": {\"level_9\": {\"best_seconds\": 3.5}}, \"settings\": {\"music\": 0.5}}"


## The tick count follows the Main that runs: after Enter on a card reloads the
## scene, the new Main is the current scene before follow_reload() hands it to
## `main`, and its first ticks in play must count too. (save_game_test.gd
## counts only `main`, which is right when no reload happens mid-count.)
func _physics_process(_delta: float) -> void:
	var n: Node = get_tree().current_scene
	if n == null or not is_instance_valid(n) or not n is Main:
		n = main
	if n != null and is_instance_valid(n) and n.is_inside_tree() and n.is_node_ready() \
			and ((n as Main).state == Main.State.PLAYING or (n as Main).state == Main.State.DYING):
		ticks += 1


## F's time line, from the brief's form "Time 0.95 s · Best 0.95 s · New best".
func time_line(t_ticks: int, best: Variant, new_best: bool) -> String:
	var s := "Time %.2f s" % (t_ticks / 60.0)
	if best != null:
		s += " · Best %.2f s" % float(best)
	if new_best:
		s += " · New best"
	return s


## A completion of Level 1 from a fresh Main in play, after `wait_first` counted
## ticks; returns the ticks counted, or -1 after an abort.
func complete_level_1(wait_first: int) -> int:
	ticks = 0
	await fresh_main(LEVEL_1, false)
	print("FIXTURE: Main on Level 1, in play (title_shown true)")
	if wait_first > 0:
		await until(func() -> bool: return ticks >= wait_first, wait_first + 30)
	if not await to_circle(NEAR_PORTAL_1, "Level 1"):
		return -1
	var t := ticks
	if not await wait_for_card():
		return -1
	print("COUNTED: %d ticks in play" % t)
	return t


func _ready() -> void:
	# EC6.1 first, while no test has set a save path in this process (S9).
	print("FIXTURE: no save path set; Progress.saving_enabled() %s" % Progress.saving_enabled())
	var t := await complete_level_1(0)
	if t < 0:
		return
	var lines := card_lines()
	var ec6_1 := lines == ["Level complete", time_line(t, null, false), GO_ON_LINE]
	var ec6_1_seen := "no path, %d ticks: %s" % [t, str(lines)]

	# EC2: a first completion with a save path.
	var path := setup_dir("menu-end-card") + "/progress.json"
	use_save(path)
	var t1 := await complete_level_1(0)
	if t1 < 0:
		return
	lines = card_lines()
	check("EC2", lines == ["Level complete", time_line(t1, t1 / 60.0, true), GO_ON_LINE] and file_best(path, "level_1") == t1 / 60.0,
			"a first completion of Level 1 shows Level complete, its time and best with New best, and Press Enter to go on",
			"%d ticks; card %s; file best %s" % [t1, str(lines), str(file_best(path, "level_1"))],
			"M6, decision F")

	# EC1: Enter on Level 1's card.
	var old_id := main.get_instance_id()
	ticks = 0
	if not await accept(KEY_ENTER, "(none)"):
		abort("something was focused on Level 1's card")
		return
	if not await follow_reload(old_id, 30):
		abort("Enter on Level 1's card started no new Main")
		return
	await wait(2)
	var fresh := level_2_fresh() if level_file() == LEVEL_2 else "not Level 2"
	check("EC1", level_file() == LEVEL_2 and Main.level_path == LEVEL_2 and main.state == Main.State.PLAYING and mode_name() == "PLAY"
			and not hud().is_showing_title() and rudy().hearts == 3 and rudy().gear == Rudy.Gear.NONE
			and fresh == LEVEL_2_FRESH,
			"Enter on Level 1's card goes on to Level 2, in play: no title, 3 hearts, no gear, every enemy and the health pack at its start",
			"level %s, state %s, Rudy %s, title %s, hearts %d, gear %s; %s" % [level_file(), state_name(), mode_name(),
				hud().is_showing_title(), rudy().hearts, Rudy.Gear.keys()[rudy().gear], fresh],
			"D4: Enter goes to the next level in the list")

	# Fixture (Revision 6; Revision 14, R14.6): to Level 3 as a player now goes,
	# through Level 2's card. The tick count restarts for Level 3.
	if not await to_circle(NEAR_PORTAL_2, "Level 2"):
		return
	if not await wait_for_card():
		return
	old_id = main.get_instance_id()
	ticks = 0
	if not await accept(KEY_ENTER, "(none)"):
		abort("something was focused on Level 2's card")
		return
	if not await follow_reload(old_id, 30):
		abort("Enter on Level 2's card started no new Main")
		return
	await wait(2)
	if level_file() != GIANT_WOOD:
		abort("Enter on Level 2's card did not go on to Level 3 (level %s)" % level_file())
		return
	print("FIXTURE: Level 2's card reached from 300 px left of its circle; Enter on it went on to %s; tick count reset" % level_file())

	# EC4: Level 3's card, a middle level's (Revisions 11 and 14).
	if not await to_circle(NEAR_PORTAL_GW, "Level 3"):
		return
	var td := ticks
	if not await wait_for_card():
		return
	var level_3_lines := card_lines()
	old_id = main.get_instance_id()
	if not await accept(KEY_ENTER, "(none)"):
		abort("something was focused on Level 3's card")
		return
	if not await follow_reload(old_id, 30):
		abort("Enter on Level 3's card started no new Main")
		return
	await wait(2)
	# Read Level 4's things only on Level 4, so a wrong level fails the check, named.
	var fresh4 := level_4_fresh() if level_file() == LEVEL_4 else "not Level 4"
	check("EC4", level_3_lines == ["Level complete", time_line(td, td / 60.0, true), GO_ON_LINE]
			and level_file() == LEVEL_4 and Main.level_path == LEVEL_4 and Main.title_shown and main.state == Main.State.PLAYING
			and not hud().is_showing_title() and rudy().hearts == 3 and rudy().gear == Rudy.Gear.NONE and fresh4 == LEVEL_4_FRESH,
			"Level 3's card says Press Enter to go on, and Enter there goes on to Level 4, in play with no title, 3 hearts, no gear, everything fresh",
			"%d ticks; card %s; then level %s (level_path \"%s\", title_shown %s), state %s, title %s, hearts %d, gear %s; %s" % [td,
				str(level_3_lines), level_file(), Main.level_path, Main.title_shown, state_name(), hud().is_showing_title(),
				rudy().hearts, Rudy.Gear.keys()[rudy().gear], fresh4],
			"D4, M6; Revisions 11 and 14: Level 4 follows Level 3")

	# Fixture (Revision 11, R11.5): a new start of the game, on the title over
	# Level 1, for EC3 and the checks after it.
	await fresh_main(LEVEL_1, true)
	await wait(2)
	print("FIXTURE: a fresh Main on the title over Level 1 (Main.level_path \"%s\", title_shown %s), as a new start of the game, for EC3, EC5 and EC6" % [
		Main.level_path, Main.title_shown])

	# EC3: New journey, then a slower run of Level 1.
	var main_id := main.get_instance_id()
	ticks = 0
	if not await accept(KEY_ENTER, "New journey"):
		abort("New journey did not have the focus")
		return
	await until(func() -> bool: return main.state == Main.State.PLAYING, 10)
	if not same_main(main_id):
		abort("New journey did not start play on the same Main")
		return
	await until(func() -> bool: return ticks >= t1 + 60, t1 + 120)
	if not await to_circle(NEAR_PORTAL_1, "Level 1"):
		return
	var t2 := ticks
	if not await wait_for_card():
		return
	lines = card_lines()
	check("EC3", t2 > t1 and lines == ["Level complete", time_line(t2, t1 / 60.0, false), GO_ON_LINE] and file_best(path, "level_1") == t1 / 60.0,
			"a slower second run of Level 1 shows its time and the first best, with no New best; the file keeps the first best",
			"%d ticks after %d; card %s; file best %s" % [t2, t1, str(lines), str(file_best(path, "level_1"))],
			"decision F: New best only when record() wrote")

	# EC5: go_on on Level 1's card.
	old_id = main.get_instance_id()
	print("INPUT: → on Level 1's card")
	await press_once(KEY_RIGHT)
	if not await follow_reload(old_id, 30):
		check("EC5", false, "→ on Level 1's card goes on to Level 2", "no new Main within 30 frames", "R13: go_on")
	else:
		await wait(2)
		check("EC5", level_file() == LEVEL_2 and main.state == Main.State.PLAYING and not hud().is_showing_title() and rudy().hearts == 3,
				"→ (go_on) on Level 1's card still goes on to Level 2, in play",
				"level %s, state %s, title %s, hearts %d" % [level_file(), state_name(), hud().is_showing_title(), rudy().hearts],
				"Assignment 9, R13: go_on, its destination from the level list")

	# EC6.2: a newer file.
	var pn := setup_dir("menu-end-card-newer") + "/progress.json"
	write_fixture(pn, V2)
	var before := sha(pn)
	use_save(pn)
	var tn := await complete_level_1(0)
	if tn < 0:
		return
	lines = card_lines()
	var ec6_2 := lines == ["Level complete", time_line(tn, null, false), GO_ON_LINE] and sha(pn) == before
	var ec6_2_seen := "newer, %d ticks: %s, sha256 %s -> %s" % [tn, str(lines), before, sha(pn)]

	# EC6.3: a failed write over an older best. A folder named progress.json.tmp
	# makes the temporary file impossible to open.
	var pf := setup_dir("menu-end-card-failed") + "/progress.json"
	write_fixture(pf, "{\"version\": 1, \"format\": \"%s\", \"levels\": {\"level_1\": {\"best_seconds\": %s}}}" % [FORMAT, OLDER_BEST])
	var made := DirAccess.make_dir_absolute(pf + ".tmp")
	print("FIXTURE: a folder at %s.tmp (make: error %d), so the write fails" % [pf, made])
	var before_f := sha(pf)
	use_save(pf)
	var tf := await complete_level_1(0)
	if tf < 0:
		return
	lines = card_lines()
	var ec6_3 := lines == ["Level complete", time_line(tf, OLDER_BEST, false), GO_ON_LINE, SAVE_FAILED_TEXT] and sha(pf) == before_f
	var ec6_3_seen := "failed over a best, %d ticks: %s, sha256 %s -> %s" % [tf, str(lines), before_f, sha(pf)]

	# EC6.4: a failed write with no best: a folder that does not exist.
	var pu := setup_dir("menu-end-card-unwritable") + "/no_such_folder/progress.json"
	use_save(pu)
	var tu := await complete_level_1(0)
	if tu < 0:
		return
	lines = card_lines()
	var ec6_4 := lines == ["Level complete", time_line(tu, null, false), GO_ON_LINE, SAVE_FAILED_TEXT] and not FileAccess.file_exists(pu)
	var ec6_4_seen := "failed with no best, %d ticks: %s" % [tu, str(lines)]

	check("EC6.1", ec6_1, "with no save path, the card's time line is the time alone", ec6_1_seen, "F: no path (S9)")
	check("EC6.2", ec6_2, "with a newer file, the time line is the time alone, and the file is unchanged", ec6_2_seen, "F: newer file (S6)")
	check("EC6.3", ec6_3, "a failed write over an older best shows the time and the older best, no New best, and S7's line last", ec6_3_seen, "F: failed write (S7)")
	check("EC6.4", ec6_4, "a failed write with no best shows the time alone, and S7's line last", ec6_4_seen, "F: failed write (S7, S8)")
	finish()
