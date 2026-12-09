extends Node2D


@export var window_interval : Vector2
@export var window_spawn_origin : Vector2
var columns_and_rows : Vector2i
var windows_state : Array[bool]
var floors_state : Array[bool]
@export var weird_window_sprites : Array[Texture2D]
@export var very_weird_window_sprite : Texture2D
var window_super_pixels_per_side : Vector2i = Vector2i(31,52)
var window_min_super_pixels_to_clear : int

signal on_necessary_cleanlyness_modified(window_super_pixels_per_side)
signal on_reset_windows

func _ready() -> void:
	Stats.on_run_started.connect(recalculate_window_min_super_pixels_to_clear)
	window_interval = Stats.window_size
	window_min_super_pixels_to_clear = (window_super_pixels_per_side.x * window_super_pixels_per_side.y) * Stats.necessary_cleanlyness
	Objectives.window_height = window_interval.y
	Objectives.window_spawn_y = window_spawn_origin.y

func on_window_cleaned(window_num : int, window_pos : Vector2) -> void:
	InGameUi.clean_minimap_window(window_num)
	windows_state[window_num] = true
	Stats.add_window_cleaned(window_pos)
	var floor : int = window_num / columns_and_rows.x
	var floor_cleaned = true
	for i in range(floor * columns_and_rows.x, floor * columns_and_rows.x + columns_and_rows.x):
		if !windows_state[i]:
			floor_cleaned = false
			break
	if floor_cleaned:
		floors_state[floor] = true
		Stats.add_floor_cleaned(floor)

func reset_windows(player_inital_pos : Vector2) -> void:
	window_spawn_origin.x = Stats.get_map_h_limits().x
	columns_and_rows = Stats.get_map_windows_amount()
	InGameUi.initialize_minimap(columns_and_rows, player_inital_pos)
	on_reset_windows.emit()
	windows_state.clear()
	floors_state.clear()
	var spawned_window : Node2D
	windows_state.resize(columns_and_rows.x * columns_and_rows.y + columns_and_rows.x)
	floors_state.resize(columns_and_rows.y)
	for floor in floors_state:
		floor = false
	var weird_window_column_1 : int
	var weird_window_column_2 : int
	for rows in columns_and_rows.y:
		weird_window_column_1 = randi_range(0, 9)
		weird_window_column_2 = randi_range(0, 9)
		for columns in columns_and_rows.x:
			spawned_window = Stats.window_prefab.instantiate()
			on_reset_windows.connect(spawned_window.delete_window) 
			spawned_window.has_spot = randi() % 2
			spawned_window.global_position = window_spawn_origin + Vector2 (window_interval.x * columns + window_interval.x / 2.0, -window_interval.y * rows)
			spawned_window.stage_manager = self
			on_necessary_cleanlyness_modified.connect(spawned_window.update_min_super_pixels_to_clear)
			spawned_window.initialize(window_super_pixels_per_side, window_min_super_pixels_to_clear)
			if columns == weird_window_column_1 || columns == weird_window_column_2:
				spawned_window.change_clean_sprite(get_weird_window_sprite())
			var current_window_num = rows * columns_and_rows.x + columns
			spawned_window.window_num = current_window_num
			windows_state[current_window_num] = false
			add_child(spawned_window)

func recalculate_window_min_super_pixels_to_clear() -> void:
	var new_window_min_super_pixels_to_clear : int = (window_super_pixels_per_side.x * window_super_pixels_per_side.y) * Stats.necessary_cleanlyness
	if window_min_super_pixels_to_clear != new_window_min_super_pixels_to_clear:
		window_min_super_pixels_to_clear = new_window_min_super_pixels_to_clear
		on_necessary_cleanlyness_modified.emit(window_min_super_pixels_to_clear)

func get_weird_window_sprite() -> Texture2D:
	if randf() <= 0.01:
		return very_weird_window_sprite
	return weird_window_sprites.pick_random()
