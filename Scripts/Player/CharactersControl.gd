extends Node

@export var boy_character: CharacterBody2D
@export var shadow_character: CharacterBody2D

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("change_character"):
		CharactersStates.change_character()

	_update_shadow_position()


func _update_shadow_position() -> void:
	if CharactersStates.get_current_character() == Global.playableCharacters.BOY:
		shadow_character.global_position = boy_character.global_position + Vector2(
			boy_character.facing_direction * 5,
			0
		)
