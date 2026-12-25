extends CharacterBody2D

@export var speed: int = 130;
@export var jump_force: int = -300;

func _physics_process(delta: float) -> void:
	 # Gravidade
	Global.apply_gravity(self, delta);

	# Pulo
	if Input.is_action_just_pressed("move_jump") and is_on_floor():
		velocity.y = jump_force;

	# Movimentação horizontal
	var direction := Input.get_axis("ui_left", "ui_right");

	velocity.x = direction * speed;

	# Aplicar movimento
	move_and_slide();
