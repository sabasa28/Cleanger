extends Node

@export var elon_musk : bool

func _ready() -> void:
	if elon_musk:
		Stats.total_coins = 1000000000000000
