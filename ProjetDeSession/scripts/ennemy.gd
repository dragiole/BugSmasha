extends CharacterBody2D

@export var stats: Stats 
@export var xp_reward: float = 50.0
@export var attack_range := 40.0 
@export var attack_cooldown := 1.5 
@export var xp_orb_scene: PackedScene 
@export var xp_orb_count := 3

var target : CharacterBody2D = null
var is_dead := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine = $StateMachine
@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var hitbox_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D

func _ready() -> void:
	if stats:
		stats = stats.duplicate()
		stats.init_stats()
		stats.current_health = stats.max_health
		stats.died.connect(_on_stats_died)
	else:
		push_error("ERREUR : Pas de ressource Stats !")
		
	if detection_area:
		if not detection_area.body_entered.is_connected(_on_detection_area_body_entered):
			detection_area.body_entered.connect(_on_detection_area_body_entered)
		if not detection_area.body_exited.is_connected(_on_detection_area_body_exited):
			detection_area.body_exited.connect(_on_detection_area_body_exited)
		
	if attack_hitbox:
		if not attack_hitbox.body_entered.is_connected(_on_attack_hitbox_body_entered):
			attack_hitbox.body_entered.connect(_on_attack_hitbox_body_entered)
		hitbox_shape.set_deferred("disabled", true) # Hitbox éteinte par défaut

func _physics_process(delta: float) -> void:
	if is_dead: return 
	
	# Plus de gravité pour éviter que l'ennemi ne s'écrase au sol en isométrique
	move_and_slide()

func get_animation_player() -> AnimationPlayer:
	return anim_player

# --- DÉTECTION DU JOUEUR ---
func _on_detection_area_body_entered(body: Node2D) -> void:
	print("Zone : ", body.name, " | dans Player ? ", body.is_in_group("Player"))
	if body.is_in_group("Player"):
		target = body

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target:
		target = null

# --- COMBAT ---
func set_hitbox_active(active: bool) -> void:
	hitbox_shape.set_deferred("disabled", not active)

func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and body.has_method("take_damage"):
		var final_dmg = stats.attack_dmg
		if randf() <= stats.crit_chance:
			final_dmg *= stats.crit_dmg
		body.stats.take_damage(final_dmg)

func take_damage(amount: float, attacker_stats: Stats) -> void:
	if not stats or stats.current_health <= 0: return
	
	stats.take_damage(amount)
	sprite.modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	if is_instance_valid(sprite):
		sprite.modulate = Color.WHITE

func _spawn_xp_orbs() -> void:
	if not xp_orb_scene:
		return
	for i in xp_orb_count:
		var orb = xp_orb_scene.instantiate()
		orb.xp_value = xp_reward / xp_orb_count
		get_tree().current_scene.add_child(orb)
		orb.global_position = global_position


func _on_stats_died() -> void:
	print("SIGNAL DIED REÇU ! L'ennemi est mort.")
	var player = get_tree().get_first_node_in_group("Player")
	if player and player.stats:
		_spawn_xp_orbs()
	
	if state_machine and state_machine.current_state:
		state_machine.current_state.exit()
		var death_state = state_machine.states.get("dead")
		if death_state:
			death_state.enter()
			state_machine.current_state = death_state
		else:
			queue_free()
