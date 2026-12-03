class_name PlayerJump
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer
var current_anim := ""

# Paramètres du saut
@export var jump_force := -400.0
@export var gravity := 980.0
@export var jump_cut_multiplier := 0.5 # Pour les sauts variables (relâcher la touche coupe le saut)

func enter() -> void:
	if not anim_player:
		anim_player = player.get_animation_player()

	# On applique la force de saut
	player.velocity.y = jump_force
	
	# On joue l'animation de saut
	anim_player.play("Jump")
	current_anim = "Jump"

func update(delta : float) -> void:
	if not anim_player: return

	# 1. Gestion de la gravité
	player.velocity.y += gravity * delta

	# 2. Saut variable (si on relâche la touche "jump" en montant, on coupe le saut)
	if Input.is_action_just_released("jump") and player.velocity.y < 0:
		player.velocity.y *= jump_cut_multiplier

	# 3. Mouvement horizontal (pour pouvoir sauter en avant)
	var dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	if dir.x != 0:
		player.velocity.x = move_toward(player.velocity.x, dir.x * player.max_speed, player.acceleration * delta)
		player.facing_right = dir.x > 0
		player.sprite.flip_h = not player.facing_right
	else:
		player.velocity.x = move_toward(player.velocity.x, 0.0, player.acceleration * delta)

	# 4. Transition vers l'état de chute (Fall) quand on commence à descendre
	if player.velocity.y > 0:
		Transitioned.emit(self, "PlayerFall")
		
	# 5. Sécurité : si on touche le sol prématurément, on repasse en Idle
	if player.is_on_floor() and player.velocity.y >= 0:
		Transitioned.emit(self, "PlayerIdle")

func physics_update(delta : float) -> void:
	# Optionnel : si vous voulez jouer une animation différente quand on atteint le sommet
	pass

func exit() -> void:
	current_anim = ""

func handle_inputs(_input_event: InputEvent) -> void:
	pass
