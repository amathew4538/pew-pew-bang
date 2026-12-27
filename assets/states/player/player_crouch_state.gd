extends LimboState

@export var animation_name: StringName;
@export var stats: PlayerStats;

func _enter() -> void:
	agent.sprite.play(animation_name)

func _update(_delta: float) -> void:
	if (!agent.is_on_floor()):
		if (agent.velocity.y < 0.0):
			print("Switching to fall state");
			dispatch(&"fall");
			return;
		else:
			print("Switching to jump state");
			dispatch(&"jump");
			return;

	if (!Input.is_action_pressed("crouch")):
		if (agent.velocity != Vector3.ZERO):
			if (Input.is_action_pressed("sprint") && stats.current_stamina > 0):
				print("Switching to sprint state");
				dispatch(&"sprint");
				return;

			else:
				print("Switching to move state");
				dispatch(&"move");
				return;

		else:
			print("Switching to idle state");
			dispatch(&"idle");
			return;
