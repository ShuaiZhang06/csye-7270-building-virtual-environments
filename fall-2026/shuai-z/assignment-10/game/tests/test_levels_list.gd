extends "res://tests/save_test.gd"
## The level list (CHANGE-BRIEF.md section 9, "The level contract"; Run 2a).
##   ./scripts/run-test.sh test_levels_list.tscn 60
## Expected: level_1, level_2, giant_wood, level_4, level_5, then level_6 (section 9; Level 2 inserted by
## CHANGE-BRIEF.md Revision 6, which re-pinned LV1 and LV4; Level 3's Giant Wood half
## inserted by Revision 9, whose R9.5 re-pinned LV1 and LV4 again; Level 4 appended after
## the dunes by Revision 11, whose R11.5 re-pinned LV1 and LV4 once more). Revision 14
## made Level 3 one level: the dunes left the list, their stretch now Giant Wood's desert
## half, and its R14.6 re-pinned LV1-LV4. dunes.tscn stays, the rule tests' stage, which
## the list no longer names: LV2-LV4 check that it is no level. Level 5 appended after
## Level 4 by Revision 16, whose R16.5 re-pinned LV1 and LV4: Level 4 now leads to Level 5,
## and Level 5 is the last level. Level 6 appended after Level 5 by Revision 19, whose
## R19.5 re-pinned LV1 and LV4: Level 5 now leads to Level 6, and Level 6 is the last
## level. The dunes' path is
## section 1's; Level 1's is the scene Main holds as Level1 (main.tscn, as R13 prints it).
## Main runs Level 1 when Main.level_path is "" (main.gd:57, :79), so "" is
## Level 1 too. Each scene must have the nodes Main reads (main.gd:70-78).

const L1_PATH := "res://content/level_1/level_1.tscn"
const DUNES_PATH := "res://content/dunes/dunes.tscn"
const LEVEL_2 := "level_2" ## Revision 6
const L2_PATH := "res://content/level_2/level_2.tscn" ## Revision 6, R6.2
const GIANT_WOOD_ID := "giant_wood" ## Revision 9
const GW_PATH := "res://content/giant_wood/giant_wood.tscn" ## Revision 9, R9.3 X6
const LEVEL_4_ID := "level_4" ## Revision 11
const L4_PATH := "res://content/level_4/level_4.tscn" ## Revision 11, R11.3 X8
const LEVEL_5_ID := "level_5" ## Revision 16
const L5_PATH := "res://content/level_5/level_5.tscn" ## Revision 16, R16.3 X21
const LEVEL_6_ID := "level_6" ## Revision 19
const L6_PATH := "res://content/level_6/level_6.tscn" ## Revision 19, R19.3 X30
## A real scene that is not a level. checks.gd fails on any res:// path a
## script names that does not exist, so the test names no made-up path.
const NOT_A_LEVEL := "res://app/main.tscn"
const NODES_MAIN_READS := ["StartPoint", "Bounds/Right", "Enemies", "Waystone", "Portal", "SwordPickup"]


func _ready() -> void:
	var ids := Levels.ids()
	check("LV1", "the list is level_1, level_2, giant_wood, level_4, level_5, then level_6", ids == [LEVEL_1, LEVEL_2, GIANT_WOOD_ID, LEVEL_4_ID, LEVEL_5_ID, LEVEL_6_ID], str(ids))
	check("LV2", "each id has its scene path; dunes, no longer in the list, has none", Levels.path_of(LEVEL_1) == L1_PATH and Levels.path_of(GIANT_WOOD_ID) == GW_PATH
				and Levels.path_of(DUNES) == "" and Levels.path_of("level_9") == "",
		"level_1 %s, giant_wood %s, dunes \"%s\", level_9 \"%s\"" % [Levels.path_of(LEVEL_1), Levels.path_of(GIANT_WOOD_ID), Levels.path_of(DUNES), Levels.path_of("level_9")])
	check("LV3", "\"\" and Level 1's path are level_1; Giant Wood's path is giant_wood; dunes.tscn, the stage, and main.tscn are no level",
		Levels.id_of_path("") == LEVEL_1 and Levels.id_of_path(L1_PATH) == LEVEL_1 and Levels.id_of_path(GW_PATH) == GIANT_WOOD_ID
				and Levels.id_of_path(DUNES_PATH) == "" and Levels.id_of_path(NOT_A_LEVEL) == "",
		"\"\" -> %s, level_1.tscn -> %s, giant_wood.tscn -> %s, dunes.tscn -> \"%s\", main.tscn -> \"%s\"" % [Levels.id_of_path(""), Levels.id_of_path(L1_PATH),
				Levels.id_of_path(GW_PATH), Levels.id_of_path(DUNES_PATH), Levels.id_of_path(NOT_A_LEVEL)])
	check("LV4", "after \"\" and after Level 1 comes Level 2; after Level 2, Giant Wood; after Giant Wood, Level 4; after Level 4, Level 5; after Level 5, Level 6; after Level 6, nothing; after dunes.tscn, nothing",
		Levels.next_path("") == L2_PATH and Levels.next_path(L1_PATH) == L2_PATH and Levels.next_path(L2_PATH) == GW_PATH
				and Levels.next_path(GW_PATH) == L4_PATH and Levels.next_path(L4_PATH) == L5_PATH and Levels.next_path(L5_PATH) == L6_PATH
				and Levels.next_path(L6_PATH) == ""
				and Levels.next_path(DUNES_PATH) == "",
		"\"\" -> %s, level_1.tscn -> %s, level_2.tscn -> %s, giant_wood.tscn -> %s, level_4.tscn -> %s, level_5.tscn -> %s, level_6.tscn -> \"%s\", dunes.tscn -> \"%s\"" % [Levels.next_path(""),
				Levels.next_path(L1_PATH), Levels.next_path(L2_PATH), Levels.next_path(GW_PATH), Levels.next_path(L4_PATH), Levels.next_path(L5_PATH), Levels.next_path(L6_PATH),
				Levels.next_path(DUNES_PATH)])
	var missing := []
	for id: String in ids:
		var scene := load(Levels.path_of(id)) as PackedScene
		if scene == null:
			missing.append("%s: no scene" % id)
			continue
		var level := scene.instantiate()
		for node: String in NODES_MAIN_READS:
			if not level.has_node(node):
				missing.append("%s: %s" % [id, node])
		level.free()
	check("LV5", "every level's scene loads and has the nodes Main reads", missing.is_empty(), "missing %s" % str(missing))
	finish()
