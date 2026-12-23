extends CanvasLayer

@export var timer_label : RichTextLabel
@export var combo_amount_label : Label
@export var combo_circular_timer : TextureProgressBar
@export var combo_timer_base_color : Color
@export var combo_timer_half_color : Color
@export var combo_timer_low_color : Color
@export var combo_timer_stoped_color : Color
@export var objective_label1 : RichTextLabel
@export var objective_label2 : RichTextLabel
var objective_1_crossed_out : bool = false
var objective_2_crossed_out : bool = false
@export var windows_label : RichTextLabel
@export var floors_label : RichTextLabel
@export var final_windows_label : Label
@export var final_spots_label : Label
@export var final_coins_label : Label
@export var objectives_results_panel : Control
@export var objective_coins_label : Label
@export var upgrades_unlocked_label : Label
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
	visible = false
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
	@warning_ignore("integer_division")
	var mins = time_left_num / 60
	var secs = time_left_num % 60
	if secs < 10:
		secs = "0" + str(secs)
	return str(mins, ":", secs)

func update_objectives_text(minor_objective_text : String, mayor_objective_text : String) -> void:
	objective_1_crossed_out = false
	objective_2_crossed_out = false
	fade_out_text_change_obj_fade_in(minor_objective_text, mayor_objective_text)

func fade_out_text_change_obj_fade_in(minor_objective_text : String, mayor_objective_text : String) -> void:
	var initial_color_1 : Color = objective_label1.get("theme_override_colors/default_color")
	var initial_color_2 : Color = objective_label2.get("theme_override_colors/default_color")
	var fade_time : float = 1.0 #total time is this doubled because of fade in and out
	var timer : float = 0.0
	
	while timer < fade_time:
		timer += get_process_delta_time()
		objective_label1.set("theme_override_colors/default_color", lerp(initial_color_1,Color.TRANSPARENT, timer / fade_time))
		objective_label2.set("theme_override_colors/default_color", lerp(initial_color_2,Color.TRANSPARENT, timer / fade_time))
		await get_tree().process_frame
	
	objective_label1.set("theme_override_colors/default_color", Color.TRANSPARENT)
	objective_label2.set("theme_override_colors/default_color", Color.TRANSPARENT)
	if objective_1_crossed_out:
		objective_label1.text = "[i]" + minor_objective_text + "[/i]"
	else:
		objective_label1.text = minor_objective_text
	
	if objective_2_crossed_out:
		objective_label2.text = "[i]" + mayor_objective_text + "[/i]"
	else:
		objective_label2.text = mayor_objective_text
	
	timer = 0.0
	
	while timer < fade_time:
		timer += get_process_delta_time()
		objective_label1.set("theme_override_colors/default_color", lerp(Color.TRANSPARENT, initial_color_1, timer / fade_time))
		objective_label2.set("theme_override_colors/default_color", lerp(Color.TRANSPARENT, initial_color_2, timer / fade_time))
		await get_tree().process_frame
	
	objective_label1.set("theme_override_colors/default_color", initial_color_1)
	objective_label2.set("theme_override_colors/default_color", initial_color_2)

func cross_out_minor_objective() -> void:
	objective_1_crossed_out = true
	cross_out_objective(0)

func cross_out_mayor_objective() -> void:
	objective_2_crossed_out = true
	cross_out_objective(1)

func cross_out_objective(obj_num : int) -> void:
	match obj_num:
		0:
			objective_label1.text = "[i]" + objective_label1.text + "[/i]"#o se puede usar [s][/s]
		1:
			objective_label2.text = "[i]" + objective_label2.text + "[/i]"

func update_windows_label(new_windows_amount : int) -> void:
	windows_label.text = str(new_windows_amount)

func update_run_coins_label(run_coins : int) -> void:
	final_coins_label.text = str(run_coins, " argentinian pesos!")

func update_objective_run_coins_label(run_objective_coins : int) -> void:
	if run_objective_coins > 0:
		objective_coins_label.text = str("- ", run_objective_coins ," pesos")
		objective_coins_label.visible = true
	else:
		objective_coins_label.visible = false

func update_upgrades_unlocked_label(run_upgrades_unlocked : String) -> void:
	if run_upgrades_unlocked != "":
		upgrades_unlocked_label.text = str("- Upgrades unlocked: ", run_upgrades_unlocked)
		upgrades_unlocked_label.visible = true
	else:
		upgrades_unlocked_label.visible = false

func update_objective_results_visibility() -> void:
	objectives_results_panel.visible = objective_coins_label.visible || upgrades_unlocked_label.visible

func update_run_windows_floors_and_combo(windows : int, spots : int) -> void:
	final_windows_label.text = str("- ", windows, " windows cleaned.")
	final_spots_label.text = str("- ", spots, " spots cleaned.")

func reset_ui() -> void:
	windows_label.text = str(0)
	return
	floors_label.text = str(1.0, "x")

func show_run_stats() -> void:
	end_day_button.disabled = true
	update_objective_results_visibility()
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
