extends CanvasLayer

@onready var return_button: Button = get_node_or_null("%Button") as Button

var _score_label: Label
var _music: AudioStreamPlayer
var _played := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if not return_button:
		for child in find_children("*", "Button", true, false):
			return_button = child
			break
	if return_button:
		return_button.pressed.connect(_go_to_main_menu)
	else:
		push_error("GameOver : aucun Button trouvé (mettez-le en nom unique %Button)")

	_music = get_node_or_null("%AudioStreamPlayer") as AudioStreamPlayer
	if not _music:
		for child in find_children("*", "AudioStreamPlayer", true, false):
			_music = child
			break
	if _music:
		_music.process_mode = Node.PROCESS_MODE_ALWAYS

	if _music:
		_music.stop()

	_build_score_label()

	await get_tree().process_frame
	var player = get_tree().get_first_node_in_group("Player")
	if player and player.has_signal("died"):
		if player.get("is_dead"):
			_on_player_died()
		else:
			player.died.connect(_on_player_died)

func _on_player_died() -> void:
	if _played:
		return
	_played = true
	visible = true
	get_tree().paused = true
	await get_tree().process_frame
	_score_label.text = "Score final : %d\nTemps : %02d:%02d  |  Niveau : %d\nEnnemis tués : %d (rares : %d)" % [
		GameScore.final_score,
		int(GameScore.final_time / 60.0), int(GameScore.final_time) % 60,
		GameScore.final_level,
		GameScore.kills, GameScore.rare_kills]
	if _music and not _music.playing:
		if _music.stream and "loop" in _music.stream:
			_music.stream.loop = false
		_music.play()

func _build_score_label() -> void:
	_score_label = get_node_or_null("%ScoreLabel") as Label
	if _score_label:
		return

	_score_label = Label.new()
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score_label.add_theme_font_size_override("font_size", 24)

	var parent := return_button.get_parent() if return_button else null
	if parent is Container:
		parent.add_child(_score_label)
		parent.move_child(_score_label, return_button.get_index())
		return

	_score_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_score_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_score_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_score_label.offset_bottom = -40
	add_child(_score_label)

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			get_viewport().set_input_as_handled()
			_go_to_main_menu()

func _go_to_main_menu() -> void:
	if _music:
		_music.stop()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu/MainMenu.tscn")
