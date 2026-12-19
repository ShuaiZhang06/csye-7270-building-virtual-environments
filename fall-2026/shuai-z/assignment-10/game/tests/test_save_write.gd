extends "res://tests/save_test.gd"
## Writing (CHANGE-BRIEF.md S2, S3 (4), S5, S7, S10). Run 2a.
##   ./scripts/run-test.sh test_save_write.tscn 60
## WR1 an unknown level id is kept and written back unchanged; WR2 a first
## completion writes S2's object with ticks / 60; WR3 a slower or equal time
## writes nothing; WR4 a faster one replaces it; WR5 a corrupt file is
## replaced by the next save; WR6 an id not in the level list is refused.
## The Level 2 session (CHANGE-BRIEF.md Revision 6, R6.5) changed WR1's fixture
## id from level_2, which is now in the list, to level_9, the id the other
## tests use for a level not in the list (LV2, WR6, TM9). Its expected values
## are unchanged.
## Revision 14 (CHANGE-BRIEF.md, R14.6) changed WR1's recorded id from dunes,
## which left the level list, to giant_wood, Level 3's id: a record of an id not
## in the list is refused (WR6), so WR1 needs one that is in it. Its expected
## values are unchanged: level_9 and level_1 kept, the new entry beside them,
## three entries. Changed by Claude Code (Claude Opus 5.5) in that session.

const LEVEL_3_ID := "giant_wood" ## Level 3's id in the level list (R14.2, J2)
const WITH_LEVEL_9 := "{\"version\": 1, \"format\": \"walker-rudy.progress\", \"levels\": {\"level_1\": {\"best_seconds\": 12.65}, \"level_9\": {\"best_seconds\": 30.5, \"beetles\": 4}}}"


func _ready() -> void:
	var p := setup_dir("write") + "/progress.json"
	var tmp := p + ".tmp"

	write_fixture(p, WITH_LEVEL_9)
	var fixture_levels: Dictionary = JSON.parse_string(WITH_LEVEL_9)["levels"]
	Progress.use_path(p)
	var st := Progress.load_progress()
	var r := Progress.record(LEVEL_3_ID, 1200)
	var data: Variant = parsed(p)
	var levels: Dictionary = data["levels"] if data is Dictionary and data.get("levels") is Dictionary else {}
	print("WRITTEN: top-level keys %s; %s" % [str(data.keys()) if data is Dictionary else "-", text_of(p).c_escape()])
	check("WR1", "level_9, not in the list, is kept and written back unchanged beside level_1 and the new giant_wood",
		st == Progress.Load.LOADED and r == Progress.Save.WRITTEN and levels.get("level_9") == fixture_levels["level_9"] and levels.get("level_1") == fixture_levels["level_1"] and levels.get(LEVEL_3_ID, {}).get("best_seconds") == 1200 / TICKS_PER_S and levels.size() == 3 and not FileAccess.file_exists(tmp),
		"loaded %s, record %s, levels %s, tmp %s" % [load_name(st), save_name(r), str(levels), FileAccess.file_exists(tmp)])

	p = setup_dir("write-first") + "/progress.json"
	tmp = p + ".tmp"
	print("FIXTURE: no file at %s" % p)
	Progress.use_path(p)
	st = Progress.load_progress()
	r = Progress.record(LEVEL_1, 759)
	data = parsed(p)
	var shape_ok: bool = data is Dictionary and data.get("version") == 1 and data.get("format") == FORMAT and data.get("levels") is Dictionary and data["levels"].size() == 1 and data["levels"].get("level_1", {}).get("best_seconds") == 759 / TICKS_PER_S
	print("WRITTEN: %s" % text_of(p).c_escape())
	check("WR2", "a first completion in 759 ticks writes S2's object, level_1 best exactly 759 / 60, and leaves no .tmp",
		st == Progress.Load.MISSING and r == Progress.Save.WRITTEN and shape_ok and Progress.best_seconds(LEVEL_1) == 759 / TICKS_PER_S and not FileAccess.file_exists(tmp) and DirAccess.get_files_at(dir) == PackedStringArray(["progress.json"]),
		"record %s, file best %s, memory best %s, files %s" % [save_name(r), str(data["levels"]["level_1"]["best_seconds"]) if shape_ok else "-", Progress.best_seconds(LEVEL_1), str(DirAccess.get_files_at(dir))])

	var before := sha(p)
	var slower := Progress.record(LEVEL_1, 800)
	var same := Progress.record(LEVEL_1, 759)
	check("WR3", "a slower (800) or equal (759) time writes nothing",
		slower == Progress.Save.NOT_BETTER and same == Progress.Save.NOT_BETTER and sha(p) == before and Progress.best_seconds(LEVEL_1) == 759 / TICKS_PER_S and not FileAccess.file_exists(tmp),
		"record %s, %s; sha256 same %s" % [save_name(slower), save_name(same), sha(p) == before])

	var faster := Progress.record(LEVEL_1, 700)
	data = parsed(p)
	var file_best: Variant = data["levels"]["level_1"]["best_seconds"] if data is Dictionary else null
	check("WR4", "a faster time (700 ticks) replaces the best with exactly 700 / 60",
		faster == Progress.Save.WRITTEN and file_best == 700 / TICKS_PER_S and Progress.best_seconds(LEVEL_1) == 700 / TICKS_PER_S and not FileAccess.file_exists(tmp),
		"record %s, file best %s, memory best %s" % [save_name(faster), str(file_best), Progress.best_seconds(LEVEL_1)])

	p = setup_dir("write-corrupt") + "/progress.json"
	write_fixture(p, "not json at all")
	Progress.use_path(p)
	st = Progress.load_progress()
	r = Progress.record(LEVEL_1, 759)
	data = parsed(p)
	check("WR5", "S5: a corrupt file is replaced by the next save, with a valid file",
		st == Progress.Load.CORRUPT and r == Progress.Save.WRITTEN and data is Dictionary and data.get("format") == FORMAT and data["levels"]["level_1"]["best_seconds"] == 759 / TICKS_PER_S,
		"loaded %s, record %s, now %s" % [load_name(st), save_name(r), text_of(p).c_escape()])

	before = sha(p)
	r = Progress.record("level_9", 100)
	check("WR6", "an id not in the level list is not recorded", r != Progress.Save.WRITTEN and sha(p) == before,
		"record %s" % save_name(r))
	finish()
