extends CanvasLayer

@onready var health_bar: ProgressBar = $HUDRoot/HealthBar;
@onready var stamina_bar: ProgressBar = $HUDRoot/StaminaBar;
@onready var crosshair: TextureRect = $HUDRoot/Crosshair/CrosshairTexture
@onready var hit_marks: Node2D = $HUDRoot/Crosshair/hitMarks

func _ready() -> void:
	if Events.stats:
		_on_stats_ready(Events.stats);
	else:
		Events.stats_ready.connect(_on_stats_ready);

func _on_stats_ready(stats: PlayerStats) -> void:
	stats.health_changed.connect(_on_health_changed);
	stats.stamina_changed.connect(_on_stamina_changed);
	
	_on_health_changed(stats.current_health, stats.max_health);
	_on_stamina_changed(stats.current_stamina, stats.max_stamina);

func _on_health_changed(current_health: int, max_health: int) -> void:
	health_bar.value = current_health;
	health_bar.max_value = max_health;

func _on_stamina_changed(current_stamina: int, max_stamina: int) -> void:
	stamina_bar.value = current_stamina;
	stamina_bar.max_value = max_stamina;

func _physics_process(delta: float) -> void:
	if hit_marks.modulate.a > 0: hit_marks.modulate.a = lerp(hit_marks.modulate.a, 0.0, delta*4)
