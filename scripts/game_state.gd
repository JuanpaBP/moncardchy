class_name GameState
extends RefCounted

const METER_MIN := 0
const METER_MAX := 100
const METER_START := 50
const METER_KEYS := ["crown", "church", "army", "treasury"]

enum Phase { PROMPT, OUTCOME, GAME_OVER }

var crown: int = METER_START
var church: int = METER_START
var army: int = METER_START
var treasury: int = METER_START

var turns_survived: int = 0
var phase: Phase = Phase.PROMPT
var game_over_reason: String = ""
var current_outcome: String = ""

var cards: Array = []
var current_card: Dictionary = {}
var previous_card_id: String = ""

var rng: RandomNumberGenerator

func _init() -> void:
	rng = RandomNumberGenerator.new()
	rng.randomize()
	_load_cards()
	draw_card()
	phase = Phase.PROMPT

func _load_cards() -> void:
	if not FileAccess.file_exists("res://data/cards.json"):
		push_error("GameState: res://data/cards.json does not exist.")
		cards = []
		return

	var file: FileAccess = FileAccess.open("res://data/cards.json", FileAccess.READ)
	if file == null:
		push_error("GameState: failed to open res://data/cards.json (err %d)." % FileAccess.get_open_error())
		cards = []
		return

	var content: String = file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(content)
	if typeof(parsed) != TYPE_ARRAY:
		push_error("GameState: res://data/cards.json must contain a JSON array.")
		cards = []
		return
	cards = parsed

func draw_card() -> void:
	if cards.is_empty():
		current_card = {}
		return

	var candidates: Array = cards
	if previous_card_id != "" and cards.size() > 1:
		candidates = cards.filter(func(card: Variant) -> bool:
			return typeof(card) == TYPE_DICTIONARY and String(card.get("id", "")) != previous_card_id
		)
		if candidates.is_empty():
			candidates = cards

	var index: int = rng.randi_range(0, candidates.size() - 1)
	current_card = candidates[index]
	previous_card_id = String(current_card.get("id", ""))

func get_meter(key: String) -> int:
	match key:
		"crown": return crown
		"church": return church
		"army": return army
		"treasury": return treasury
		_: return 0

func set_meter(key: String, value: int) -> void:
	var clamped: int = clampi(value, METER_MIN, METER_MAX)
	match key:
		"crown": crown = clamped
		"church": church = clamped
		"army": army = clamped
		"treasury": treasury = clamped
		_: pass

func _meter_label(key: String) -> String:
	match key:
		"crown": return "Crown"
		"church": return "Church"
		"army": return "Army"
		"treasury": return "Treasury"
		_: return key.capitalize()

func choose(side: String) -> void:
	if phase != Phase.PROMPT:
		return

	var choice: Variant = current_card.get(side, null)
	if typeof(choice) != TYPE_DICTIONARY:
		push_error("GameState: choice side '%s' is missing on the current card." % side)
		return

	var effects: Variant = choice.get("effects", {})
	if typeof(effects) == TYPE_DICTIONARY:
		for key in METER_KEYS:
			if effects.has(key):
				set_meter(key, get_meter(key) + int(effects[key]))

	current_outcome = String(choice.get("outcome", ""))
	turns_survived += 1
	phase = Phase.OUTCOME

func advance_turn() -> void:
	for key in METER_KEYS:
		var value: int = get_meter(key)
		if value <= METER_MIN:
			phase = Phase.GAME_OVER
			game_over_reason = "Your %s has been depleted!" % _meter_label(key)
			return
		if value >= METER_MAX:
			phase = Phase.GAME_OVER
			game_over_reason = "Your %s has reached its limit!" % _meter_label(key)
			return

	draw_card()
	phase = Phase.PROMPT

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
