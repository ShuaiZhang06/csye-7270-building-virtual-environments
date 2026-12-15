extends "res://tests/save_test.gd"
## F1 (CHANGE-BRIEF.md section 7): after every suite has run under the scratch
## HOME, the scratch user:// tree has no progress.json and no
## progress.json.tmp. That proves the in-code rule (S9), not only the
## backstop. Scratch HOME only; run it last:
##   HOME=<...>/scratch-home ./scripts/run-test.sh test_no_progress_anywhere.tscn 60
## It searches <scratch-home>/Library, where Godot puts user:// under that HOME
## (the HOME probe). The save tests' own files under
## <scratch-home>/save-tests/ are fixtures with explicit paths, not searched.
## It only reads.


func _ready() -> void:
	if not home_is_scratch():
		check("NP0", "runs only under the scratch HOME", false, "HOME %s" % OS.get_environment("HOME"))
		finish()
		return
	var library := scratch_root() + "/Library"
	var user_dir := OS.get_user_data_dir()
	var files := []
	_walk(library, files)
	print("FIXTURE: searched %s (user data %s); %d files" % [library, user_dir, files.size()])
	for f: String in files:
		print("  %s" % f.trim_prefix(library + "/"))
	var found := files.filter(func(f: String) -> bool: return f.get_file() == "progress.json" or f.get_file() == "progress.json.tmp")
	check("NP1", "the scratch HOME's user:// tree exists, under scratch-home", user_dir.begins_with(library + "/") and DirAccess.dir_exists_absolute(user_dir), user_dir)
	check("NP2", "no progress.json or progress.json.tmp anywhere in it", found.is_empty(), "found %s" % str(found))
	finish()


func _walk(path: String, out: Array) -> void:
	var d := DirAccess.open(path)
	if d == null:
		return
	d.include_hidden = true
	for f in d.get_files():
		out.append(path + "/" + f)
	for sub in d.get_directories():
		_walk(path + "/" + sub, out)
