extends "res://tests/real_folder_test.gd"
## S9: the real folder, after. Real HOME only. It lists the folder again and
## compares with the listing test_real_folder_before.tscn stored.
##   ./scripts/run-test.sh test_real_folder_after.tscn 60


func _ready() -> void:
	if not sees_real_folder():
		finish()
		return
	var stored: Variant = JSON.parse_string(text_of(listing_path())) if FileAccess.file_exists(listing_path()) else null
	print("FIXTURE: the listing from test_real_folder_before, %s, sha256 %s" % [listing_path(), sha(listing_path())])
	if not stored is Dictionary:
		check("RF3", "test_real_folder_before's listing exists", false, "none at %s" % listing_path())
		finish()
		return
	var listing := list_folder()
	print_listing("after", listing)
	var changed := []
	for k: String in stored:
		if listing.get(k) != stored[k]:
			changed.append("%s: %s -> %s" % [k, stored[k], listing.get(k, "gone")])
	for k: String in listing:
		if not stored.has(k):
			changed.append("%s: new, %s" % [k, listing[k]])
	check("RF3", "every file in the real folder is the same, by size and SHA-256, and none is new", changed.is_empty(), "%d files; changes %s" % [listing.size(), str(changed)])
	# Run 4 (CHANGE-BRIEF.md Revision 4, R4.2): the player's own progress.json
	# may be here; it must exist after exactly when it existed before.
	check("RF4", "the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before", not listing.has("progress.json.tmp") and listing.has("progress.json") == stored.has("progress.json"), "keys %s; progress.json before %s, after %s" % [str(listing.keys()), stored.get("progress.json", "none"), listing.get("progress.json", "none")])
	finish()
