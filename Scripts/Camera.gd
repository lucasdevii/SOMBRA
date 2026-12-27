extends Camera2D

@export var shadow_character: CharacterBody2D
@export var boy_character: CharacterBody2D
@export var follow_speed: float = 6.0


func _ready() -> void:
	# A camera comeca no garoto e vira a camera ativa da cena.
	global_position = boy_character.global_position
	make_current()


func _process(delta: float) -> void:
	# Segue quem estiver sendo controlado: a sombra quando ela sai,
	# e volta para o garoto quando ela retorna.
	var target := shadow_character \
		if CharactersStates.get_current_character() == Global.playableCharacters.SHADOW \
		else boy_character

	# Movimento suave, sem depender do FPS.
	var weight := 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(target.global_position, weight)
