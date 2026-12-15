extends "res://tests/save_test.gd"
## S9 in code: a run that did not start from the main scene loads and saves
## nothing unless a test has set a path. Run 2a. Scratch HOME only:
##   HOME=<...>/scratch-home ./scripts/run-test.sh test_save_guard.tscn 60
## It is the only test that saves without a path, so it refuses to run with
## the real HOME (GD0) before touching Progress: if the guard were broken, the
## file would land in the scratch user:// folder, where GD4 looks for it.


func _ready() -> void:
	if not home_is_scratch():
		check("GD0", "runs only under the scratch HOME", false, "HOME %s; nothing was called" % OS.get_environment("HOME"))
		finish()
		return
	await get_tree().process_frame
	await get_tree().process_frame
	var user_dir := OS.get_user_data_dir()
	print("FIXTURE: HOME %s, user data %s; no path set" % [OS.get_environment("HOME"), user_dir])
	check("GD1", "launched from a test scene, saving is off", not Progress.saving_enabled() and Progress.save_path == "", "enabled %s" % Progress.saving_enabled())
	var st := Progress.load_progress()
	check("GD2", "load_progress() loads nothing", st == Progress.Load.DISABLED and not Progress.is_completed(LEVEL_1), load_name(st))
	var r := Progress.record(LEVEL_1, 32)
	check("GD3", "record() saves nothing", r == Progress.Save.DISABLED, save_name(r))
	check("GD4", "no progress.json or .tmp in the scratch user:// folder", user_dir.begins_with(scratch_root()) and not FileAccess.file_exists(user_dir + "/progress.json") and not FileAccess.file_exists(user_dir + "/progress.json.tmp"),
		"files %s" % str(DirAccess.get_files_at(user_dir)))
	finish()
