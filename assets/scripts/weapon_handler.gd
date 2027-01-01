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
@export var base_damage: float = 25.0;
@export var pierce_count: int = 0;
@export var can_wallbang: bool = false;
@export var wallbang_damage_mult: float = 0.5;
@export var can_destroy_walls: bool = false;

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
			var results := fire_hitscan()
			var hit_any_enemy := false

			for entry in results:
				if entry["kind"] == "enemy":
					hit_any_enemy = true
					break

			if hit_any_enemy:
				hud.hit_marks.modulate.a = 1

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

func fire_hitscan() -> Array[Dictionary]:
	var hits_log: Array[Dictionary] = [];
	
	var space_state := get_world_3d().direct_space_state;
	var origin: Vector3 = camera.global_position;
	var forward: Vector3 = -camera.global_transform.basis.z.normalized();
	var end_pos: Vector3 = origin + forward * attack_range;
	
	# Make sure parent isn't affected
	var excluded: Array[RID] = [get_parent().get_rid()];
	var current_start: Vector3 = origin;
	var current_damage: float = base_damage;
	var remaining_pierces: int = pierce_count;
	var passed_through_wall: bool = false;

	while true:
		var query := PhysicsRayQueryParameters3D.create(current_start, end_pos);
		query.collision_mask = hit_scanner.collision_mask;
		query.exclude = excluded;

		var hit := space_state.intersect_ray(query);
		if hit.is_empty():
			break;

		var collider: Object = hit["collider"];
		var hit_pos: Vector3 = hit["position"];
		var hit_normal: Vector3 = hit["normal"];
		excluded.append(hit["rid"]);
		
		var collider_name: String = collider.name if collider is Node else str(collider)
		var dist := origin.distance_to(hit_pos)

		if collider is Node && collider.is_in_group("enemy"):
			var dmg := current_damage * (wallbang_damage_mult if passed_through_wall else 1.0);
			if collider.has_method("take_damage"):
				collider.take_damage(dmg);

			hits_log.append({
				"collider": collider,
				"name": collider_name,
				"kind": "enemy",
				"damage": dmg,
				"distance": dist,
				"position": hit_pos,
				"normal": hit_normal,
			})

			if remaining_pierces > 0:
				remaining_pierces -= 1;
				current_start = hit_pos + forward * 0.02;
				continue
			break

		var broke_wall: bool = false;
		if collider is Node && collider.has_method("apply_wall_hit"):
			broke_wall = collider.apply_wall_hit(current_damage, can_destroy_walls);
			if broke_wall:
				_spawn_wall_impact(hit_pos, hit_normal, true);
				
				hits_log.append({
					"collider": collider,
					"name": collider_name,
					"kind": "wall_destroyed",
					"damage": current_damage,
					"distance": dist,
					"position": hit_pos,
					"normal": hit_normal,
				});

				current_start = hit_pos + forward * 0.05;
				continue;

		_spawn_wall_impact(hit_pos, hit_normal, false);

		var can_wallbang_this_wall: bool = (
			can_wallbang &&
			collider is Node &&
			collider.is_in_group("wallbangable")
		);

		hits_log.append({
			"collider": collider,
			"name": collider_name,
			"kind": "wall_banged" if can_wallbang_this_wall else "wall_stopped",
			"damage": 0.0,
			"distance": dist,
			"position": hit_pos,
			"normal": hit_normal,
		})

		if can_wallbang_this_wall:
			passed_through_wall = true;
			current_start = hit_pos + forward * 0.05;
			continue;

		break;
		
	_print_hitscan_log(hits_log)
	return hits_log

func _print_hitscan_log(hits_log: Array[Dictionary]) -> void:
	if hits_log.is_empty():
		print("fire_hitscan(): no hits within ", attack_range, "m")
		return

	for i in range(hits_log.size()):
		var entry: Dictionary = hits_log[i]
		print(
			"  [", i + 1, "] ", entry["kind"], " -> ", entry["name"],
			" (", snapped(entry["distance"], 0.01), "m",
			", dmg=", entry["damage"], ")"
		)

func _spawn_wall_impact(pos: Vector3, normal: Vector3, destroyed: bool) -> void:
	# TODO: Hook pixel debris spawn here (particles?)
	if destroyed:
		pass
	else:
		pass
