class_name BossIdle
extends BaseState



@export var idle_time := 1.0 

var boss 
var _timer := 0.0

func enter() -> void:
	if not boss:
		boss = owner 
	_timer = 0.0
	boss.velocity = Vector2.ZERO
	boss.play_idle()

func update(delta: float) -> void:
	if boss.is_dead:
		return
	_timer += delta
	boss.face(boss.dir_to_target()) 
	if _timer >= idle_time:
		Transitioned.emit(self, "move")

func physics_update(_delta: float) -> void:
	boss.velocity = boss.velocity.lerp(Vector2.ZERO, 0.2) 

func exit() -> void:
	pass

func handle_inputs(_input_event: InputEvent) -> void:
	pass
