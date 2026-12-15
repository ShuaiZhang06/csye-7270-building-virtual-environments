extends "res://tests/save_test.gd"
## A round trip across two processes, part 2 of 2. Run 2a. Run after
## test_save_round_trip_write.tscn, in a new process. It reads the file that
## part 1 left, as a fixture, and prints its SHA-256 to compare with part 1's.


func _ready() -> void:
	dir = scratch_root() + "/save-tests/round-trip"
	var p := dir + "/progress.json"
	var before := sha(p)
	print("FIXTURE: %s, left by test_save_round_trip_write, sha256 %s: %s" % [p, before, text_of(p).c_escape()])
	Progress.use_path(p)
	var st := Progress.load_progress()
	check("RT2", "a new process loads level_1's best as exactly 759 / 60, and nothing else",
		st == Progress.Load.LOADED and Progress.is_completed(LEVEL_1) and Progress.best_seconds(LEVEL_1) == 759 / TICKS_PER_S and not Progress.is_completed(DUNES),
		"loaded %s, best %s" % [load_name(st), Progress.best_seconds(LEVEL_1)])
	check("RT3", "loading changed nothing on disk", sha(p) == before and not FileAccess.file_exists(p + ".tmp"), "sha256 %s" % sha(p))
	finish()
