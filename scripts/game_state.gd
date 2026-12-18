class_name GameState
extends RefCounted

## The four realm meters, always clamped between 0 and 100.
const METER_MIN := 0
const METER_MAX := 100
const METER_START := 50

## Turn-based phase of the game loop.
enum Phase { PROMPT, OUTCOME, GAME_OVER }

## Realm meters.
var crown: int = METER_START
var church: int = METER_START
var army: int = METER_START
var treasury: int = METER_START

## Turn counter.
var turns_survived: int = 0

## Current loop phase.
var phase: Phase = Phase.PROMPT

## Human-readable reason the run ended (only meaningful in GAME_OVER).
var game_over_reason: String = ""

## Outcome text of the most recent choice (shown during OUTCOME).
var current_outcome: String = ""

## Cards loaded from res://data/cards.json.
var cards: Array = []

## Card currently being presented to the player.
var current_card: Dictionary = {}

## ID of the last drawn card, used to avoid immediate repeats when possible.
var previous_card_id: String = ""

var rng: RandomNumberGenerator

func _init() -> void:
	rng = RandomNumberGenerator.new()
	rng.randomize()
	_load_cards()
	draw_card()
	phase = Phase.PROMPT

func _load_cards() -> void:
	var file: FileAccess = FileAccess.open("res://data/cards.json", FileAccess.READ)
	var content: String = file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(content)
	if typeof(parsed) != TYPE_ARRAY:
		push_error("GameState: res://data/cards.json must contain a JSON array of card objects.")
		cards = []
		return
	cards = parsed

## Draws a random card, avoiding the immediately previous one when possible.
func draw_card() -> void:
	if cards.is_empty():
		current_card = {}
		return

	var candidates: Array = cards
	if previous_card_id != "" && cards.size() > 1:
		candidates = cards.filter(func(card) -> bool:
			return card.id != previous_card_id
		)

	var index: int = rng.randi_range(0, candidates.size() - 1)
	current_card = candidates[index]
	previous_card_id = current_card.id

func get_meter(key: String) -> int:
	match key:
		"crown": return crown
		"church": return church
		"army": return army
		"treasury": return treasury
		_: return 0

func set_meter(key: String, value: int) -> void:
	match key:
		"crown": crown = clamp(value, METER_MIN, METER_MAX)
		"church": church = clamp(value, METER_MIN, METER_MAX)
		"army": army = clamp(value, METER_MIN, METER_MAX)
		"treasury": treasury = clamp(value, METER_MIN, METER_MAX)
		_: pass

func _meter_label(key: String) -> String:
	match key:
		"crown": return "Crown"
		"church": return "Church"
		"army": return "Army"
		"treasury": return "Treasury"
		_: return key.capitalize()

## Applies the chosen side's effects, stores the outcome, and moves to OUTCOME.
func choose(side: String) -> void:
	if phase != Phase.PROMPT:
		return

	var choice: Variant = current_card[side]
	if typeof(choice) != TYPE_DICTIONARY:
		push_error("GameState: choice side '%s' is missing on the current card." % [side])
		return

	var effects: Dictionary = choice.get("effects", {})
	if typeof(effects) == TYPE_DICTIONARY:
		for key in effects.keys():
			if key in ["crown", "church", "army", "treasury"]:
				var delta: int = int(effects[key])
				set_meter(key, get_meter(key) + delta)

	current_outcome = String(choice.get("outcome", ""))
	turns_survived += 1
	phase = Phase.OUTCOME

## Checks for game-over conditions, then either ends the run or draws the next card.
func advance_turn() -> void:
	for key in ["crown", "church", "army", "treasury"]:
		var value: int = get_meter(key)
		if value <= METER_MIN:
			phase = Phase.GAME_OVER
			game_over_reason = "Your %s has been depleted!" % [_meter_label(key)]
			return
		if value >= METER_MAX:
			phase = Phase.GAME_OVER
			game_over_reason = "Your %s has reached its limit!" % [_meter_label(key)]
			return

	draw_card()
	phase = Phase.PROMPT

## Resets meters, counters, and draws a fresh starting card.
func restart() -> void:
	crown = METER_START
	church = METER_START
	army = METER_START
	treasury = METER_START
	turns_survived = 0
	phase = Phase.PROMPT
	game_over_reason = ""
	current_outcome = ""
	previous_card_id = ""
	draw_card()
