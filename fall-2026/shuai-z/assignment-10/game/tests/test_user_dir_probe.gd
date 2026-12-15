extends SceneTree
## The HOME probe (CHANGE-BRIEF.md S9, the backstop). Where user:// goes on
## this Mac, with and without the scratch HOME. Run it in both forms:
##   ./scripts/run-test.sh test_user_dir_probe.gd 60
##   HOME=<...>/scratch-home ./scripts/run-test.sh test_user_dir_probe.gd 60
## It fails if user:// does not follow HOME: user data must be
## $HOME/Library/Application Support/Godot/app_userdata/Walker Rudy (S1).
## Under the scratch HOME only, and only once H1 and H2 hold with user data
## under scratch-home, it writes user://home_probe.txt and checks that the
## file is at that path under scratch-home; otherwise H3 fails and nothing is
## written. Under the real HOME it writes nothing. It names no game class, so it runs as --script.

const TAIL := "/Library/Application Support/Godot/app_userdata/Walker Rudy"

var _checks := 0
var _failures := 0


func _init() -> void:
	var home := OS.get_environment("HOME")
	var user_dir := OS.get_user_data_dir()
	var user_global := ProjectSettings.globalize_path("user://")
	var scratch := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().get_base_dir() + "/scratch-home"
	var under_scratch := home.simplify_path() == scratch.simplify_path()
	print("HOME: ", home)
	print("OS.get_user_data_dir(): ", user_dir)
	print("globalize_path(\"user://\"): ", user_global)
	print("scratch-home: ", scratch)
	print("FORM: ", "scratch HOME" if under_scratch else "real HOME; this run writes nothing")
	var expected := home + TAIL
	var h1 := user_dir == expected
	var h2 := user_global.trim_suffix("/") == expected
	_check("H1", "user data is $HOME + the app_userdata path for Walker Rudy", h1, "expected %s" % expected)
	_check("H2", "user:// globalizes to the same folder", h2, user_global)
	# The write happens only once user data is known to be under scratch-home:
	# where HOME did not move user://, user:// is the real folder, and nothing
	# may be written there (Run 2a gate).
	var safe_to_write := under_scratch and h1 and h2 and user_dir.begins_with(scratch + "/") and user_global.begins_with(scratch + "/")
	if under_scratch and not safe_to_write:
		_check("H3", "user data is under scratch-home, so the probe may write there", false, "user data %s; nothing written" % user_dir)
	elif under_scratch:
		var f := FileAccess.open("user://home_probe.txt", FileAccess.WRITE)
		var opened := f != null
		if opened:
			f.store_string("home probe\n")
			f.close()
		var at := scratch + TAIL + "/home_probe.txt"
		print("FIXTURE: wrote user://home_probe.txt (opened %s)" % opened)
		_check("H3", "a file written to user:// lands under scratch-home", FileAccess.file_exists(at), at)
	else:
		_check("H3", "user data is not under scratch-home", not user_dir.begins_with(scratch), user_dir)
	if _failures == 0:
		print("RESULT PASS: %d checks, 0 failed" % _checks)
	else:
		print("RESULT FAIL: %d checks, %d failed" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func _check(id: String, what: String, ok: bool, measured: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("%s  %s %s  (%s)" % ["PASS" if ok else "FAIL", id, what, measured])
