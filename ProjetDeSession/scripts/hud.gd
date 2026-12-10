extends CanvasLayer

@onready var health_bar: ProgressBar = %HealthBar
@onready var health_label: Label = %HealthLabel
@onready var timer_label: Label = %TimerLabel
@onready var attack_bar: ProgressBar = %AttackBar
@onready var xp_bar: ProgressBar = get_node_or_null("%XPBar") if get_node_or_null("%XPBar") else get_node_or_null("%XpBar")
@onready var level_label: Label = %LevelLabel

var elapsed := 0.0
var running := true
var _player
var _bar_tween: Tween
var _xp_tween: Tween
var _level_up_screen: LevelUpScreen
var _score_label: Label
var _portal_arrow: Polygon2D
const PORTAL_ARROW_MARGIN := 40.0

func _ready() -> void:
	add_to_group("HUD")
	if GameScore.carry_run:
		elapsed = GameScore.carry_elapsed
		GameScore.carry_run = false
	else:
		GameScore.reset()
	_build_portal_arrow()
	_build_score_label()

	await get_tree().process_frame

	_player = get_tree().get_first_node_in_group("Player")
	if not _player or not _player.stats:
		push_error("HUD : joueur ou stats introuvable !")
		return

	var stats: Stats = _player.stats
	stats.health_changed.connect(_on_health_changed)
	stats.xp_changed.connect(_on_xp_changed)
	_player.died.connect(_on_player_died)

	_level_up_screen = LevelUpScreen.new()
	add_child(_level_up_screen)
	_level_up_screen.setup(stats)
	stats.leveled_up.connect(_level_up_screen.on_level_up)

	_update_health(stats.current_health, stats.max_health, false)
	_on_xp_changed(stats.current_xp, stats.xp_to_next_level, stats.level)
	attack_bar.value = attack_bar.max_value

func _process(delta: float) -> void:
	_update_portal_arrow()

	if is_instance_valid(_player):
		var total: float = _player.attack_cooldown_total
		if total > 0.0:
			attack_bar.max_value = total
			attack_bar.value = total - _player.attack_cooldown_left
		else:
			attack_bar.value = attack_bar.max_value

	if not running:
		return
	elapsed += delta
	var minutes := int(elapsed / 60.0)
	var seconds := int(elapsed) % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]

	if is_instance_valid(_player) and _player.stats:
		var level: int = _player.stats.level
		_score_label.text = "Score : %d\nTués : %d (rares : %d)" % [GameScore.total(elapsed, level), GameScore.kills, GameScore.rare_kills]

func _build_score_label() -> void:
	_score_label = Label.new()
	_score_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_score_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_score_label.offset_top = 16
	_score_label.offset_right = -16
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_score_label.add_theme_font_size_override("font_size", 20)
	_score_label.text = "Score : 0"
	add_child(_score_label)

func _on_health_changed(current: float, max_hp: float) -> void:
	_update_health(max(current, 0.0), max_hp, true)

func _update_health(current: float, max_hp: float, animated: bool) -> void:
	health_bar.max_value = max_hp
	health_label.text = "%d / %d" % [int(current), int(max_hp)]

	if _bar_tween and _bar_tween.is_valid():
		_bar_tween.kill()
	if animated:
		_bar_tween = create_tween()
		_bar_tween.tween_property(health_bar, "value", current, 0.2)
	else:
		health_bar.value = current

func _on_xp_changed(current: float, needed: float, lvl: int) -> void:
	xp_bar.max_value = needed
	level_label.text = "Niv. %d" % lvl

	if _xp_tween and _xp_tween.is_valid():
		_xp_tween.kill()
	if current < xp_bar.value:
		xp_bar.value = current
	else:
		_xp_tween = create_tween()
		_xp_tween.tween_property(xp_bar, "value", current, 0.25)

func _on_player_died() -> void:
	running = false
	GameScore.finalize(elapsed, _player.stats.level)

func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not is_instance_valid(_player) or not _player.stats:
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var stats: Stats = _player.stats
	if event.keycode == KEY_F10:
		stats.add_xp(maxf(stats.xp_to_next_level - stats.current_xp, 1.0))
	elif event.keycode == KEY_F9:
		stats.take_damage(stats.max_health * 1000.0 + 100000.0)

func _build_portal_arrow() -> void:
	_portal_arrow = Polygon2D.new()
	_portal_arrow.polygon = PackedVector2Array([Vector2(22, 0), Vector2(-14, -16), Vector2(-6, 0), Vector2(-14, 16)])
	_portal_arrow.color = Color(0.45, 0.85, 1.0)
	_portal_arrow.visible = false
	add_child(_portal_arrow)

func _update_portal_arrow() -> void:
	var portal := get_tree().get_first_node_in_group("Portal") as Node2D
	var camera := get_viewport().get_camera_2d()
	if not portal or not camera:
		_portal_arrow.visible = false
		return

	var half := get_viewport().get_visible_rect().size / 2.0
	var _decalage := (portal.global_position - camera.get_screen_center_position()) * camera.zoom
	var limit := half - Vector2.ONE * PORTAL_ARROW_MARGIN

	if absf(_decalage.x) <= limit.x and absf(_decalage.y) <= limit.y:
		_portal_arrow.visible = false
		return

	var to_edge := minf(limit.x / maxf(absf(_decalage.x), 0.001), limit.y / maxf(absf(_decalage.y), 0.001))
	_portal_arrow.visible = true
	_portal_arrow.position = half + _decalage * to_edge
	_portal_arrow.rotation = _decalage.angle()
