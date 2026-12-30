class_name PlayerController
extends CharacterBody3D

@export_category("References")
@export var sprite: AnimatedSprite3D;
@export var stats: PlayerStats;
@export var camera: Camera3D
@export var hud: CanvasLayer
@onready var hitscanner: RayCast3D = $hitScanner
@onready var fire_timer: Timer = $fireTimer

@export_category("Movement Settings")
@export var speed: float = 5;
@export var jump_velocity: float = 4.5;
@export var sprint_mult: float = 2;
@export var crouch_mult: float = 0.5;
@export var zoom_mult: float = 0.65

@export_category("Weapon Settings") # Once a weapon system is made, these will be set by what's held/equipped.
enum weaponType {RANGED_HITSCAN, RANGED_PROJECTILE, MELEE}
@export var equipped_weapon_type: weaponType = weaponType.RANGED_HITSCAN
@export var attack_range: float = 20
@export var fire_rate: float = 3.5

func use_weapon() -> void: # TODO: Implement projectile-launch and melee case
	if hud.reload_timer.time_left > 0: return
	match equipped_weapon_type:
		weaponType.RANGED_HITSCAN:
			
			hitscanner.force_raycast_update()
			if hitscanner.is_colliding() and hitscanner.get_collider() is CharacterBody3D:
				hud.hit_marks.modulate.a = 1
				print("use_weapon(): shot " + hitscanner.get_collider().name + " from " + str(position.distance_to(hitscanner.get_collision_point())) + " meters away")
			elif hitscanner.is_colliding() and hitscanner.get_collider() is StaticBody3D:
				print("use_weapon(): shot the ground (" + hitscanner.get_collider().name + ") from " + str(position.distance_to(hitscanner.get_collision_point())) + " meters away")
			else: print("use_weapon(): nothing shot within " + str(attack_range) + " meters")
			
		weaponType.RANGED_PROJECTILE: pass
		
		weaponType.MELEE:
			
			hitscanner.force_raycast_update()
			if hitscanner.is_colliding():
				print("use_weapon(): hit " + hitscanner.get_collider().name + " from " + str(position.distance_to(hitscanner.get_collision_point())) + " meters away")
			else: print("use_weapon(): nothing hit within " + str(attack_range) + " meters")
			
	fire_timer.start(1/fire_rate)
	

func _ready() -> void:
	match equipped_weapon_type:
		weaponType.RANGED_HITSCAN: hitscanner.target_position.z = -attack_range
		weaponType.RANGED_PROJECTILE: pass
		weaponType.MELEE: pass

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
	
	hitscanner.rotation = camera.rotation
	hitscanner.global_transform = camera.global_transform
	
	if hitscanner.is_colliding() and hitscanner.get_collider() is CharacterBody3D and hud.reload_timer.is_stopped(): hud.crosshair.self_modulate = Color(1.0, 0.0, 0.0, 1.0)
	else: hud.crosshair.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	if Input.is_action_pressed("interact") and fire_timer.time_left == 0: use_weapon()
	camera.fov = move_toward(camera.fov, 45 if Input.is_action_pressed("zoom") else 75, 5)

func update_rotation(input_rotation: Vector3) -> void:
	transform.basis = Basis.from_euler(input_rotation);
