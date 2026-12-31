class_name PlayerHUD
extends CanvasLayer

signal set_crosshair_enemy_state(sees_enemy: bool);

@export_category("References")
@export var health_bar: ProgressBar;
@export var stamina_bar: ProgressBar;
@export var ammo_label: Label;
@export var reload_label: Label;
@export var crosshair: TextureRect;
@export var hit_marks: Node2D;

func _ready() -> void:
	set_crosshair_enemy_state.connect(_set_crosshair_color)
	
	if Events.stats:
		_on_stats_ready(Events.stats);
	else:
		Events.stats_ready.connect(_on_stats_ready);

func _physics_process(delta: float) -> void:
	if hit_marks.modulate.a > 0: 
		hit_marks.modulate.a = lerp(hit_marks.modulate.a, 0.0, delta*4);

func _on_stats_ready(stats: PlayerStats) -> void:
	stats.health_changed.connect(_on_health_changed);
	stats.stamina_changed.connect(_on_stamina_changed);
	stats.ammo_changed.connect(_on_ammo_changed);
	stats.reloading.connect(_on_reloading);
	stats.reload_reminder.connect(_on_reload_reminder);
	stats.empty_ammo.connect(_on_empty_ammo);
	stats.reloaded.connect(_on_reloaded);
	
	_on_health_changed(stats.current_health, stats.max_health);
	_on_stamina_changed(stats.current_stamina, stats.max_stamina);
	_on_ammo_changed(stats.current_ammo, stats.max_ammo);
	
	
func _set_crosshair_color(sees_enemy: bool):
	if sees_enemy:
		crosshair.self_modulate = Color.RED;
	else:
		crosshair.self_modulate = Color.WHITE;

func _on_health_changed(current_health: int, max_health: int) -> void:
	health_bar.value = current_health;
	health_bar.max_value = max_health;

func _on_stamina_changed(current_stamina: int, max_stamina: int) -> void:
	stamina_bar.value = current_stamina;
	stamina_bar.max_value = max_stamina;
	
func _on_ammo_changed(current_ammo: int, max_ammo: int):
	ammo_label.text = "%d / %d" % [current_ammo, max_ammo];
	
func _on_reloading():
	reload_label.visible = true;
	reload_label.text = "Reloading...";
	reload_label.add_theme_color_override(
		"font_color", Color(1.0, 1.0, 1.0, 1.0)
	);

func _on_reload_reminder():
	reload_label.visible = true;
	reload_label.text = "Press \"R\" to Reload!";
	reload_label.add_theme_color_override(
		"font_color", Color(1.0, 1.0, 1.0, 1.0)
	);
	
func _on_empty_ammo():
	reload_label.visible = true;
	reload_label.text = "Press \"R\" to Reload!";
	reload_label.add_theme_color_override(
		"font_color", Color(1.0, 0.0, 0.0, 1.0)
	);

func _on_reloaded():
	reload_label.visible = false;
