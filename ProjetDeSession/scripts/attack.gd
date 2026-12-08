class_name PlayerAttack
extends BaseState

@export var player : CharacterBody2D
@export var move_speed_multiplier := 1.0 # 1.0 = vitesse normale pendant l'attaque
@export var max_attack_time := 2.0 # Doit être >= à la plus longue animation d'attaque
@export var shoot_delay := 0.0 # Secondes après le début de l'animation (0 = tir immédiat)
@export var sprite_faces_right := false # L'art d'attackLat regarde vers la gauche

var anim_player : AnimationPlayer
var sprite : Sprite2D

var is_attacking := false
var anim_finished := false
var has_shot := false
var attack_direction := Vector2.DOWN
var attack_timer := 0.0

func enter() -> void:
	# Sécurité : si l'attaque est déjà en cours, on ne fait RIEN.
	if is_attacking:
		return

	if not player:
		push_error("PlayerAttack : 'player' n'est pas assigné dans l'Inspecteur !")
		return

	is_attacking = true
	anim_finished = false
	has_shot = false
	attack_timer = max_attack_time
	player.start_attack_cooldown(max_attack_time) # Valeur de secours, remplacée plus bas

	if not anim_player:
		anim_player = player.get_animation_player()
	if not sprite:
		sprite = player.get_node_or_null("Sprite2D")

	# Direction de l'attaque : celle du mouvement, sinon celle où regarde le joueur
	var input_dir := Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	if input_dir != Vector2.ZERO:
		attack_direction = input_dir.normalized()
	else:
		attack_direction = Vector2.RIGHT if player.facing_right else Vector2.LEFT

	if not anim_player:
		return

	var anim_name := "attackDown"
	if abs(attack_direction.x) >= abs(attack_direction.y):
		anim_name = "attackLat"
		# Un seul sprite : on le retourne selon le côté de l'attaque
		if sprite:
			var attacking_right := attack_direction.x > 0.0
			sprite.flip_h = (not attacking_right) if sprite_faces_right else attacking_right
	elif attack_direction.y < 0.0:
		anim_name = "attackUp"

	anim_player.play(anim_name)
	anim_player.seek(0.0, true) # Redémarrage propre

	# Le cooldown dure exactement le temps de l'animation
	if anim_player.has_animation(anim_name):
		player.start_attack_cooldown(anim_player.get_animation(anim_name).length)

	if not anim_player.animation_finished.is_connected(_on_animation_finished):
		anim_player.animation_finished.connect(_on_animation_finished)

func update(delta : float) -> void:
	# Timer de secours si l'animation ne se termine jamais
	if not anim_finished:
		attack_timer -= delta
		if attack_timer <= 0.0:
			_finish_attack()
			return

	# Tir au bon moment de l'animation
	if is_attacking and not has_shot and (max_attack_time - attack_timer) >= shoot_delay:
		has_shot = true
		player.shoot(attack_direction)

	if anim_finished:
		_finish_attack()

func physics_update(delta : float) -> void:
	if not player:
		return
	# Le joueur peut se déplacer pendant l'attaque
	var input_dir: Vector2 = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	var target_velocity: Vector2 = input_dir * player.max_speed * move_speed_multiplier
	player.velocity = player.velocity.lerp(target_velocity, player.acceleration * delta)

func _finish_attack() -> void:
	if not is_attacking:
		return # Empêche de le faire deux fois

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

	if anim_player:
		anim_player.stop()
		if anim_player.animation_finished.is_connected(_on_animation_finished):
			anim_player.animation_finished.disconnect(_on_animation_finished)

func _on_animation_finished(anim_name: String) -> void:
	if anim_name.begins_with("attack"):
		anim_finished = true

func handle_inputs(_input_event: InputEvent) -> void:
	pass
