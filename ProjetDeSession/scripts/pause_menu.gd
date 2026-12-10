extends CanvasLayer


@export var toggle_action := "ui_cancel" 
@export_file("*.tscn") var main_menu_scene := "res://scenes/menu/MainMenu.tscn"

@export var main_panel: Control

var _resume_button: Button
var _options_button: Button
var _main_menu_button: Button
var _options_menu: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS 
	visible = false
	_set_always(self)

	_options_menu = _find_options_menu(self)
	_find_buttons()

	if not main_panel and _resume_button and _resume_button.get_parent() is Control:
		main_panel = _resume_button.get_parent()

	if _resume_button:
		_resume_button.pressed.connect(resume)
	if _options_button:
		_options_button.pressed.connect(_open_options)
	if _main_menu_button:
		_main_menu_button.pressed.connect(go_to_main_menu)
	if _options_menu:
		_options_menu.hide()
		_options_menu.closed.connect(_on_options_closed)


func _find_options_menu(node: Node) -> Control:
	for child in node.get_children():
		if child is Control and child.has_signal("closed") and child.has_method("open"):
			return child
		var found := _find_options_menu(child)
		if found:
			return found
	return null

func _find_buttons() -> void:
	_resume_button = get_node_or_null("%ResumeButton") as Button
	_options_button = get_node_or_null("%OptionsButton") as Button
	_main_menu_button = get_node_or_null("%MainMenuButton") as Button


	var buttons: Array[Button] = []
	for node in find_children("*", "Button", true, false):
		if _options_menu and _options_menu.is_ancestor_of(node):
			continue
		buttons.append(node)

	var rest: Array[Button] = []
	for b in buttons:
		if b != _resume_button and b != _options_button and b != _main_menu_button:
			rest.append(b)

	if not _resume_button and not rest.is_empty():
		_resume_button = rest.pop_front()
	if not _options_button and _options_menu and rest.size() > 1:
		_options_button = rest.pop_front()
	if not _main_menu_button and not rest.is_empty():
		_main_menu_button = rest.pop_front()


func _set_always(node: Node) -> void:
	for child in node.get_children():
		child.process_mode = Node.PROCESS_MODE_ALWAYS
		_set_always(child)

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(toggle_action):
		return
	if _is_blocked():
		return
	get_viewport().set_input_as_handled()
	if _options_menu and _options_menu.visible:
		_on_options_closed_by_key()
	elif visible:
		resume()
	else:
		pause()


func _is_blocked() -> bool:
	if get_tree().paused and not visible:
		return true 
	var player = get_tree().get_first_node_in_group("Player")
	return player != null and player.get("is_dead") == true

func _show_main_panel() -> void:
	if _options_menu:
		_options_menu.hide()
	if main_panel:
		main_panel.show()

func _open_options() -> void:
	if not _options_menu:
		return
	if main_panel:
		main_panel.hide()
	_options_menu.open()

func _on_options_closed() -> void:
	if main_panel:
		main_panel.show()
	if _options_button:
		_options_button.grab_focus()

func _on_options_closed_by_key() -> void:
	_options_menu.hide()
	_on_options_closed()

func pause() -> void:
	_show_main_panel()
	visible = true
	get_tree().paused = true 
	if _resume_button:
		_resume_button.grab_focus()

func resume() -> void:
	_show_main_panel()
	visible = false
	get_tree().paused = false

func go_to_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)
