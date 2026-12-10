class_name BossHealthBar
extends CanvasLayer

@export var bar_height := 24.0
@export var gap := 8.0
@export var fill_color := Color(0.78, 0.12, 0.12)
@export var above_boss := true
@export var overhead_width := 110.0
@export var overhead_height := 14.0

var _boss
var _bar: ProgressBar
var _label: Label
var _tween: Tween

func setup(boss) -> void:
	_boss = boss

func _ready() -> void:
	layer = 11
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(0, bar_height)

	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.08, 0.05, 0.05, 0.85)
	background.set_border_width_all(2)
	background.border_color = Color(0.9, 0.8, 0.5)
	background.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(3)
	_bar.add_theme_stylebox_override("background", background)
	_bar.add_theme_stylebox_override("fill", fill)
	add_child(_bar)

	_label = Label.new()
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 10 if above_boss else 15)
	_label.add_theme_constant_override("outline_size", 4)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_bar.add_child(_label)

	if is_instance_valid(_boss) and _boss.stats:
		_boss.stats.health_changed.connect(_on_health_changed)
		_update(_boss.stats.current_health, _boss.stats.max_health, false)

	var player := get_tree().get_first_node_in_group("Player")
	if player and player.has_signal("died"):
		player.died.connect(_on_player_died)

func _on_player_died() -> void:
	hide()

func _process(_delta: float) -> void:
	if not is_instance_valid(_boss):
		queue_free()
		return

	if above_boss:
		_follow_boss()
		return

	var viewport_size := get_viewport().get_visible_rect().size
	var rect := Rect2(viewport_size.x * 0.5 - 300.0, viewport_size.y - 80.0, 600.0, bar_height)

	var hud = get_tree().get_first_node_in_group("HUD")
	if hud and hud.get("xp_bar"):
		var xp_bar := hud.get("xp_bar") as Control
		if xp_bar:
			var xp_rect := xp_bar.get_global_rect()
			rect = Rect2(xp_rect.position.x, xp_rect.position.y - bar_height - gap, xp_rect.size.x, bar_height)

	_bar.position = rect.position
	_bar.size = rect.size

func _follow_boss() -> void:
	var top_y: float = _boss.global_position.y - 60.0
	var sprite: Sprite2D = _boss.get_node_or_null("Sprite2D")
	if sprite and sprite.texture:
		var h: float = float(sprite.texture.get_height()) / float(maxi(sprite.vframes, 1))
		h *= absf(sprite.global_scale.y)
		top_y = sprite.global_position.y - h * 0.5
	var screen_pos: Vector2 = get_viewport().get_canvas_transform() * Vector2(_boss.global_position.x, top_y)
	_bar.size = Vector2(overhead_width, overhead_height)
	_bar.position = Vector2(screen_pos.x - overhead_width * 0.5, screen_pos.y - overhead_height - gap)
	_bar.visible = not _boss.is_dead

func _on_health_changed(current: float, max_hp: float) -> void:
	_update(maxf(current, 0.0), max_hp, true)

func _update(current: float, max_hp: float, animated: bool) -> void:
	_bar.max_value = max_hp
	_label.text = ("%d / %d" if above_boss else "BOSS   %d / %d") % [int(current), int(max_hp)]
	if _tween and _tween.is_valid():
		_tween.kill()
	if animated:
		_tween = create_tween()
		_tween.tween_property(_bar, "value", current, 0.2)
	else:
		_bar.value = current
