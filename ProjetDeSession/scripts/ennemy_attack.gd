class_name EnemyAttack
extends BaseState

@export var player : CharacterBody2D # l'ennemi
var timer := 0.0

func enter() -> void:
	player.velocity = Vector2.ZERO
	player.get_animation_player().play("idle")
	timer = 0.2 # petit délai avant le premier coup

func update(delta : float) -> void:
	if not is_instance_valid(player.target):
		
		Transitioned.emit(self, "wander")
		return
	if player.target.is_dead:
		return
	if player.global_position.distance_to(player.target.global_position) > player.attack_range + 10.0:
		Transitioned.emit(self, "move")
		return

	timer -= delta
	if timer <= 0:
		_hit()
		timer = player.attack_cooldown

func _hit() -> void:
	var damage = player.stats.attack_dmg
	if randf() <= player.stats.crit_chance:
		damage *= player.stats.crit_dmg
	print("L'ennemi frappe : ", damage)
	player.target.stats.take_damage(damage)
	print("Vie du joueur : ", player.target.stats.current_health)

func physics_update(_delta : float) -> void:
	pass

func exit() -> void:
	pass
	
func handle_inputs(input_event: InputEvent) -> void:
	pass
