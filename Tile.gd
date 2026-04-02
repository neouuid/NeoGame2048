class_name Tile
extends ColorRect

var value: int = 0:
	set(v):
		value = v
		update_visuals()

var grid_pos: Vector2 = Vector2.ZERO
var target_pos: Vector2 = Vector2.ZERO

@onready var label: Label = $Label

var colors: Dictionary = {
	0: Color("#cdc1b4"),
	2: Color("#eee4da"),
	4: Color("#ede0c8"),
	8: Color("#f2b179"),
	16: Color("#f59563"),
	32: Color("#f67c5f"),
	64: Color("#f65e3b"),
	128: Color("#edcf72"),
	256: Color("#edcc61"),
	512: Color("#edc850"),
	1024: Color("#edc53f"),
	2048: Color("#edc22e")
}

func _ready() -> void:
	update_visuals()

func update_visuals() -> void:
	if not is_inside_tree():
		return
	if value == 0:
		hide()
	else:
		show()
		label.text = str(value)
		if value in colors:
			color = colors[value]
		else:
			color = Color("#3c3a32") # Super high values
		
		if value >= 8:
			label.add_theme_color_override("font_color", Color.WHITE)
		else:
			label.add_theme_color_override("font_color", Color("#776e65"))

func move_to(new_pos: Vector2, animate: bool = true) -> void:
	target_pos = new_pos
	if animate:
		var tween: Tween = create_tween()
		tween.tween_property(self, "position", target_pos, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		position = target_pos
