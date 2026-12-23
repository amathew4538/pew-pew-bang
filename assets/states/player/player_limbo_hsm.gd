extends LimboHSM

@export var player: CharacterBody3D;

@onready var idle_state: LimboState = $IdleState;
@onready var move_state: LimboState = $MoveState;
@onready var sprint_state: LimboState = $SprintState;
@onready var crouch_state: LimboState = $CrouchState;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	init_state_machine();
	initialize(player);
	set_active(true);

func init_state_machine() -> void:
	add_transition(ANYSTATE, idle_state, &"idle");
	add_transition(ANYSTATE, move_state, &"move");
	add_transition(ANYSTATE, sprint_state, &"sprint");
	add_transition(ANYSTATE, crouch_state, &"crouch");
