extends LimboHSM

@export var character : CharacterBody3D;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	initialize(character)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
