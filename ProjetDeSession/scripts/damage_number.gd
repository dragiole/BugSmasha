class_name DamageNumber
extends RefCounted

const NORMAL_COLOR := Color(0.62, 0.4, 0.2)
const CRIT_COLOR := Color(0.72, 0.3, 1.0)

static func spawn(parent: Node, pos: Vector2, amount: float, is_crit: bool) -> void:
	var label := Label.new()
	label.text = str(int(round(amount)))
	if is_crit:
		label.text += "!"
	label.z_index = 100
	label.add_theme_font_size_override("font_size", 34 if is_crit else 20)
	label.add_theme_color_override("font_color", CRIT_COLOR if is_crit else NORMAL_COLOR)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 7 if is_crit else 4)

	parent.add_child(label)
	label.global_position = pos + Vector2(-8 + randf_range(-12.0, 12.0), -40)
	label.pivot_offset = label.get_minimum_size() / 2.0

	var rise := 45.0 if is_crit else 30.0
	var duration := 0.8 if is_crit else 0.6

	var tween := label.create_tween().set_parallel(true)
	tween.tween_property(label, "global_position:y", label.global_position.y - rise, duration)
	tween.tween_property(label, "modulate:a", 0.0, duration * 0.6).set_delay(duration * 0.4)
	if is_crit:
		label.scale = Vector2(1.6, 1.6)
		tween.tween_property(label, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_callback(label.queue_free)
