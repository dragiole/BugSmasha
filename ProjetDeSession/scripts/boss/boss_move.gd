class_name BossMove
extends BaseState


var boss 
@export var move_speed := 110.0
@export var acceleration := 6.0
@export var chase_time_min := 2.0
@export var chase_time_max := 4.0

var _time_left := 0.0

func enter() -> void:
	_time_left = randf_range(chase_time_min, chase_time_max)

func update(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		_choose_attack()

func physics_update(delta: float) -> void:
	var dir: Vector2 = boss.dir_to_target()
	boss.velocity = boss.velocity.lerp(dir * move_speed, clampf(acceleration * delta, 0.0, 1.0))
	boss.play_directional("move", dir)

func _choose_attack() -> void:
	Transitioned.emit(self, "charge") 

func exit() -> void:
	pass

func handle_inputs(_input_event: InputEvent) -> void:
	pass
