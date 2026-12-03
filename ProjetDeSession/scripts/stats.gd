class_name Stats
extends Resource

# --- SIGNAUX ---
# Attention : les ressources ne gèrent pas les signaux de manière persistante entre scènes.
# On les connectera depuis le script du Player/Enemy.
signal health_changed(current: float, max_hp: float)
signal died

@export_group("Progression")
@export var level: int = 1
@export var current_xp: float = 0.0
@export var xp_to_next_level: float = 100.0
@export var xp_multiplier: float = 1.5

@export_group("Base Stats")
@export var base_max_health: float = 100.0
@export var base_armor: float = 0.0
@export var base_attack_dmg: float = 10.0
@export var base_regen: float = 1.0
@export var base_crit_chance: float = 0.05
@export var base_crit_dmg: float = 1.5

@export_group("Current Stats")
var max_health: float
var armor: float
var attack_dmg: float
var regen: float
var crit_chance: float
var crit_dmg: float
var current_health: float

# Initialisation (appelée par le Player/Enemy au démarrage)
func init_stats() -> void:
	calculate_stats()
	current_health = max_health

func calculate_stats() -> void:
	max_health = base_max_health + (level * 20)
	armor = base_armor + (level * 2)
	attack_dmg = base_attack_dmg + (level * 5)
	regen = base_regen + (level * 0.5)
	crit_chance = base_crit_chance + (level * 0.01)
	crit_dmg = base_crit_dmg + (level * 0.05)

# --- GESTION DES DÉGÂTS ---
func take_damage(amount: float) -> void:
	var damage_reduction = armor / (armor + 100.0)
	var final_damage = amount * (1.0 - damage_reduction)
	
	current_health -= final_damage
	emit_signal("health_changed", current_health, max_health)
	
	if current_health <= 0:
		current_health = 0
		emit_signal("died")

# --- GESTION DE L'EXPÉRIENCE ---
func add_xp(amount: float) -> void:
	current_xp += amount
	while current_xp >= xp_to_next_level:
		current_xp -= xp_to_next_level
		_level_up()

func _level_up() -> void:
	level += 1
	xp_to_next_level *= xp_multiplier
	calculate_stats()
	current_health = max_health # Soin complet au level up
	emit_signal("health_changed", current_health, max_health)
