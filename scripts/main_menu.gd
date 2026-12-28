class_name MainMenu
extends Control

const GAME_SCENE_PATH := "res://scenes/main.tscn"

const BG_COLOR := Color("#1C1714")
const PARCHMENT_BG := Color("#EDE2CC")
const PARCHMENT_BORDER := Color("#6E5338")
const INK_DARK := Color("#231B15")
const INK_MUTED := Color("#5A4A3B")
const INK_LIGHT := Color("#F3EAD8")
const BTN_BG := Color("#3A3028")
const BTN_HOVER := Color("#4E4035")
const BTN_PRESSED := Color("#261F1A")
const ACCENT_BG := Color("#7C3F28")
const ACCENT_HOVER := Color("#964D32")

var _mute_button: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 280)
	var style := StyleBoxFlat.new()
	style.bg_color = PARCHMENT_BG
	style.border_color = PARCHMENT_BORDER
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	style.shadow_size = 14
	style.shadow_offset = Vector2(0, 6)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "MONCARDCHY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", INK_DARK)
	title.add_theme_font_size_override("font_size", 32)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Rule by the card"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", INK_MUTED)
	subtitle.add_theme_font_size_override("font_size", 16)
	vbox.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	vbox.add_child(spacer)

	var play_btn := _make_button("Start Reign", true)
	play_btn.pressed.connect(_on_play_pressed)
	vbox.add_child(play_btn)

	_mute_button = _make_button("", false)
	_sync_mute_label()
	_mute_button.pressed.connect(_on_mute_pressed)
	vbox.add_child(_mute_button)

	var quit_btn := _make_button("Quit", false)
	quit_btn.pressed.connect(_on_quit_pressed)
	vbox.add_child(quit_btn)

func _make_button(text: String, accent: bool) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(220, 46)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.add_theme_color_override("font_color", INK_LIGHT)
	btn.add_theme_color_override("font_hover_color", INK_LIGHT)
	btn.add_theme_color_override("font_pressed_color", INK_LIGHT)
	btn.add_theme_font_size_override("font_size", 16)

	var normal := StyleBoxFlat.new()
	normal.bg_color = ACCENT_BG if accent else BTN_BG
	normal.border_color = PARCHMENT_BG.lerp(PARCHMENT_BORDER, 0.45) if accent else PARCHMENT_BORDER
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(8)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = ACCENT_HOVER if accent else BTN_HOVER

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = BTN_PRESSED

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	return btn

func _sync_mute_label() -> void:
	var audio := get_node_or_null("/root/MusicPlayer") as AudioManager
	var muted := audio != null and audio.is_muted()
	_mute_button.text = "Music: Off" if muted else "Music: On"

func _on_mute_pressed() -> void:
	var audio := get_node_or_null("/root/MusicPlayer") as AudioManager
	if audio != null:
		audio.set_muted(not audio.is_muted())
	_sync_mute_label()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(GAME_SCENE_PATH)

func _on_quit_pressed() -> void:
	get_tree().quit()
