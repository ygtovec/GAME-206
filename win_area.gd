extends Area3D
class_name WinArea

@export var player_group := "player"

var _triggered := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if _triggered:
		return

	if not _is_player_body(body):
		return

	_triggered = true
	set_deferred("monitoring", false)

	var pause_menu := get_node_or_null("/root/PauseMenu")
	if pause_menu != null and pause_menu.has_method("show_win_menu"):
		pause_menu.show_win_menu()


func _is_player_body(body: Node3D) -> bool:
	if body.is_in_group(player_group):
		return true

	for fuel_system: FuelSystem in get_tree().get_nodes_in_group("fuel_system"):
		if fuel_system.vehicle == body:
			return true

	return body.name == "VehicleRigidBody"
