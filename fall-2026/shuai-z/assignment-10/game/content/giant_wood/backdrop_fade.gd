extends Sprite2D
## Level 3's desert sky (CHANGE-BRIEF.md, Revision 14, R14.3, J5): drawn over
## the forest's sky in the same CanvasLayer, and faded in as the camera passes
## x 5800 to 6400, the forest's edge past the waystone. It reads the
## viewport's camera and writes only its own modulate.a. No test reads it: how
## it looks is judged in play.

const FADE_FROM := 5800.0 ## camera x (screen centre) where the desert sky starts to show
const FADE_TO := 6400.0 ## camera x where it covers the forest's sky


func _ready() -> void:
	modulate.a = 0.0


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var x := camera.get_screen_center_position().x
	modulate.a = clampf((x - FADE_FROM) / (FADE_TO - FADE_FROM), 0.0, 1.0)
