class_name PlayerDodge
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer

@export var dodge_speed := 400.0
@export var dodge_duration := 0.2

var dodge_timer := 0.0
var dodge_direction := Vector2.ZERO

func enter() -> void:
	if not anim_player:
		anim_player = player.get_animation_player()
	
	# 1. On récupère la direction
	dodge_direction = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	
	if dodge_direction == Vector2.ZERO:
		dodge_direction = Vector2.RIGHT if player.facing_right else Vector2.LEFT
	
	# 2. On joue l'animation pendant l'esquive
	if anim_player:
		if abs(dodge_direction.x) >= abs(dodge_direction.y):
			# --- HORIZONTAL ---
			# On joue TOUJOURS runLeft
			anim_player.play("runLeft") 
			
			# Si on va à droite, on flip le sprite (runLeft devient visuellement runRight)
			if dodge_direction.x > 0:
				player.sprite.flip_h = true
			else:
				player.sprite.flip_h = false
				
		elif dodge_direction.y > 0:
			# --- VERTICAL BAS ---
			anim_player.play("runDown")
			player.sprite.flip_h = false
			
		elif dodge_direction.y < 0:
			# --- VERTICAL HAUT ---
			anim_player.play("runUp")
			player.sprite.flip_h = false
			
	dodge_timer = dodge_duration

func update(delta : float) -> void:
	dodge_timer -= delta
	
	# Vitesse constante
	player.velocity = dodge_direction.normalized() * dodge_speed

	if dodge_timer <= 0:
		# On retourne à l'état run si on maintient une touche, sinon idle
		var dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
		if dir != Vector2.ZERO:
			Transitioned.emit(self, "run")
		else:
			Transitioned.emit(self, "idle")

func physics_update(delta : float) -> void:
	pass
	
func handle_inputs(_input_event: InputEvent) -> void:
	pass

func exit() -> void:
	player.velocity = Vector2.ZERO
