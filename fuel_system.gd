extends Node
class_name FuelSystem

signal fuel_depleted

@export_group("Fuel")
@export var maxFuel: float = 100.0
@export var currentFuel: float = 100.0
@export var fuelDrainRate: float = 2.0

@export_group("References")
@export var vehicle: Vehicle
@export var fuel_ui: ProgressBar
@export var fuel_label: Label

var _fuel_depleted_emitted := false


func _ready() -> void:
	add_to_group("fuel_system")
	maxFuel = maxf(maxFuel, 0.0)
	currentFuel = maxFuel
	_fuel_depleted_emitted = false
	_update_ui()


func _physics_process(delta: float) -> void:
	if vehicle == null:
		return

	if currentFuel <= 0.0:
		currentFuel = 0.0
		vehicle.throttle_input = 0.0
		_emit_fuel_depleted_once()
	elif absf(vehicle.speed) > 0.1:
		currentFuel = maxf(currentFuel - maxf(fuelDrainRate, 0.0) * delta, 0.0)
		if currentFuel <= 0.0:
			vehicle.throttle_input = 0.0
			_emit_fuel_depleted_once()

	_update_ui()


func has_fuel() -> bool:
	return currentFuel > 0.0


func add_fuel(amount: float) -> float:
	var previous_fuel := currentFuel
	currentFuel = clampf(currentFuel + maxf(amount, 0.0), 0.0, maxFuel)
	_update_ui()
	return currentFuel - previous_fuel


func _update_ui() -> void:
	if fuel_ui != null:
		fuel_ui.max_value = maxFuel
		fuel_ui.value = currentFuel

	if fuel_label != null:
		fuel_label.text = "Fuel: %d / %d" % [roundi(currentFuel), roundi(maxFuel)]


func _emit_fuel_depleted_once() -> void:
	if _fuel_depleted_emitted:
		return

	_fuel_depleted_emitted = true
	fuel_depleted.emit()
	var pause_menu := get_node_or_null("/root/PauseMenu")
	if pause_menu != null and pause_menu.has_method("show_lose_menu"):
		pause_menu.show_lose_menu()
