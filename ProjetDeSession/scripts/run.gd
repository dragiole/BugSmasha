class_name PlayerRun
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer
var current_anim := ""

func handle_inputs(_event: InputEvent) -> void:
	pass # On utilise Input.get_vector directement dans update()

func update(delta : float) -> void:
	if not anim_player:
		anim_player = player.get_animation_player()
		
	if Input.is_action_just_pressed("attack"):
		Transitioned.emit(self, "attack") 
		return

	# Vérifier l'esquive
	if Input.is_action_just_pressed("dodge"):
		Transitioned.emit(self, "dodge")
		return

	var dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	
	# 3. Appliquer le mouvement
	if dir.length() > 0:
		player.velocity = player.velocity.lerp(dir * player.max_speed, player.acceleration * delta)
	else:
		player.velocity = player.velocity.lerp(Vector2.ZERO, player.acceleration * delta)

	# 4. Passer à l'état Idle si on s'arrête (seuil pour éviter le blocage avec lerp)
	if player.velocity.length() < 5.0:
		Transitioned.emit(self, "idle")
		return

	# 5. Mettre à jour l'orientation
	if abs(player.velocity.x) > 5.0:
		player.facing_right = player.velocity.x > 0
		if player.facing_right:
			player.sprite.flip_h = false
		else:
			player.sprite.flip_h = true

func physics_update(delta: float) -> void:
	if not anim_player: return

	var target := ""

	# On utilise vos vrais noms d'animations
	if abs(player.velocity.x) >= abs(player.velocity.y):
		if player.velocity.x > 0:
			target = "walkRight" # <--- Nom exact
			player.sprite.flip_h = false
		elif player.velocity.x < 0:
			target = "walkRight" # <--- On utilise la même et on flip
			player.sprite.flip_h = true
	elif player.velocity.y > 0:
		target = "walkDown" # <--- Nom exact
		player.sprite.flip_h = false
	elif player.velocity.y < 0:
		target = "walkUp" # <--- Nom exact
		player.sprite.flip_h = false

	if target != "" and target != current_anim:
		current_anim = target
		anim_player.play(target)

func enter() -> void:
	pass

func exit() -> void:
	current_anim = ""
