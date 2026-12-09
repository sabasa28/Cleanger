class_name RisingTextPool
extends Control

var text_pool : Array[Node]
var next_index_to_release : int = 0

func _ready() -> void:
	text_pool.append_array(get_children())

func release_array_element(text_to_show : String, pos_for_rising_text : Vector2) -> void:
	if next_index_to_release >= text_pool.size():
		next_index_to_release = 0
	get_tree().current_scene.add_child(text_pool[next_index_to_release])
	text_pool[next_index_to_release].global_position = pos_for_rising_text
	text_pool[next_index_to_release].initialize(text_to_show)
	next_index_to_release += 1
