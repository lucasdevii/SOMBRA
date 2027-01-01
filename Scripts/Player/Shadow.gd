extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D2
@onready var hitbox: Area2D = $Hitbox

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

# Preparacao do pulo: os 4 primeiros quadros da animacao Jump (agachando)
# a 20 FPS; ela so sai do chao quando essa parte termina, igual ao boy.
const JUMP_PREP_TIME: float = 0.2
var jump_preparing: bool = false
var jump_prep_timer: float = 0.0

# Landing: ao cair no chao (pulando ou de um lugar alto) ela toca a
# animacao Landing (3 ultimos quadros da sheet de pulo) e fica sem se
# mover ate terminar. 3 quadros a 15 FPS = 0.2s.
const LANDING_TIME: float = 0.2
var landing: bool = false
var landing_timer: float = 0.0
var was_airborne: bool = false

# Ataque leve (botao esquerdo do mouse): 12 quadros a 24 FPS = 0.5s,
# sem se mover durante o ataque.
# Combo: clicar de novo durante o primeiro ataque guarda o clique
# (combo_queued) e, quando o primeiro termina, o segundo ataque
# (13 quadros a 24 FPS) comeca na sequencia, sem voltar pro Idle.
const ATTACK_TIME: float = 0.5
const ATTACK2_TIME: float = 13.0 / 24.0
const ATTACK3_TIME: float = 20.0 / 24.0
var attacking: bool = false
var attack_timer: float = 0.0
var attack_stage: int = 0 # 0 = sem ataque, 1/2/3 = golpe atual do combo
var combo_queued: bool = false

# Hitbox do combo: so fica ativa nos quadros em que o golpe esta
# estendido (frame data medido nas sheets a 24 FPS).
# Attack: quadros 6-8 -> 5/24s ate 8/24s apos o clique.
# Attack2: quadros 8-10 (o arco) -> 7/24s ate 10/24s.
const ATTACK_ACTIVE_START: float = 5.0 / 24.0
const ATTACK_ACTIVE_END: float = 8.0 / 24.0
const ATTACK2_ACTIVE_START: float = 7.0 / 24.0
const ATTACK2_ACTIVE_END: float = 10.0 / 24.0
# Attack3 (broca): quadros 9-13, com um dash curto pra frente nessa janela.
const ATTACK3_ACTIVE_START: float = 8.0 / 24.0
const ATTACK3_ACTIVE_END: float = 13.0 / 24.0
const ATTACK3_DASH_SPEED: float = 260.0
var attack_elapsed: float = 0.0
var hit_this_stage: bool = false


func _ready() -> void:
	hitbox.monitoring = false
	hitbox.area_entered.connect(_on_hitbox_area_entered)


func _physics_process(delta: float) -> void:
	Global.apply_gravity(self, delta)

	if not _is_controlled():
		jump_preparing = false
		landing = false
		attacking = false
		attack_stage = 0
		combo_queued = false
		hitbox.monitoring = false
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
		_handle_landing(delta)
		_handle_attack(delta)
		_handle_jump(delta)
		_handle_movement()
		_handle_dash()

	if not is_dashing:
		_handle_animation()

	move_and_slide()
	_check_landing()


func _is_controlled() -> bool:
	return CharactersStates.get_current_character() == Global.playableCharacters.SHADOW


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
		if _is_controlled() and not jump_preparing and not is_dashing:
			landing = true
			landing_timer = LANDING_TIME
			_play_animation(&"Landing")


func _handle_attack(delta: float) -> void:
	if attacking:
		# Clique durante um golpe: guarda pra emendar o proximo do combo.
		if attack_stage < 3 and Input.is_action_just_pressed("attack_light"):
			combo_queued = true
		attack_timer -= delta
		attack_elapsed += delta
		_update_hitbox()
		if attack_timer <= 0.0:
			if attack_stage < 3 and combo_queued:
				combo_queued = false
				attack_stage += 1
				attack_timer = ATTACK2_TIME if attack_stage == 2 else ATTACK3_TIME
				attack_elapsed = 0.0
				hit_this_stage = false
				_play_animation(&"Attack2" if attack_stage == 2 else &"Attack3")
			else:
				attacking = false
				attack_stage = 0
				combo_queued = false
				hitbox.monitoring = false
	elif Input.is_action_just_pressed("attack_light") and is_on_floor() and not landing and not jump_preparing:
		attacking = true
		attack_stage = 1
		combo_queued = false
		attack_timer = ATTACK_TIME
		attack_elapsed = 0.0
		hit_this_stage = false
		_play_animation(&"Attack")


## Liga a hitbox so nos quadros ativos do golpe atual, na frente dela.
func _update_hitbox() -> void:
	var active := false
	if attack_stage == 1:
		active = attack_elapsed >= ATTACK_ACTIVE_START and attack_elapsed < ATTACK_ACTIVE_END
	elif attack_stage == 2:
		active = attack_elapsed >= ATTACK2_ACTIVE_START and attack_elapsed < ATTACK2_ACTIVE_END
	elif attack_stage == 3:
		active = attack_elapsed >= ATTACK3_ACTIVE_START and attack_elapsed < ATTACK3_ACTIVE_END
	hitbox.position.x = facing_direction * (45.0 if attack_stage == 3 else 32.0)
	hitbox.monitoring = active


func _on_hitbox_area_entered(area: Area2D) -> void:
	if hit_this_stage:
		return
	if area.has_method("take_hit"):
		hit_this_stage = true
		area.take_hit(attack_stage, facing_direction)


func _handle_jump(delta: float) -> void:
	if jump_preparing:
		jump_prep_timer -= delta
		if jump_prep_timer <= 0.0:
			jump_preparing = false
			velocity.y = jump_force
	elif Input.is_action_just_pressed("move_jump") and is_on_floor() and not landing and not attacking:
		jump_preparing = true
		jump_prep_timer = JUMP_PREP_TIME
		_play_animation(&"Jump")


func _handle_movement() -> void:
	if attacking and attack_stage == 3 and attack_elapsed >= ATTACK3_ACTIVE_START and attack_elapsed < ATTACK3_ACTIVE_END:
		# Dash curto pra frente enquanto a broca esta estendida.
		velocity.x = facing_direction * ATTACK3_DASH_SPEED
		return
	if jump_preparing or landing or attacking:
		velocity.x = 0
		return
	var direction := Input.get_axis("ui_left", "ui_right")
	var current_speed := speed

	if Input.is_action_pressed("move_run"):
		current_speed += sprint_add

	velocity.x = direction * current_speed

func _handle_dash() -> void:
	if Input.is_action_just_pressed("move_dash") and not jump_preparing and not landing and not attacking:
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
	if attacking:
		_play_animation([&"Attack", &"Attack2", &"Attack3"][attack_stage - 1])
		sprite.speed_scale = 1.0
	elif landing:
		_play_animation(&"Landing")
		sprite.speed_scale = 1.0
	elif jump_preparing or not is_on_floor() or velocity.y < 0:
		_play_animation(&"Jump")
		# Depois da preparacao os quadros restantes tocam um pouco mais
		# lentos para acompanhar o tempo no ar ate o pouso.
		sprite.speed_scale = 1.0 if jump_preparing else 0.6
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
	elif animation_name == &"Attack3":
		# TEMPORARIO: idem ao Walk, frames do Attack3 sao maiores que o Idle.
		sprite.scale = Vector2(1.563, 1.563)
		sprite.position.y = -9.4
	elif animation_name == &"Attack":
		# TEMPORARIO: idem ao Walk, sheet do Attack embutida menor.
		sprite.scale = Vector2(1.453, 1.453)
		sprite.position.y = -14.7
	elif animation_name == &"Jump" or animation_name == &"Landing" or animation_name == &"Attack2":
		# TEMPORARIO: idem ao Walk, frames do Jump/Landing sao maiores que o Idle.
		sprite.scale = Vector2(1.090, 1.090)
		sprite.position.y = -14.7
	elif animation_name == &"Dash":
		# TEMPORARIO: idem ao Walk, sheet do Dash embutida menor.
		sprite.scale = Vector2(1.453, 1.453)
		sprite.position.y = -6.5
	else:
		# TEMPORARIO: idem ao Walk, frames do Idle sao maiores que o sprite antigo.
		sprite.scale = Vector2(1.082, 1.082)
		sprite.position.y = -14.2
	if sprite.animation != animation_name:
		sprite.play(animation_name)
