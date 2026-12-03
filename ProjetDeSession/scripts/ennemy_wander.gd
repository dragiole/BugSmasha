class_name EnemyWander
extends BaseState

@export var player : CharacterBody2D
var anim_player : AnimationPlayer
var current_anim := ""

var wander_timer := 0.0
var wander_direction := Vector2.ZERO

@export var min_wander_time := 1.0
@export var max_wander_time := 3.0
@export var move_speed := 30.0

func enter() -> void:
	if not anim_player:
		anim_player = player.get_animation_player()
	_choose_new_direction()

func update(delta : float) -> void:
	if player.target != null:
		Transitioned.emit(self, "move")
		return

	player.velocity = wander_direction * move_speed

	wander_timer -= delta
	if wander_timer <= 0:
		_choose_new_direction()

func physics_update(delta : float) -> void:
	if not anim_player: return

	var target_anim := "moveDown"
	if abs(wander_direction.x) > abs(wander_direction.y):
		target_anim = "moveLateral"
		player.sprite.flip_h = wander_direction.x > 0
	elif wander_direction.y > 0:
		target_anim = "moveDown"
		player.sprite.flip_h = false
	elif wander_direction.y < 0:
		target_anim = "moveUp"
		player.sprite.flip_h = false
	else:
		target_anim = "idle"

	if target_anim != current_anim:
		current_anim = target_anim
		anim_player.play(target_anim)
func exit() -> void:
	current_anim = ""
	player.velocity = Vector2.ZERO

func _choose_new_direction() -> void:
	if randf() < 0.2: # 20% de chance de s'arrêter
		wander_direction = Vector2.ZERO
	else:
		var random_x = randi_range(-1, 1)
		var random_y = randi_range(-1, 1)
		wander_direction = Vector2(random_x, random_y).normalized()

	wander_timer = randf_range(min_wander_time, max_wander_time)
	
func handle_inputs(_input_event: InputEvent) -> void:
	pass
