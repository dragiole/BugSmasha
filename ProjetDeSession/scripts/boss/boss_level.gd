extends Node2D

@export var player_scene: PackedScene
@export var boss_scene: PackedScene
@export var boss_spawn_delay := 1.0

@export var extra_scenes: Array[PackedScene] = []

@export var kill_boss_key: Key = KEY_K

var _boss

@onready var player_spawner: Marker2D = $PlayerSpawner
@onready var boss_spawner: Marker2D = $BossSpawner

func _ready() -> void:
	_play_level_music()

	if not player_scene or not boss_scene:
		push_error("BossLevel : assignez 'Player Scene' et 'Boss Scene' dans l'Inspecteur !")
		return

	var player := player_scene.instantiate() as Node2D
	add_child(player)
	player.global_position = player_spawner.global_position
	if player.get("stats"):
		GameScore.apply_carry(player.stats)

	for scene in extra_scenes:
		if scene:
			add_child(scene.instantiate())

	if get_tree().get_nodes_in_group("WinMenu").is_empty():
		add_child(WinMenu.new())

	if boss_spawn_delay > 0.0:
		await get_tree().create_timer(boss_spawn_delay).timeout
	_boss = boss_scene.instantiate()
	add_child(_boss)
	_boss.global_position = boss_spawner.global_position

func _play_level_music() -> void:
	for child in get_children():
		if child is AudioStreamPlayer or child is AudioStreamPlayer2D:
			if child.stream:
				child.play()
			else:
				push_warning("BossLevel : l'AudioStreamPlayer '%s' n'a pas de Stream assigné." % child.name)
			return

func is_on_arcade() -> bool:
	return OS.get_executable_path().to_lower().contains("/home/prof/")

func manage_end_game() -> void:
	if is_on_arcade() :
		if Input.is_action_pressed("Hotkey") and Input.is_action_pressed("Quit"):
			get_tree().quit()
	else :
		if Input.is_action_just_pressed("Quit"):
			get_tree().quit()

func _process(_delta: float) -> void:
	manage_end_game()

func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == kill_boss_key:
		if is_instance_valid(_boss) and not _boss.is_dead and _boss.stats:
			_boss.stats.take_damage(999999.0)
