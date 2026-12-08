extends Node2D

# --- CONFIGURATION ---
@export var spawn_radius: float = 80.0 # Rayon autour de chaque point de spawn
@export var min_spawn_radius: float = 0.0 # Distance minimale (évite de spawn pile sur le marqueur)
@export var isometric_squash: float = 0.5 # 0.5 = zone aplatie en ellipse (vue iso), 1.0 = cercle parfait
@export var enemy_scene: PackedScene # Glissez votre scene enemy.tscn ici dans l'Inspecteur
@export var initial_spawn_delay: float = 2.0 # Temps avant le premier ennemi
@export var min_spawn_time: float = 3.0 # Temps minimum entre deux ennemis
@export var max_spawn_time: float = 8.0 # Temps maximum entre deux ennemis

# Difficulté (optionnel)
@export var time_between_difficulty_increase: float = 30.0
@export var spawn_speed_increase: float = 0.5

# --- VARIABLES INTERNES ---
var spawn_points: Array[Marker2D] = []
var time_elapsed: float = 0.0
var current_difficulty_multiplier: float = 1.0

@onready var timer: Timer = $Timer

func _ready() -> void:
	print("--- Initialisation du Spawner ---")
	
	# 1. Vérification de la scène d'ennemi
	if not enemy_scene:
		push_error("ERREUR : Aucune scène d'ennemi assignée dans l'Inspecteur !")
		return

	# 2. Récupération des points de spawn (Marker2D)
	for child in get_children():
		if child is Marker2D:
			spawn_points.append(child)
			
	if spawn_points.is_empty():
		push_error("ERREUR : Aucun Marker2D trouvé en enfant du Spawner !")
		return
	print("Points de spawn trouvés : ", spawn_points.size())
	
	# 3. Vérification du Timer
	if not timer:
		push_error("ERREUR : Le nœud Timer est introuvable !")
		return
	
	# 4. Connexion et démarrage du Timer
	timer.timeout.connect(_on_timer_timeout)
	timer.wait_time = initial_spawn_delay
	timer.start()
	print("Timer démarré. Premier spawn dans ", timer.wait_time, " secondes.")

func _process(delta: float) -> void:
	# Gestion de la difficulté
	time_elapsed += delta
	if time_elapsed >= time_between_difficulty_increase:
		time_elapsed = 0.0
		current_difficulty_multiplier += spawn_speed_increase
		current_difficulty_multiplier = clamp(current_difficulty_multiplier, 1.0, 5.0)
		print("Difficulté augmentée ! Vitesse de spawn x", current_difficulty_multiplier)

func _on_timer_timeout() -> void:
	print("Le timer a sonné ! Spawn d'un ennemi...")
	_spawn_enemy()
	
	# Calcul du temps pour le prochain spawn
	var next_time = randf_range(min_spawn_time, max_spawn_time)
	next_time = next_time / current_difficulty_multiplier # Plus difficile = plus rapide
	timer.wait_time = max(0.5, next_time) # Minimum 0.5 seconde
	timer.start()
	print("Prochain spawn dans ", timer.wait_time, " secondes.")

func _spawn_enemy() -> void:
	if spawn_points.is_empty():
		print("Erreur : pas de points de spawn.")
		return
		
	# Choix aléatoire d'un point, puis d'une position aléatoire autour
	var random_point: Marker2D = spawn_points.pick_random()
	var spawn_pos: Vector2 = random_point.global_position + _get_random_offset()
	
	var enemy = enemy_scene.instantiate()
	
	var parent: Node = get_tree().current_scene if get_tree().current_scene else self
	parent.add_child(enemy)
	enemy.global_position = spawn_pos # Après add_child pour que la position globale soit correcte
	
	# On force l'ennemi à se poser sur le sol
	if enemy.has_method("snap_to_floor"):
		enemy.snap_to_floor()
	
	print("Ennemi spawné à la position : ", enemy.global_position)

func _get_random_offset() -> Vector2:
	var angle: float = randf() * TAU
	# sqrt() pour une répartition uniforme dans le disque (sinon trop de spawns au centre)
	var t: float = randf()
	var distance: float = lerp(min_spawn_radius, spawn_radius, sqrt(t))
	var offset := Vector2(cos(angle), sin(angle)) * distance
	offset.y *= isometric_squash # Aplatit verticalement pour coller à la perspective iso
	return offset
