class_name PlayerAttack
extends BaseState

@export var player : CharacterBody2D
@export var move_speed_multiplier := 1.0 
@export var max_attack_time := 2.0 
@export var shoot_delay := 0.0 
@export var sprite_faces_right := false 

var anim_player : AnimationPlayer
var sprite : Sprite2D

var is_attacking := false
var anim_finished := false
var has_shot := false
var attack_direction := Vector2.DOWN
var attack_timer := 0.0
var attack_elapsed := 0.0
var current_speed := 1.0 

func enter() -> void:
	if is_attacking:
		return

	if not player:
		push_error("PlayerAttack : 'player' n'est pas assigné dans l'Inspecteur !")
		return

	current_speed = 1.0
	if player.stats:
		current_speed = max(player.stats.attack_speed, 0.1)

	is_attacking = true
	anim_finished = false
	has_shot = false
	attack_elapsed = 0.0
	attack_timer = max_attack_time / current_speed
	player.start_attack_cooldown(attack_timer) 

	if not anim_player:
		anim_player = player.get_animation_player()
	if not sprite:
		sprite = player.get_node_or_null("Sprite2D")

	var input_dir := Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	if input_dir != Vector2.ZERO:
		attack_direction = input_dir.normalized()
	else:
		attack_direction = player.last_move_direction

	if not anim_player:
		return

	var anim_name := "attackDown"
	if abs(attack_direction.x) >= abs(attack_direction.y):
		anim_name = "attackLat"
		if sprite:
			var attacking_right := attack_direction.x > 0.0
			sprite.flip_h = (not attacking_right) if sprite_faces_right else attacking_right
	elif attack_direction.y < 0.0:
		anim_name = "attackUp"


	anim_player.play(anim_name, -1, current_speed)
	anim_player.seek(0.0, true) 

	if anim_player.has_animation(anim_name):
		player.start_attack_cooldown(anim_player.get_animation(anim_name).length / current_speed)

	if not anim_player.animation_finished.is_connected(_on_animation_finished):
		anim_player.animation_finished.connect(_on_animation_finished)

func update(delta : float) -> void:
	attack_elapsed += delta

	if not anim_finished:
		attack_timer -= delta
		if attack_timer <= 0.0:
			_finish_attack()
			return

	if is_attacking and not has_shot and attack_elapsed >= shoot_delay / current_speed:
		has_shot = true
		player.shoot(attack_direction)

	if anim_finished:
		_finish_attack()

func physics_update(delta : float) -> void:
	if not player:
		return
	var input_dir: Vector2 = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	var target_velocity: Vector2 = input_dir * player.max_speed * move_speed_multiplier
	player.velocity = player.velocity.lerp(target_velocity, player.acceleration * delta)

func _finish_attack() -> void:
	if not is_attacking:
		return 

	is_attacking = false
	anim_finished = false

	var dir := Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	if dir != Vector2.ZERO:
		Transitioned.emit(self, "run")
	else:
		Transitioned.emit(self, "idle")

func exit() -> void:
	is_attacking = false
	anim_finished = false
	has_shot = false
	attack_timer = 0.0
	attack_elapsed = 0.0

	if anim_player:
		anim_player.stop()
		if anim_player.animation_finished.is_connected(_on_animation_finished):
			anim_player.animation_finished.disconnect(_on_animation_finished)

func _on_animation_finished(anim_name: String) -> void:
	if anim_name.begins_with("attack"):
		anim_finished = true

func handle_inputs(_input_event: InputEvent) -> void:
	pass
