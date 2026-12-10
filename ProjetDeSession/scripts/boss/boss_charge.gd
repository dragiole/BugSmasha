class_name BossCharge
extends BaseState


enum Phase { WINDUP, DASH, RECOVER }

var boss 
@export var windup_time := 0.7
@export var dash_speed := 650.0
@export var dash_time := 0.45
@export var dash_anim_speed := 2.5 
@export var recover_time := 0.7
@export var charge_damage := 75.0 
@export var charge_color := Color(3.0, 3.0, 3.0) 

var _phase := Phase.WINDUP
var _timer := 0.0
var _dir := Vector2.DOWN
var _hit_done := false

func enter() -> void:
	_phase = Phase.WINDUP
	_timer = 0.0
	_hit_done = false
	boss.velocity = Vector2.ZERO
	boss.play_idle()
	boss.tint_to(charge_color, windup_time) 

func update(delta: float) -> void:
	_timer += delta
	match _phase:
		Phase.WINDUP:
			_dir = boss.dir_to_target() 
			boss.face(_dir)
			if _timer >= windup_time:
				_start_dash()
		Phase.DASH:
			if _timer >= dash_time or _hit_wall():
				_end_dash()
		Phase.RECOVER:
			if _timer >= recover_time:
				Transitioned.emit(self, "shoot")

func physics_update(_delta: float) -> void:
	match _phase:
		Phase.WINDUP:
			boss.velocity = boss.velocity.lerp(Vector2.ZERO, 0.3)
		Phase.DASH:
			boss.velocity = _dir * dash_speed
			if not _hit_done:
				for body in boss.attack_hitbox.get_overlapping_bodies():
					if boss.hit_player(body, charge_damage):
						_hit_done = true
						break
		Phase.RECOVER:
			boss.velocity = boss.velocity.lerp(Vector2.ZERO, 0.15)

func _start_dash() -> void:
	_phase = Phase.DASH
	_timer = 0.0
	boss.set_hitbox_active(true)
	boss.play_directional("move", _dir, dash_anim_speed)

func _end_dash() -> void:
	_phase = Phase.RECOVER
	_timer = 0.0
	boss.set_hitbox_active(false)
	boss.tint_to(Color.WHITE, recover_time)


func _hit_wall() -> bool:
	if _timer < 0.05:
		return false
	for i in boss.get_slide_collision_count():
		var collider := boss.get_slide_collision(i).get_collider() as Node
		if collider and not collider.is_in_group("Player"):
			return true
	return false

func exit() -> void:
	boss.set_hitbox_active(false)
	boss.tint_to(Color.WHITE, 0.1)

func handle_inputs(_input_event: InputEvent) -> void:
	pass
