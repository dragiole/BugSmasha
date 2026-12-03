class_name PlayerDeath
extends BaseState


@export var player : CharacterBody2D
var anim_player : AnimationPlayer

var is_dead := false

func enter() -> void:
	is_dead = true

	if not anim_player:
		anim_player = player.get_animation_player()

	# Stoppe tout mouvement résiduel
	player.velocity = Vector2.ZERO

	# Joue l'animation de mort (une seule fois)
	anim_player.play("death")

	# Optionnel : écouter la fin de l'animation
	if not anim_player.animation_finished.is_connected(_on_animation_finished):
		anim_player.animation_finished.connect(_on_animation_finished)

func exit() -> void:
	is_dead = false
	if anim_player and anim_player.animation_finished.is_connected(_on_animation_finished):
		anim_player.animation_finished.disconnect(_on_animation_finished)

func update(delta : float) -> void:
	# Aucun input, aucun mouvement : le joueur est mort
	player.velocity = Vector2.ZERO

func physics_update(delta : float) -> void:
	# On laisse move_and_slide() gérer la gravité éventuelle
	# mais sans vitesse horizontale
	pass

func _on_animation_finished(anim_name : String) -> void:
	if anim_name == "death":
		# Fin de l'animation : respawn, game over, ou écran de fin
		# Exemple : recharger la scène
		# get_tree().reload_current_scene()

		# Ou émettre une transition vers un état "mort permanente"
		# Transitioned.emit(self, "PlayerGameOver")
		pass
func handle_inputs(_input_event: InputEvent) -> void:
	pass
