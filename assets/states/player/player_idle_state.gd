extends PlayerState

func _update(_delta: float) -> void:
	if (agent.velocity != Vector3.ZERO):
		if (agent.velocity == Vector3.DOWN):
			print("Switching to fall state");
			dispatch(&"fall");
			
		if (Input.is_action_pressed("crouch")):
			print("Switching to crouch state");
			dispatch(&"crouch");
			
		elif (Input.is_action_pressed("sprint")):
			print("Switching to sprint state");
			dispatch(&"sprint");
			
		else:
			print("Switching to move state");
			dispatch(&"move");
