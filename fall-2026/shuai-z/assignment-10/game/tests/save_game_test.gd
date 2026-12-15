extends "res://tests/scorpion_rule_test.gd"
## The shared base of Run 2b's save tests: saving through the real game
## (CHANGE-BRIEF.md S5-S7, S10, F2, F8). It extends the scorpion rule tests'
## base, so it runs the real Main at --fixed-fps 60 and drives Rudy only with
## key events; every placement of Rudy is a printed fixture.
##
## Rules every 2b save test keeps (the test contract, section 2):
## - It sets the save path itself, with Progress.use_path(), to a folder under
##   ../scratch-home/save-tests/, worked out from res://, and prints it as a
##   FIXTURE. Every file it writes as a starting point is a fixture too.
## - A level is completed only through the real game: a placement fixture,
##   then D held until Main's state is COMPLETE.
## - The expected time is the ticks the test counts itself, divided by 60
##   (S10): one count per physics tick on which the running Main is in play
##   (PLAYING, or DYING through a death). It never reads Main's own counter.
## - It reads the file (bytes, SHA-256, parsed JSON), Progress's public state,
##   the HUD's visible labels, Main.state and get_tree().paused.

const NEAR_PORTAL_1 := Vector2(6900, 840) ## 300 px left of Level 1's circle (test_level_flow_pin's fixture)
const NEAR_PORTAL_DUNES := Vector2(4500, 840) ## the stretch: past the gap, 300 px left of its circle
## CHANGE-BRIEF.md section 3, copied from the brief, never from progress.gd.
const FORMAT := "walker-rudy.progress" ## S2
const CORRUPT_TEXT := "Saved progress could not be read. It will be replaced when you next finish a level." ## S5
const NEWER_TEXT := "Saved progress is from a newer version. This session will not be saved." ## S6
const SAVE_FAILED_TEXT := "Progress could not be saved." ## S7

var ticks := 0 ## physics ticks this test counted with the running Main in play
var dir := ""


func _physics_process(_delta: float) -> void:
	if main != null and is_instance_valid(main) and main.is_inside_tree() and main.is_node_ready() \
			and (main.state == Main.State.PLAYING or main.state == Main.State.DYING):
		ticks += 1


# --- Files ---

func scratch_root() -> String:
	return ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().get_base_dir() + "/scratch-home"


func setup_dir(name: String) -> String:
	dir = scratch_root() + "/save-tests/" + name
	if DirAccess.dir_exists_absolute(dir):
		wipe(dir)
	var err := DirAccess.make_dir_recursive_absolute(dir)
	print("FIXTURE: test folder %s, emptied (make: error %d); HOME is %s" % [dir, err, OS.get_environment("HOME")])
	return dir


func wipe(path: String) -> void:
	if not path.begins_with(scratch_root() + "/save-tests/"):
		push_error("save_game_test.wipe refused %s" % path)
		return
	var d := DirAccess.open(path)
	if d == null:
		return
	d.include_hidden = true
	for f in d.get_files():
		DirAccess.remove_absolute(path + "/" + f)
	for sub in d.get_directories():
		wipe(path + "/" + sub)
		DirAccess.remove_absolute(path + "/" + sub)


func write_fixture(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("FIXTURE ERROR: cannot write %s (error %d)" % [path, FileAccess.get_open_error()])
		return
	f.store_string(text)
	f.close()
	print("FIXTURE: %s, %d bytes, sha256 %s: %s" % [path, text.to_utf8_buffer().size(), sha(path), text.c_escape()])


## Sets the save path and loads it, as the game's launch would; prints it.
func use_save(path: String) -> int:
	Progress.use_path(path)
	var st := Progress.load_progress()
	print("FIXTURE: save path %s; Progress.load_progress() -> %s" % [path, Progress.Load.keys()[st]])
	return st


func sha(path: String) -> String:
	if not FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path):
		return "(no file)"
	return FileAccess.get_sha256(path)


func text_of(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path)


## The best_seconds the file holds for a level id, or null.
func file_best(path: String, id: String) -> Variant:
	var json := JSON.new()
	if json.parse(text_of(path)) != OK or not json.data is Dictionary:
		return null
	var levels: Variant = json.data.get("levels")
	if not levels is Dictionary or not levels.get(id) is Dictionary:
		return null
	return levels[id].get("best_seconds")


# --- The game ---

## A fixture near a circle, then D held until the level is complete.
func to_circle(at: Vector2, where: String) -> bool:
	place(at, "300 px left of %s's teleport circle" % where)
	if not await hold_until(KEY_D, func() -> bool: return main.state == Main.State.COMPLETE, 120):
		abort("Rudy did not reach %s's circle (at %s)" % [where, rudy().global_position])
		return false
	return true


func wait_for_card() -> bool:
	if not await until(func() -> bool: return hud().is_showing_end_card(), 300):
		abort("the end card did not show")
		return false
	await wait(2)
	return true


## The texts of the title's visible labels.
func title_lines() -> Array[String]:
	var out: Array[String] = []
	for child in main.get_node("Hud/Title").get_children():
		if child is Label and child.visible:
			out.append(child.text)
	return out
