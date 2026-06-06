extends Node
class_name ScoreSystem

@export_group("Score")
@export var scorePerSecond: float = 10.0
@export var total_score: float = 0.0

@export_group("References")
@export var fuel_system: FuelSystem
@export var score_label: Label


func _ready() -> void:
	add_to_group("score_system")
	_update_ui()


func _process(delta: float) -> void:
	if fuel_system != null and fuel_system.has_fuel():
		total_score += maxf(scorePerSecond, 0.0) * delta
		_update_ui()


func add_score(amount: float) -> void:
	total_score += maxf(amount, 0.0)
	_update_ui()


func _update_ui() -> void:
	if score_label != null:
		score_label.text = "Score: %d" % floori(total_score)
