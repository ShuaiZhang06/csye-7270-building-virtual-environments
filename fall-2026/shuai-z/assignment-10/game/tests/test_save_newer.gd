extends "res://tests/save_test.gd"
## A newer version (CHANGE-BRIEF.md S3 (3), S6; F2). Run 2a.
##   ./scripts/run-test.sh test_save_newer.tscn 60
## NW1 version 2 with a different format, levels as an array and an unknown
## level: it is newer, not corrupt, because version is read first. NW2 saves
## to it are refused and it stays byte for byte. NW3 a version-2 file that is
## otherwise version 1's shape, with a slow best: a faster time is refused too.
## Revision 14 (CHANGE-BRIEF.md, R14.6) changed NW2's second record from dunes,
## which left the level list and so could not be written in any case, to
## giant_wood, Level 3's id, so that both records could be written but for the
## newer file. Changed by Claude Code (Claude Opus 5.5) in that session.

const LEVEL_3_ID := "giant_wood" ## Level 3's id in the level list (R14.2, J2)

const V2_ODD := "{\"version\": 2, \"format\": \"walker-rudy.progress.v2\", \"levels\": [{\"id\": \"level_9\", \"best_seconds\": 3.5}], \"settings\": {\"music\": 0.5}}"
const V2_LIKE_V1 := "{\"version\": 2.0, \"format\": \"walker-rudy.progress\", \"levels\": {\"level_1\": {\"best_seconds\": 99.0}}}"


func _ready() -> void:
	setup_dir("newer")
	var p := dir + "/progress.json"
	var tmp := p + ".tmp"

	write_fixture(p, V2_ODD)
	var before := sha(p)
	Progress.use_path(p)
	var st := Progress.load_progress()
	check("NW1", "version 2, whatever its other fields, is newer: S6's line, empty progress",
		st == Progress.Load.NEWER and Progress.load_warning == NEWER_TEXT and not Progress.is_completed(LEVEL_1),
		"loaded %s, warning \"%s\"" % [load_name(st), Progress.load_warning])
	var r1 := Progress.record(LEVEL_1, 759)
	var r2 := Progress.record(LEVEL_3_ID, 1200)
	check("NW2", "F2: two completions write nothing; the file is byte for byte the same, with no .tmp",
		r1 != Progress.Save.WRITTEN and r2 != Progress.Save.WRITTEN and sha(p) == before and not FileAccess.file_exists(tmp) and text_of(p) == V2_ODD,
		"record %s, %s; sha256 %s -> %s; tmp %s" % [save_name(r1), save_name(r2), before, sha(p), FileAccess.file_exists(tmp)])

	write_fixture(p, V2_LIKE_V1)
	before = sha(p)
	Progress.use_path(p)
	st = Progress.load_progress()
	var r3 := Progress.record(LEVEL_1, 600)
	check("NW3", "a version-2 file in version 1's shape is newer too, and a faster level_1 (10 s < 99 s) is not written",
		st == Progress.Load.NEWER and r3 != Progress.Save.WRITTEN and sha(p) == before and not FileAccess.file_exists(tmp) and Progress.best_seconds(LEVEL_1) == -1.0,
		"loaded %s, record %s, sha256 same %s, tmp %s" % [load_name(st), save_name(r3), sha(p) == before, FileAccess.file_exists(tmp)])
	finish()
