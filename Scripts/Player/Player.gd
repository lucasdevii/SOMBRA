extends CharacterBody2D;

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D;

@export var speed: int = 130;
@export var jump_force: int = -300;
@export var sprint_add: int = 130;

func _physics_process(delta: float) -> void:
	 # Gravidade
	Global.apply_gravity(self, delta);
	
	# Pulo
	if Input.is_action_just_pressed("move_jump") and is_on_floor():
		velocity.y = jump_force;
		
	# Movimentação horizontal
	var direction := Input.get_axis("ui_left", "ui_right");
	
	if direction < 0:
		sprite.flip_h = true;
	elif direction > 0:
		sprite.flip_h = false;
	
	# Corrida
	if Input.is_action_pressed("move_run"):
		velocity.x = direction * speed + sprint_add * direction;
	else:
		velocity.x = direction * speed;
	
	# Aplicar movimento
	move_and_slide();
