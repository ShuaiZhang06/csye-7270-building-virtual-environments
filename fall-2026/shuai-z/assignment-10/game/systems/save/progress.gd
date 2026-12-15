extends Node
## The save module, an autoload named Progress (CHANGE-BRIEF.md section 3,
## S1-S10). It is the one writer of saved progress, in memory and on disk
## (CLAUDE.md, "One authority").
##
## - S1: the path is `user://progress.json` in normal play. use_path() sets
##   another one, before loading.
## - S2: one JSON object: {"version": 1, "format": "walker-rudy.progress",
##   "levels": {"<id>": {"best_seconds": <finite number > 0>}}}.
## - S3, S4: load_progress() reads in S3's order and builds new progress apart
##   from the live one. Progress is replaced in one step, only once every check
##   has passed; a file that fails anywhere changes nothing in memory.
## - S5: a corrupt file: push_warning and load_warning; the file is left as it
##   is until the next save replaces it.
## - S6: a newer version: push_warning and load_warning, and nothing is written
##   to that path for the rest of the session.
## - S7, S8: record() writes only a first completion or a better time: the whole
##   object to "<path>.tmp", closed, then renamed over the path. On a failed
##   open, write or rename: push_warning, save_warning, the temporary file is
##   removed if it is a regular file, and progress in memory stays as it was.
##   This module never creates a folder.
## - S9: saving is on only if the game started from its main scene
##   (application/run/main_scene), decided once, at launch, or after a test
##   calls use_path(). When in doubt, it saves nothing.
## - S10: record() takes physics ticks; best_seconds is ticks / 60.
##
## Kept: an unknown level id with a valid entry, and extra keys inside a level
## entry, are written back as read. Dropped: unknown top-level keys; only
## version, format and levels are written (a Run 2a decision, HANDOFF.md).
## Since Run 2a. From Run 2b a launch from the main scene loads the save once,
## and Main records each level reached (S7, S10) and shows the warnings.

enum Load { NOT_LOADED, DISABLED, MISSING, LOADED, CORRUPT, NEWER }
enum Save { WRITTEN, NOT_BETTER, BLOCKED, FAILED, DISABLED, NOT_LOADED, UNKNOWN_LEVEL, BAD_TIME }

const DEFAULT_PATH := "user://progress.json"
const FORMAT := "walker-rudy.progress"
const VERSION := 1
const TICKS_PER_SECOND := 60.0
const CORRUPT_TEXT := "Saved progress could not be read. It will be replaced when you next finish a level."
const NEWER_TEXT := "Saved progress is from a newer version. This session will not be saved."
const SAVE_FAILED_TEXT := "Progress could not be saved."

## What the last load_progress() found. Read-only.
var last_load: Load:
	get:
		return _last_load
	set(_value):
		push_error("Progress.last_load is read-only")
## The title's line after a corrupt or newer file (S5, S6), else "". Read-only.
var load_warning: String:
	get:
		return _load_warning
	set(_value):
		push_error("Progress.load_warning is read-only")
## The end card's line after a failed save (S7), else "". Read-only.
var save_warning: String:
	get:
		return _save_warning
	set(_value):
		push_error("Progress.save_warning is read-only")
## The save path in use, "" while saving is off. Read-only; use use_path().
var save_path: String:
	get:
		return _path if _enabled else ""
	set(_value):
		push_error("Progress.save_path is read-only; call use_path()")

var _path := ""
var _enabled := false
var _decided := false ## the launch decision (S9) has been made, or a test set a path
var _loaded := false ## load_progress() has run on this path, so a save may replace the file
var _blocked := false ## a newer file was found on this path (S6)
var _levels := {}
var _last_load := Load.NOT_LOADED
var _load_warning := ""
var _save_warning := ""


func _ready() -> void:
	set_process(false)
	set_physics_process(false)
	_decide_launch.call_deferred()


## S9: on only when the scene the game started with is its main scene. Runs
## once, deferred from _ready(), before any test's deferred calls, so the
## scene is the one Godot launched, not a Main a test adds later.
func _decide_launch() -> void:
	if _decided:
		return
	_decided = true
	var scene := get_tree().current_scene
	if scene == null:
		return
	var main_scene := str(ProjectSettings.get_setting("application/run/main_scene", ""))
	if main_scene.begins_with("uid://"):
		main_scene = ResourceUID.get_id_path(ResourceUID.text_to_id(main_scene))
	if main_scene != "" and scene.scene_file_path == main_scene:
		_path = DEFAULT_PATH
		_enabled = true
		load_progress() # Run 2b: the game's own launch loads its save once


## Sets the save path and turns saving on (S9: "a test has set a path").
## Progress in memory is empty again until load_progress().
func use_path(path: String) -> void:
	_decided = true
	_path = path
	_enabled = true
	_loaded = false
	_blocked = false
	_levels = {}
	_last_load = Load.NOT_LOADED
	_load_warning = ""
	_save_warning = ""


func saving_enabled() -> bool:
	return _enabled


func is_completed(level_id: String) -> bool:
	return _levels.has(level_id)


## The level's best time in seconds, or -1.0 if it is not completed.
func best_seconds(level_id: String) -> float:
	if not _levels.has(level_id):
		return -1.0
	return float(_levels[level_id]["best_seconds"])


## Reads the file at the save path (S3-S6).
func load_progress() -> Load:
	if not _enabled:
		_last_load = Load.DISABLED
		return _last_load
	_loaded = true
	var absolute := ProjectSettings.globalize_path(_path)
	if DirAccess.dir_exists_absolute(absolute):
		return _corrupt("the path is a folder")
	if not FileAccess.file_exists(_path):
		_levels = {}
		_load_warning = ""
		_last_load = Load.MISSING
		return _last_load
	var text := FileAccess.get_file_as_string(_path)
	if text == "" and FileAccess.get_open_error() != OK:
		return _corrupt("cannot read it: error %d" % FileAccess.get_open_error())
	var json := JSON.new()
	if json.parse(text) != OK:
		return _corrupt("not JSON: %s at line %d" % [json.get_error_message(), json.get_error_line()])
	var data: Variant = json.data
	if typeof(data) != TYPE_DICTIONARY:
		return _corrupt("not a JSON object")
	# S3 (3): version before any other field.
	if not data.has("version"):
		return _corrupt("no version")
	var version: Variant = data["version"]
	if not _is_whole(version) or float(version) < 1.0:
		return _corrupt("version is not a whole number of at least 1")
	if float(version) > VERSION:
		_blocked = true
		_load_warning = NEWER_TEXT
		push_warning("Progress: %s is from a newer version (%s); it will not be written this session" % [_path, str(version)])
		_last_load = Load.NEWER
		return _last_load
	# S3 (4): format, then levels and each entry.
	if typeof(data.get("format")) != TYPE_STRING or data["format"] != FORMAT:
		return _corrupt("format is not %s" % FORMAT)
	if typeof(data.get("levels")) != TYPE_DICTIONARY:
		return _corrupt("levels is not an object")
	var fresh := {}
	var levels: Dictionary = data["levels"]
	for id: Variant in levels:
		if typeof(id) != TYPE_STRING or str(id) == "":
			return _corrupt("a level id is not a name")
		if not _valid_entry(levels[id]):
			return _corrupt("the entry for %s is not valid" % id)
		fresh[id] = (levels[id] as Dictionary).duplicate(true)
	# S4: every check passed; replace progress in one step.
	_levels = fresh
	_load_warning = ""
	_last_load = Load.LOADED
	return _last_load


## A level reached its teleport circle after `ticks` physics ticks (S7, S10).
func record(level_id: String, ticks: int) -> Save:
	_save_warning = ""
	if not _enabled:
		return Save.DISABLED
	if not _loaded:
		return Save.NOT_LOADED
	if _blocked:
		return Save.BLOCKED
	if not Levels.ids().has(level_id):
		push_error("Progress.record: %s is not in the level list" % level_id)
		return Save.UNKNOWN_LEVEL
	if ticks <= 0:
		push_error("Progress.record: %d ticks is not a time" % ticks)
		return Save.BAD_TIME
	var seconds := float(ticks) / TICKS_PER_SECOND
	if _levels.has(level_id) and seconds >= float(_levels[level_id]["best_seconds"]):
		return Save.NOT_BETTER
	var next := _levels.duplicate(true)
	var entry: Dictionary = (next.get(level_id, {}) as Dictionary).duplicate(true)
	entry["best_seconds"] = seconds
	next[level_id] = entry
	if not _write(next):
		return Save.FAILED
	_levels = next
	return Save.WRITTEN


func _write(levels: Dictionary) -> bool:
	var data := {"version": VERSION, "format": FORMAT, "levels": levels}
	var text := JSON.stringify(data, "\t", false, true)
	var tmp := _path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return _save_failed("cannot open %s: error %d" % [tmp, FileAccess.get_open_error()], tmp)
	file.store_string(text)
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		return _save_failed("cannot write %s: error %d" % [tmp, write_error], tmp)
	var rename_error := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(_path))
	if rename_error != OK:
		return _save_failed("cannot rename %s over %s: error %d" % [tmp, _path, rename_error], tmp)
	return true


func _save_failed(why: String, tmp: String) -> bool:
	push_warning("Progress: not saved, %s" % why)
	_save_warning = SAVE_FAILED_TEXT
	var absolute := ProjectSettings.globalize_path(tmp)
	if FileAccess.file_exists(tmp) and not DirAccess.dir_exists_absolute(absolute):
		DirAccess.remove_absolute(absolute)
	return false


func _corrupt(why: String) -> Load:
	_load_warning = CORRUPT_TEXT
	push_warning("Progress: %s could not be read (%s); it will be replaced on the next save" % [_path, why])
	_last_load = Load.CORRUPT
	return _last_load


static func _is_whole(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) == TYPE_FLOAT:
		return is_finite(value) and value == floorf(value)
	return false


static func _valid_entry(entry: Variant) -> bool:
	if typeof(entry) != TYPE_DICTIONARY or not (entry as Dictionary).has("best_seconds"):
		return false
	var best: Variant = entry["best_seconds"]
	if typeof(best) != TYPE_FLOAT and typeof(best) != TYPE_INT:
		return false
	return is_finite(float(best)) and float(best) > 0.0
