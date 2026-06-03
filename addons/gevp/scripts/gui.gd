extends Control

@export var vehicle : Vehicle

@onready var speed_label = $VBoxContainer/Speed
@onready var rpm_label = $VBoxContainer/RPM
@onready var gear_label = $VBoxContainer/Rectangle/Gear

@onready var speed_needle = $VBoxContainer/Speedometer1/Pointershaft
@onready var rpm_needle = $VBoxContainer/Tachometer2/Pointershaft1

@export var max_speed := 220.0
@export var max_rpm := 9000.0

func _process(delta):
	if vehicle == null:
		return

	var speed_kmh = vehicle.speed * 3.6

	speed_label.text = str(round(speed_kmh)) + " km/h"
	rpm_label.text = str(round(vehicle.motor_rpm)) + " rpm"
	gear_label.text = str(vehicle.current_gear)

	var speed_ratio = clamp(speed_kmh / max_speed, 0.0, 1.0)
	speed_needle.rotation_degrees = lerp(-130.0, 130.0, speed_ratio)

	var rpm_ratio = clamp(vehicle.motor_rpm / max_rpm, 0.0, 1.0)
	rpm_needle.rotation_degrees = lerp(-200.0, 55.0, rpm_ratio)
