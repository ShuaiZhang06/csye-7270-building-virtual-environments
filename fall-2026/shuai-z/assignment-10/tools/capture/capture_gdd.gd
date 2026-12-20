extends "res://tests/scorpion_rule_test.gd"
## In-game stills for GDD.md v3 (figures 1, 5 and 8). Written by Claude Code
## on 2026-12-20. It is not a test, and it never runs inside this repository:
## tools/capture/capture_gdd.sh copies the game to a scratch folder outside it,
## puts this script and capture_gdd.tscn into the copy's tests/, and runs it in
## a window, under a HOME of its own, so the player's real save is never read
## or written (and a run that does not start from main.tscn saves nothing
## anyway, brief S9).
##
## Each shot starts the real Main on a level, as the rule tests do. Where a
## shot needs Rudy somewhere, he is placed there, and the placement is printed
## as a FIXTURE: line; the figures' captions say so. Otherwise it only waits,
## or sends the keys a player would. The frame is the window's own drawing,
## saved as JPEG at 1920 x 1080 into the folder given as out=<absolute path>
## after "--".

const SHOTS := [
	# name, level, with title, Rudy placed at (or null), keys held, ticks to wait, what it shows
	["title", LEVEL_1, true, null, [], 90, "the title menu over Level 1's opening"],
	["pause", LEVEL_1, false, Vector2(1800, 840), [], 30, "the pause menu and the controls line"],
	["level-2", LEVEL_2, false, Vector2(6800, 840), [], 60, "Level 2: the waystone, a beetle on a narrow ledge, the health pack on a crumbling ledge"],
	["level-3-forest", GIANT_WOOD, false, Vector2(3360, 840), [], 150, "Level 3: a mushroom and its spore, the chasm and its vine planks"],
	["level-3-desert", GIANT_WOOD, false, Vector2(9180, 840), [], 50, "Level 3: a sand scorpion out of the sand and chasing, quicksand behind it"],
	["level-4", LEVEL_4, false, Vector2(7700, 840), [], 130, "Level 4: the pirates' ship, its archers on the cargo and the yards, an arrow"],
	["level-5-chase", LEVEL_5, false, Vector2(1500, 560), [], 12, "Level 5: the snow wall running down the pass"],
	["level-5-fortress", LEVEL_5, false, Vector2(8300, 840), [], 40, "Level 5: shield guards in the fortress, the tower with the health pack"],
	["level-6", LEVEL_6, false, Vector2(6000, 840), [], 230, "Level 6: Aldric Voss awake in the arena, his bar, an attack"],
]

var out_dir := ""


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="):
			out_dir = arg.substr(4)
	if out_dir == "" or not DirAccess.dir_exists_absolute(out_dir):
		push_error("capture_gdd: give out=<an existing absolute folder> after --")
		get_tree().quit(2)
		return
	for shot in SHOTS:
		await _take(shot)
	print("capture_gdd: done, %d shots" % SHOTS.size())
	get_tree().quit(0)


func _take(shot: Array) -> void:
	var name: String = shot[0]
	await fresh_main(shot[1], shot[2])
	if shot[3] != null:
		await wait(2)
		place(shot[3], "for the still %s" % name)
	for code: Key in shot[4]:
		key(code, true)
	await wait(shot[5])
	if name == "pause":
		await press_once(KEY_ESCAPE)
		await wait(20)
	for code: Key in shot[4]:
		key(code, false)
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var rendered := image.get_size()
	if rendered != Vector2i(1920, 1080):
		image.resize(1920, 1080, Image.INTERPOLATE_LANCZOS)
	var path := out_dir.path_join(name + ".jpg")
	image.save_jpg(path, 0.9)
	print("SHOT: %s, rendered at %d x %d, Rudy at %s, mode %s, hearts %d: %s" % [
		name, rendered.x, rendered.y, rudy().global_position.round(), mode_name(), rudy().hearts, shot[6]])
	if name == "pause":
		await press_once(KEY_ESCAPE)
		await wait(5)
