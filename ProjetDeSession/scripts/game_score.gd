class_name GameScore
extends RefCounted

const POINTS_PER_SECOND := 1.0
const POINTS_PER_LEVEL := 100

static var kills := 0
static var rare_kills := 0
static var kill_points := 0
static var run_time := 0.0
static var final_score := 0
static var final_time := 0.0
static var final_level := 1

static var carry_run := false
static var carry_elapsed := 0.0
static var _carry_stats := {}

static func save_carry(stats: Stats, elapsed: float) -> void:
	carry_run = true
	carry_elapsed = elapsed
	_carry_stats = {
		"level": stats.level,
		"current_xp": stats.current_xp,
		"xp_to_next_level": stats.xp_to_next_level,
		"bonuses": stats.bonuses.duplicate(),
		"current_health": stats.current_health,
	}

static func apply_carry(stats: Stats) -> void:
	if _carry_stats.is_empty():
		return
	stats.level = _carry_stats["level"]
	stats.current_xp = _carry_stats["current_xp"]
	stats.xp_to_next_level = _carry_stats["xp_to_next_level"]
	stats.bonuses = _carry_stats["bonuses"].duplicate()
	stats.calculate_stats()
	stats.current_health = minf(_carry_stats["current_health"], stats.max_health)
	_carry_stats = {}

static func reset() -> void:
	carry_run = false
	carry_elapsed = 0.0
	_carry_stats = {}
	kills = 0
	rare_kills = 0
	kill_points = 0
	final_score = 0
	final_time = 0.0
	final_level = 1

static func register_kill(points: int, is_rare: bool) -> void:
	kills += 1
	if is_rare:
		rare_kills += 1
	kill_points += points

static func total(elapsed: float, level: int) -> int:
	return int(elapsed * POINTS_PER_SECOND) + (level - 1) * POINTS_PER_LEVEL + kill_points

static func finalize(elapsed: float, level: int) -> void:
	final_time = elapsed
	final_level = level
	final_score = total(elapsed, level)
