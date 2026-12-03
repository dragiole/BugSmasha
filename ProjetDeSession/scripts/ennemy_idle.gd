class_name EnemyIdle
extends BaseState

@export var player : CharacterBody2D # Ici, "player" représente l'ennemi
var anim_player : AnimationPlayer

func enter() -> void:
	if not anim_player:
		anim_player = player.get_animation_player()
	
	if anim_player:
		anim_player.play("idle")
	
	player.velocity.x = 0
	player.direction = Vector2.ZERO

func update(delta : float) -> void:
	# Si l'ennemi détecte le joueur, il passe en mode Move
	# (On suppose que player.target est rempli par une Area2D sur l'ennemi)
	if player.target != null:
		Transitioned.emit(self, "Move") # "move" car le nœud s'appelle Move

func physics_update(delta : float) -> void:
	pass

func exit() -> void:
	pass

func handle_inputs(_input_event: InputEvent) -> void:
	pass
