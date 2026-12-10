class_name BossMove
extends BaseState


var boss
@export var move_speed := 110.0
@export var acceleration := 6.0
@export var chase_time_min := 2.0
@export var chase_time_max := 4.0

@export_group("Dégâts de contact")
@export var contact_damage := 30.0
@export var contact_cooldown := 0.8
@export var contact_margin := 6.0

var _time_left := 0.0
var _contact_area: Area2D
var _contact_cooldown_left := 0.0

func enter() -> void:
	_time_left = randf_range(chase_time_min, chase_time_max)
	if _contact_area:
		_contact_area.set_deferred("monitoring", true)

func update(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		_choose_attack()

func physics_update(delta: float) -> void:
	var dir: Vector2 = boss.dir_to_target()
	boss.velocity = boss.velocity.lerp(dir * move_speed, clampf(acceleration * delta, 0.0, 1.0))
	boss.play_directional("move", dir)
	_check_contact_damage(delta)

func _check_contact_damage(delta: float) -> void:
	if not _contact_area:
		_create_contact_area()
		return
	_contact_cooldown_left = maxf(_contact_cooldown_left - delta, 0.0)
	if _contact_cooldown_left > 0.0 or not _contact_area.is_inside_tree() or not _contact_area.monitoring:
		return
	for body in _contact_area.get_overlapping_bodies():
		if boss.hit_player(body, contact_damage):
			_contact_cooldown_left = contact_cooldown
			return

func _create_contact_area() -> void:
	_contact_area = Area2D.new()
	_contact_area.name = "ContactDamageArea"
	_contact_area.collision_layer = 0
	if is_instance_valid(boss.target):
		_contact_area.collision_mask = boss.target.collision_layer
	else:
		_contact_area.collision_mask = 1

	var shape_node := CollisionShape2D.new()
	var source: CollisionShape2D = boss.body_shape
	if source and source.shape:
		shape_node.shape = _grow_shape(source.shape)
		shape_node.position = source.position
		shape_node.rotation = source.rotation
	else:
		var circle := CircleShape2D.new()
		circle.radius = 40.0
		shape_node.shape = circle
	_contact_area.add_child(shape_node)
	boss.add_child.call_deferred(_contact_area)

func _grow_shape(original: Shape2D) -> Shape2D:
	var shape := original.duplicate() as Shape2D
	if shape is CircleShape2D:
		shape.radius += contact_margin
	elif shape is CapsuleShape2D:
		shape.radius += contact_margin
		shape.height += contact_margin * 2.0
	elif shape is RectangleShape2D:
		shape.size += Vector2.ONE * contact_margin * 2.0
	return shape

func _choose_attack() -> void:
	Transitioned.emit(self, "charge")

func exit() -> void:
	if _contact_area:
		_contact_area.set_deferred("monitoring", false)

func handle_inputs(_input_event: InputEvent) -> void:
	pass
