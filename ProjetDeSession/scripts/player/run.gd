class_name PlayerRun
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer
var current_anim := ""

func handle_inputs(_event: InputEvent) -> void:
	pass

func update(delta : float) -> void:
	if not anim_player:
		anim_player = player.get_animation_player()
		
	if Input.is_action_just_pressed("attack"):
		Transitioned.emit(self, "attack") 
		return

	if Input.is_action_just_pressed("dodge"):
		Transitioned.emit(self, "dodge")
		return

	var dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	
	if dir.length() > 0:
		player.velocity = player.velocity.lerp(dir * player.max_speed, player.acceleration * delta)
	else:
		player.velocity = player.velocity.lerp(Vector2.ZERO, player.acceleration * delta)

	if player.velocity.length() < 5.0:
		Transitioned.emit(self, "idle")
		return

	if abs(player.velocity.x) > 5.0:
		player.facing_right = player.velocity.x > 0
		if player.facing_right:
			player.sprite.flip_h = false
		else:
			player.sprite.flip_h = true

func physics_update(_delta: float) -> void:
	if not anim_player: return
	
	var target := ""
	
	if abs(player.velocity.x) >= abs(player.velocity.y):
		if player.velocity.x > 0:
			target = "walkRight" 
			player.sprite.flip_h = false
		elif player.velocity.x < 0:
			target = "walkRight" 
			player.sprite.flip_h = true
	elif player.velocity.y > 0:
		target = "walkDown" 
		player.sprite.flip_h = false
	elif player.velocity.y < 0:
		target = "walkUp" 
		player.sprite.flip_h = false

	if target != "" and target != current_anim:
		current_anim = target
		anim_player.play(target)

func enter() -> void:
	pass

func exit() -> void:
	current_anim = ""
