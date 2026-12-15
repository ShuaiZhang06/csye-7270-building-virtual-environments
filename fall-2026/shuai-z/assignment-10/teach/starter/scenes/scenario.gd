extends Node2D
## The root of every scene in this project. It shows the title line while Rudy
## waits for Enter (e1_wake.tscn only has one) and nothing else.
##
## The order of the root's children matters: Rudy comes before the scorpion,
## so the scorpion's physics tick runs after his and senses where he is after
## his move on the same tick.

@onready var _rudy: StandIn = $Rudy
@onready var _title: Label = get_node_or_null(^"Hud/Title")


func _process(_delta: float) -> void:
	if _title != null:
		_title.visible = not _rudy.is_in_play()
