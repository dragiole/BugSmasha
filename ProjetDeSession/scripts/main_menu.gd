class_name MainMenu
extends Control

@onready var options_menu : OptionsMenu = $OptionMenu
@onready var start_button : Button = %StartButton
@onready var options_button : Button = %OptionsButton
@onready var instruction_button : Button = %InstructionButton
@onready var exit_button : Button = %ExitButton
@onready var music : AudioStreamPlayer = %AudioStreamPlayer

var instructions_menu: InstructionMenu

func _ready() -> void:
	instructions_menu = InstructionMenu.new()
	add_child(instructions_menu)

	start_button.pressed.connect(_on_start_pressed)
	options_button.pressed.connect(_on_options_pressed)
	instruction_button.pressed.connect(_on_instructions_pressed)
	exit_button.pressed.connect(_on_quit_pressed)
	options_menu.closed.connect(_on_options_closed)
	instructions_menu.closed.connect(_on_instructions_closed)
	start_button.grab_focus()
	music.play()

func _on_options_pressed() -> void:
	options_menu.open()

func _on_options_closed() -> void:
	options_button.grab_focus()

func _on_instructions_pressed() -> void:
	instructions_menu.open()

func _on_instructions_closed() -> void:
	instruction_button.grab_focus()

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/world.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
