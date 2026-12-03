extends Node

@export var initial_state : BaseState
@export var actor : CharacterBody2D # Glissez le nœud "Ennemy" ici

var current_state : BaseState
var states : Dictionary = {}

func _ready() -> void:
	print("--- INITIALISATION STATE MACHINE ---")
	
	if not actor:
		push_error("ERREUR : La case 'Actor' est vide dans l'Inspecteur de la StateMachine !")
		return
	
	# Attendre que l'ennemi ait initialisé ses variables @onready
	if not actor.is_node_ready():
		await actor.ready
	
	for child in get_children():
		if child is BaseState:
			print("État trouvé et enregistré : ", child.name)
			states[child.name.to_lower()] = child
			child.Transitioned.connect(on_child_transition)
			if "player" in child:
				child.player = actor
				
	if initial_state:
		print("Démarrage de l'état initial : ", initial_state.name)
		current_state = initial_state
		current_state.enter()
	else:
		push_error("ERREUR CRITIQUE : Aucun 'Initial State' n'est assigné dans l'Inspecteur !")

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.update(delta)
		current_state.physics_update(delta)

func on_child_transition(state, new_state_name):
	print("Transition : ", state.name, " -> ", new_state_name, " | trouvé ? ", states.has(new_state_name.to_lower()))
	# ... le reste ne change pas
	if state != current_state: return
	var new_state = states.get(new_state_name.to_lower())
	if !new_state: return
	if current_state: current_state.exit()
	new_state.enter()
	current_state = new_state
