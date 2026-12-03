extends CharacterBody2D

signal died

@export var stats : Stats
@export var max_speed: float = 150.0
@export var acceleration: float = 10.0
@export var facing_right: bool = true

@onready var sprite: Sprite2D = $Sprite2D
var is_dead := false

func _ready() -> void:
	add_to_group("Player")
	if stats:
		stats = stats.duplicate()
		stats.init_stats()
		stats.current_health = stats.max_health
		stats.died.connect(_on_stats_died)
	else:
		push_error("Le joueur n'a pas de ressource Stats !")

func _physics_process(_delta: float) -> void:
	if is_dead:
		return
	move_and_slide()

# La fonction que vos états cherchent :
func get_animation_player() -> AnimationPlayer:
	return %AnimationPlayer

func _on_stats_died() -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	died.emit()
	print("MORT du joueur")
	
	var anim := get_animation_player()
	if anim.has_animation("death"):
		anim.play("death")
		await get_tree().create_timer(anim.get_animation("death").length).timeout
	
	var game_over = get_tree().current_scene.get_node_or_null("%GameOver")
	if game_over:
		game_over.show()
		
		var son = game_over.get_node_or_null("AudioStreamPlayer")
		if son:
			son.play()
		else:
			push_error("AudioStreamPlayer introuvable dans GameOver !")
		
		get_tree().paused = true
		print("Game Over affiché")
	else:
		push_error("GameOver introuvable !")
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"): # Entrée ou Espace
		print("Test de mort")
		_on_stats_died()
