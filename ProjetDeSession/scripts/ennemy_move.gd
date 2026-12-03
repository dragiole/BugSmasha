class_name EnemyMove
extends BaseState

@export var player : CharacterBody2D # l'ennemi (rempli par la StateMachine)
@export var move_speed := 50.0

func enter() -> void:
	print("L'ennemi poursuit le joueur")

func update(_delta : float) -> void:
	if not is_instance_valid(player.target):
		Transitioned.emit(self, "wander")
		return

	if player.global_position.distance_to(player.target.global_position) <= player.attack_range:
		Transitioned.emit(self, "attack")

func physics_update(_delta : float) -> void:
	if not is_instance_valid(player.target):
		return

	var direction := player.global_position.direction_to(player.target.global_position)
	player.velocity = direction * move_speed

	var anim := "moveDown"
	if abs(direction.x) > abs(direction.y):
		anim = "moveLateral"
		player.sprite.flip_h = direction.x > 0
	else:
		anim = "moveDown" if direction.y > 0 else "moveUp"
		player.sprite.flip_h = false

	player.get_animation_player().play(anim)

func exit() -> void:
	player.velocity = Vector2.ZERO
	
func handle_inputs(input_event: InputEvent) -> void:
	pass
