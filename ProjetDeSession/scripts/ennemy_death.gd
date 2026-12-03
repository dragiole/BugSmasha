class_name EnemyDead
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer

func enter() -> void:
	player.is_dead = true
	player.velocity = Vector2.ZERO
	
	if not anim_player:
		anim_player = player.get_animation_player()
		
	if anim_player:
		# Choisissez l'animation de mort (ou laissez "idle" si vous n'en avez pas)
		anim_player.play("deathDown") 
		
	# Attendre 5 secondes puis disparaître
	await get_tree().create_timer(5.0).timeout
	
	if is_instance_valid(player):
		player.queue_free()

func update(delta : float) -> void:
	pass

func physics_update(delta : float) -> void:
	pass

func exit() -> void:
	pass

func handle_inputs(_input_event: InputEvent) -> void:
	pass
