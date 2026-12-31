class_name PlayerController
extends CharacterBody3D

@export_category("References")
@export var sprite: AnimatedSprite3D;
@export var stats: PlayerStats;
@export var camera: Camera3D;
@export var hud: PlayerHUD;

@export_category("Movement Settings")
@export var speed: float = 5;
@export var jump_velocity: float = 4.5;
@export var sprint_mult: float = 2;
@export var crouch_mult: float = 0.5;
@export var zoom_mult: float = 0.65;

func _physics_process(delta: float) -> void:
	var input_velocity: Vector3 = velocity;
	
	if (!is_on_floor()):
		input_velocity += get_gravity() * delta;
		
	if (Input.is_action_just_pressed("jump") && is_on_floor()):
		input_velocity.y = jump_velocity;
		
	var input_direction: Vector2 = Input.get_vector(
		"left",
		"right",
		"forward",
		"backward"
	);

	var direction: Vector3 = (
		transform.basis *
		Vector3(input_direction.x, 0, input_direction.y)
	).normalized();

	if (direction != Vector3.ZERO):
		if (Input.is_action_pressed("crouch")):
			input_velocity.x = direction.x * speed * crouch_mult;
			input_velocity.z = direction.z * speed * crouch_mult;
		
		elif Input.is_action_pressed("zoom"):
			input_velocity.x = direction.x * speed * zoom_mult;
			input_velocity.z = direction.z * speed * zoom_mult;
			
		elif (Input.is_action_pressed("sprint") && stats.current_stamina > 0):
			input_velocity.x = direction.x * speed * sprint_mult;
			input_velocity.z = direction.z * speed * sprint_mult;
			
		else:
			input_velocity.x = direction.x * speed;
			input_velocity.z = direction.z * speed;
	else:
		input_velocity.x = move_toward(input_velocity.x, 0, speed);
		input_velocity.z = move_toward(input_velocity.z, 0, speed);
		
	velocity = input_velocity;
	move_and_slide();

func update_rotation(input_rotation: Vector3) -> void:
	transform.basis = Basis.from_euler(input_rotation);
