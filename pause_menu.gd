extends CanvasLayer

const MAIN_MENU_SCENE := "res://main_menu.tscn"
const PLAYGROUND_SCENE := "res://playground.scn"

enum MenuMode {
	PAUSE,
	LOSE,
	WIN,
}

@onready var overlay: Control = $Overlay
@onready var title_label: Label = $Overlay/CenterContainer/PanelContainer/MarginContainer/MenuContent/TitleLabel
@onready var continue_button: Button = $Overlay/CenterContainer/PanelContainer/MarginContainer/MenuContent/ContinueButton

var _menu_mode := MenuMode.PAUSE
var _restart_scene_path := PLAYGROUND_SCENE


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)
	_connect_existing_fuel_systems()
	_hide_pause_menu()


func _input(event: InputEvent) -> void:
	if not _is_playground_scene():
		return

	if _menu_mode != MenuMode.PAUSE:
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
	_show_pause_menu()


func _show_pause_menu() -> void:
	_menu_mode = MenuMode.PAUSE
	title_label.text = "Paused"
	continue_button.text = "Continue"
	get_tree().paused = true
	overlay.show()
	continue_button.grab_focus()


func _resume_game() -> void:
	get_tree().paused = false
	_hide_pause_menu()


func _hide_pause_menu() -> void:
	overlay.hide()
	_menu_mode = MenuMode.PAUSE


func _is_playground_scene() -> bool:
	var current_scene := get_tree().current_scene
	return current_scene != null and current_scene.scene_file_path == PLAYGROUND_SCENE


func _on_continue_button_pressed() -> void:
	if _menu_mode == MenuMode.LOSE or _menu_mode == MenuMode.WIN:
		_restart_gameplay_scene()
	else:
		_resume_game()


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	_hide_pause_menu()
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _on_node_added(node: Node) -> void:
	if node is FuelSystem:
		_connect_fuel_system(node)


func _connect_existing_fuel_systems() -> void:
	for fuel_system: FuelSystem in get_tree().get_nodes_in_group("fuel_system"):
		_connect_fuel_system(fuel_system)


func _connect_fuel_system(fuel_system: FuelSystem) -> void:
	if fuel_system.fuel_depleted.is_connected(_on_fuel_depleted):
		return

	fuel_system.fuel_depleted.connect(_on_fuel_depleted)


func show_lose_menu() -> void:
	if _menu_mode == MenuMode.LOSE or _menu_mode == MenuMode.WIN:
		return

	_show_game_over_menu(MenuMode.LOSE, "You Lost")


func show_win_menu() -> void:
	if _menu_mode == MenuMode.LOSE or _menu_mode == MenuMode.WIN:
		return

	_show_game_over_menu(MenuMode.WIN, "You Won")


func _on_fuel_depleted() -> void:
	show_lose_menu()


func _show_game_over_menu(mode: int, title: String) -> void:
	var current_scene := get_tree().current_scene
	if current_scene != null and current_scene.scene_file_path != "":
		_restart_scene_path = current_scene.scene_file_path
	else:
		_restart_scene_path = PLAYGROUND_SCENE

	_menu_mode = mode
	title_label.text = title
	continue_button.text = "Restart"
	get_tree().paused = true
	overlay.show()
	continue_button.grab_focus()


func _restart_gameplay_scene() -> void:
	get_tree().paused = false
	_hide_pause_menu()
	get_tree().change_scene_to_file(_restart_scene_path)
