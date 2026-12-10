class_name PlayerDeath
extends BaseState


@export var player : CharacterBody2D
var anim_player : AnimationPlayer

var is_dead := false

func enter() -> void:
	is_dead = true
	if not anim_player:
		anim_player = player.get_animation_player()
	player.velocity = Vector2.ZERO
	anim_player.play("death")
	if not anim_player.animation_finished.is_connected(_on_animation_finished):
		anim_player.animation_finished.connect(_on_animation_finished)

func exit() -> void:
	is_dead = false
	if anim_player and anim_player.animation_finished.is_connected(_on_animation_finished):
		anim_player.animation_finished.disconnect(_on_animation_finished)

func update(_delta : float) -> void:
	player.velocity = Vector2.ZERO

func physics_update(_delta : float) -> void:
	pass

func _on_animation_finished(anim_name : String) -> void:
	if anim_name == "death":

		pass
func handle_inputs(_input_event: InputEvent) -> void:
	pass
