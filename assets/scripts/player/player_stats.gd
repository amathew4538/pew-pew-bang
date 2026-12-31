class_name PlayerStats
extends Node

signal health_changed(current_health: int, max_health: int);
signal stamina_changed(current_stamina: int, max_stamina: int);
signal ammo_changed(current_ammo: int, max_ammo: int);
signal died;
@warning_ignore("unused_signal") signal reloading;
signal reload_reminder;
signal empty_ammo;
signal reloaded;

@export_category("Health")
@export var max_health: int = 100;
@export var current_health: int = 100:
	set(value):
		current_health = clampi(value, 0, max_health);
		health_changed.emit(current_health, max_health);
		if current_health == 0:
			died.emit();

@export_category("Stamina")
@export var max_stamina: int = 100;
@export var stamina_decay: int = 250;
@export var current_stamina: int = 100:
	set(value):
		current_stamina = clampi(value, 0, max_stamina);
		stamina_changed.emit(current_stamina, max_stamina);

@export_category("Ammo")
@export var max_ammo: int = 10;
@export var reload_reminder_percent: float = 0.2;
@export var current_ammo: int = 10:
	set(value):
		current_ammo = clampi(value, 0, max_ammo);
		ammo_changed.emit(current_ammo, max_ammo);
		if current_ammo <= floori(max_ammo * reload_reminder_percent):
			reload_reminder.emit();
		if current_ammo == 0:
			empty_ammo.emit();

func _ready() -> void:
	Events.stats = self;
	Events.stats_ready.emit(self);

func _process(_delta: float) -> void:
	if (Input.is_action_pressed("sprint")):
		current_stamina -= 1;
		
func shoot():
	current_ammo -= 1;
	
func reload():
	current_ammo = max_ammo;
	reloaded.emit();
