extends Node

@warning_ignore("unused_signal") signal stats_ready(player_stats: PlayerStats);

var stats: PlayerStats;

func _ready() -> void:
	print("Events loaded")
