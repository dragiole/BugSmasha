extends CharacterBody2D

@export var stats: Stats
@export var xp_reward: float = 50.0
@export var point_value: int = 10
@export var attack_range := 40.0
@export var attack_cooldown := 1.5
@export var corpse_z_index := -1

@export_group("Orbes d'XP (optionnel)")
@export var xp_orb_scene: PackedScene
@export var xp_orb_count := 3

@export_group("Ennemi rare")
@export var rare_hp_multiplier := 3.0
@export var rare_attack_multiplier := 1.5
@export var rare_armor_bonus := 15.0
@export var rare_xp_multiplier := 3.0
@export var rare_points_multiplier := 5.0

const RARE_ANIMATIONS := {
	"moveDown": "moveDown_Rare",
	"moveLateral": "moveLat_Rare",
	"moveUp": "moveUp_Rare",
	"deathDown": "RareDeath",
	"deathLateral": "RareDeath",
	"deathUp": "RareDeath"
}

var is_rare := false
var hp_multiplier := 1.0
var attack_multiplier := 1.0
var armor_bonus := 0.0

var target : CharacterBody2D = null
var is_dead := false
var _death_handled := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine = $StateMachine
@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var hitbox_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D

func _ready() -> void:
	if stats:
		stats = stats.duplicate()
		var hp := hp_multiplier * (rare_hp_multiplier if is_rare else 1.0)
		var attack := attack_multiplier * (rare_attack_multiplier if is_rare else 1.0)
		var armor := armor_bonus + (rare_armor_bonus if is_rare else 0.0)
		stats.set_enemy_scaling(hp, attack, armor)
		stats.died.connect(_on_stats_died)
	else:
		push_error("ERREUR : Pas de ressource Stats !")

	if is_rare:
		_apply_rare_animations()

	if detection_area:
		if not detection_area.body_entered.is_connected(_on_detection_area_body_entered):
			detection_area.body_entered.connect(_on_detection_area_body_entered)
		if not detection_area.body_exited.is_connected(_on_detection_area_body_exited):
			detection_area.body_exited.connect(_on_detection_area_body_exited)

	if attack_hitbox:
		if not attack_hitbox.body_entered.is_connected(_on_attack_hitbox_body_entered):
			attack_hitbox.body_entered.connect(_on_attack_hitbox_body_entered)
		hitbox_shape.set_deferred("disabled", true)

	target = get_tree().get_first_node_in_group("Player")

func _physics_process(_delta: float) -> void:
	if is_dead: return

	move_and_slide()

func get_animation_player() -> AnimationPlayer:
	return anim_player

func _apply_rare_animations() -> void:
	if not anim_player or not anim_player.has_animation_library(""):
		return

	var old_library := anim_player.get_animation_library("")
	var new_library := AnimationLibrary.new()

	for entry in old_library.get_animation_list():
		var anim_name := String(entry)
		var source_name: String = RARE_ANIMATIONS.get(anim_name, anim_name)
		if source_name != anim_name and old_library.has_animation(source_name):
			new_library.add_animation(anim_name, old_library.get_animation(source_name).duplicate())
		else:
			new_library.add_animation(anim_name, old_library.get_animation(anim_name))

	anim_player.remove_animation_library("")
	anim_player.add_animation_library("", new_library)

func _on_detection_area_body_entered(_body: Node2D) -> void:
	pass

func _on_detection_area_body_exited(_body: Node2D) -> void:
	pass

func set_hitbox_active(active: bool) -> void:
	if _death_handled:
		active = false
	hitbox_shape.set_deferred("disabled", not active)

func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and body.get("stats"):
		var final_dmg = stats.attack_dmg
		if randf() <= stats.crit_chance:
			final_dmg *= stats.crit_dmg
		body.stats.take_damage(final_dmg)

func take_damage(amount: float, attacker_stats: Stats) -> void:
	if not stats or stats.current_health <= 0: return

	stats.take_damage(amount)

	var is_crit := attacker_stats != null and amount > attacker_stats.attack_dmg + 0.01
	DamageNumber.spawn(get_tree().current_scene, global_position, amount, is_crit)

	sprite.modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	if is_instance_valid(sprite):
		sprite.modulate = Color.WHITE

func _on_stats_died() -> void:
	if _death_handled:
		return
	_death_handled = true
	_disable_collisions()
	z_index = corpse_z_index

	var reward := xp_reward * (rare_xp_multiplier if is_rare else 1.0)
	var points := int(round(point_value * (rare_points_multiplier if is_rare else 1.0)))
	GameScore.register_kill(points, is_rare)

	if xp_orb_scene:
		_spawn_xp_orbs(reward)
	else:
		var player = get_tree().get_first_node_in_group("Player")
		if player and player.stats:
			player.stats.add_xp(reward)

	if state_machine and state_machine.current_state:
		state_machine.current_state.exit()
		var death_state = state_machine.states.get("dead")
		if death_state:
			death_state.enter()
			state_machine.current_state = death_state
		else:
			queue_free()
	else:
		queue_free()

func _disable_collisions() -> void:
	collision_layer = 0
	collision_mask = 0
	_disable_shapes_in(self)


func _disable_shapes_in(node: Node) -> void:
	for child in node.get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.set_deferred("disabled", true)
		elif child is Area2D:
			child.set_deferred("monitoring", false)
			child.set_deferred("monitorable", false)
			_disable_shapes_in(child)


func _spawn_xp_orbs(total_xp: float) -> void:
	for i in xp_orb_count:
		var orb = xp_orb_scene.instantiate()
		orb.xp_value = total_xp / xp_orb_count
		get_tree().current_scene.add_child(orb)
		orb.global_position = global_position
