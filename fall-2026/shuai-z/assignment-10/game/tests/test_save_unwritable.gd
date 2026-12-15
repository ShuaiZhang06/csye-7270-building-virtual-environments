extends "res://tests/save_test.gd"
## Failed writes (CHANGE-BRIEF.md S7, S8). Run 2a. No permission changes and
## no processes: each failure is the file system's own answer.
##   ./scripts/run-test.sh test_save_unwritable.tscn 60
## UW1 S8: the save folder does not exist, and the module never makes a
##     folder, so opening the temporary file fails.
## UW2 the temporary file's name is taken by a non-empty folder, so opening it
##     for writing fails; the old progress.json must be unchanged.
## UW3 progress.json is itself a non-empty folder: the temporary file is
##     written, then the rename fails, since a file cannot replace a folder;
##     the temporary file must be removed.
## Each: S7's line, no regular file at .tmp, progress in memory unchanged.

const GOOD := "{\"version\": 1, \"format\": \"walker-rudy.progress\", \"levels\": {\"level_1\": {\"best_seconds\": 12.65}}}"


func _ready() -> void:
	var root := setup_dir("unwritable")

	var p := root + "/no_such_folder/progress.json"
	print("FIXTURE: save path %s, whose folder does not exist" % p)
	Progress.use_path(p)
	var st := Progress.load_progress()
	var r := Progress.record(LEVEL_1, 759)
	check("UW1", "S8: into a folder that does not exist, the save fails with S7's line, writes nothing and keeps memory",
		r == Progress.Save.FAILED and Progress.save_warning == SAVE_FAILED_TEXT and not Progress.is_completed(LEVEL_1) and not DirAccess.dir_exists_absolute(root + "/no_such_folder") and not FileAccess.file_exists(p + ".tmp"),
		"loaded %s, record %s, warning \"%s\", folder made %s" % [load_name(st), save_name(r), Progress.save_warning, DirAccess.dir_exists_absolute(root + "/no_such_folder")])

	p = root + "/u2/progress.json"
	make_dir(root + "/u2")
	write_fixture(p, GOOD)
	make_dir(p + ".tmp")
	write_fixture(p + ".tmp/keep.txt", "keep")
	var before := sha(p)
	Progress.use_path(p)
	st = Progress.load_progress()
	r = Progress.record(LEVEL_1, 600)
	check("UW2", "with .tmp taken by a folder, a faster save fails: S7's line, progress.json byte for byte, memory still 12.65",
		st == Progress.Load.LOADED and r == Progress.Save.FAILED and Progress.save_warning == SAVE_FAILED_TEXT and sha(p) == before and Progress.best_seconds(LEVEL_1) == 12.65 and not is_regular_file(p + ".tmp") and text_of(p + ".tmp/keep.txt") == "keep",
		"loaded %s, record %s, warning \"%s\", sha256 same %s, best %s, keep.txt intact %s" % [load_name(st), save_name(r), Progress.save_warning, sha(p) == before, Progress.best_seconds(LEVEL_1), text_of(p + ".tmp/keep.txt") == "keep"])

	p = root + "/u3/progress.json"
	make_dir(p)
	write_fixture(p + "/keep.txt", "keep")
	Progress.use_path(p)
	st = Progress.load_progress()
	r = Progress.record(LEVEL_1, 759)
	check("UW3", "when the rename fails, the written .tmp is removed: S7's line, no .tmp, memory unchanged",
		r == Progress.Save.FAILED and Progress.save_warning == SAVE_FAILED_TEXT and not FileAccess.file_exists(p + ".tmp") and not Progress.is_completed(LEVEL_1) and DirAccess.dir_exists_absolute(p) and text_of(p + "/keep.txt") == "keep",
		"loaded %s, record %s, warning \"%s\", tmp %s, files in u3 %s" % [load_name(st), save_name(r), Progress.save_warning, FileAccess.file_exists(p + ".tmp"), str(DirAccess.get_files_at(root + "/u3"))])
	finish()
