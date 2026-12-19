extends Control

func _ready() -> void:
	pass
	#ResourceLoader.load_threaded_request("res://Scenes/game.tscn")

func _on_play_button_pressed() -> void:
	BaseScene.instance.load_game_scene()

func _on_options_button_pressed() -> void:
	pass # Replace with function body.

func _on_credits_button_pressed() -> void:
	pass # Replace with function body.

func _on_exit_button_pressed() -> void:
	pass # Replace with function body.
