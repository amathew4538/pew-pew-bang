extends Node3D

@export_category("References")
@export var stats: PlayerStats;
@export var hit_scanner: RayCast3D;
@export var fire_timer: Timer;
@export var reload_timer: Timer;

# Once a weapon system is made, these will be set by what's held/equipped.
# Weapon timer should not be too long, more like 0.1 seconds.
@export_category("Weapon Settings")
enum weaponType {RANGED_HITSCAN, RANGED_PROJECTILE, MELEE}
@export var equipped_weapon_type: weaponType = weaponType.RANGED_HITSCAN
@export_flags_3d_physics var hitscan_mask: int = 1 | 4 | 8
@export var attack_range: float = 20
@export var fire_rate: float = 3.5
@export var zoom_factor: float = 2;
@export var reload_time: float = 1;

@export_category("Destruction")
@export var base_damage: float = 25.0
@export var pierce_count: int = 0
@export var can_wallbang: bool = false
@export var wallbang_damage_mult: float = 0.5
@export var can_destroy_walls: bool = false

var camera: Camera3D;
var hud: PlayerHUD;

var reloading: bool = false;
var sees_enemy: bool = false;
var _last_sees_enemy: bool = false;

func _ready() -> void:
	_last_sees_enemy = !sees_enemy
	
	if camera == null:
		camera = get_parent().camera;
	
	if hud == null:
		hud = get_parent().hud;

	hit_scanner.collision_mask = hitscan_mask

	match equipped_weapon_type:
		weaponType.RANGED_HITSCAN: hit_scanner.target_position.z = -attack_range
		weaponType.RANGED_PROJECTILE: pass
		weaponType.MELEE: pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	hit_scanner.rotation = camera.rotation
	hit_scanner.global_transform = camera.global_transform
	
	if hit_scanner.is_colliding():
		var target: Object = hit_scanner.get_collider();
		sees_enemy = target != null && target.is_in_group("enemy");
	else:
		sees_enemy = false;

	if sees_enemy != _last_sees_enemy:
		_last_sees_enemy = sees_enemy;
		hud.set_crosshair_enemy_state.emit(sees_enemy);

	camera.fov = move_toward(
		camera.fov, 
		(75.0 / zoom_factor) if Input.is_action_pressed("zoom") else 75.0, 
		5
	);
	
	if (!reloading):
		if (Input.is_action_just_pressed("reload")):
			reload_timer.start(reload_time);
			reloading = true;
			stats.reloading.emit();
			return;
	else:
		if (reload_timer.is_stopped()):
			reloading = false;
			stats.reload();
		else:
			return;
	
	if (Input.is_action_pressed("interact") && 
		fire_timer.is_stopped() && 
		stats.current_ammo > 0
	):
		stats.shoot();
		use_weapon();
	
# TODO: Implement projectile-launch
func use_weapon() -> void:
	hit_scanner.force_raycast_update();

	match equipped_weapon_type:
		weaponType.RANGED_HITSCAN:
			if hit_scanner.is_colliding() && sees_enemy:
				hud.hit_marks.modulate.a = 1;
				print(
					"use_weapon(): shot " + 
					hit_scanner.get_collider().name + 
					" from " + 
					str(
						get_parent().position.distance_to(
							hit_scanner.get_collision_point()
						)
					) + 
					" meters away"
				);
				
			else: 
				print(
					"use_weapon(): nothing shot within " + 
					str(attack_range) + 
					" meters"
				);
			
		weaponType.RANGED_PROJECTILE: pass

		weaponType.MELEE:
			hit_scanner.force_raycast_update();
			if hit_scanner.is_colliding():
				print(
					"use_weapon(): hit " +
					hit_scanner.get_collider().name +
					" from " +
					str(position.distance_to(hit_scanner.get_collision_point())) +
					" meters away"
				);
			else:
				print(
					"use_weapon(): nothing hit within " + 
					str(attack_range) + 
					" meters"
				);
		
	fire_timer.start(1/fire_rate);
