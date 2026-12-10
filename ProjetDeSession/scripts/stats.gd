class_name Stats
extends Resource

signal health_changed(current: float, max_hp: float)
signal died
signal xp_changed(current: float, needed: float, lvl: int)
signal leveled_up(new_level: int)

const HP_PER_LEVEL := 10.0
const ATTACK_PER_LEVEL := 10.0

const MOVE_SPEED_PER_LEVEL := 0.0
const DASH_LENGTH_PER_LEVEL := 0.0

@export_group("Progression")
@export var level: int = 1
@export var current_xp: float = 0.0
@export var xp_to_next_level: float = 100.0
@export var xp_multiplier: float = 1.5

@export_group("Base Stats")
@export var base_max_health: float = 100.0
@export var base_armor: float = 0.0
@export var base_attack_dmg: float = 10.0
@export var base_attack_speed: float = 1.0
@export var base_regen: float = 1.0
@export var base_crit_chance: float = 0.05
@export var base_crit_dmg: float = 1.5
@export var base_luck: float = 0.0
@export var base_projectile_count: int = 1

@export_group("Current Stats")
var max_health: float
var armor: float
var attack_dmg: float
var attack_speed: float
var regen: float
var crit_chance: float
var crit_dmg: float
var luck: float
var projectile_count: int
var scaling_hp_multiplier := 1.0
var scaling_attack_multiplier := 1.0
var scaling_armor_bonus := 0.0

var move_speed_bonus: float
var dash_length_bonus: float
var current_health: float

var bonuses: Dictionary = {}

func init_stats() -> void:
	calculate_stats()
	current_health = max_health

func get_bonus(stat_id: String) -> float:
	return float(bonuses.get(stat_id, 0.0))

func calculate_stats() -> void:
	var levels_gained := level - 1
	max_health = (base_max_health + levels_gained * HP_PER_LEVEL + get_bonus("max_health")) * scaling_hp_multiplier
	attack_dmg = (base_attack_dmg + levels_gained * ATTACK_PER_LEVEL + get_bonus("attack_dmg")) * scaling_attack_multiplier
	armor = base_armor + get_bonus("armor") + scaling_armor_bonus
	attack_speed = base_attack_speed + get_bonus("attack_speed")
	regen = base_regen + get_bonus("regen")
	crit_chance = clampf(base_crit_chance + get_bonus("crit_chance"), 0.0, 1.0)
	crit_dmg = base_crit_dmg + get_bonus("crit_dmg")
	luck = base_luck + get_bonus("luck")
	projectile_count = base_projectile_count + int(get_bonus("projectile_count"))
	move_speed_bonus = levels_gained * MOVE_SPEED_PER_LEVEL + get_bonus("move_speed")
	dash_length_bonus = levels_gained * DASH_LENGTH_PER_LEVEL + get_bonus("dash_length")

func set_enemy_scaling(hp_multiplier: float, attack_multiplier: float, armor_bonus: float) -> void:
	scaling_hp_multiplier = hp_multiplier
	scaling_attack_multiplier = attack_multiplier
	scaling_armor_bonus = armor_bonus
	calculate_stats()
	current_health = max_health

func apply_upgrade(stat_id: String, amount: float) -> void:
	bonuses[stat_id] = get_bonus(stat_id) + amount
	var old_max_health := max_health
	calculate_stats()
	if stat_id == "max_health":
		current_health += max_health - old_max_health
		emit_signal("health_changed", current_health, max_health)

func heal(amount: float) -> void:
	if current_health <= 0.0 or current_health >= max_health:
		return
	current_health = minf(current_health + amount, max_health)
	emit_signal("health_changed", current_health, max_health)

func take_damage(amount: float) -> void:
	var damage_reduction = armor / (armor + 100.0)
	var final_damage = amount * (1.0 - damage_reduction)

	current_health -= final_damage
	emit_signal("health_changed", current_health, max_health)

	if current_health <= 0:
		current_health = 0
		emit_signal("died")

func add_xp(amount: float) -> void:
	current_xp += amount
	while current_xp >= xp_to_next_level:
		current_xp -= xp_to_next_level
		_level_up()
	emit_signal("xp_changed", current_xp, xp_to_next_level, level)

func _level_up() -> void:
	level += 1
	xp_to_next_level *= xp_multiplier
	calculate_stats()
	current_health = max_health
	emit_signal("health_changed", current_health, max_health)
	emit_signal("leveled_up", level)
