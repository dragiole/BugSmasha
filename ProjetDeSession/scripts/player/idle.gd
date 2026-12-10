class_name PlayerIdle
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer


func enter() -> void:
	if not anim_player:
		anim_player = player.get_animation_player()
	anim_player.play("idle")
	
	# On stoppe le joueur quand il entre en Idle
	player.velocity = Vector2.ZERO

func update(_delta : float) -> void:
	if Input.is_action_just_pressed("attack"):
		Transitioned.emit(self, "attack") 
		return

	# Vérifier l'esquive
	if Input.is_action_just_pressed("dodge"):
		Transitioned.emit(self, "dodge")
		return

	var dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	if dir != Vector2.ZERO:
		Transitioned.emit(self, "run")

func physics_update(_delta : float) -> void:
	pass

func exit() -> void:
	pass

func handle_inputs(_input_event: InputEvent) -> void:
	pass
