class_name Stage_spawner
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
@export var maps : Array[Node2D]
var map_loading_thread : Thread

signal on_necessary_cleanlyness_modified(window_super_pixels_per_side)
signal on_reset_windows

func _ready() -> void:
	map_loading_thread = Thread.new()
	Stats.on_run_started.connect(recalculate_window_min_super_pixels_to_clear)
	window_interval = Stats.window_size
	window_min_super_pixels_to_clear = int((window_super_pixels_per_side.x * window_super_pixels_per_side.y) * Stats.necessary_cleanlyness)
	Objectives.window_height = window_interval.y
	Objectives.window_spawn_y = window_spawn_origin.y
	Stats.on_floors_state_required.connect(provide_floors_stats)

func on_window_cleaned(window_num : int, window_pos : Vector2) -> void:
	InGameUi.clean_minimap_window(window_num)
	windows_state[window_num] = true
	Stats.add_window_cleaned(window_pos)
	@warning_ignore("integer_division")
	var window_floor : int = window_num / columns_and_rows.x
	var floor_cleaned = true
	for i in range(window_floor * columns_and_rows.x, window_floor * columns_and_rows.x + columns_and_rows.x):
		if !windows_state[i]:
			floor_cleaned = false
			break
	if floor_cleaned:
		floors_state[window_floor] = true
		Stats.add_floor_cleaned(floors_state)

func reset_windows(player_inital_pos : Vector2) -> void:
	#window_spawn_origin.x = Stats.get_map_h_limits().x
	columns_and_rows = Stats.get_map_windows_amount()
	InGameUi.initialize_minimap(columns_and_rows, player_inital_pos)
	on_reset_windows.emit()
	windows_state.clear()
	windows_state.resize(columns_and_rows.x * columns_and_rows.y + columns_and_rows.x)
	floors_state.clear()
	floors_state.resize(columns_and_rows.y)
	for floor_state in floors_state:
		floor_state = false
	if Stats.current_map - 1 >= 0:
		maps[Stats.current_map - 1].process_mode = Node.PROCESS_MODE_DISABLED
		maps[Stats.current_map - 1].visible = false
	map_loading_thread.start(thread_test.bind())
	#generate_windows()
	print("se calleo deferred")

func thread_test() -> void:
	Thread.set_thread_safety_checks_enabled(false)
	print("SOY UN THREAD!!!")
	generate_windows()
	thread_stop.call_deferred()

func thread_stop() -> void:
	map_loading_thread.wait_to_finish()
	print("YA NO SOY UN THREAD!!!")
	maps[Stats.current_map].process_mode = Node.PROCESS_MODE_INHERIT
	maps[Stats.current_map].visible = true
	Stats.gameplay_controller.set_building_limits()

func generate_windows() -> void:
	var spawned_window : Node2D
	var weird_window_column_1 : int
	var weird_window_column_2 : int
	var spot_amount : int = 0
	
	var min_spots_required : int = int((columns_and_rows.x * columns_and_rows.y) * 0.4)
	var windows_spawned_temp : Array[Node]
	var new_map : Node2D = maps[Stats.current_map]
	var windows : Array[Node] = new_map.get_children()
	print("STARTED LOADING ", columns_and_rows.x * columns_and_rows.y, " WINDOWS")
	
	var super_pixels_in_window : int = window_super_pixels_per_side.x * window_super_pixels_per_side.y
	@warning_ignore("integer_division")
	var super_pixels_interval : Vector2i = Stats.window_size / window_super_pixels_per_side
	
	for rows in columns_and_rows.y:
		weird_window_column_1 = randi_range(0, 9) # ADAPTAR ESTO A DIFERENTES ANCHOS DE EDIFICIOS
		weird_window_column_2 = randi_range(0, 9)
		for columns in columns_and_rows.x:
			var current_window_num = rows * columns_and_rows.x + columns
			spawned_window = windows[current_window_num]
			spawned_window.window_num = current_window_num
			windows_state[current_window_num] = false
			windows_spawned_temp.append(spawned_window)
			spawned_window.has_spot = true if (randi_range(0,columns_and_rows.y) < rows) else false
			if spawned_window.has_spot:
				spot_amount += 1
			spawned_window.stage_manager = self
			on_necessary_cleanlyness_modified.connect(spawned_window.update_min_super_pixels_to_clear)
			#the ugly price of optimization
			spawned_window.drawing_ref.super_pixels_per_side = window_super_pixels_per_side
			spawned_window.drawing_ref.set_min_super_pixels_to_clear(window_min_super_pixels_to_clear)
			spawned_window.drawing_ref.image_size = Stats.window_size
			spawned_window.drawing_ref.aux_limits.resize(4)
			for aux_limit in spawned_window.drawing_ref.aux_limits:
				aux_limit = spawned_window.drawing_ref.limit.new()
			spawned_window.drawing_ref.super_pixels_state.resize(super_pixels_in_window)
			spawned_window.drawing_ref.super_pixels_interval = super_pixels_interval
			spawned_window.drawing_ref.collision.shape.size = Stats.window_size
			spawned_window.drawing_ref.false_ready()
			if columns == weird_window_column_1 || columns == weird_window_column_2:
				spawned_window.change_clean_sprite(get_weird_window_sprite())
	if spot_amount <  min_spots_required:
		for window in windows_spawned_temp:
			pass
			print("tus pecados llegaron a buscarte hijo de puta")
			#ACA HACER QUE BORRE LAS MANCHAS Y RESETEE BARIABLES
		generate_windows()
	print("DONE WITH ALL ", columns_and_rows.x * columns_and_rows.y, " WINDOWS")

func recalculate_window_min_super_pixels_to_clear() -> void:
	var new_window_min_super_pixels_to_clear : int = int((window_super_pixels_per_side.x * window_super_pixels_per_side.y) * Stats.necessary_cleanlyness)
	if window_min_super_pixels_to_clear != new_window_min_super_pixels_to_clear:
		window_min_super_pixels_to_clear = new_window_min_super_pixels_to_clear
		on_necessary_cleanlyness_modified.emit(window_min_super_pixels_to_clear)

func get_weird_window_sprite() -> Texture2D:
	if randf() <= 0.01:
		return very_weird_window_sprite
	return weird_window_sprites.pick_random()

func _exit_tree() -> void:
	if map_loading_thread.is_alive():
		map_loading_thread.wait_to_finish()

func provide_floors_stats() -> void:
	Stats.check_floors_state_for_objectives(floors_state)
