extends Control

func _ready() -> void:
    var bg := ColorRect.new()
    bg.color = Color(0.055, 0.09, 0.15)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var title := Label.new()
    title.text = "TAJIKISTAN LIFE"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 46)
    title.set_anchors_preset(Control.PRESET_CENTER_TOP)
    title.position = Vector2(-300, 110)
    title.size = Vector2(600, 90)
    add_child(title)
    var subtitle := Label.new()
    subtitle.text = "Твоя история начинается в Таджикистане"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.set_anchors_preset(Control.PRESET_CENTER_TOP)
    subtitle.position = Vector2(-350, 205)
    subtitle.size = Vector2(700, 50)
    add_child(subtitle)
    var start := Button.new()
    start.text = "НОВАЯ ИГРА"
    start.set_anchors_preset(Control.PRESET_CENTER)
    start.position = Vector2(-130, 10)
    start.size = Vector2(260, 64)
    start.pressed.connect(_start_game)
    add_child(start)

func _start_game() -> void:
    get_tree().change_scene_to_file("res://scenes/main.tscn")
