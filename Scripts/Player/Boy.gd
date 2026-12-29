
extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@export_category("Movement")
@export var speed: int = 130
@export var jump_force: int = -300
@export var sprint_add: int = 130

var facing_direction: int = 1

# Tempo da preparacao do pulo: os 4 primeiros quadros da animacao Jump
# (agachando) a 20 FPS. Ele so sai do chao quando essa parte termina.
const JUMP_PREP_TIME: float = 0.2
var jump_preparing: bool = false
var jump_prep_timer: float = 0.0

# Landing: ao cair no chao (pulando ou de um lugar alto) ele toca a
# animacao Landing e fica sem se mover ate ela terminar.
# 3 quadros a 15 FPS = 0.2s.
const LANDING_TIME: float = 0.2
var landing: bool = false
var landing_timer: float = 0.0
var was_airborne: bool = false

func _physics_process(delta: float) -> void:
	Global.apply_gravity(self, delta)

	if not _is_controlled():
		jump_preparing = false
		landing = false
		velocity.x = 0
		_play_animation(&"Idle")
		move_and_slide()
		return

	_handle_landing(delta)
	_handle_jump(delta)
	_handle_movement()
	_handle_sprite_direction()
	_handle_animation()

	move_and_slide()
	_check_landing()


func _is_controlled() -> bool:
	return CharactersStates.get_current_character() == Global.playableCharacters.BOY


func _handle_landing(delta: float) -> void:
	if landing:
		landing_timer -= delta
		if landing_timer <= 0.0:
			landing = false


func _check_landing() -> void:
	if not is_on_floor():
		was_airborne = true
	elif was_airborne:
		was_airborne = false
		if _is_controlled() and not jump_preparing:
			landing = true
			landing_timer = LANDING_TIME
			sprite.play(&"Landing")


func _handle_jump(delta: float) -> void:
	if jump_preparing:
		jump_prep_timer -= delta
		if jump_prep_timer <= 0.0:
			jump_preparing = false
			velocity.y = jump_force
	elif Input.is_action_just_pressed("move_jump") and is_on_floor() and not landing:
		jump_preparing = true
		jump_prep_timer = JUMP_PREP_TIME
		_play_animation(&"Jump")


func _handle_movement() -> void:
	if jump_preparing or landing:
		velocity.x = 0
		return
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
	# velocity.y < 0 cobre o frame em que ele acabou de sair do chao mas
	# is_on_floor() ainda e true; sem isso a animacao passava por Idle
	# nesse frame e o Jump recomecava do zero no ar, repetindo a preparacao.
	if landing:
		_play_animation(&"Landing")
		sprite.speed_scale = 1.0
	elif jump_preparing or not is_on_floor() or velocity.y < 0:
		_play_animation(&"Jump")
		# Depois da preparacao sobram 9 quadros; um pouco mais lentos para
		# a animacao acompanhar o tempo no ar ate o pouso.
		sprite.speed_scale = 1.0 if jump_preparing else 0.75
	elif direction != 0:
		_play_animation(&"Walk")
		sprite.speed_scale = 1.6 if Input.is_action_pressed("move_run") else 1.0
	else:
		_play_animation(&"Idle")
		sprite.speed_scale = 1.0


func _play_animation(animation_name: StringName) -> void:
	if sprite.animation != animation_name:
		sprite.play(animation_name)
