class_name Boss
extends CharacterBody2D

@export var stats: Stats
@export var xp_reward := 500.0
@export var point_value := 500
@export var art_faces_right := true

@export_group("Stats du boss (fixes)")
@export var boss_max_health := 1000.0
@export var armor := 0.0

@export_group("Orbes d'XP (optionnel)")
@export var xp_orb_scene: PackedScene
@export var xp_orb_count := 8

@export_group("Effets de mort")
@export var poof_texture: Texture2D
@export var soul_texture: Texture2D

var target: CharacterBody2D = null
var is_dead := false
var _death_handled := false
var _tint_tween: Tween

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine = $StateMachine
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var hitbox_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var body_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	if stats:
		stats = stats.duplicate()
		stats.base_max_health = boss_max_health
		stats.base_armor = armor
		stats.set_enemy_scaling(1.0, 1.0, 0.0)
		stats.died.connect(_on_stats_died)
	else:
		push_error("Boss : pas de ressource Stats !")

	hitbox_shape.set_deferred("disabled", true)
	target = get_tree().get_first_node_in_group("Player")

	var health_bar := BossHealthBar.new()
	health_bar.setup(self)
	get_tree().current_scene.add_child.call_deferred(health_bar)

	if state_machine:
		for child in state_machine.get_children():
			if "boss" in child:
				child.boss = self

func _physics_process(_delta: float) -> void:
	if is_dead:
		return
	move_and_slide()

func get_animation_player() -> AnimationPlayer:
	return anim_player

func dir_to_target() -> Vector2:
	if not is_instance_valid(target):
		return Vector2.ZERO
	return (target.global_position - global_position).normalized()

func distance_to_target() -> float:
	if not is_instance_valid(target):
		return INF
	return global_position.distance_to(target.global_position)

func face(dir: Vector2) -> void:
	if absf(dir.x) > 0.1:
		sprite.flip_h = (dir.x < 0.0) if art_faces_right else (dir.x > 0.0)

func play_anim(anim_name: String, speed: float = 1.0) -> void:
	if not anim_player or not anim_player.has_animation(anim_name):
		return
	if anim_player.current_animation != anim_name or not anim_player.is_playing() \
			or not is_equal_approx(anim_player.get_playing_speed(), speed):
		anim_player.play(anim_name, -1, speed)

func play_idle() -> void:
	if not anim_player:
		return
	if anim_player.has_animation("idle"):
		play_anim("idle")
	elif anim_player.is_playing():
		anim_player.pause()

func play_directional(prefix: String, dir: Vector2, speed: float = 1.0) -> void:
	var suffix := "Down"
	if absf(dir.x) >= absf(dir.y):
		suffix = "Lat"
		face(dir)
	elif dir.y < 0.0:
		suffix = "Up"
	var anim_name := prefix + suffix
	if not anim_player or not anim_player.has_animation(anim_name):
		anim_name = prefix + "Lateral" if suffix == "Lat" else prefix
	play_anim(anim_name, speed)

func new_tint_tween() -> Tween:
	if _tint_tween and _tint_tween.is_valid():
		_tint_tween.kill()
	_tint_tween = create_tween()
	return _tint_tween

func tint_to(color: Color, duration: float) -> void:
	var tween := new_tint_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "modulate", color, duration)

func set_hitbox_active(active: bool) -> void:
	hitbox_shape.set_deferred("disabled", not active)

func hit_player(body: Node, damage_amount: float) -> bool:
	if body.is_in_group("Player") and body.get("stats"):
		body.stats.take_damage(damage_amount)
		return true
	return false

func take_damage(amount: float, attacker_stats: Stats) -> void:
	if is_dead or not stats or stats.current_health <= 0:
		return

	stats.take_damage(amount)
	var is_crit := attacker_stats != null and amount > attacker_stats.attack_dmg + 0.01
	DamageNumber.spawn(get_tree().current_scene, global_position, amount, is_crit)

	sprite.self_modulate = Color(1.0, 0.4, 0.4)
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(sprite):
		sprite.self_modulate = Color.WHITE

func _on_stats_died() -> void:
	if _death_handled:
		return
	_death_handled = true

	GameScore.register_kill(point_value, false)
	if xp_orb_scene:
		for i in xp_orb_count:
			var orb = xp_orb_scene.instantiate()
			orb.xp_value = xp_reward / xp_orb_count
			get_tree().current_scene.add_child(orb)
			orb.global_position = global_position
	else:
		var player = get_tree().get_first_node_in_group("Player")
		if player and player.stats:
			player.stats.add_xp(xp_reward)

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
