class_name EnemyMove
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer
var current_anim := ""

func enter() -> void:
	if not anim_player:
		anim_player = player.get_animation_player()

func update(delta : float) -> void:
	if player.target != null:
		# Se diriger vers le joueur
		player.direction = (player.target.global_position - player.global_position).normalized()
	else:
		# Si le joueur est perdu, retour en Idle
		Transitioned.emit(self, "idle")
		return
		
	# Appliquer la vitesse horizontale
	player.velocity.x = player.direction.x * player.speed

func physics_update(delta : float) -> void:
	if not anim_player: return

	var target_anim := "moveDown"

	# Gestion des animations directionnelles
	if abs(player.direction.x) > abs(player.direction.y):
		target_anim = "moveLateral"
		player.sprite.flip_h = player.direction.x > 0
	elif player.direction.y > 0:
		target_anim = "moveDown"
		player.sprite.flip_h = false
	elif player.direction.y < 0:
		target_anim = "moveUp"
		player.sprite.flip_h = false

	if target_anim != current_anim:
		current_anim = target_anim
		anim_player.play(target_anim)

func exit() -> void:
	current_anim = ""

func handle_inputs(_input_event: InputEvent) -> void:
	pass
