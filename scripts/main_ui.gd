class_name MainUI
extends Control

## The game logic (zero UI dependencies).
var game_state

var _game_state_script: Script = load("res://scripts/game_state.gd")

## Top bar meter refs.
var crown_bar: ProgressBar
var crown_value: Label
var church_bar: ProgressBar
var church_value: Label
var army_bar: ProgressBar
var army_value: Label
var treasury_bar: ProgressBar
var treasury_value: Label
var turns_label: Label

## Card panel refs.
var speaker_label: Label
var body_text: Label

## Action area refs.
var left_button: Button
var right_button: Button
var continue_button: Button
var restart_button: Button

func _ready() -> void:
	game_state = _game_state_script.new()

	# Root fills the window.
	anchors_preset = Control.PRESET_FULL_RECT

	# Main vertical layout container fills window.
	var root: VBoxContainer = VBoxContainer.new()
	root.anchors_preset = Control.PRESET_FULL_RECT
	add_child(root)

	# ---- Top bar ----
	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.custom_minimum_size = Vector2(0, 80)
	top_bar.separation = 16.0
	root.add_child(top_bar)

	var crown_row: Dictionary = _meter_row(top_bar, "Crown")
	crown_bar = crown_row.bar
	crown_value = crown_row.value
	var church_row: Dictionary = _meter_row(top_bar, "Church")
	church_bar = church_row.bar
	church_value = church_row.value
	var army_row: Dictionary = _meter_row(top_bar, "Army")
	army_bar = army_row.bar
	army_value = army_row.value
	var treasury_row: Dictionary = _meter_row(top_bar, "Treasury")
	treasury_bar = treasury_row.bar
	treasury_value = treasury_row.value

	var spacer_top: Control = Control.new()
	spacer_top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer_top)

	turns_label = Label.new()
	turns_label.text = "Turns: 0"
	top_bar.add_child(turns_label)

	# ---- Card panel (expands to center content vertically) ----
	var card_panel: VBoxContainer = VBoxContainer.new()
	card_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(card_panel)

	var top_spacer: Control = Control.new()
	top_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_panel.add_child(top_spacer)

	speaker_label = Label.new()
	speaker_label.text = "Speaker"
	card_panel.add_child(speaker_label)

	var body_wrapper: CenterContainer = CenterContainer.new()
	body_wrapper.custom_minimum_size = Vector2(560, 120)
	card_panel.add_child(body_wrapper)

	body_text = Label.new()
	body_text.text = "Body text"
	body_text.custom_minimum_size = Vector2(520, 0)
	body_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_wrapper.add_child(body_text)

	var bottom_spacer: Control = Control.new()
	bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_panel.add_child(bottom_spacer)

	# ---- Action area (buttons centered horizontally) ----
	var action_area: HBoxContainer = HBoxContainer.new()
	action_area.custom_minimum_size = Vector2(0, 60)
	action_area.separation = 24.0
	root.add_child(action_area)

	var spacer_left: Control = Control.new()
	spacer_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_area.add_child(spacer_left)

	left_button = _make_button("Left", action_area)
	right_button = _make_button("Right", action_area)
	continue_button = _make_button("Continue", action_area)
	continue_button.visible = false
	restart_button = _make_button("Restart", action_area)
	restart_button.visible = false

	var spacer_right: Control = Control.new()
	spacer_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_area.add_child(spacer_right)

	# ---- Signals ----
	left_button.pressed.connect(_on_left_pressed)
	right_button.pressed.connect(_on_right_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	# Typography.
	speaker_label.add_theme_font_size_override("title", 16)
	body_text.add_theme_font_size_override("title", 20)
	for button in [left_button, right_button, continue_button, restart_button]:
		button.add_theme_font_size_override("title", 16)

	_refresh_ui()

func _meter_row(parent: HBoxContainer, meter_name: String) -> Dictionary:
	var container: VBoxContainer = VBoxContainer.new()
	container.custom_minimum_size = Vector2(150, 0)
	parent.add_child(container)

	var label: Label = Label.new()
	label.text = meter_name
	container.add_child(label)

	var bar: ProgressBar = ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = 50.0
	bar.show_value = 0
	container.add_child(bar)

	var value: Label = Label.new()
	value.text = "50"
	container.add_child(value)

	return {"bar": bar, "value": value}

func _make_button(label: String, parent: HBoxContainer) -> Button:
	var button: Button = Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(160, 0)
	parent.add_child(button)
	return button

func _refresh_ui() -> void:
	_update_meter_row(crown_bar, crown_value, game_state.crown)
	_update_meter_row(church_bar, church_value, game_state.church)
	_update_meter_row(army_bar, army_value, game_state.army)
	_update_meter_row(treasury_bar, treasury_value, game_state.treasury)
	turns_label.text = "Turns: %d" % [game_state.turns_survived]

	match game_state.phase:
		0:  # PROMPT
			_show_prompt()
		1:  # OUTCOME
			_show_outcome()
		2:  # GAME_OVER
			_show_game_over()

func _update_meter_row(bar: ProgressBar, value_label: Label, value: int) -> void:
	bar.value = float(value)
	value_label.text = str(value)

func _show_prompt() -> void:
	var card: Dictionary = game_state.current_card
	speaker_label.text = String(card.get("speaker", ""))
	body_text.text = String(card.get("text", ""))
	left_button.text = String(card.get("left", {}).get("label", "Left"))
	right_button.text = String(card.get("right", {}).get("label", "Right"))

	left_button.visible = true
	right_button.visible = true
	continue_button.visible = false
	restart_button.visible = false

func _show_outcome() -> void:
	body_text.text = game_state.current_outcome
	continue_button.text = "See Fate" if _any_meter_at_limit() else "Continue"

	left_button.visible = false
	right_button.visible = false
	continue_button.visible = true
	restart_button.visible = false

func _show_game_over() -> void:
	body_text.text = "%s\n\nTurns survived: %d" % [game_state.game_over_reason, game_state.turns_survived]

	left_button.visible = false
	right_button.visible = false
	continue_button.visible = false
	restart_button.visible = true

func _any_meter_at_limit() -> bool:
	for meter in [game_state.crown, game_state.church, game_state.army, game_state.treasury]:
		if meter <= 0 or meter >= 100:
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
