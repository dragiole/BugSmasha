extends Node2D

@export var max_speed := 350.0
@export var acceleration := 900.0
@export var pickup_distance := 14.0
@export var scatter_time := 0.4

var xp_value: float = 0.0
var _player: Node2D
var _velocity := Vector2.ZERO
var _age := 0.0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("Player")
	_velocity = Vector2.from_angle(randf() * TAU) * randf_range(60.0, 140.0)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_player):
		queue_free()
		return

	_age += delta
	if _age < scatter_time:
		_velocity = _velocity.move_toward(Vector2.ZERO, 300.0 * delta)
	else:
		var to_player: Vector2 = _player.global_position - global_position
		if to_player.length() <= pickup_distance:
			_collect()
			return
		_velocity = _velocity.move_toward(to_player.normalized() * max_speed, acceleration * delta)

	global_position += _velocity * delta

func _collect() -> void:
	if _player.stats:
		_player.stats.add_xp(xp_value)
	_detach_trail()
	queue_free()

func _detach_trail() -> void:
	var trail := get_node_or_null("CPUParticles2D") as CPUParticles2D
	if not trail:
		return
	trail.emitting = false
	trail.reparent(get_tree().current_scene)
	get_tree().create_timer(trail.lifetime).timeout.connect(trail.queue_free)
