extends "res://tests/save_test.gd"
## A round trip across two processes, part 1 of 2 (CHANGE-BRIEF.md S2, S7,
## S10). Run 2a. Run this, then test_save_round_trip_read.tscn:
##   ./scripts/run-test.sh test_save_round_trip_write.tscn 60
##   ./scripts/run-test.sh test_save_round_trip_read.tscn 60
## It empties scratch-home/save-tests/round-trip, records level_1 in 759 ticks,
## and prints the file's SHA-256, which part 2 prints again.


func _ready() -> void:
	var p := setup_dir("round-trip") + "/progress.json"
	Progress.use_path(p)
	var st := Progress.load_progress()
	var r := Progress.record(LEVEL_1, 759)
	var data: Variant = parsed(p)
	print("ROUND TRIP: wrote %s, sha256 %s: %s" % [p, sha(p), text_of(p).c_escape()])
	check("RT1", "from no file, level_1 in 759 ticks is written as exactly 759 / 60",
		st == Progress.Load.MISSING and r == Progress.Save.WRITTEN and data is Dictionary and data["levels"]["level_1"]["best_seconds"] == 759 / TICKS_PER_S,
		"loaded %s, record %s" % [load_name(st), save_name(r)])
	finish()
