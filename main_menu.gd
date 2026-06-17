extends Control

const PLAYGROUND_SCENE := "res://playground.scn"


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file(PLAYGROUND_SCENE)


func _on_exit_button_pressed() -> void:
	get_tree().quit()
