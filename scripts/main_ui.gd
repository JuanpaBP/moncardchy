class_name MainUI
extends Control

const BG_COLOR := Color("#1C1714")
const PARCHMENT_BG := Color("#EDE2CC")
const PARCHMENT_BORDER := Color("#6E5338")
const INK_DARK := Color("#231B15")
const INK_MUTED := Color("#5A4A3B")
const INK_LIGHT := Color("#F3EAD8")
const TRACK_BG := Color("#2B231D")

const BTN_BG := Color("#3A3028")
const BTN_HOVER := Color("#4E4035")
const BTN_PRESSED := Color("#261F1A")
const ACCENT_BG := Color("#7C3F28")
const ACCENT_HOVER := Color("#964D32")

const METER_COLORS := {
	"crown": Color("#C9962B"),
	"church": Color("#7A3E52"),
	"army": Color("#4F6D47"),
	"treasury": Color("#B56528"),
}

var game_state: GameState

var crown_bar: ProgressBar
var crown_value: Label
var church_bar: ProgressBar
var church_value: Label
var army_bar: ProgressBar
var army_value: Label
var treasury_bar: ProgressBar
var treasury_value: Label
var turns_label: Label

var speaker_label: Label
var body_text: Label
var card_frame: PanelContainer

var left_button: Button
var right_button: Button
var continue_button: Button
var restart_button: Button

func _ready() -> void:
	game_state = GameState.new()

	# Stretch root to the full viewport (anchors + offsets).
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_viewport().size_changed.connect(_on_viewport_resized)

	var bg: ColorRect = ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 32)
	add_child(margin)

	var root: VBoxContainer = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 20)
	margin.add_child(root)

	# ---- Top bar ----
	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 16)
	root.add_child(top_bar)

	var crown_row: Dictionary = _meter_row(top_bar, "Crown", METER_COLORS["crown"])
	crown_bar = crown_row.bar
	crown_value = crown_row.value
	var church_row: Dictionary = _meter_row(top_bar, "Church", METER_COLORS["church"])
	church_bar = church_row.bar
	church_value = church_row.value
	var army_row: Dictionary = _meter_row(top_bar, "Army", METER_COLORS["army"])
	army_bar = army_row.bar
	army_value = army_row.value
	var treasury_row: Dictionary = _meter_row(top_bar, "Treasury", METER_COLORS["treasury"])
	treasury_bar = treasury_row.bar
	treasury_value = treasury_row.value

	turns_label = Label.new()
	turns_label.text = "Turns: 0"
	turns_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	turns_label.add_theme_color_override("font_color", INK_LIGHT)
	top_bar.add_child(turns_label)

	# ---- Card panel (centered parchment card) ----
	var card_wrap: CenterContainer = CenterContainer.new()
	card_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(card_wrap)

	card_frame = PanelContainer.new()
	card_frame.custom_minimum_size = Vector2(540, 260)
	card_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_frame.add_theme_stylebox_override("panel", _make_card_style())
	card_wrap.add_child(card_frame)

	var card_margin: MarginContainer = MarginContainer.new()
	card_margin.add_theme_constant_override("margin_left", 28)
	card_margin.add_theme_constant_override("margin_right", 28)
	card_margin.add_theme_constant_override("margin_top", 24)
	card_margin.add_theme_constant_override("margin_bottom", 24)
	card_frame.add_child(card_margin)

	var card_content: VBoxContainer = VBoxContainer.new()
	card_content.add_theme_constant_override("separation", 14)
	card_margin.add_child(card_content)

	speaker_label = Label.new()
	speaker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speaker_label.add_theme_color_override("font_color", INK_MUTED)
	card_content.add_child(speaker_label)

	var divider: HSeparator = HSeparator.new()
	divider.add_theme_color_override("color", PARCHMENT_BORDER)
	card_content.add_child(divider)

	body_text = Label.new()
	body_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	body_text.add_theme_color_override("font_color", INK_DARK)
	card_content.add_child(body_text)

	# ---- Action area ----
	var action_area: HBoxContainer = HBoxContainer.new()
	action_area.custom_minimum_size = Vector2(0, 56)
	action_area.alignment = BoxContainer.ALIGNMENT_CENTER
	action_area.add_theme_constant_override("separation", 18)
	root.add_child(action_area)

	left_button = _make_button("Left", action_area, false)
	right_button = _make_button("Right", action_area, false)
	continue_button = _make_button("Continue", action_area, true)
	continue_button.visible = false
	restart_button = _make_button("Restart", action_area, true)
	restart_button.visible = false

	left_button.pressed.connect(_on_left_pressed)
	right_button.pressed.connect(_on_right_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	_apply_ui_scale()
	_refresh_ui()

func _make_card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PARCHMENT_BG
	style.border_color = PARCHMENT_BORDER
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	style.shadow_size = 14
	style.shadow_offset = Vector2(0, 6)
	return style

func _apply_bar_theme(bar: ProgressBar, fill_color: Color) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = TRACK_BG
	bg.border_color = PARCHMENT_BORDER.darkened(0.25)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(5)

	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(5)

	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)

func _make_button_style(bg_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

func _make_button(label: String, parent: HBoxContainer, accent: bool) -> Button:
	var button: Button = Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(180, 48)
	button.add_theme_color_override("font_color", INK_LIGHT)
	button.add_theme_color_override("font_hover_color", INK_LIGHT)
	button.add_theme_color_override("font_pressed_color", INK_LIGHT)

	var base_bg := ACCENT_BG if accent else BTN_BG
	var hover_bg := ACCENT_HOVER if accent else BTN_HOVER
	var border := PARCHMENT_BG.lerp(PARCHMENT_BORDER, 0.45) if accent else PARCHMENT_BORDER

	button.add_theme_stylebox_override("normal", _make_button_style(base_bg, border))
	button.add_theme_stylebox_override("hover", _make_button_style(hover_bg, border))
	button.add_theme_stylebox_override("pressed", _make_button_style(BTN_PRESSED, border))
	parent.add_child(button)
	return button

func _get_ui_scale() -> float:
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.y <= 0.0:
		return 1.0
	return clampf(vp_size.y / 720.0, 0.75, 1.6)

func _apply_ui_scale() -> void:
	var scale: float = _get_ui_scale()
	var value_size: int = int(15.0 * scale)
	var body_size: int = int(21.0 * scale)
	var button_size: int = int(16.0 * scale)

	crown_value.add_theme_font_size_override("font_size", value_size)
	church_value.add_theme_font_size_override("font_size", value_size)
	army_value.add_theme_font_size_override("font_size", value_size)
	treasury_value.add_theme_font_size_override("font_size", value_size)

	speaker_label.add_theme_font_size_override("font_size", int(15.0 * scale))
	body_text.add_theme_font_size_override("font_size", body_size)

	left_button.add_theme_font_size_override("font_size", button_size)
	right_button.add_theme_font_size_override("font_size", button_size)
	continue_button.add_theme_font_size_override("font_size", button_size)
	restart_button.add_theme_font_size_override("font_size", button_size)
	turns_label.add_theme_font_size_override("font_size", button_size)

	# Keep the parchment card proportional to the viewport width.
	var vp_w: float = get_viewport_rect().size.x
	card_frame.custom_minimum_size = Vector2(clampf(vp_w * 0.65, 340.0, 760.0), 260.0)

func _on_viewport_resized() -> void:
	_apply_ui_scale()

func _meter_row(parent: HBoxContainer, meter_name: String, color: Color) -> Dictionary:
	var container: VBoxContainer = VBoxContainer.new()
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.add_theme_constant_override("separation", 4)
	parent.add_child(container)

	var label: Label = Label.new()
	label.text = meter_name
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", INK_LIGHT)
	container.add_child(label)

	var bar: ProgressBar = ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = 50.0
	bar.custom_minimum_size = Vector2(0, 18)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_apply_bar_theme(bar, color)
	container.add_child(bar)

	var value: Label = Label.new()
	value.text = "50"
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.add_theme_color_override("font_color", PARCHMENT_BG)
	container.add_child(value)

	return {"bar": bar, "value": value}

func _refresh_ui() -> void:
	_update_meter_row(crown_bar, crown_value, game_state.crown)
	_update_meter_row(church_bar, church_value, game_state.church)
	_update_meter_row(army_bar, army_value, game_state.army)
	_update_meter_row(treasury_bar, treasury_value, game_state.treasury)
	turns_label.text = "Turns: %d" % game_state.turns_survived

	match game_state.phase:
		GameState.Phase.PROMPT:
			_show_prompt()
		GameState.Phase.OUTCOME:
			_show_outcome()
		GameState.Phase.GAME_OVER:
			_show_game_over()

func _update_meter_row(bar: ProgressBar, value_label: Label, value: int) -> void:
	bar.value = float(value)
	value_label.text = str(value)

func _show_prompt() -> void:
	var card: Dictionary = game_state.current_card
	speaker_label.text = String(card.get("speaker", "")).to_upper()
	body_text.text = String(card.get("text", ""))
	left_button.text = String(card.get("left", {}).get("label", "Left"))
	right_button.text = String(card.get("right", {}).get("label", "Right"))

	left_button.visible = true
	right_button.visible = true
	continue_button.visible = false
	restart_button.visible = false

func _show_outcome() -> void:
	speaker_label.text = "OUTCOME"
	body_text.text = game_state.current_outcome
	continue_button.text = "See Fate" if _any_meter_at_limit() else "Continue"

	left_button.visible = false
	right_button.visible = false
	continue_button.visible = true
	restart_button.visible = false

func _show_game_over() -> void:
	speaker_label.text = "END OF REIGN"
	body_text.text = "%s\n\nTurns survived: %d" % [game_state.game_over_reason, game_state.turns_survived]

	left_button.visible = false
	right_button.visible = false
	continue_button.visible = false
	restart_button.visible = true

func _any_meter_at_limit() -> bool:
	for key in GameState.METER_KEYS:
		var value: int = game_state.get_meter(key)
		if value <= GameState.METER_MIN or value >= GameState.METER_MAX:
			return true
	return false

func _on_left_pressed() -> void:
	game_state.choose("left")
	_refresh_ui()

func _on_right_pressed() -> void:
	game_state.choose("right")
	_refresh_ui()

func _on_continue_pressed() -> void:
	game_state.advance_turn()
	_refresh_ui()

func _on_restart_pressed() -> void:
	game_state.restart()
	_refresh_ui()
