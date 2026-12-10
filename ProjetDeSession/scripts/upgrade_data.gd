class_name UpgradeData
extends RefCounted

enum Rarity { NORMAL, RARE, EPIC, LEGENDARY }

const RARITY_NAMES := ["Normal", "Rare", "Epic", "Legendary"]
const RARITY_COLORS := [
	Color(0.75, 0.75, 0.75),
	Color(0.35, 0.60, 1.00),
	Color(0.70, 0.35, 0.95),
	Color(1.00, 0.70, 0.15)
]

const RARITY_MULTIPLIERS := [1.0, 2.0, 3.0, 5.0]

const RARITY_WEIGHTS := [60.0, 25.0, 10.0, 5.0]

# Chance (luck) : chaque point augmente le poids de tirage des raretés élevées.
# poids = poids_de_base * (1 + luck * LUCK_FACTOR * indice_de_rareté)
# (indice : Normal 0, Rare 1, Epic 2, Legendary 3 ; Normal n'est jamais favorisé)
# Exemple avec luck = 4 : Rare x2, Epic x3, Legendary x4 par rapport au poids de base.
const LUCK_FACTOR := 0.25

const STATS := {
	"max_health": { "name": "Max HP", "step": 10.0 },
	"attack_dmg": { "name": "Attack", "step": 5.0 },
	"attack_speed": { "name": "Attack speed", "step": 0.1 },
	"armor": { "name": "Armor", "step": 2.0 },
	"regen": { "name": "Regen", "step": 0.5 },
	"crit_chance": { "name": "Crit chance", "step": 0.02, "percent": true },
	"crit_dmg": { "name": "Crit damage", "step": 0.1 },
	"luck": { "name": "Luck", "step": 1.0 },
	"move_speed": { "name": "Move speed", "step": 5.0, "max_clicks": 2 },
	"dash_length": { "name": "Dash length", "step": 8.0, "max_clicks": 2 },
	"projectile_count": { "name": "Projectiles", "step": 1.0, "max_clicks": 1, "steps": [1.0, 1.0, 1.0, 2.0] }
}

static func increment(stat_id: String, rarity: int) -> float:
	var info: Dictionary = STATS[stat_id]
	if info.has("steps"):
		return float(info["steps"][rarity])
	return float(info["step"]) * float(RARITY_MULTIPLIERS[rarity])

static func max_clicks(stat_id: String) -> int:
	return int(STATS[stat_id].get("max_clicks", 3))

static func roll_rarity(luck: float) -> int:
	var weights: Array[float] = []
	var total := 0.0
	for i in RARITY_WEIGHTS.size():
		var weight: float = RARITY_WEIGHTS[i] * (1.0 + maxf(luck, 0.0) * LUCK_FACTOR * i)
		weights.append(weight)
		total += weight

	var roll := randf() * total
	for i in weights.size():
		roll -= weights[i]
		if roll <= 0.0:
			return i
	return Rarity.NORMAL

static func generate_choices(luck: float, count: int = 3) -> Array[Dictionary]:
	var ids: Array = STATS.keys()
	ids.shuffle()

	var choices: Array[Dictionary] = []
	for i in mini(count, ids.size()):
		choices.append({ "stat": ids[i], "rarity": roll_rarity(luck) })
	return choices

static func format_gain(stat_id: String, amount: float) -> String:
	if STATS[stat_id].get("percent", false):
		return "+%d%%" % int(round(amount * 100.0))
	if is_equal_approx(amount, round(amount)):
		return "+%d" % int(round(amount))
	return "+%.2f" % amount

static func current_value(stats: Stats, stat_id: String) -> float:
	match stat_id:
		"max_health": return stats.max_health
		"attack_dmg": return stats.attack_dmg
		"attack_speed": return stats.attack_speed
		"armor": return stats.armor
		"regen": return stats.regen
		"crit_chance": return stats.crit_chance
		"crit_dmg": return stats.crit_dmg
		"luck": return stats.luck
		"move_speed": return stats.move_speed_bonus
		"dash_length": return stats.dash_length_bonus
		"projectile_count": return float(stats.projectile_count)
	return 0.0

static func format_value(stat_id: String, value: float) -> String:
	if STATS[stat_id].get("percent", false):
		return "%d%%" % int(round(value * 100.0))
	if is_equal_approx(value, round(value)):
		return "%d" % int(round(value))
	return "%.2f" % value
