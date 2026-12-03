extends Node

@export var initial_state : BaseState
@export var player : CharacterBody2D 

var current_state : BaseState
var states : Dictionary = {}

func _ready() -> void:
	for child in get_children():
		if child is BaseState:
			states[child.name.to_lower()] = child
			child.Transitioned.connect(on_child_transition)
			if "player" in child:
				child.player = player

	if initial_state:
		initial_state.enter()
		current_state = initial_state

	if player and player.has_signal("died"):
		player.died.connect(_on_player_died)

func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		print("État actuel : ", current_state.name) # <--- TEST
		current_state.physics_update(delta)
	else:
		print("ERREUR : current_state est null !")

func on_child_transition(state, new_state_name):
	if state != current_state:
		return

	var new_state = states.get(new_state_name.to_lower())

	if !new_state:
		push_warning("État introuvable : " + new_state_name)
		return

	if current_state:
		current_state.exit()

	new_state.enter()
	current_state = new_state

func _on_player_died() -> void:
	var death_state = states.get("death")
	if death_state and current_state != death_state:
		current_state.exit()
		death_state.enter()
		current_state = death_state
