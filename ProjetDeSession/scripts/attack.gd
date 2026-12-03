class_name PlayerAttack
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer
var is_attacking := false
var anim_finished := false
var attack_direction := Vector2.DOWN

var attack_timer := 0.0
@export var max_attack_time := 1.0 

var sprite_normal: Sprite2D
var sprite_shovel: Sprite2D

func enter() -> void:
	# Sécurité : Si l'attaque est déjà en cours, on ne fait RIEN.
	if is_attacking: 
		return
		
	is_attacking = true
	anim_finished = false
	attack_timer = max_attack_time 
	
	if not player: return
	if not anim_player:
		anim_player = player.get_animation_player()
	
	sprite_normal = player.get_node("Sprite2D")
	sprite_shovel = player.get_node("Sprite2DShovel")
	
	if not sprite_normal or not sprite_shovel: return

	sprite_normal.visible = false
	sprite_shovel.visible = true
	
	var input_dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	
	if input_dir != Vector2.ZERO:
		attack_direction = input_dir.normalized()
	else:
		attack_direction = Vector2.RIGHT if player.facing_right else Vector2.LEFT

	if anim_player:
		var anim_name := "attackDown"
		
		sprite_normal.flip_h = false
		sprite_shovel.flip_h = false

		if abs(attack_direction.x) >= abs(attack_direction.y):
			anim_name = "attackLat"
			if attack_direction.x > 0:
				sprite_shovel.flip_h = true
			else:
				sprite_shovel.flip_h = false
		elif attack_direction.y > 0:
			anim_name = "attackDown"
		elif attack_direction.y < 0:
			anim_name = "attackUp"
			
		anim_player.play(anim_name)
		# On force le redémarrage propre
		anim_player.seek(0.0, true) 
		
		if not anim_player.animation_finished.is_connected(_on_animation_finished):
			anim_player.animation_finished.connect(_on_animation_finished)

func update(delta : float) -> void:
	# Timer de secours
	if not anim_finished:
		attack_timer -= delta
		if attack_timer <= 0:
			_finish_attack()

	if anim_finished:
		_finish_attack()

func physics_update(delta : float) -> void:
	# Annule totalement la vélocité pour éviter que le joueur ne glisse ou ne tombe
	player.velocity = Vector2.ZERO

func _finish_attack() -> void:
	if not is_attacking: return # Empêche de le faire deux fois
	
	is_attacking = false
	anim_finished = false
	
	var dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	if dir != Vector2.ZERO:
		Transitioned.emit(self, "run")
	else:
		Transitioned.emit(self, "idle")

func exit() -> void:
	is_attacking = false
	anim_finished = false
	attack_timer = 0.0
	
	if anim_player:
		anim_player.stop()

	if sprite_normal and sprite_shovel:
		sprite_normal.visible = true
		sprite_shovel.visible = false
	
	if anim_player and anim_player.animation_finished.is_connected(_on_animation_finished):
		anim_player.animation_finished.disconnect(_on_animation_finished)

func _on_animation_finished(anim_name: String) -> void:
	if anim_name.begins_with("attack"):
		anim_finished = true

func handle_inputs(_input_event: InputEvent) -> void:
	pass
