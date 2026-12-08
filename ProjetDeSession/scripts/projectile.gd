extends CharacterBody2D

@export var speed := 300.0
@export var lifetime := 2.0

# L'art du projectile regarde vers le bas : on le tourne de -90°
const ART_ROTATION_OFFSET := -PI / 2.0

var dir: float
var spawnPos: Vector2
var spawnRot: float
var damage: float = 10.0
var shooter_stats: Stats
var shooter: Node2D

@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	global_position = spawnPos
	global_rotation = spawnRot + ART_ROTATION_OFFSET
	
	if shooter:
		add_collision_exception_with(shooter)
	
	_play_animation()

func _play_animation() -> void:
	if not anim_player:
		return
	for anim_name in anim_player.get_animation_list():
		if anim_name != "RESET": # RESET est une animation vide créée par Godot
			anim_player.play(anim_name)
			return

func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	
	var collision := move_and_collide(Vector2.RIGHT.rotated(dir) * speed * delta)
	if collision:
		var body := collision.get_collider()
		if body and body.has_method("take_damage"):
			body.take_damage(damage, shooter_stats)
		queue_free()
