class_name LevelUpScreen
extends CanvasLayer

const CARD_COUNT := 3
const POINTS_PER_LEVEL_UP := 3

var _stats: Stats
var _pending := 0
var _points_left := 0
var _choices: Array[Dictionary] = []
var _counts: Array[int] = []
var _cards: Array[Dictionary] = []

var _title: Label
var _points_label: Label
var _confirm_button: Button

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	visible = false

func setup(stats: Stats) -> void:
	_stats = stats

func on_level_up(_new_level: int) -> void:
	_pending += 1
	if not visible:
		_open_next()


func _open_next() -> void:
	if _pending <= 0:
		return
	_pending -= 1

	_points_left = POINTS_PER_LEVEL_UP
	_choices = UpgradeData.generate_choices(_stats.luck, CARD_COUNT, _stats)
	_counts = []
	for i in CARD_COUNT:
		_counts.append(0)

	_title.text = "LEVEL UP!  (niveau %d)" % _stats.level
	_refresh()
	visible = true
	get_tree().paused = true

func _on_confirm() -> void:
	for i in CARD_COUNT:
		if _counts[i] > 0:
			var stat_id: String = _choices[i]["stat"]
			var rarity: int = _choices[i]["rarity"]
			_stats.apply_upgrade(stat_id, UpgradeData.increment(stat_id, rarity) * _counts[i])

	visible = false
	if _pending > 0:
		_open_next()
	else:
		get_tree().paused = false


func _on_plus(index: int) -> void:
	if _points_left <= 0 or _would_exceed_max(index):
		return
	_counts[index] += 1
	_points_left -= 1
	_refresh()

func _would_exceed_max(index: int) -> bool:
	var stat_id: String = _choices[index]["stat"]
	var rarity: int = _choices[index]["rarity"]
	var step := UpgradeData.increment(stat_id, rarity)
	var value := UpgradeData.current_value(_stats, stat_id) + step * _counts[index]
	return UpgradeData.is_value_maxed(stat_id, value)

func _on_minus(index: int) -> void:
	if _counts[index] <= 0:
		return
	_counts[index] -= 1
	_points_left += 1
	_refresh()


func _refresh() -> void:
	var spent := POINTS_PER_LEVEL_UP - _points_left
	_points_label.text = "Points restants : %d" % _points_left
	_confirm_button.disabled = spent <= 0

	for i in CARD_COUNT:
		var stat_id: String = _choices[i]["stat"]
		var rarity: int = _choices[i]["rarity"]
		var card: Dictionary = _cards[i]
		var color: Color = UpgradeData.RARITY_COLORS[rarity]
		var step := UpgradeData.increment(stat_id, rarity)

		card["rarity_label"].text = UpgradeData.RARITY_NAMES[rarity]
		card["rarity_label"].add_theme_color_override("font_color", color)
		card["name_label"].text = UpgradeData.STATS[stat_id]["name"]
		var current: float = UpgradeData.current_value(_stats, stat_id)
		var current_text := "Actuel : " + UpgradeData.format_value(stat_id, current)
		if _counts[i] > 0:
			current_text += "  →  " + UpgradeData.format_value(stat_id, current + step * _counts[i])
		card["current_label"].text = current_text
		card["step_label"].text = "%s par clic" % UpgradeData.format_gain(stat_id, step)
		card["total_label"].text = UpgradeData.format_gain(stat_id, step * _counts[i])
		card["count_label"].text = str(_counts[i])
		card["minus"].disabled = _counts[i] <= 0
		card["plus"].disabled = _points_left <= 0 or _would_exceed_max(i)
		card["style"].border_color = color

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	center.add_child(column)

	_title = _make_label("LEVEL UP!", 36)
	column.add_child(_title)

	_points_label = _make_label("", 20)
	column.add_child(_points_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	column.add_child(row)
	for i in CARD_COUNT:
		var card := _build_card(i)
		_cards.append(card)
		row.add_child(card["panel"])

	_confirm_button = Button.new()
	_confirm_button.text = "Confirmer"
	_confirm_button.custom_minimum_size = Vector2(180, 46)
	_confirm_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_confirm_button.pressed.connect(_on_confirm)
	column.add_child(_confirm_button)

func _build_card(index: int) -> Dictionary:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(230, 280)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.10, 0.14, 0.95)
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var rarity_label := _make_label("", 16)
	var name_label := _make_label("", 24)
	var current_label := _make_label("", 18)
	var step_label := _make_label("", 14)
	var total_label := _make_label("", 30)
	box.add_child(rarity_label)
	box.add_child(name_label)
	box.add_child(current_label)
	box.add_child(step_label)
	box.add_child(total_label)

	var controls := HBoxContainer.new()
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	controls.add_theme_constant_override("separation", 10)
	box.add_child(controls)

	var minus := Button.new()
	minus.text = "-"
	minus.custom_minimum_size = Vector2(44, 44)
	minus.pressed.connect(_on_minus.bind(index))
	controls.add_child(minus)

	var count_label := _make_label("0", 22)
	count_label.custom_minimum_size = Vector2(40, 0)
	controls.add_child(count_label)

	var plus := Button.new()
	plus.text = "+"
	plus.custom_minimum_size = Vector2(44, 44)
	plus.pressed.connect(_on_plus.bind(index))
	controls.add_child(plus)

	return {
		"panel": panel,
		"style": style,
		"rarity_label": rarity_label,
		"name_label": name_label,
		"current_label": current_label,
		"step_label": step_label,
		"total_label": total_label,
		"count_label": count_label,
		"minus": minus,
		"plus": plus
	}

func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	return label
