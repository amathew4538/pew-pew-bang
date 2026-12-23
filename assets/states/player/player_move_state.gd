extends PlayerState

func _update(_delta: float) -> void:
	if (agent.velocity == Vector3.ZERO):
		print("Switching to idle state!");
		dispatch(&"idle");
		
	elif (agent.velocity == Vector3.DOWN):
		print("Switching to fall state");
		dispatch(&"fall");
		
	else:
		if (Input.is_action_pressed("crouch")):
			print("Switching to crouch state");
			dispatch(&"crouch");
			
		elif (Input.is_action_pressed("sprint")):
			print("Switching to sprint state");
			dispatch(&"sprint");
