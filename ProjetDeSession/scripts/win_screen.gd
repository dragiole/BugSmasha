class_name WinMenu
extends CanvasLayer

@export var victory_sound: AudioStream
const DEFAULT_VICTORY_SOUND := "res://audio/sfx/253177__suntemple__retro-accomplished-sfx.wav"
@export_file("*.tscn") var main_menu_scene := "res://scenes/menu/MainMenu.tscn"

var _title: Label
var _stats_label: Label
var _total_label: Label
var _button: Button
var _audio: AudioStreamPlayer
var _shown := false

func _ready() -> void:
	add_to_group("WinMenu")
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	visible = false

static func show_after(tree: SceneTree, delay: float) -> void:
	await tree.create_timer(delay).timeout
	tree.call_group("WinMenu", "show_victory")

func show_victory() -> void:
	if _shown:
		return
	_shown = true

	var elapsed := 0.0
	var level := 1
	var hud = get_tree().get_first_node_in_group("HUD")
	if hud:
		elapsed = hud.elapsed
		hud.running = false
	var player = get_tree().get_first_node_in_group("Player")
	if player and player.get("stats"):
		level = player.stats.level
	GameScore.finalize(elapsed, level)

	var time_points := int(elapsed * GameScore.POINTS_PER_SECOND)
	var level_points := (level - 1) * GameScore.POINTS_PER_LEVEL
	_stats_label.text = "Temps survécu  %02d:%02d   →   +%d\nNiveau atteint  %d   →   +%d\nEnnemis tués  %d (rares : %d)   →   +%d (boss inclus)" % [
		int(elapsed / 60.0), int(elapsed) % 60, time_points,
		level, level_points,
		GameScore.kills, GameScore.rare_kills, GameScore.kill_points]
	_total_label.text = "SCORE TOTAL : 0"

	visible = true
	get_tree().paused = true
	_button.grab_focus()
	var sound: AudioStream = victory_sound
	if not sound and ResourceLoader.exists(DEFAULT_VICTORY_SOUND):
		sound = load(DEFAULT_VICTORY_SOUND)
	if sound:
		_audio.stream = sound
		_audio.play()
	else:
		push_warning("WinMenu : son de victoire introuvable (%s)." % DEFAULT_VICTORY_SOUND)

	_title.modulate.a = 0.0
	create_tween().tween_property(_title, "modulate:a", 1.0, 0.8)

	var count := create_tween()
	count.tween_method(_set_total, 0, GameScore.final_score, 1.5).set_delay(0.6)

func _set_total(value: int) -> void:
	_total_label.text = "SCORE TOTAL : %d" % value

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			get_viewport().set_input_as_handled()
			_go_to_main_menu()

func _go_to_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 24)
	center.add_child(column)

	_title = _make_label("INSECTES ÉCRASÉS !", 64)
	_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	_title.add_theme_constant_override("outline_size", 8)
	_title.add_theme_color_override("font_outline_color", Color.BLACK)
	column.add_child(_title)

	column.add_child(_make_label("Le boss est vaincu", 22))

	_stats_label = _make_label("", 26)
	column.add_child(_stats_label)

	_total_label = _make_label("SCORE TOTAL : 0", 40)
	_total_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	_total_label.add_theme_constant_override("outline_size", 6)
	_total_label.add_theme_color_override("font_outline_color", Color.BLACK)
	column.add_child(_total_label)

	_button = Button.new()
	_button.text = "Menu principal"
	_button.custom_minimum_size = Vector2(240, 54)
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.pressed.connect(_go_to_main_menu)
	column.add_child(_button)

	_audio = AudioStreamPlayer.new()
	add_child(_audio)

func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	return label
