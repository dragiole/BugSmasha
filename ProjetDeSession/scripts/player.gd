extends CharacterBody2D

@export var stats_resource: Stats
@export var max_speed: float = 150.0
@export var acceleration: float = 10.0
@export var facing_right: bool = true 

signal died

@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(delta):
	move_and_slide()

# La fonction que vos états cherchent :
func get_animation_player() -> AnimationPlayer:
	return %AnimationPlayer

func die() -> void:
	died.emit()
