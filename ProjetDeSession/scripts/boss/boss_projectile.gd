class_name BossProjectile
extends CharacterBody2D


@export var speed := 260.0
@export var lifetime := 4.0
@export var droplet_texture: Texture2D
@export var trail_color := Color(0.5, 0.85, 0.25)

@export var art_rotation_offset_degrees := 90.0
@export var radius := 8.0
@export var visual_scale := 1.5
@export var flight_animation := "bossProjectile"
@export_file("*.tscn") var projectile_scene_path := "res://Scenes/boss_projectile.tscn"
@export var trail_amount := 8
@export var trail_offset := 10.0


var dir := 0.0
var spawnPos := Vector2.ZERO
var damage := 10.0
var shooter: Node2D
var slime_texture: Texture2D

const SLIME_FRAMES := 7
const DROPLET_FRAMES := 8
const SPLAT_TIME := 0.35
const SPLAT_ANIMS := ["splat", "impact", "hit"]

var _splatting := false
var _sprite: Sprite2D
var _sprite_built_in_code := false
var _anim: AnimationPlayer
var _trail: CPUParticles2D


func setup(direction: Vector2, move_speed: float, dmg: float, life: float, slime: Texture2D = null, droplets: Texture2D = null) -> void:
	dir = direction.angle()
	speed = move_speed
	damage = dmg
	lifetime = life
	if slime:
		slime_texture = slime
	if droplets:
		droplet_texture = droplets

func _ready() -> void:
	_load_scene_children_if_missing()
	global_position = spawnPos

	if shooter:
		add_collision_exception_with(shooter)

	var has_shape := false
	for child in get_children():
		if child is CollisionShape2D:
			has_shape = true
	if not has_shape:
		var shape := CircleShape2D.new()
		shape.radius = radius
		var collision := CollisionShape2D.new()
		collision.shape = shape
		add_child(collision)

	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	_anim = get_node_or_null("AnimationPlayer") as AnimationPlayer

	if not _sprite and slime_texture:
		_sprite = Sprite2D.new()
		_sprite.texture = slime_texture
		_sprite.hframes = SLIME_FRAMES
		_sprite.frame = 0
		_sprite.scale = Vector2.ONE * visual_scale
		add_child(_sprite)
		_sprite_built_in_code = true

	if _sprite:
		_sprite.rotation = dir + deg_to_rad(art_rotation_offset_degrees)

	_play_flight_animation()
	if droplet_texture:
		_build_trail()

func _load_scene_children_if_missing() -> void:
	if scene_file_path != "" or has_node("AnimationPlayer"):
		return
	if not ResourceLoader.exists(projectile_scene_path):
		return
	var template := (load(projectile_scene_path) as PackedScene).instantiate()
	if not droplet_texture and template.get("droplet_texture"):
		droplet_texture = template.droplet_texture
	for child in template.get_children():
		_clear_owner(child)
		template.remove_child(child)
		add_child(child)
	template.free()


func _clear_owner(node: Node) -> void:
	node.owner = null
	for child in node.get_children():
		_clear_owner(child)


func _physics_process(delta: float) -> void:
	if _splatting:
		return

	lifetime -= delta
	if lifetime <= 0.0:
		_splat()
		return

	var motion := Vector2.RIGHT.rotated(dir) * speed * delta
	var collision := move_and_collide(motion)
	if not collision:
		return

	var body := collision.get_collider()
	if body and body.is_in_group("Player") and body.get("stats"):
		body.stats.take_damage(damage)
		_splat()
	elif body is CharacterBody2D:
		add_collision_exception_with(body)
	else:
		_splat()

func _draw() -> void:
	if _sprite:
		return
	draw_circle(Vector2.ZERO, radius * 1.5, Color(trail_color.r, trail_color.g, trail_color.b, 0.25))
	draw_circle(Vector2.ZERO, radius, trail_color)


func _play_flight_animation() -> void:
	if not _anim:
		return
	if _anim.has_animation(flight_animation):
		_anim.play(flight_animation)
		return
	var to_play := _anim.autoplay
	if to_play == "":
		for anim_name in _anim.get_animation_list():
			if anim_name != "RESET" and not SPLAT_ANIMS.has(String(anim_name).to_lower()):
				to_play = anim_name
				break
	if to_play != "":
		_anim.play(to_play)


func _build_trail() -> void:
	_trail = CPUParticles2D.new()
	_trail.texture = droplet_texture
	var mat := CanvasItemMaterial.new()
	mat.particles_animation = true
	mat.particles_anim_h_frames = DROPLET_FRAMES
	mat.particles_anim_v_frames = 1
	mat.particles_anim_loop = false
	_trail.material = mat

	_trail.local_coords = false
	_trail.position = -Vector2.RIGHT.rotated(dir) * trail_offset
	_trail.amount = trail_amount
	_trail.lifetime = 0.35
	_trail.gravity = Vector2.ZERO
	_trail.direction = -Vector2.RIGHT.rotated(dir)
	_trail.spread = 15.0
	_trail.initial_velocity_min = 10.0
	_trail.initial_velocity_max = 20.0
	_trail.scale_amount_min = 0.9
	_trail.scale_amount_max = 1.3
	_trail.anim_speed_min = 1.0
	_trail.anim_speed_max = 1.0

	_trail.color = trail_color
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 1))
	ramp.set_color(1, Color(1, 1, 1, 0))
	_trail.color_ramp = ramp

	_trail.show_behind_parent = true
	add_child(_trail)
	_trail.emitting = true



func _splat() -> void:
	if _splatting:
		return
	_splatting = true
	collision_layer = 0
	collision_mask = 0

	if _trail:
		_trail.emitting = false
		_trail.reparent(get_tree().current_scene)
		get_tree().create_timer(_trail.lifetime + 0.2).timeout.connect(_trail.queue_free)

	if _anim:
		for anim_name in _anim.get_animation_list():
			if SPLAT_ANIMS.has(String(anim_name).to_lower()):
				if _sprite:
					_sprite.rotation = 0.0
				_anim.play(anim_name)
				_anim.animation_finished.connect(func(_n): queue_free())
				get_tree().create_timer(2.0).timeout.connect(queue_free)
				return

	if _sprite and _sprite_built_in_code:
		_sprite.rotation = 0.0
		_sprite.frame = 1
		var tween := create_tween()
		tween.tween_property(_sprite, "frame", SLIME_FRAMES - 1, SPLAT_TIME)
		tween.finished.connect(queue_free)
	else:
		queue_free()
