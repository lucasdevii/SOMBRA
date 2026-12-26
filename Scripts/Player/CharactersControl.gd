extends Node

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("change_character"):
		CharactersStates.change_character()
