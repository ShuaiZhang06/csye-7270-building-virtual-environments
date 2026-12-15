extends "res://tests/save_test.gd"
## Reading (CHANGE-BRIEF.md S3, S4, S5; F3). Run 2a.
##   ./scripts/run-test.sh test_save_read.tscn 60
## RD1 a missing file; RD2.n each corrupt file; RD3 F3, a file valid but for
## its last level entry; RD4 S4, a failed load changes nothing in memory.

const HEAD := "{\"version\": 1, \"format\": \"walker-rudy.progress\", \"levels\": "
const GOOD := HEAD + "{\"level_1\": {\"best_seconds\": 12.65}}}"
const CORRUPT_CASES := [
	["not JSON", "{\"version\": 1, \"format\": "],
	["not an object", "[1, 2]"],
	["version missing", "{\"format\": \"walker-rudy.progress\", \"levels\": {\"level_1\": {\"best_seconds\": 12.65}}}"],
	["version 1.5", "{\"version\": 1.5, \"format\": \"walker-rudy.progress\", \"levels\": {}}"],
	["version \"1\"", "{\"version\": \"1\", \"format\": \"walker-rudy.progress\", \"levels\": {}}"],
	["version 0", "{\"version\": 0, \"format\": \"walker-rudy.progress\", \"levels\": {}}"],
	["version true", "{\"version\": true, \"format\": \"walker-rudy.progress\", \"levels\": {}}"],
	["wrong format", "{\"version\": 1, \"format\": \"walker-rudy.save\", \"levels\": {\"level_1\": {\"best_seconds\": 12.65}}}"],
	["format missing", "{\"version\": 1, \"levels\": {\"level_1\": {\"best_seconds\": 12.65}}}"],
	["levels missing", "{\"version\": 1, \"format\": \"walker-rudy.progress\"}"],
	["levels not an object", HEAD + "[\"level_1\"]}"],
	["entry not an object", HEAD + "{\"level_1\": 12.65}}"],
	["best_seconds missing", HEAD + "{\"level_1\": {}}}"],
	["best_seconds 0", HEAD + "{\"level_1\": {\"best_seconds\": 0}}}"],
	["best_seconds -3", HEAD + "{\"level_1\": {\"best_seconds\": -3}}}"],
	["best_seconds \"12.65\"", HEAD + "{\"level_1\": {\"best_seconds\": \"12.65\"}}}"],
	["best_seconds 1e999", HEAD + "{\"level_1\": {\"best_seconds\": 1e999}}}"],
]
const LAST_BAD := HEAD + "{\"level_1\": {\"best_seconds\": 12.65}, \"dunes\": {\"best_seconds\": -1}}}"


func _ready() -> void:
	setup_dir("read")
	var p := dir + "/progress.json"
	var tmp := p + ".tmp"

	print("FIXTURE: no file at %s" % p)
	Progress.use_path(p)
	var st := Progress.load_progress()
	check("RD1", "a missing file is empty progress: no warning, nothing written",
		st == Progress.Load.MISSING and Progress.load_warning == "" and not Progress.is_completed(LEVEL_1) and not FileAccess.file_exists(p) and not FileAccess.file_exists(tmp) and DirAccess.get_files_at(dir).is_empty(),
		"loaded %s, warning \"%s\", files in folder %s" % [load_name(st), Progress.load_warning, str(DirAccess.get_files_at(dir))])

	var n := 0
	for c: Array in CORRUPT_CASES:
		n += 1
		write_fixture(p, c[1])
		var before := sha(p)
		Progress.use_path(p)
		st = Progress.load_progress()
		var ok: bool = st == Progress.Load.CORRUPT and Progress.load_warning == CORRUPT_TEXT and not Progress.is_completed(LEVEL_1) and not Progress.is_completed(DUNES) and sha(p) == before and not FileAccess.file_exists(tmp)
		check("RD2.%d" % n, "%s is corrupt: S5's line, empty progress, the file untouched" % c[0], ok,
			"loaded %s, warning \"%s\", level_1 completed %s, sha256 same %s, tmp %s" % [load_name(st), Progress.load_warning, Progress.is_completed(LEVEL_1), sha(p) == before, FileAccess.file_exists(tmp)])

	write_fixture(p, LAST_BAD)
	var last_bad_sha := sha(p)
	Progress.use_path(p)
	st = Progress.load_progress()
	check("RD3", "F3: valid but for its last level entry, the file leaves progress empty; level_1 is not applied",
		st == Progress.Load.CORRUPT and not Progress.is_completed(LEVEL_1) and Progress.best_seconds(LEVEL_1) == -1.0 and not Progress.is_completed(DUNES) and sha(p) == last_bad_sha,
		"loaded %s, level_1 completed %s, best %s" % [load_name(st), Progress.is_completed(LEVEL_1), Progress.best_seconds(LEVEL_1)])

	write_fixture(p, GOOD)
	Progress.use_path(p)
	var first := Progress.load_progress()
	var best_first := Progress.best_seconds(LEVEL_1)
	write_fixture(p, LAST_BAD)
	st = Progress.load_progress()
	check("RD4", "S4: after a good load (level_1 12.65), loading a bad file changes nothing in memory",
		first == Progress.Load.LOADED and best_first == 12.65 and st == Progress.Load.CORRUPT and Progress.best_seconds(LEVEL_1) == 12.65 and not Progress.is_completed(DUNES),
		"first %s best %s; then %s, best %s, dunes completed %s" % [load_name(first), best_first, load_name(st), Progress.best_seconds(LEVEL_1), Progress.is_completed(DUNES)])
	finish()
