class_name PlayerDodge
extends BaseState

@export var player : CharacterBody2D
@export var dodge_speed := 400.0
@export var dodge_duration := 0.2 
@export var min_dodge_distance := 20.0 
@export var run_art_faces_right := true 

var anim_player : AnimationPlayer

var dodge_timer := 0.0
var dodge_direction := Vector2.ZERO

func enter() -> void:
	if not player:
		push_error("PlayerDodge : 'player' n'est pas assigné dans l'Inspecteur !")
		return

	if not anim_player:
		anim_player = player.get_animation_player()

	dodge_direction = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	if dodge_direction == Vector2.ZERO:
		dodge_direction = player.last_move_direction
	dodge_direction = dodge_direction.normalized()

	var distance: float = dodge_speed * dodge_duration
	if player.stats:
		distance += player.stats.dash_length_bonus
	dodge_timer = max(distance, min_dodge_distance) / dodge_speed

	if anim_player:
		if abs(dodge_direction.x) >= abs(dodge_direction.y):
			anim_player.play("runLeft")
			var going_right := dodge_direction.x > 0.0
			player.sprite.flip_h = (not going_right) if run_art_faces_right else going_right
		elif dodge_direction.y > 0.0:
			anim_player.play("runDown")
			player.sprite.flip_h = false
		else:
			anim_player.play("runUp")
			player.sprite.flip_h = false

func update(delta : float) -> void:
	dodge_timer -= delta

	if dodge_timer <= 0.0:
		var dir := Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
		if dir != Vector2.ZERO:
			Transitioned.emit(self, "run")
		else:
			Transitioned.emit(self, "idle")

func physics_update(_delta : float) -> void:
	if player:
		player.velocity = dodge_direction * dodge_speed

func handle_inputs(_input_event: InputEvent) -> void:
	pass

func exit() -> void:
	if player:
		player.velocity = Vector2.ZERO
