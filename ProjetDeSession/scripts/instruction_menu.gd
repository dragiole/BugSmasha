class_name InstructionMenu
extends Control

signal closed

const GOAL_TEXT := "Survivez aux insectes, montez de niveau et améliorez votre personnage. Après 2 minutes, ou dès le niveau 5, un portail apparaît : entrez-y pour affronter le boss !"

const CONTROLS := [
	["Déplacement", "W A S D  ou  flèches"],
	["Attaquer", "Clic gauche de la souris"],
	["Esquive", "Maj (Shift)"],
	["Interagir / entrer dans le portail", "E"],
	["Pause", "Échap"],
]

const TIPS := [
	"Ramassez les orbes d'XP : 3 points d'amélioration par niveau.",
	"Les ennemis rares valent plus de points, mais sont plus forts.",
]

var _back_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	visible = false

func open() -> void:
	visible = true
	_back_button.grab_focus()

func close() -> void:
	visible = false
	closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		close()

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.8)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.10, 0.14, 0.97)
	style.set_border_width_all(3)
	style.border_color = Color(0.9, 0.8, 0.5)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)

	var title := _make_label("INSTRUCTIONS", 28, Color(1.0, 0.85, 0.3))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	column.add_child(_make_label("Objectif", 18, Color(0.6, 0.85, 1.0)))
	var goal := _make_label(GOAL_TEXT, 15)
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal.custom_minimum_size = Vector2(530, 0)
	column.add_child(goal)

	column.add_child(_make_label("Contrôles", 18, Color(0.6, 0.85, 1.0)))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 2)
	column.add_child(grid)
	for row in CONTROLS:
		grid.add_child(_make_label(row[0], 15))
		grid.add_child(_make_label(row[1], 15, Color(1.0, 0.85, 0.3)))

	column.add_child(_make_label("Conseils", 18, Color(0.6, 0.85, 1.0)))
	for tip in TIPS:
		var line := _make_label("•  " + tip, 15)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size = Vector2(530, 0)
		column.add_child(line)

	_back_button = Button.new()
	_back_button.text = "Retour"
	_back_button.custom_minimum_size = Vector2(160, 36)
	_back_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_back_button.pressed.connect(close)
	column.add_child(_back_button)

func _make_label(text: String, font_size: int, color: Color = Color.WHITE) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
