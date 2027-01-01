extends Area2D
## Boneco de treino: recebe os golpes da sombra, pisca, balanca e conta
## os acertos. Nao bloqueia o movimento (e so uma Area2D, sem corpo).

var hit_count: int = 0
var flash_timer: float = 0.0
var shake_timer: float = 0.0
var shake_direction: int = 1
var base_x: float = 0.0

@onready var body: Polygon2D = $Body
@onready var label: Label = $Label


func _ready() -> void:
	base_x = position.x
	_update_label()


func _process(delta: float) -> void:
	if flash_timer > 0.0:
		flash_timer -= delta
		if flash_timer <= 0.0:
			body.color = Color(0.45, 0.35, 0.25)
	if shake_timer > 0.0:
		shake_timer -= delta
		var offset := sin(shake_timer * 60.0) * 4.0 * shake_direction
		position.x = base_x + offset
		if shake_timer <= 0.0:
			position.x = base_x


## Chamado pela hitbox da sombra quando o golpe acerta.
func take_hit(damage: int, from_direction: int) -> void:
	hit_count += 1
	flash_timer = 0.15
	shake_timer = 0.25
	shake_direction = from_direction
	body.color = Color(1.0, 0.25, 0.25)
	_update_label()
	print("Boneco de treino: acerto ", hit_count, " (dano ", damage, ")")


func _update_label() -> void:
	label.text = "Acertos: %d" % hit_count
