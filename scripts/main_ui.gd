class_name MainUI
extends Control

## The game logic (zero UI dependencies).
var game_state: GameState

## Top bar.
@onready var turns_label: Label = $MainContainer/TopBar/TurnsLabel
@onready var crown_bar: ProgressBar = $MainContainer/TopBar/CrownMeter/CrownBar
@onready var crown_value: Label = $MainContainer/TopBar/CrownMeter/CrownValue
@onready var church_bar: ProgressBar = $MainContainer/TopBar/ChurchMeter/ChurchBar
@onready var church_value: Label = $MainContainer/TopBar/ChurchMeter/ChurchValue
@onready var army_bar: ProgressBar = $MainContainer/TopBar/ArmyMeter/ArmyBar
@onready var army_value: Label = $MainContainer/TopBar/ArmyMeter/ArmyValue
@onready var treasury_bar: ProgressBar = $MainContainer/TopBar/TreasuryMeter/TreasuryBar
@onready var treasury_value: Label = $MainContainer/TopBar/TreasuryMeter/TreasuryValue

## Card panel.
@onready var speaker_label: Label = $MainContainer/CardPanel/Speaker
@onready var body_text: Label = $MainContainer/CardPanel/BodyWrapper/BodyText

## Action area.
@onready var left_button: Button = $MainContainer/ActionArea/LeftButton
@onready var right_button: Button = $MainContainer/ActionArea/RightButton
@onready var continue_button: Button = $MainContainer/ActionArea/ContinueButton
@onready var restart_button: Button = $MainContainer/ActionArea/RestartButton

func _ready() -> void:
	game_state = GameState.new()

	body_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Typography.
	speaker_label.add_theme_font_size_override("title", 16)
	body_text.add_theme_font_size_override("title", 20)
	for button in [left_button, right_button, continue_button, restart_button]:
		button.add_theme_font_size_override("title", 16)

	# Signals.
	left_button.pressed.connect(_on_left_pressed)
	right_button.pressed.connect(_on_right_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	_refresh_ui()

func _refresh_ui() -> void:
	_update_meter_row(crown_bar, crown_value, game_state.crown)
	_update_meter_row(church_bar, church_value, game_state.church)
	_update_meter_row(army_bar, army_value, game_state.army)
	_update_meter_row(treasury_bar, treasury_value, game_state.treasury)
	turns_label.text = "Turns: %d" % [game_state.turns_survived]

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
