extends Node2D

@export var enemy_scene: PackedScene
@export var initial_spawn_delay: float = 2.0
@export var min_spawn_time: float = 3.0
@export var max_spawn_time: float = 8.0

@export var time_between_difficulty_increase: float = 30.0
@export var spawn_speed_increase: float = 0.5

@export_group("Spawn hors caméra")
@export var camera_margin: float = 80.0
@export var camera_margin_random: float = 60.0

@export_group("Évitement des murs et zones")
@export_flags_2d_physics var wall_collision_mask: int = 1
@export var spawn_clearance_radius: float = 20.0
@export var deadzone_group: String = "Deadzone"
@export var deadzone_name_prefix: String = "Deadzone"
@export var max_spawn_attempts: int = 15

@export_group("Stats des ennemis selon le temps")
@export var hp_growth_per_minute: float = 0.20
@export var attack_growth_per_minute: float = 0.15
@export var armor_growth_per_minute: float = 3.0

@export_group("Ennemis rares")
@export var rare_chance_start: float = 0.05
@export var rare_chance_per_minute: float = 0.01
@export var rare_chance_max: float = 0.30

var time_elapsed: float = 0.0
var total_time: float = 0.0
var current_difficulty_multiplier: float = 1.0

@onready var timer: Timer = $Timer

func _ready() -> void:
	if not enemy_scene:
		push_error("ERREUR : Aucune scène d'ennemi assignée dans l'Inspecteur !")
		return

	if not timer:
		push_error("ERREUR : Le nœud Timer est introuvable !")
		return

	timer.timeout.connect(_on_timer_timeout)
	timer.wait_time = initial_spawn_delay
	timer.start()

func _process(delta: float) -> void:
	total_time += delta

	time_elapsed += delta
	if time_elapsed >= time_between_difficulty_increase:
		time_elapsed = 0.0
		current_difficulty_multiplier += spawn_speed_increase
		current_difficulty_multiplier = clamp(current_difficulty_multiplier, 1.0, 5.0)

func _on_timer_timeout() -> void:
	_spawn_enemy()

	var next_time = randf_range(min_spawn_time, max_spawn_time)
	next_time = next_time / current_difficulty_multiplier
	timer.wait_time = max(0.5, next_time)
	timer.start()

func _spawn_enemy() -> void:
	var camera := get_viewport().get_camera_2d()
	if not camera:
		push_error("ERREUR : Aucune Camera2D active, impossible de placer les ennemis !")
		return

	var spawn_pos := Vector2.ZERO
	var found := false
	for attempt in max_spawn_attempts:
		spawn_pos = _get_position_outside_camera(camera)
		if _is_spawn_position_free(spawn_pos):
			found = true
			break
	if not found:
		return

	var enemy = enemy_scene.instantiate()

	var minutes := total_time / 60.0
	enemy.set("hp_multiplier", 1.0 + hp_growth_per_minute * minutes)
	enemy.set("attack_multiplier", 1.0 + attack_growth_per_minute * minutes)
	enemy.set("armor_bonus", armor_growth_per_minute * minutes)
	var rare_chance := minf(rare_chance_start + rare_chance_per_minute * minutes, rare_chance_max)
	enemy.set("is_rare", randf() < rare_chance)

	var parent: Node = get_tree().current_scene if get_tree().current_scene else self
	parent.add_child(enemy)
	enemy.global_position = spawn_pos

	if enemy.has_method("snap_to_floor"):
		enemy.snap_to_floor()

func _get_position_outside_camera(camera: Camera2D) -> Vector2:
	var view_size: Vector2 = get_viewport().get_visible_rect().size / camera.zoom
	var half: Vector2 = view_size / 2.0 + Vector2.ONE * (camera_margin + randf() * camera_margin_random)
	var center: Vector2 = camera.get_screen_center_position()

	var perimeter := 4.0 * (half.x + half.y)
	var d := randf() * perimeter
	var local: Vector2
	if d < 2.0 * half.x:
		local = Vector2(-half.x + d, -half.y)
	elif d < 4.0 * half.x:
		local = Vector2(-half.x + (d - 2.0 * half.x), half.y)
	elif d < 4.0 * half.x + 2.0 * half.y:
		local = Vector2(-half.x, -half.y + (d - 4.0 * half.x))
	else:
		local = Vector2(half.x, -half.y + (d - 4.0 * half.x - 2.0 * half.y))
	return center + local

func _is_spawn_position_free(pos: Vector2) -> bool:
	var shape := CircleShape2D.new()
	shape.radius = spawn_clearance_radius
	var space := get_world_2d().direct_space_state

	var walls := PhysicsShapeQueryParameters2D.new()
	walls.shape = shape
	walls.transform = Transform2D(0.0, pos)
	walls.collision_mask = wall_collision_mask
	walls.collide_with_bodies = true
	walls.collide_with_areas = false
	if not space.intersect_shape(walls, 1).is_empty():
		return false

	var zones := PhysicsShapeQueryParameters2D.new()
	zones.shape = shape
	zones.transform = Transform2D(0.0, pos)
	zones.collision_mask = 0xFFFFFFFF
	zones.collide_with_bodies = false
	zones.collide_with_areas = true
	for hit in space.intersect_shape(zones, 32):
		var zone := hit["collider"] as Node
		if zone and _is_deadzone(zone):
			return false
	return true

func _is_deadzone(node: Node) -> bool:
	if deadzone_group != "" and node.is_in_group(deadzone_group):
		return true
	return deadzone_name_prefix != "" and node.name.begins_with(deadzone_name_prefix)
