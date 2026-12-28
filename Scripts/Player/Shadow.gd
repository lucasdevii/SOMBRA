extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D2

@export_category("Movement")
@export var speed: int = 130
@export var jump_force: int = -300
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
		
	else: visible = true

	_handle_jump()
	_handle_movement()
	_handle_sprite_direction()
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


func _handle_sprite_direction() -> void:
	var direction := Input.get_axis("ui_left", "ui_right")

	if direction != 0:
		facing_direction = int(sign(direction))
		sprite.flip_h = facing_direction < 0

func _handle_animation() -> void:
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction != 0:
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
	if animation_name == &"Walk":
		sprite.scale = Vector2(0.187, 0.187)
	else:
		sprite.scale = Vector2(0.447, 0.444)
	if sprite.animation != animation_name:
		sprite.play(animation_name)
