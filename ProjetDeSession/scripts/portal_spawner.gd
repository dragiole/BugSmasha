class_name PortalSpawner
extends Marker2D

signal portal_spawned(portal: Node2D)
signal portal_entered(player: Node2D)

@export var portal_scene: PackedScene
@export var spawn_time := 120.0
@export var spawn_level := 5
@export var debug_key: Key = KEY_P

@export_group("Collision")
@export var collision_radius := 28.0
@export var collision_offset := Vector2.ZERO

@export_group("Entrée du niveau du boss")
@export var interact_key: Key = KEY_E
@export var interact_radius := 100.0
@export var recommended_level := 5
@export_file("*.tscn") var boss_level_scene := "res://scenes/levels/BossLevel.tscn"
@export var announce_time := 6.0

var portal: Node2D
var _portal_body: StaticBody2D
var _time := 0.0
var _player_near := false
var _announce_label: Label
var _prompt_label: Label

func _ready() -> void:
	_build_ui()

func _process(delta: float) -> void:
	if is_instance_valid(portal):
		_update_prompt()
		return
	_time += delta
	if _time >= spawn_time or _player_level() >= spawn_level:
		spawn_portal()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if OS.is_debug_build() and event.keycode == debug_key:
		spawn_portal()
	elif event.keycode == interact_key and _player_near:
		get_viewport().set_input_as_handled()
		_enter_boss_level()

func spawn_portal() -> void:
	if is_instance_valid(portal):
		return

	if not portal_scene:
		push_error("PortalSpawner : glissez votre scène Portail dans 'Portal Scene' (Inspecteur du PortalMarker).")
		return
	portal = portal_scene.instantiate()
	portal.add_to_group("Portal")

	get_parent().add_child(portal)
	portal.global_position = global_position

	_add_collision()
	_play_portal_animation()
	_show_announcement()
	portal_spawned.emit(portal)

func _add_collision() -> void:
	var body := StaticBody2D.new()
	var shape := CircleShape2D.new()
	shape.radius = collision_radius
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = collision_offset
	body.add_child(collision)
	portal.add_child(body)
	_portal_body = body

	for node in get_tree().current_scene.find_children("*", "CharacterBody2D", true, false):
		_let_pass(node)
	get_tree().node_added.connect(_let_pass)

func _let_pass(node: Node) -> void:
	if is_instance_valid(_portal_body) and node is CharacterBody2D and not node.is_in_group("Player"):
		node.add_collision_exception_with(_portal_body)

func _play_portal_animation() -> void:
	var anim := portal.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if not anim or anim.is_playing():
		return
	var name_to_play := anim.autoplay
	if name_to_play == "":
		for anim_name in anim.get_animation_list():
			if anim_name != "RESET":
				name_to_play = anim_name
				break
	if name_to_play != "":
		anim.play(name_to_play)

func _player_level() -> int:
	var player = get_tree().get_first_node_in_group("Player")
	if player and player.get("stats"):
		return player.stats.level
	return 1

func _show_announcement() -> void:
	var level := _player_level()
	var text := "Le portail est apparu !\nNiveau %d recommandé" % recommended_level
	var color := Color(1.0, 0.9, 0.4)
	if level < recommended_level:
		text += "\n(vous êtes niveau %d)" % level
		color = Color(1.0, 0.45, 0.35)
	_announce_label.text = text
	_announce_label.add_theme_color_override("font_color", color)
	_announce_label.modulate.a = 1.0
	_announce_label.visible = true

	var tween := create_tween()
	tween.tween_interval(announce_time)
	tween.tween_property(_announce_label, "modulate:a", 0.0, 1.0)
	tween.tween_callback(_announce_label.hide)

func _update_prompt() -> void:
	var player := get_tree().get_first_node_in_group("Player") as Node2D
	_player_near = player != null and player.global_position.distance_to(portal.global_position) <= interact_radius
	_prompt_label.visible = _player_near
	if _player_near:
		var level := _player_level()
		var text := "Appuyez sur [%s] pour entrer dans le niveau du boss" % OS.get_keycode_string(interact_key)
		if level < recommended_level:
			text += "\nNiveau %d recommandé (vous : %d)" % [recommended_level, level]
		_prompt_label.text = text

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 15
	add_child(layer)

	_announce_label = _make_label(26)
	_announce_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_announce_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_announce_label.offset_top = 90
	_announce_label.visible = false
	layer.add_child(_announce_label)

	_prompt_label = _make_label(22)
	_prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_prompt_label.offset_bottom = -110
	_prompt_label.visible = false
	layer.add_child(_prompt_label)

func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	return label

func _enter_boss_level() -> void:
	var path := boss_level_scene
	if not ResourceLoader.exists(path):
		path = _find_scene_file("bosslevel.tscn")
	if path == "":
		push_error("PortalSpawner : scène du boss introuvable. Réglez 'Boss Level Scene' sur le PortalMarker (icône de dossier).")
		return

	var player := get_tree().get_first_node_in_group("Player") as Node2D
	portal_entered.emit(player)

	var hud = get_tree().get_first_node_in_group("HUD")
	if player and player.get("stats") and hud:
		GameScore.save_carry(player.stats, hud.elapsed)
	get_tree().paused = false
	get_tree().change_scene_to_file(path)

func _find_scene_file(file_name: String, dir_path: String = "res://") -> String:
	var dir := DirAccess.open(dir_path)
	if not dir:
		return ""
	for sub in dir.get_directories():
		if sub.begins_with(".") or sub == "addons":
			continue
		var found := _find_scene_file(file_name, dir_path.path_join(sub))
		if found != "":
			return found
	for file in dir.get_files():
		var normalized := file.to_lower().replace("_", "").replace("-", "").replace(" ", "")
		if normalized == file_name:
			return dir_path.path_join(file)
	return ""
