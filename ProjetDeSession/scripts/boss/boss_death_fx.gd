class_name BossDeathFx
extends RefCounted


const POOF_LIFETIME := 0.7
const SOUL_DELAY := 0.35 
const SOUL_LIFETIME := 1.6

static func spawn(parent: Node, pos: Vector2, poof_texture: Texture2D, soul_texture: Texture2D) -> float:
	var total := 0.0
	if poof_texture:
		_spawn_poof(parent, pos, poof_texture)
		total = POOF_LIFETIME
	if soul_texture:
		parent.get_tree().create_timer(SOUL_DELAY).timeout.connect(_spawn_soul.bind(parent, pos, soul_texture))
		total = maxf(total, SOUL_DELAY + SOUL_LIFETIME)
	return total

static func _spawn_poof(parent: Node, pos: Vector2, texture: Texture2D) -> void:
	var p := _make_particles(texture, 8, 6, POOF_LIFETIME)
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = 10.0
	p.initial_velocity_max = 45.0
	p.scale_amount_min = 1.6
	p.scale_amount_max = 2.6
	_start(parent, p, pos)

static func _spawn_soul(parent: Node, pos: Vector2, texture: Texture2D) -> void:
	if not is_instance_valid(parent):
		return
	var p := _make_particles(texture, 12, 3, SOUL_LIFETIME)
	p.explosiveness = 0.4
	p.direction = Vector2.UP
	p.spread = 12.0
	p.initial_velocity_min = 25.0
	p.initial_velocity_max = 40.0
	p.scale_amount_min = 1.6
	p.scale_amount_max = 2.2
	_start(parent, p, pos + Vector2(0, -10))

static func _make_particles(texture: Texture2D, h_frames: int, amount: int, lifetime: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = texture
	var material := CanvasItemMaterial.new()
	material.particles_animation = true
	material.particles_anim_h_frames = h_frames
	material.particles_anim_v_frames = 1
	material.particles_anim_loop = false 
	p.material = material
	p.amount = amount
	p.lifetime = lifetime
	p.one_shot = true
	p.explosiveness = 1.0
	p.gravity = Vector2.ZERO
	p.anim_speed_min = 1.0
	p.anim_speed_max = 1.0
	p.z_index = 10
	return p

static func _start(parent: Node, p: CPUParticles2D, pos: Vector2) -> void:
	parent.add_child(p)
	p.global_position = pos
	p.emitting = true
	parent.get_tree().create_timer(p.lifetime + 0.5).timeout.connect(p.queue_free)
