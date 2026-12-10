extends CharacterBody2D

signal died

@export var projectile: PackedScene
@export var projectile_spawn_offset: float = 40.0
@export var projectile_spawn_height: Vector2 = Vector2.ZERO
@export var projectile_spread_degrees: float = 12.0

@export var stats : Stats
@export var max_speed: float = 150.0
@export var acceleration: float = 10.0
@export var facing_right: bool = true
@export var hit_tint: Color = Color(1.0, 0.25, 0.25)
@export var hit_flash_duration: float = 0.2
@export var damage_number_color: Color = Color(1.0, 0.3, 0.3)

const PROJECTILE_PATH := "res://Scenes/projectile.tscn"

var last_move_direction := Vector2.DOWN
const FACING_HOLD_TIME := 0.08
var _pending_dir := Vector2.ZERO
var _pending_time := 0.0

var attack_cooldown_total := 0.0
var attack_cooldown_left := 0.0

var _base_max_speed: float = 0.0
const REGEN_INTERVAL := 0.5

var _regen_timer := 0.0
var _last_health: float = 0.0
var _flash_tween: Tween

@onready var sprite: Sprite2D = $Sprite2D
var is_dead := false

func _ready() -> void:
	add_to_group("Player")
	_base_max_speed = max_speed

	if not projectile:
		projectile = load(PROJECTILE_PATH)

	if not stats:
		push_warning("Le joueur n'a pas de ressource Stats dans l'Inspecteur : stats par défaut utilisées.")
		stats = Stats.new()
	else:
		stats = stats.duplicate()
	stats.init_stats()
	stats.current_health = stats.max_health
	_last_health = stats.current_health
	stats.health_changed.connect(_on_health_changed)
	stats.died.connect(_on_stats_died)

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if stats:
		max_speed = _base_max_speed + stats.move_speed_bonus

	var input_dir := Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	if input_dir != Vector2.ZERO:
		var dir_n := input_dir.normalized()
		if dir_n.distance_to(_pending_dir) > 0.1:
			_pending_dir = dir_n
			_pending_time = 0.0
		_pending_time += delta
		if _pending_time >= FACING_HOLD_TIME:
			last_move_direction = _pending_dir
	else:
		_pending_time = 0.0

	attack_cooldown_left = max(attack_cooldown_left - delta, 0.0)
	_apply_regen(delta)
	move_and_slide()

func _apply_regen(delta: float) -> void:
	if not stats or stats.regen <= 0.0:
		return
	_regen_timer += delta
	if _regen_timer >= REGEN_INTERVAL:
		stats.heal(stats.regen * _regen_timer)
		_regen_timer = 0.0

func get_animation_player() -> AnimationPlayer:
	return %AnimationPlayer

func can_attack() -> bool:
	return attack_cooldown_left <= 0.0 and not is_dead

func start_attack_cooldown(duration: float) -> void:
	attack_cooldown_total = duration
	attack_cooldown_left = duration

func shoot(direction: Vector2) -> void:
	if is_dead:
		return
	if not projectile:
		push_error("Aucune scène de projectile disponible pour le joueur !")
		return

	var count: int = max(stats.projectile_count, 1)
	var dir_n := direction.normalized()

	for i in count:
		var offset_angle := deg_to_rad((i - (count - 1) / 2.0) * projectile_spread_degrees)
		_spawn_projectile(dir_n.rotated(offset_angle))

func _spawn_projectile(shot_direction: Vector2) -> void:
	var angle := shot_direction.angle()

	var instance = projectile.instantiate()
	instance.dir = angle
	instance.spawnPos = global_position + projectile_spawn_height + shot_direction * projectile_spawn_offset
	instance.spawnRot = angle
	var shot_damage := stats.attack_dmg
	if randf() < stats.crit_chance:
		shot_damage *= stats.crit_dmg
	instance.damage = shot_damage
	instance.shooter_stats = stats
	instance.shooter = self
	get_tree().current_scene.add_child.call_deferred(instance)

func _on_stats_died() -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	died.emit()

	var anim := get_animation_player()
	if anim.has_animation("death"):
		anim.play("death")
		await get_tree().create_timer(anim.get_animation("death").length).timeout

	var game_over = _find_game_over()
	if game_over:
		game_over.show()

		var son = game_over.get_node_or_null("AudioStreamPlayer")
		if son:
			son.play()
		else:
			push_error("AudioStreamPlayer introuvable dans GameOver !")

		get_tree().paused = true
	else:
		push_error("GameOver introuvable !")

func _find_game_over() -> Node:
	var scene := get_tree().current_scene
	if not scene:
		return null
	var found := scene.get_node_or_null("%GameOver")
	if not found:
		found = get_tree().get_first_node_in_group("GameOver")
	if not found:
		found = scene.find_child("GameOver", true, false)
	return found

func _on_health_changed(current: float, _max_hp: float) -> void:
	current = max(current, 0.0)
	var damage := _last_health - current
	_last_health = current

	if damage > 0.0:
		_flash_red()
		_show_damage_number(damage)

func _flash_red() -> void:
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()
	sprite.modulate = hit_tint
	_flash_tween = create_tween()
	_flash_tween.tween_property(sprite, "modulate", Color.WHITE, hit_flash_duration)

func _show_damage_number(amount: float) -> void:
	var label := Label.new()
	label.text = str(int(round(amount)))
	label.z_index = 100
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", damage_number_color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)

	var parent: Node = get_tree().current_scene if get_tree().current_scene else self
	parent.add_child(label)
	label.global_position = global_position + Vector2(-8 + randf_range(-10, 10), -50)

	var tween := label.create_tween().set_parallel(true)
	tween.tween_property(label, "global_position:y", label.global_position.y - 30, 0.6)
	tween.tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.2)
	tween.chain().tween_callback(label.queue_free)
