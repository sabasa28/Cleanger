extends Node

@export var timer_label : RichTextLabel
@export var combo_amount_label : Label
@export var combo_circular_timer : TextureProgressBar
@export var combo_timer_base_color : Color
@export var combo_timer_half_color : Color
@export var combo_timer_low_color : Color
@export var combo_timer_stoped_color : Color
@export var objective_label1 : RichTextLabel
@export var objective_label2 : RichTextLabel
@export var objective_label3 : RichTextLabel
@export var windows_label : RichTextLabel
@export var floors_label : RichTextLabel
@export var final_windows_label : Label
@export var final_spots_label : Label
@export var final_floor_label : Label
@export var final_combo_label : Label
@export var final_coins_label : Label
@export var windows_rising_text_pool : RisingTextPool
@export var floors_rising_text_pool : RisingTextPool
@export var end_stats_panel : Control
@export var end_day_button : Button
@export var end_day_button_grace_period : float
var end_day_button_timer : float = 0.0
signal on_day_end
@export var combo_ui : Control
@export var floors_ui : Control
var minimap_window_prefab = preload("res://Scenes/minimap_window.tscn")
@export var minimap_panel : Control
@export var minimap_holder : Control
var minimap_enabled : bool = false
@export var minimap_text_panel : Control
@export var minimap_windows_text : RichTextLabel
@export var minimap_altitude_text : RichTextLabel
var minimap_text_enabled : bool = false
@export var minimap_arrows : Control
var minimap_arrow_enabled : bool = false
var minimap_window_size : Vector2 = Vector2(50.0,75.0)
var minimap_window_offset : float = 2.0
var minimap_dist_between_windows : Vector2
var minimap_windows : Array[TextureRect]
var minimap_origin : Vector2
var minimap_proportion_to_real_map : Vector2
var minimap_total_windows : int
@export var minimap_scale : float

func _ready() -> void:
	#final_floor_label.text = ""
	#final_combo_label.text = ""
	minimap_dist_between_windows = minimap_window_size + Vector2.ONE * minimap_window_offset
	minimap_origin = minimap_panel.position
	end_stats_panel.visible = false
	display_combo(false)
	display_floors(false)

func _process(delta: float) -> void:
	if end_day_button.disabled:
		end_day_button_timer += delta
		if end_day_button_timer >= end_day_button_grace_period:
			end_day_button.disabled = false
			end_day_button_timer = 0.0

func set_timer_text(time_left_num : int) -> void:
	timer_label.text = format_time(time_left_num)

func set_combo_timer_text(time_left_num : int, time_left_ooo : float) -> void: #ooo = out of one
	return
	if time_left_ooo == 0.0:
		combo_circular_timer.value = 1.0
		combo_circular_timer.tint_progress = combo_timer_stoped_color
		return
	
	combo_circular_timer.value = time_left_ooo
	if time_left_ooo < 0.66:
		if time_left_ooo < 0.33:
			combo_circular_timer.tint_progress = combo_timer_low_color
		else:
			combo_circular_timer.tint_progress = combo_timer_half_color
	else:
		combo_circular_timer.tint_progress = combo_timer_base_color

func set_combo_amount_text(new_combo_amount : int) -> void:
	return
	new_combo_amount+=1
	combo_amount_label.text = str(new_combo_amount)

func reset_combo_amount_text() -> void:
	return
	combo_amount_label.text = str(0)

func format_time(time_left_num : int) -> String:
	var mins = time_left_num / 60
	var secs = time_left_num % 60
	if secs < 10:
		secs = "0" + str(secs)
	return str(mins, ":", secs)

func update_minor_objective_text(objective_text1 : String, objective_text2 : String, objective_text3 : String) -> void:
	objective_label1.text = objective_text1
	objective_label2.text = objective_text2
	objective_label3.text = objective_text3

func update_mayor_objective_text(objective_text : String) -> void:
	objective_label1.text = ""
	objective_label2.text = objective_text
	objective_label3.text = ""

func cross_out_minor_objective(obj_num : int) -> void:
	match obj_num:
		0:
			objective_label1.text = "[i]" + objective_label1.text + "[/i]"#o se puede usar [s][/s]
		1:
			objective_label2.text = "[i]" + objective_label2.text + "[/i]"
		_:
			objective_label3.text = "[i]" + objective_label3.text + "[/i]"

func update_windows_label(new_windows_amount : int, windows_added : int, pos_for_rising_text : Vector2) -> void:
	windows_label.text = str(new_windows_amount)
	#windows_rising_text_pool.release_array_element(str(windows_added), pos_for_rising_text)

func update_floor_multiplier_label(new_floor_multiplier : float, multiplier_added : float) -> void:
	return
	#floors_label.text = str(new_floor_multiplier, "x")
	#floors_rising_text_pool.release_array_element(str(multiplier_added, "x"))

func update_run_coins_label(run_coins : int) -> void:
	final_coins_label.text = str(run_coins, " argentinian pesos!")

func update_run_windows_floors_and_combo(windows : int, spots : int, floors : int, combo : int) -> void:
	return
	final_windows_label.text = str("- ", windows, " windows cleaned.")
	final_spots_label.text = str("- ", spots, " spots cleaned.")
	if floors != -1:
		final_floor_label.text = str("- ", floors, " floors cleaned.")
	if combo != -1:
		final_combo_label.text = str("- ", combo + 1, " max combo achieved.")

func reset_ui() -> void:
	windows_label.text = str(0)
	return
	floors_label.text = str(1.0, "x")

func show_run_stats() -> void:
	end_day_button.disabled = true
	end_stats_panel.visible = true

func _on_end_day_button_pressed() -> void:
	end_stats_panel.visible = false
	on_day_end.emit()

func display_combo(display : bool) -> void:
	return
	combo_ui.visible = display

func display_floors(display : bool) -> void:
	return
	floors_ui.visible = display

func initialize_minimap(windows : Vector2i, player_inital_pos : Vector2) -> void:
	minimap_panel.size = minimap_dist_between_windows * Vector2(windows)
	minimap_total_windows = windows.x * windows.y
	var window_spawn_origin = Vector2 (0.0, minimap_panel.size.y - minimap_dist_between_windows.y)
	for rows in windows.y:
		for columns in windows.x:
			var spawned_window : TextureRect = minimap_window_prefab.instantiate()
			minimap_panel.add_child(spawned_window)
			minimap_windows.append(spawned_window)
			spawned_window.size = minimap_window_size
			spawned_window.position = window_spawn_origin + Vector2 (minimap_dist_between_windows.x * columns, -minimap_dist_between_windows.y * rows)
	minimap_panel.scale = Vector2.ONE * minimap_scale
	minimap_panel.position = minimap_origin - Vector2(minimap_panel.size.x / 2.0, minimap_panel.size.y / 2.0)
	minimap_panel.position.y -= minimap_panel.size.y / 2.0 * minimap_panel.scale.y
	minimap_proportion_to_real_map = (Vector2(windows) * minimap_dist_between_windows) / Vector2(windows * Stats.window_size) * minimap_panel.scale
	update_minimap_pos(player_inital_pos, player_inital_pos.y)

func clean_minimap_window(window_num : int) -> void:
	minimap_windows[window_num].self_modulate = Color.GREEN

func update_minimap_pos(real_world_delta : Vector2, real_world_altitude : float) -> void:
	minimap_panel.position -= real_world_delta * minimap_proportion_to_real_map
	minimap_altitude_text.text = str("Altitude:\n", int(round(-real_world_altitude / Stats.pixels_in_a_meter)),"mts")

func reset_minimap_pos(player_initial_pos) -> void:
	minimap_panel.position = minimap_origin - Vector2(minimap_panel.size.x / 2.0, minimap_panel.size.y / 2.0)
	minimap_panel.position.y -= minimap_panel.size.y / 2.0 * minimap_panel.scale.y
	update_minimap_pos(player_initial_pos, player_initial_pos.y)

func enable_minimap() -> void:
	minimap_holder.visible = true

func enable_minimap_text() -> void:
	minimap_text_panel.visible = true
	minimap_windows_text.text = str("Windows:\n", "0/", minimap_total_windows)
	Stats.on_total_windows_updated.connect(update_minimap_windows_text)

func update_minimap_windows_text(run_windows_cleaned : int) -> void:
	minimap_windows_text.text = str("Windows:\n", run_windows_cleaned, "/", minimap_total_windows)

func enable_minimap_arrows() -> void:
	pass
	#minimap_arrows.visible = true

#append n
#
#for x = 1 ; x < cantidad que checkear inicialmente; x ++
#{
#l = x //esto no es nada, es para no perderme
#f = x
#
#fvpp = x*vpp
#
#append n + x, n - x, n + fvpp, n - fvpp
#
#for i = 1 ; i < x ; i++
#{
		 #append n + fvpp + i,  n + fvpp - i, n - fvpp + i,  n - fvpp - i
		 #ivpp = i*vpp
		#append n + x + ivpp, n + x - ivpp, n - x + ivpp , n - x -  ivpp
#}
#
#append n - x + fvpp, n - x - fvpp, n + x + fvpp, n + x - fvpp
#}
