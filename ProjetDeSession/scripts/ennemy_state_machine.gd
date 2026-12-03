extends CharacterBody2D

@export var speed := 50.0
@export var gravity := 980.0

var direction := Vector2.ZERO # Direction actuelle du mouvement
var target : CharacterBody2D = null # Le joueur (si détecté)
var facing_right := true # Pour gérer le flip_h

signal died

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _physics_process(delta: float) -> void:
	# Appliquer la gravité
	if not is_on_floor():
		velocity.y += gravity * delta
		
	# C'est la StateMachine qui va appeler move_and_slide() via ses états
	move_and_slide()

func get_animation_player() -> AnimationPlayer:
	return anim_player

func die() -> void:
	died.emit()

# Optionnel : Fonction pour détecter le joueur via une Area2D
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		target = body

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
