class_name CameraController
extends Node3D

@export var debug: bool = false;

@export_category("References")
@export var player_controller: PlayerController;
@export var mouse_capture: MouseCapture;

@export_category("Camera Settings")
@export_group("Camera Tilt")
@export_range(-90, -60) var tilt_lower_limit: float = -90;
@export_range(60, 90) var tilt_upper_limit: float = 90;

var input_rotation: Vector3;

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	update_camera_rotation(
		mouse_capture.get_mouse_input() * 
		(0.65 if Input.is_action_pressed("zoom") else 1.0)
	);
	
func update_camera_rotation(input: Vector2) -> void:
	input_rotation.x += input.y;
	input_rotation.y += input.x;
	
	input_rotation.x = clampf(
		input_rotation.x,
		deg_to_rad(tilt_lower_limit), 
		deg_to_rad(tilt_upper_limit)
	);
	
	var player_rotation: Vector3 = Vector3(0, input_rotation.y, 0);
	var camera_rotation: Vector3 = Vector3(input_rotation.x, 0, 0);
	
	transform.basis = Basis.from_euler(camera_rotation);
	player_controller.update_rotation(player_rotation);
	
	input_rotation.z = 0;
	
