extends Node

enum playableCharacters{
	SHADOW,
	BOY
}

const GRAVITY: float = 900.0;

func apply_gravity(body: CharacterBody2D, delta: float) -> void:
	if not body.is_on_floor():
		body.velocity.y += GRAVITY * delta;
	elif body.velocity.y > 0:
		body.velocity.y = 0;
