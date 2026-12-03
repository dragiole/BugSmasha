extends CharacterBody2D

# On exporte la ressource
@export var stats: Stats

func _ready() -> void:
	# On initialise les stats au démarrage
	stats.init_stats()
	
	# On connecte les signaux de la ressource au script du Player
	stats.health_changed.connect(_on_health_changed)
	stats.died.connect(_on_died)

func _physics_process(delta: float) -> void:
	move_and_slide()
	
	# Régénération des PV gérée par le Player
	if stats.current_health > 0 and stats.current_health < stats.max_health:
		stats.current_health = min(stats.current_health + stats.regen * delta, stats.max_health)
		# On prévient l'UI (mais pas besoin de recalculer la mort ici)
		if Engine.get_physics_frames() % 10 == 0: # On update l'UI toutes les 10 frames
			stats.emit_signal("health_changed", stats.current_health, stats.max_health)

func _on_health_changed(current: float, max_hp: float) -> void:
	# Mettre à jour votre barre de vie UI ici
	pass

func _on_died() -> void:
	# Transition vers l'état Death
	var sm = $StateMachine
	sm.current_state.exit()
	var death_state = sm.states.get("death")
	death_state.enter()
	sm.current_state = death_state

# Fonction appelée par l'attaque
func deal_damage_to(enemy: Node2D) -> void:
	var final_dmg = stats.attack_dmg
	var is_crit = randf() <= stats.crit_chance
	
	if is_crit:
		final_dmg *= stats.crit_dmg
		
	if enemy.has_method("take_damage"):
		enemy.take_damage(final_dmg, stats) # On passe la ressource au monstre
