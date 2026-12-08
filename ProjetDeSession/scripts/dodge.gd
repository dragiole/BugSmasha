class_name PlayerDodge
extends BaseState

@export var player : CharacterBody2D
@export var dodge_speed := 400.0
@export var dodge_duration := 0.2
@export var run_art_faces_right := true # L'animation runLeft montre le personnage vers la droite

var anim_player : AnimationPlayer

var dodge_timer := 0.0
var dodge_direction := Vector2.ZERO

func enter() -> void:
	if not player:
		push_error("PlayerDodge : 'player' n'est pas assigné dans l'Inspecteur !")
		return

	if not anim_player:
		anim_player = player.get_animation_player()

	# 1. Direction de l'esquive : celle du mouvement, sinon celle où regarde le joueur
	dodge_direction = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	if dodge_direction == Vector2.ZERO:
		dodge_direction = Vector2.RIGHT if player.facing_right else Vector2.LEFT
	dodge_direction = dodge_direction.normalized()

	# 2. Animation pendant l'esquive
	if anim_player:
		if abs(dodge_direction.x) >= abs(dodge_direction.y):
			# Horizontal : toujours runLeft, retourné selon le côté
			anim_player.play("runLeft")
			var going_right := dodge_direction.x > 0.0
			player.sprite.flip_h = (not going_right) if run_art_faces_right else going_right
		elif dodge_direction.y > 0.0:
			anim_player.play("runDown")
			player.sprite.flip_h = false
		else:
			anim_player.play("runUp")
			player.sprite.flip_h = false

	dodge_timer = dodge_duration

func update(delta : float) -> void:
	dodge_timer -= delta

	if dodge_timer <= 0.0:
		# Retour à run si une touche est maintenue, sinon idle
		var dir := Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
		if dir != Vector2.ZERO:
			Transitioned.emit(self, "run")
		else:
			Transitioned.emit(self, "idle")

func physics_update(_delta : float) -> void:
	# Vitesse constante pendant toute l'esquive
	if player:
		player.velocity = dodge_direction * dodge_speed

func handle_inputs(_input_event: InputEvent) -> void:
	pass

func exit() -> void:
	if player:
		player.velocity = Vector2.ZERO
