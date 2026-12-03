class_name EnemyDeath
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer
var is_dead := false

func enter() -> void:
	if is_dead: return
	is_dead = true
	
	if not anim_player:
		anim_player = player.get_animation_player()
	
	player.velocity = Vector2.ZERO
	player.set_physics_process(false) # Désactive la physique de l'ennemi
	
	var death_anim := "deathDown"
	
	if player.target != null:
		if player.target.global_position.y < player.global_position.y:
			death_anim = "deathUp"
		elif player.target.global_position.y > player.global_position.y:
			death_anim = "deathDown"
		else:
			death_anim = "deathLateral"
			player.sprite.flip_h = player.target.global_position.x > player.global_position.x
	else:
		if abs(player.direction.x) > abs(player.direction.y):
			death_anim = "deathLateral"
		elif player.direction.y < 0:
			death_anim = "deathUp"
			
	if anim_player:
		anim_player.play(death_anim)
		await anim_player.animation_finished
		player.queue_free()

func update(delta : float) -> void:
	pass

func physics_update(delta : float) -> void:
	pass

func exit() -> void:
	pass

func handle_inputs(_input_event: InputEvent) -> void:
	pass
