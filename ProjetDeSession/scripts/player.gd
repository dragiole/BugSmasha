extends CharacterBody2D

signal died

@export var projectile: PackedScene # Si vide, chargé automatiquement dans _ready()
@export var projectile_spawn_offset: float = 40.0
@export var projectile_spawn_height: Vector2 = Vector2.ZERO

@export var stats : Stats
@export var max_speed: float = 150.0
@export var acceleration: float = 10.0
@export var facing_right: bool = true
@export var hit_tint: Color = Color(1.0, 0.25, 0.25)
@export var hit_flash_duration: float = 0.2
@export var damage_number_color: Color = Color(1.0, 0.3, 0.3)

const PROJECTILE_PATH := "res://Scenes/projectile.tscn" # Vérifiez la casse du dossier

# Dernière direction saisie (utilisée pour attaquer à l'arrêt). Défaut : vers le bas.
var last_move_direction := Vector2.DOWN

# --- Cooldown d'attaque (affiché par la jauge du HUD) ---
var attack_cooldown_total := 0.0
var attack_cooldown_left := 0.0

var _last_health: float = 0.0
var _flash_tween: Tween

@onready var sprite: Sprite2D = $Sprite2D
var is_dead := false

func _ready() -> void:
	add_to_group("Player")

	# Filet de sécurité : fonctionne même si le slot Projectile n'est pas sauvegardé dans la scène
	if not projectile:
		projectile = load(PROJECTILE_PATH)

	if stats:
		stats = stats.duplicate()
		stats.init_stats()
		stats.current_health = stats.max_health
		_last_health = stats.current_health
		stats.health_changed.connect(_on_health_changed)
		stats.died.connect(_on_stats_died)
	else:
		push_error("Le joueur n'a pas de ressource Stats !")

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Mémorise la dernière direction saisie
	var input_dir := Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	if input_dir != Vector2.ZERO:
		last_move_direction = input_dir.normalized()

	attack_cooldown_left = max(attack_cooldown_left - delta, 0.0)
	move_and_slide()

func get_animation_player() -> AnimationPlayer:
	return %AnimationPlayer

# --- COOLDOWN D'ATTAQUE ---
func can_attack() -> bool:
	return attack_cooldown_left <= 0.0 and not is_dead

func start_attack_cooldown(duration: float) -> void:
	attack_cooldown_total = duration
	attack_cooldown_left = duration

# --- TIR ---
func shoot(direction: Vector2) -> void:
	if is_dead:
		return
	if not projectile:
		push_error("Aucune scène de projectile disponible pour le joueur !")
		return

	var dir_n := direction.normalized()
	var angle := dir_n.angle()

	var instance = projectile.instantiate()
	instance.dir = angle
	instance.spawnPos = global_position + projectile_spawn_height + dir_n * projectile_spawn_offset
	instance.spawnRot = angle
	instance.damage = stats.attack_dmg
	instance.shooter_stats = stats
	instance.shooter = self
	get_tree().current_scene.add_child.call_deferred(instance)

# --- MORT ---
func _on_stats_died() -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	died.emit()
	print("MORT du joueur")

	var anim := get_animation_player()
	if anim.has_animation("death"):
		anim.play("death")
		await get_tree().create_timer(anim.get_animation("death").length).timeout

	var game_over = get_tree().current_scene.get_node_or_null("%GameOver")
	if game_over:
		game_over.show()

		var son = game_over.get_node_or_null("AudioStreamPlayer")
		if son:
			son.play()
		else:
			push_error("AudioStreamPlayer introuvable dans GameOver !")

		get_tree().paused = true
		print("Game Over affiché")
	else:
		push_error("GameOver introuvable !")

# --- DÉGÂTS (flash rouge + chiffre) ---
func _on_health_changed(current: float, _max_hp: float) -> void:
	current = max(current, 0.0) # take_damage() émet avant de clamper à 0
	var damage := _last_health - current
	_last_health = current

	if damage > 0.0: # Ignore les soins (level up, etc.)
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
