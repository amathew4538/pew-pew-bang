extends LimboHSM

@export var player: CharacterBody3D;

@onready var idle_state: LimboState = $IdleState;
@onready var move_state: LimboState = $MoveState;
@onready var sprint_state: LimboState = $SprintState;
@onready var crouch_state: LimboState = $CrouchState;
@onready var fall_state: LimboState = $FallState;
@onready var jump_state: LimboState = $JumpState;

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
	add_transition(ANYSTATE, fall_state, &"fall");
	add_transition(ANYSTATE, jump_state, &"jump")
