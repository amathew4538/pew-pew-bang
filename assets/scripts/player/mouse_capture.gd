class_name MouseCapture
extends Node

@export var debug: bool = false;

@export_category("Mouse Settings")
@export var current_mouse_mode: Input.MouseMode = Input.MouseMode.MOUSE_MODE_CAPTURED;
@export var mouse_sensitivity: float = 0.005;
var zoom_sensitivity := mouse_sensitivity*0.65

var mouse_input: Vector2;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = current_mouse_mode;


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	mouse_input = Vector2.ZERO;
	
	if (Input.is_action_just_pressed("exit") && Input.mouse_mode == Input.MouseMode.MOUSE_MODE_CAPTURED):
		Input.mouse_mode = Input.MouseMode.MOUSE_MODE_VISIBLE;
		current_mouse_mode = Input.MouseMode.MOUSE_MODE_VISIBLE;

	if (Input.is_action_just_pressed("interact") && Input.mouse_mode == Input.MouseMode.MOUSE_MODE_VISIBLE):
		Input.mouse_mode = Input.MouseMode.MOUSE_MODE_CAPTURED;
		current_mouse_mode = Input.MouseMode.MOUSE_MODE_CAPTURED;

func _unhandled_input(event: InputEvent) -> void:
	var mouse_motion := event as InputEventMouseMotion
	if (mouse_motion && (Input.mouse_mode == Input.MouseMode.MOUSE_MODE_CAPTURED)):
		if Input.is_action_pressed("zoom"):
			mouse_input.x += -mouse_motion.screen_relative.x * zoom_sensitivity;
			mouse_input.y += -mouse_motion.screen_relative.y * zoom_sensitivity;
		else:
			mouse_input.x += -mouse_motion.screen_relative.x * mouse_sensitivity;
			mouse_input.y += -mouse_motion.screen_relative.y * mouse_sensitivity;

	if (debug):
		print(mouse_input);

func get_mouse_input() -> Vector2:
	return mouse_input;
