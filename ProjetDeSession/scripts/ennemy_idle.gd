class_name EnemyIdle
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer
var idle_timer := 0.0

func enter() -> void:
	print("L'ennemi est en Idle")
	if not anim_player:
		anim_player = player.get_animation_player()
	
	if anim_player:
		anim_player.play("idle")
	
	player.velocity = Vector2.ZERO
	idle_timer = randf_range(1.0, 3.0)

func update(_delta : float) -> void:
	if player.target != null:
		Transitioned.emit(self, "move")
		return

func physics_update(_delta : float) -> void:
	pass
func exit() -> void:
	pass
func handle_inputs(_input_event: InputEvent) -> void:
	pass
