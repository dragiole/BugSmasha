class_name BossDead
extends BaseState



var boss 
@export var flash_count := 6
@export var flash_time := 0.12
@export var flash_color := Color(2.0, 0.2, 0.2)

func enter() -> void:
	boss.is_dead = true
	boss.velocity = Vector2.ZERO
	boss.set_hitbox_active(false)
	boss.body_shape.set_deferred("disabled", true)
	boss.sprite.self_modulate = Color.WHITE
	boss.sprite.modulate = Color.WHITE

	var tween: Tween = boss.new_tint_tween()
	for i in flash_count:
		tween.tween_property(boss.sprite, "modulate", flash_color, flash_time)
		tween.tween_property(boss.sprite, "modulate", Color.WHITE, flash_time)
	tween.finished.connect(_on_flash_finished)

func _on_flash_finished() -> void:
	var tree: SceneTree = boss.get_tree()
	var fx_time := BossDeathFx.spawn(tree.current_scene, boss.global_position, boss.poof_texture, boss.soul_texture)
	boss.queue_free()

	WinMenu.show_after(tree, fx_time + 0.3)

func update(_delta: float) -> void:
	pass

func physics_update(_delta: float) -> void:
	pass

func exit() -> void:
	pass

func handle_inputs(_input_event: InputEvent) -> void:
	pass
