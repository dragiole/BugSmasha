class_name EnemyMove
extends BaseState

@export var player : CharacterBody2D
@export var move_speed := 50.0

func enter() -> void:
	pass

func update(_delta : float) -> void:
	if player.get("is_dead"):
		return

	if not is_instance_valid(player.target):
		Transitioned.emit(self, "wander")
		return

	var attack_range = player.get("attack_range")
	if attack_range != null and player.global_position.distance_to(player.target.global_position) <= attack_range:
		Transitioned.emit(self, "attack")

func physics_update(_delta : float) -> void:
	if player.get("is_dead") or not is_instance_valid(player.target):
		return

	var direction: Vector2 = player.global_position.direction_to(player.target.global_position)
	player.velocity = direction * move_speed

	var anim := "moveDown"
	if abs(direction.x) > abs(direction.y):
		anim = "moveLateral"
		var flip: bool = direction.x > 0
		if player.get("is_rare"):
			flip = not flip
		player.sprite.flip_h = flip
	else:
		anim = "moveDown" if direction.y > 0 else "moveUp"
		player.sprite.flip_h = false

	var anim_player: AnimationPlayer = player.get_animation_player()
	if anim_player.current_animation != anim:
		anim_player.play(anim)

func exit() -> void:
	player.velocity = Vector2.ZERO

func handle_inputs(_input_event: InputEvent) -> void:
	pass
