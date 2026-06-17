extends CanvasLayer

const MAIN_MENU_SCENE := "res://main_menu.tscn"
const PLAYGROUND_SCENE := "res://playground.scn"

@onready var overlay: Control = $Overlay
@onready var continue_button: Button = $Overlay/CenterContainer/PanelContainer/MarginContainer/MenuButtons/ContinueButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_hide_pause_menu()


func _input(event: InputEvent) -> void:
	if not _is_playground_scene():
		return

	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		_toggle_pause_menu()
		get_viewport().set_input_as_handled()


func _toggle_pause_menu() -> void:
	if get_tree().paused:
		_resume_game()
	else:
		_pause_game()


func _pause_game() -> void:
	get_tree().paused = true
	overlay.show()
	continue_button.grab_focus()


func _resume_game() -> void:
	get_tree().paused = false
	_hide_pause_menu()


func _hide_pause_menu() -> void:
	overlay.hide()


func _is_playground_scene() -> bool:
	var current_scene := get_tree().current_scene
	return current_scene != null and current_scene.scene_file_path == PLAYGROUND_SCENE


func _on_continue_button_pressed() -> void:
	_resume_game()


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	_hide_pause_menu()
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
