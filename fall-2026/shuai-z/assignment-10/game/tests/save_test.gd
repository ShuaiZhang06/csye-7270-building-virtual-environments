extends Node
## The shared base of the save tests (Run 2a; CHANGE-BRIEF.md sections 2 and
## 3). A save test extends this file and runs as a scene at --fixed-fps 60:
##   ./scripts/run-test.sh test_save_read.tscn 60
##   HOME=<...>/scratch-home ./scripts/run-test.sh test_save_read.tscn 60
##
## Rules every save test keeps:
## - It sets the save path itself, with Progress.use_path(), to a folder under
##   ../scratch-home/save-tests/, worked out from res://, never from HOME, and
##   prints it as FIXTURE:. It never saves without a path, so it never writes
##   to the real user:// folder (S9).
## - Every file it writes as a starting point is a fixture, printed with its
##   bytes and SHA-256.
## - It calls only Progress's public functions and reads its public state:
##   last_load, load_warning, save_warning, is_completed(), best_seconds(). It
##   never calls a function whose name starts with "_", and never patches it.
## - Expected values come from the brief: S2's format, S5-S7's texts and S10's
##   ticks / 60, written here, never read from progress.gd.
## - One PASS/FAIL line per check, then a RESULT line; exit 1 on a failure.

const LEVEL_1 := "level_1"
const DUNES := "dunes"
## CHANGE-BRIEF.md section 3, copied from the brief, never from progress.gd.
const FORMAT := "walker-rudy.progress" ## S2
const CORRUPT_TEXT := "Saved progress could not be read. It will be replaced when you next finish a level." ## S5
const NEWER_TEXT := "Saved progress is from a newer version. This session will not be saved." ## S6
const SAVE_FAILED_TEXT := "Progress could not be saved." ## S7
const TICKS_PER_S := 60.0 ## S10
const REAL_TAIL := "/Library/Application Support/Godot/app_userdata/Walker Rudy" ## S1, on macOS

var dir := "" ## this test's scratch folder
var _checks := 0
var _failures := 0


## <assignment-10>/../scratch-home, from res://, so HOME does not move it.
func scratch_root() -> String:
	return ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().get_base_dir() + "/scratch-home"


func home_is_scratch() -> bool:
	return OS.get_environment("HOME").simplify_path() == scratch_root().simplify_path()


## Empties and makes this test's folder, scratch-home/save-tests/<name>.
func setup_dir(name: String) -> String:
	dir = scratch_root() + "/save-tests/" + name
	if DirAccess.dir_exists_absolute(dir):
		wipe(dir)
	var err := DirAccess.make_dir_recursive_absolute(dir)
	print("FIXTURE: test folder %s, emptied (make: error %d); HOME is %s" % [dir, err, OS.get_environment("HOME")])
	return dir


## Removes everything inside a folder under scratch-home/save-tests/, and
## refuses any other folder.
func wipe(path: String) -> void:
	if not path.begins_with(scratch_root() + "/save-tests/"):
		push_error("save_test.wipe refused %s" % path)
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


func make_dir(path: String) -> void:
	var err := DirAccess.make_dir_recursive_absolute(path)
	print("FIXTURE: folder %s made (error %d)" % [path, err])


func write_fixture(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("FIXTURE ERROR: cannot write %s (error %d)" % [path, FileAccess.get_open_error()])
		return
	f.store_string(text)
	f.close()
	print("FIXTURE: %s, %d bytes, sha256 %s: %s" % [path, text.to_utf8_buffer().size(), sha(path), text.c_escape()])


func sha(path: String) -> String:
	if not FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path):
		return "(no file)"
	return FileAccess.get_sha256(path)


func text_of(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path)


## The file parsed as JSON, or null.
func parsed(path: String) -> Variant:
	var json := JSON.new()
	if json.parse(text_of(path)) != OK:
		return null
	return json.data


func is_regular_file(path: String) -> bool:
	return FileAccess.file_exists(path) and not DirAccess.dir_exists_absolute(path)


func load_name(value: int) -> String:
	return Progress.Load.keys()[value]


func save_name(value: int) -> String:
	return Progress.Save.keys()[value]


func check(id: String, what: String, ok: bool, measured: String) -> void:
	_checks += 1
	if ok:
		print("PASS  %s %s  (%s)" % [id, what, measured])
	else:
		_failures += 1
		print("FAIL  %s %s  (%s)" % [id, what, measured])


func finish() -> void:
	if _failures == 0:
		print("RESULT PASS: %d checks, 0 failed" % _checks)
	else:
		print("RESULT FAIL: %d checks, %d failed" % [_checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)
