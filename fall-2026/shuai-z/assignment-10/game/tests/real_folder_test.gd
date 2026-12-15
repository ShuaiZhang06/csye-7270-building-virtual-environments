extends "res://tests/save_test.gd"
## The shared base of test_real_folder_before and _after (CHANGE-BRIEF.md S9,
## "Tests never touch the player's real save"). Run with the real HOME only.
## It lists the real user:// folder,
## ~/Library/Application Support/Godot/app_userdata/Walker Rudy/, with each
## file's size and SHA-256, leaving out logs/ and shader_cache/ at its top,
## which Godot writes itself (P2). It only reads that folder: it opens files
## for reading and never calls Progress. Its one write is the listing, under
## scratch-home/real-folder/.

const SKIPPED := ["logs", "shader_cache"]


func real_dir() -> String:
	return OS.get_user_data_dir()


func listing_path() -> String:
	return scratch_root() + "/real-folder/listing.json"


## False, with a FAIL line, unless this run sees the real folder.
func sees_real_folder() -> bool:
	var ok := not home_is_scratch() and real_dir().ends_with(REAL_TAIL) and not real_dir().begins_with(scratch_root())
	check("RF0", "this run sees the real user:// folder", ok, "HOME %s, user data %s" % [OS.get_environment("HOME"), real_dir()])
	return ok


## {relative path: "size sha256"} for every file, hidden ones too.
func list_folder() -> Dictionary:
	var out := {}
	_list_into(real_dir(), "", out)
	return out


func _list_into(path: String, rel: String, out: Dictionary) -> void:
	var d := DirAccess.open(path)
	if d == null:
		return
	d.include_hidden = true
	for f in d.get_files():
		var full := path + "/" + f
		var file := FileAccess.open(full, FileAccess.READ)
		var size := file.get_length() if file != null else -1
		if file != null:
			file.close()
		out[rel + f] = "%d %s" % [size, FileAccess.get_sha256(full)]
	for sub in d.get_directories():
		if rel == "" and SKIPPED.has(sub):
			continue
		_list_into(path + "/" + sub, rel + sub + "/", out)


func print_listing(label: String, listing: Dictionary) -> void:
	print("LISTING %s: %s, %d files (logs/ and shader_cache/ left out)" % [label, real_dir(), listing.size()])
	for k: String in listing:
		print("  %s  %s" % [k, listing[k]])
