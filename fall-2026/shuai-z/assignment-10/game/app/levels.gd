class_name Levels
extends RefCounted
## The game's one list of levels, in play order (CHANGE-BRIEF.md section 9,
## "The level contract"). Main, the end card and Continue read it; a new level
## is one new entry here. Save files are keyed by these ids (S2).
##
## Main runs Level 1 from its own Level1 node when `Main.level_path` is ""
## (main.gd:57, :79), so "" is also Level 1's path here: id_of_path("") is
## "level_1", and next_path("") is the level after it.
## Written in Run 2a; nothing reads it until Run 2b.

const LIST := [
	{"id": "level_1", "path": "res://content/level_1/level_1.tscn"}, ## Level 1, Harvest Fields
	{"id": "level_2", "path": "res://content/level_2/level_2.tscn"}, ## Level 2, The Ashen Reach (brief Revision 6)
	{"id": "giant_wood", "path": "res://content/giant_wood/giant_wood.tscn"}, ## Level 3, Giant Wood to the dunes (brief Revisions 9 and 14)
	## The dunes (res://content/dunes/dunes.tscn) left the list in Revision 14:
	## their stretch is Level 3's desert half, and the scene stays as the stage
	## of Assignment 9's rule tests, which load it by path.
	{"id": "level_4", "path": "res://content/level_4/level_4.tscn"}, ## Level 4, The port and the crossing (brief Revision 11)
	{"id": "level_5", "path": "res://content/level_5/level_5.tscn"}, ## Level 5, The border mountains (brief Revision 16)
	{"id": "level_6", "path": "res://content/level_6/level_6.tscn"}, ## Level 6, Ambervale, after (brief Revision 19)
]
const MAIN_OWN_LEVEL := "" ## Main.level_path when Main runs its own Level1


## Every level id, in order.
static func ids() -> Array:
	var out := []
	for level in LIST:
		out.append(level["id"])
	return out


## The scene path of a level id, or "" if the id is not in the list.
static func path_of(id: String) -> String:
	for level in LIST:
		if level["id"] == id:
			return level["path"]
	return ""


## The id of the level at a scene path, or "" if no level has it. "" is
## Level 1, as Main runs it.
static func id_of_path(path: String) -> String:
	if path == MAIN_OWN_LEVEL:
		return LIST[0]["id"]
	for level in LIST:
		if level["path"] == path:
			return level["id"]
	return ""


## The scene path of the level after the one at `path`, or "" after the last
## level or for a path not in the list.
static func next_path(path: String) -> String:
	var id := id_of_path(path)
	for i in LIST.size() - 1:
		if LIST[i]["id"] == id:
			return LIST[i + 1]["path"]
	return ""
