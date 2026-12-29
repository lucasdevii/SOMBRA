extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D2

@export_category("Movement")
@export_category("Dash")

@export var dash_speed: float = 500.0
@export var dash_duration: float = 0.2

var dash_direction: int = 1
var is_dashing := false
var dash_timer := 0.0

@export var speed: int = 130
@export var jump_force: int = -350
@export var sprint_add: int = 130

var facing_direction: int = 1


func _physics_process(delta: float) -> void:
	Global.apply_gravity(self, delta)

	if not _is_controlled():
		velocity.x = 0
		visible = false
		_play_animation(&"Idle")
		move_and_slide()
		return

	visible = true

	if not is_dashing:
		_handle_sprite_direction()

	if is_dashing:
		_process_dash(delta)
	else:
		_handle_jump()
		_handle_movement()
		_handle_dash()

	if not is_dashing:
		_handle_animation()

	move_and_slide()


func _is_controlled() -> bool:
	return CharactersStates.get_current_character() == Global.playableCharacters.SHADOW


func _handle_jump() -> void:
	if Input.is_action_just_pressed("move_jump") and is_on_floor():
		velocity.y = jump_force


func _handle_movement() -> void:
	var direction := Input.get_axis("ui_left", "ui_right")
	var current_speed := speed

	if Input.is_action_pressed("move_run"):
		current_speed += sprint_add

	velocity.x = direction * current_speed

func _handle_dash() -> void:
	if Input.is_action_just_pressed("move_dash"):
		is_dashing = true
		dash_timer = dash_duration

		dash_direction = facing_direction

		velocity = Vector2(
			dash_direction * dash_speed,
			0
		)

		sprite.flip_h = dash_direction < 0
		_play_animation(&"Dash")
	
func _process_dash(delta: float) -> void:
	dash_timer -= delta

	velocity.x = dash_direction * dash_speed

	if dash_timer <= 0:
		is_dashing = false
		
func _handle_sprite_direction() -> void:
	var direction := Input.get_axis("ui_left", "ui_right")

	if direction != 0:
		facing_direction = int(sign(direction))
		sprite.flip_h = facing_direction < 0

func _handle_animation() -> void:
	var direction := Input.get_axis("ui_left", "ui_right")
	if not is_on_floor():
		_play_animation(&"Jump")
		sprite.speed_scale = 1.0
	elif direction != 0:
		_play_animation(&"Walk")
		sprite.speed_scale = 1.6 if Input.is_action_pressed("move_run") else 1.0
	else:
		_play_animation(&"Idle")
		sprite.speed_scale = 1.0


func _play_animation(animation_name: StringName) -> void:
	# TEMPORARIO: o sheet de Walk esta numa resolucao bem maior que o sprite
	# Idle, entao a escala diminui durante o Walk para a sombra nao crescer
	# ao andar. Remover isto quando os sprites forem padronizados na mesma
	# resolucao (ai Idle e Walk voltam a usar uma escala so).
	# TEMPORARIO (posicao Y): cada animacao tem os pes numa altura diferente
	# dentro do quadro, entao o sprite sobe/desce um pouco por animacao para
	# os pes ficarem sempre na linha do chao (base da colisao), sem afundar
	# na terra ao aterrissar ou ao ativar a sombra.
	
	if animation_name == &"Walk":
		sprite.scale = Vector2(0.570, 0.570)
		sprite.position.y = -0.5
	elif animation_name == &"Jump":
		# TEMPORARIO: idem ao Walk, frames do Jump sao maiores que o Idle.
		sprite.scale = Vector2(0.545, 0.545)
		sprite.position.y = -14.7
	elif animation_name == &"Dash":
		# TEMPORARIO: idem ao Walk, frames do Dash sao maiores que o Idle.
		sprite.scale = Vector2(1.090, 1.090)
		sprite.position.y = -14.7
	else:
		# TEMPORARIO: idem ao Walk, frames do Idle sao maiores que o sprite antigo.
		sprite.scale = Vector2(0.541, 0.541)
		sprite.position.y = -10.4
	if sprite.animation != animation_name:
		sprite.play(animation_name)
