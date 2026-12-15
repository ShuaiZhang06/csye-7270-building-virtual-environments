extends "res://tests/real_folder_test.gd"
## S9: the real folder, before. Real HOME only. Run first, then every save
## test, then test_real_folder_after.tscn:
##   ./scripts/run-test.sh test_real_folder_before.tscn 60
## It stores the listing at scratch-home/real-folder/listing.json.


func _ready() -> void:
	if not sees_real_folder():
		finish()
		return
	var listing := list_folder()
	print_listing("before", listing)
	DirAccess.make_dir_recursive_absolute(listing_path().get_base_dir())
	write_fixture(listing_path(), JSON.stringify(listing, "", true))
	# Run 4 (CHANGE-BRIEF.md Revision 4, R4.2): a progress.json here is the
	# player's own save. It is listed by size and SHA-256 and never read.
	check("RF1", "the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read", not listing.has("progress.json.tmp"), "keys %s; progress.json %s" % [str(listing.keys()), listing.get("progress.json", "none")])
	check("RF2", "the listing is stored", FileAccess.file_exists(listing_path()), listing_path())
	finish()
