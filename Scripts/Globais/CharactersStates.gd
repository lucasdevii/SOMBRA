extends Node

enum playableCharacters{
	SHADOW,
	BOY
}

var _current_character: playableCharacters = playableCharacters.BOY

func change_character():
	if (_current_character == playableCharacters.BOY):
		_current_character = playableCharacters.SHADOW;
	else:
		_current_character = playableCharacters.BOY;

func get_current_character():
	return _current_character;
