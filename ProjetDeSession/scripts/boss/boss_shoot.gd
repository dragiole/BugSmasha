class_name BossShoot
extends BaseState


enum Phase { WINDUP, FIRE, RECOVER }

var boss 
@export var windup_time := 0.6
@export var burst_count := 3
@export var burst_interval := 0.4
@export var projectiles_per_burst := 5
@export var spread_degrees := 50.0
@export var projectile_speed := 260.0
@export var projectile_damage := 50.0 
@export var projectile_lifetime := 4.0
@export var spawn_offset := 30.0
@export var recover_time := 0.6
@export var shoot_color := Color(1.0, 0.55, 0.1) 

@export_group("Projectile")
@export var projectile_scene: PackedScene 
@export var slime_texture: Texture2D 
@export var droplet_texture: Texture2D 

var _phase := Phase.WINDUP
var _timer := 0.0
var _bursts_fired := 0

func enter() -> void:
	_phase = Phase.WINDUP
	_timer = 0.0
	_bursts_fired = 0
	boss.velocity = Vector2.ZERO
	boss.play_idle()
	boss.tint_to(shoot_color, windup_time) 

func update(delta: float) -> void:
	_timer += delta
	boss.face(boss.dir_to_target())
	match _phase:
		Phase.WINDUP:
			if _timer >= windup_time:
				_phase = Phase.FIRE
				_timer = 0.0
				_fire_burst()
		Phase.FIRE:
			if _timer >= burst_interval:
				_timer = 0.0
				if _bursts_fired < burst_count:
					_fire_burst()
				else:
					_phase = Phase.RECOVER
					boss.tint_to(Color.WHITE, recover_time)
		Phase.RECOVER:
			if _timer >= recover_time:
				Transitioned.emit(self, "move")

func physics_update(_delta: float) -> void:
	boss.velocity = boss.velocity.lerp(Vector2.ZERO, 0.3)

func _fire_burst() -> void:
	_bursts_fired += 1
	var base_dir: Vector2 = boss.dir_to_target()
	if base_dir == Vector2.ZERO:
		base_dir = Vector2.DOWN
	var spread := deg_to_rad(spread_degrees)
	var damage: float = projectile_damage

	for i in projectiles_per_burst:
		var t := 0.5 if projectiles_per_burst == 1 else float(i) / float(projectiles_per_burst - 1)
		var shot_dir := base_dir.rotated(lerpf(-spread / 2.0, spread / 2.0, t))

		var projectile = projectile_scene.instantiate() if projectile_scene else BossProjectile.new()
		projectile.setup(shot_dir, projectile_speed, damage, projectile_lifetime, slime_texture, droplet_texture)
		projectile.spawnPos = boss.global_position + shot_dir * spawn_offset
		projectile.shooter = boss
		boss.get_parent().add_child(projectile)

func exit() -> void:
	boss.tint_to(Color.WHITE, 0.1)

func handle_inputs(_input_event: InputEvent) -> void:
	pass
