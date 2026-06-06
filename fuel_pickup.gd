extends Area3D
class_name FuelPickup

@export var fuel_amount: float = 25.0
@export var rotation_speed: float = 1.5

var _collected := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	rotate_y(rotation_speed * delta)


func _on_body_entered(body: Node3D) -> void:
	if _collected:
		return

	for fuel_system: FuelSystem in get_tree().get_nodes_in_group("fuel_system"):
		if fuel_system.vehicle == body and fuel_system.add_fuel(fuel_amount) > 0.0:
			_collected = true
			set_deferred("monitoring", false)
			queue_free()
			return
