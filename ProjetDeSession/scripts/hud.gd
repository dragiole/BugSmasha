extends CanvasLayer

@onready var health_bar: ProgressBar = %HealthBar
@onready var health_label: Label = %HealthLabel
@onready var timer_label: Label = %TimerLabel
@onready var attack_bar: ProgressBar = %AttackBar
@onready var xp_bar: ProgressBar = %XPBar
@onready var level_label: Label = %LevelLabel

var elapsed := 0.0
var running := true
var _player # Non typé pour accéder aux variables personnalisées du joueur
var _bar_tween: Tween
var _xp_tween: Tween

func _ready() -> void:
	# On attend une frame pour que le joueur ait initialisé (dupliqué) ses stats
	await get_tree().process_frame

	_player = get_tree().get_first_node_in_group("Player")
	if not _player or not _player.stats:
		push_error("HUD : joueur ou stats introuvable !")
		return

	var stats: Stats = _player.stats
	stats.health_changed.connect(_on_health_changed)
	stats.xp_changed.connect(_on_xp_changed)
	_player.died.connect(_on_player_died)

	_update_health(stats.current_health, stats.max_health, false)
	_on_xp_changed(stats.current_xp, stats.xp_to_next_level, stats.level)
	attack_bar.value = attack_bar.max_value # Prêt à attaquer

func _process(delta: float) -> void:
	# --- Jauge d'attaque (cooldown = durée de l'animation) ---
	if is_instance_valid(_player):
		var total: float = _player.attack_cooldown_total
		if total > 0.0:
			attack_bar.max_value = total
			attack_bar.value = total - _player.attack_cooldown_left
		else:
			attack_bar.value = attack_bar.max_value

	# --- Chrono ---
	if not running:
		return
	elapsed += delta
	var minutes := int(elapsed / 60.0)
	var seconds := int(elapsed) % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]

# --- VIE ---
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

# --- XP ---
func _on_xp_changed(current: float, needed: float, lvl: int) -> void:
	xp_bar.max_value = needed
	level_label.text = "Niv. %d" % lvl

	if _xp_tween and _xp_tween.is_valid():
		_xp_tween.kill()
	if current < xp_bar.value:
		xp_bar.value = current # Passage de niveau : la barre repart de zéro
	else:
		_xp_tween = create_tween()
		_xp_tween.tween_property(xp_bar, "value", current, 0.25)

# --- MORT ---
func _on_player_died() -> void:
	running = false # Fige le chrono à la mort
