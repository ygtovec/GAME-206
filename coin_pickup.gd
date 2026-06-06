extends Area3D
class_name CoinPickup

@export var coinScoreValue: float = 100.0
@export var rotation_speed: float = 2.5

var _collected := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	rotate_y(rotation_speed * delta)


func _on_body_entered(body: Node3D) -> void:
	if _collected:
		return

	for score_system: ScoreSystem in get_tree().get_nodes_in_group("score_system"):
		if score_system.fuel_system != null and score_system.fuel_system.vehicle == body:
			_collected = true
			set_deferred("monitoring", false)
			score_system.add_score(coinScoreValue)
			queue_free()
			return
