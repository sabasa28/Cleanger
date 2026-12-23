extends Node

signal on_coins_changed(coins_total, coins_this_run, coins_just_earned)
signal on_height_changed(current_height, last_height, map)
signal on_floor_cleaned(total_floors_cleaned, floors_state)
signal on_window_cleaned(current_run_windows_cleaned, windows_just_cleaned)
signal on_total_windows_updated(current_total_windows_cleaned)
signal on_spot_cleaned(spots_cleaned_run, spots_just_cleaned)
signal on_run_started
signal on_run_ended
signal on_rotation_speed_changed(current_rot_speed)
signal on_speed_modified(new_speed_modifier : float, new_speed_level : int)
signal on_width_modified(new_width_level : int)
signal on_cleaner_explotion_unlocked()
signal on_pasive_water_bomb_unlocked()
signal on_water_bomb_frenesi_started()
signal on_super_impulse_enabled()
#objectives instacomplete callbacks
signal on_floors_state_required()
signal on_windows_state_required()
signal on_coins_state_required()

var gameplay_controller : GameplayController

var total_coins : int = 0
var run_coins : int = 0
var run_coins_for_objectives : int = 0
var run_upgrades_unlocked : String = ""
var floors_cleaned : int
var current_floor : int
var run_windows_cleaned : int
var total_windows_cleaned : int
var total_runs : int
var run_spots_cleaned : int
var golden_spots_cleaned : int
var window_value : float = 10.0
var floor_value : float = 0.0
var spot_value : float = 2.0
var golden_spot_value : float = 50.0
#combo related
var initial_combo_value : int = 0
var current_combo_value : int = 0
const initial_time_for_combo : float = 10000.0 #in miliseconds
var current_time_for_combo : float 
var combo_time_lowering_speed : float = 1.0
const time_for_combo_multiplier : float = 0.95
var last_combo_time : float = 0.0
var min_combo_time : float = 0.5
var current_combo_num : int = 0
var current_combo_coins : int = 0
var total_combo_coins : int = 0 #remover?
var max_run_combo : int = 0

var cleaning_power : float = 4.0 #(times to clean spot, lower is better)
var has_dirt_spot_remover : bool = false
var has_gold_spot_remover : bool = false
var has_uv_spot_remover : bool = false
var spot_removal_power : float = 0.0

var rotation_speed : float = 0.3 #actually a multiplier
var strength_modifier : float = 1.0
var cleaner_width_modifier : float = 1.0
var speed_modifier : float = 1.0
var cleaner_width_level : int = 0
var cleaner_speed_level : int = 0

var necessary_cleanlyness : float = 0.95

var pasive_water_bomb_max_cd : float = 10.0
var pasive_water_bomb_unlocked : bool = false
var water_bomb_explotion_time_min : float = 0.4
var water_bomb_explotion_time_max : float = 0.7
var water_bomb_explotion_range : float = 1.0 #actually a multiplier
var water_bomb_water_bomb_chance : float = 0.0
var water_bomb_instant_clean_unlocked : bool = false
var water_bomb_instant_clean_chance : float = 0.0
var super_water_bomb_enabled : bool = false
var super_water_bomb_explotion_range : float = 4.0 #multiplier
var water_bomb_frenesi_enabled : bool = false
const water_bomb_frenesi_time : float = 3.0
var water_bomb_cd_on_frenesi : float
var water_bombs_per_frenesi : int = 0
var windows_before_water_bomb_frenesi : int = 15
var current_windows_before_water_bomb_frenesi : int = 20

var cleaner_explotion_times : float = 8.0
var cleaner_explotion_unlocked : bool = false
var cleaner_explotion_range : float = 1.0 #actually a multiplier
var cleaner_explotion_water_bomb_chance : float = 0.0
var spots_explotion_chance : float = 0.0
var spots_trigger_explotion_unlocked : bool = false

var all_explotions_range_buff : float = 0.0

var min_time_pelican_spawn = 1.0
var max_time_pelican_spawn = 8.0
var water_pelican_chance = 0.0
var persistent_pelicans_enabled = false

var stun_resistance : float = 0.0

var max_overtime_time : float = 20.0
var overtime_time : float = 0.0
var overtime_extra_coin_percentage : float = 0.0
var on_overtime : bool = false

var super_impulse_enabled : bool = false

var minimap_lvl :  int = 0

#map stuff
var current_map : int = 0
var h_limit : Vector2
const windows_amount : Array[Vector2i] = [Vector2i(10,20), Vector2i(15,80), Vector2i(20,200)] #x width, y height
const window_size : Vector2i = Vector2i(496,832) #si se modifica hay que ver que sea divisible por los superpixelsperside en drawing
var limits_calculated : bool = false #reset to false whenever we change map ah por que hablaba en ingles
const pixels_in_a_meter : float = 280.0

#prefabs
var water_bomb_prefab = preload("res://Scenes/water_bomb.tscn")
var explotion_prefab = preload("res://Scenes/water_explotion.tscn")
var spot_prefab = preload("res://Scenes/dirty_spot.tscn")
var window_prefab = preload("res://Scenes/window_square.tscn")
var pelican_prefab = preload("res://Scenes/pelican.tscn")

enum explotion_origin
{
	water_bomb,
	super_water_bomb,
	regular_explotion
}
enum spot_type
{
	dirt,
	gold,
	uv,
	rainbow
}

func set_initial_values() -> void:
	on_rotation_speed_changed.emit(rotation_speed)
	on_speed_modified.emit(speed_modifier, cleaner_speed_level)
	on_width_modified.emit(cleaner_width_level)
	#on_windows_state_required.connect()

func start_run() -> void:
	on_run_started.emit()
	InGameUi.reset_ui()
	current_combo_value = initial_combo_value
	current_time_for_combo = initial_time_for_combo

func end_run() -> void:
	add_run_coins_to_total()
	total_runs += 1
	InGameUi.update_run_windows_floors_and_combo(run_windows_cleaned, run_spots_cleaned)
	run_coins = 0
	InGameUi.update_objective_run_coins_label(run_coins_for_objectives)
	if run_coins_for_objectives > 0:
		total_coins += run_coins_for_objectives
		on_coins_changed.emit(total_coins, run_coins, 0)
	run_coins_for_objectives = 0
	InGameUi.update_upgrades_unlocked_label(run_upgrades_unlocked)
	run_upgrades_unlocked = ""
	floors_cleaned = 0
	run_windows_cleaned = 0
	run_spots_cleaned = 0
	golden_spots_cleaned = 0
	total_combo_coins = 0
	current_combo_coins = 0
	current_combo_num = 0
	max_run_combo = 0
	current_windows_before_water_bomb_frenesi = windows_before_water_bomb_frenesi
	InGameUi.reset_combo_amount_text()
	on_run_ended.emit()
	on_overtime = false

func on_overtime_start() -> void:
	on_overtime = true

func add_coins_to_run_coins(coins_to_add : int) -> void:
	run_coins += coins_to_add
	on_coins_changed.emit(total_coins, run_coins, coins_to_add)

func add_objective_coins_to_total(objective_coins : int) -> void:
	run_coins_for_objectives += objective_coins

func add_run_upgrade_unlocked_name(new_upgrades_unlocked_name) -> void:
	if run_upgrades_unlocked == "":
		run_upgrades_unlocked += new_upgrades_unlocked_name
	else:
		run_upgrades_unlocked += str(", ", new_upgrades_unlocked_name)

func add_run_coins_to_total() -> void:
	#var coins_earned : int = int((run_windows_cleaned * window_value + spots_cleaned * spot_value + golden_spots_cleaned * golden_spot_value + total_combo_coins) * (1.0 + floors_cleaned * floor_value)) #aca se multiplicaria con el multiplicador
	total_coins += run_coins
	InGameUi.update_run_coins_label(run_coins)
	on_coins_changed.emit(total_coins, run_coins, 0)

func try_remove_coins_from_total(coins_to_remove : int) -> bool:
	if coins_to_remove < total_coins:
		total_coins -= coins_to_remove
		on_coins_changed.emit(total_coins, run_coins, 0)
		return true
	else:
		return false

func add_floor_cleaned(floors_state : Array[bool]) -> void:
	floors_cleaned += 1 #necessary??
	#if super_water_bomb_enabled:
		#var spawned_bomb = Stats.water_bomb_prefab.instantiate()
		#var player : Node = gameplay_controller.player
		#spawned_bomb.global_position = player.global_position
		#player.add_sibling(spawned_bomb)
		#spawned_bomb.initialize(false, true)
	on_floor_cleaned.emit(floors_cleaned, floors_state)

func add_window_cleaned(window_pos : Vector2) -> void:
	run_windows_cleaned += 1
	total_windows_cleaned += 1
	on_total_windows_updated.emit(total_windows_cleaned)
	var coins_gained : int = window_value if !on_overtime else window_value * (1.0 + overtime_extra_coin_percentage / 100.0)
	add_coins_to_run_coins(coins_gained)
	if water_bomb_frenesi_enabled:
		current_windows_before_water_bomb_frenesi -= 1
		if current_windows_before_water_bomb_frenesi == 0:
			on_water_bomb_frenesi_started.emit()
	try_add_combo()
	update_window_related_ui(coins_gained, window_pos)
	on_window_cleaned.emit(run_windows_cleaned, 1)

func try_add_combo() -> void:
	if initial_combo_value == 0.0: #this means we didn't unlock combo yet
		return
	var current_time = Time.get_ticks_msec()
	if ((current_time - last_combo_time) < current_time_for_combo):
		#combo logrado, sigue el combo
		current_time_for_combo *= time_for_combo_multiplier
		current_combo_num += 1
		InGameUi.set_combo_amount_text(current_combo_num)
		current_combo_value += initial_combo_value
		current_combo_coins += current_combo_value
		print("current_combo_value_added", current_combo_value)
		print("current_combo_coins", current_combo_coins)
	else:
		InGameUi.set_combo_amount_text(0)
	gameplay_controller.set_combo_timer(current_time_for_combo / 1000)
	#print("time between windows cleaned", current_time - last_combo_time)
	last_combo_time = current_time

func on_combo_finished() -> void:
	if current_combo_num > 0: 
		current_time_for_combo = initial_time_for_combo
		current_combo_value = initial_combo_value
		if current_combo_num > max_run_combo:
			max_run_combo = current_combo_num
		current_combo_num = 0
		InGameUi.reset_combo_amount_text()
		add_coins_to_run_coins(current_combo_coins)
		#update_window_related_ui(current_combo_coins)
		current_combo_coins = 0

func check_height(player_height : float, last_player_height : float) -> void:
	on_height_changed.emit(player_height, last_player_height, current_map)

func add_dirty_spot_cleaned(spot : Node2D) -> void: #remover parametro?
	run_spots_cleaned += 1
	on_spot_cleaned.emit(run_spots_cleaned, 1)

func add_golden_spot_cleaned(golden_spot : Node2D) -> void: #remover parametro?
	golden_spots_cleaned += 1
	var coins_gained : int = golden_spot_value if !on_overtime else golden_spot_value * (1.0 + overtime_extra_coin_percentage / 100.0)
	add_coins_to_run_coins(coins_gained)
	update_window_related_ui(coins_gained, golden_spot.global_position)
	#on_golden_spot_cleaned.emit(golden_spots_cleaned)

func update_window_related_ui(last_value_added : float, pos : Vector2) -> void:
	#InGameUi.update_windows_label(run_windows_cleaned * window_value + spots_cleaned * spot_value + golden_spots_cleaned * golden_spot_value + total_combo_coins, last_value_added)
	InGameUi.update_windows_label(run_coins)
	gameplay_controller.release_floating_numbers(int(last_value_added), pos)

func update_cleaning_power(new_cleaning_power : float) -> void:
	cleaning_power = new_cleaning_power

func raise_spot_removal_power(amount_ro_raise) -> void:
	spot_removal_power += amount_ro_raise

func enable_dirt_spot_remover() -> void:
	has_dirt_spot_remover = true

func enable_gold_spot_remover() -> void:
	has_gold_spot_remover = true

func enable_uv_spot_remover() -> void:
	has_uv_spot_remover = true

func get_cleaning_power() -> float:
	return cleaning_power

func set_rotation_speed(new_speed : float) -> void:
	rotation_speed = new_speed
	on_rotation_speed_changed.emit(rotation_speed)

func raise_window_value(amount_to_raise : float) -> void:
	window_value += amount_to_raise

func raise_floor_value(amount_to_raise : float) -> void:
	if floor_value == 0:
		InGameUi.display_floors(true)
	floor_value += amount_to_raise

func raise_spot_value(amount_to_raise : float) -> void:
	spot_value += amount_to_raise

func raise_golden_spot_value(amount_to_raise : float) -> void:
	golden_spot_value += amount_to_raise

func raise_combo_value(amount_to_raise : float) -> void:
	if initial_combo_value == 0:
		InGameUi.display_combo(true)
	initial_combo_value += amount_to_raise

func raise_strength(amount_to_raise : float) -> void:
	strength_modifier += amount_to_raise

func raise_width_level(amount_to_raise : int) -> void:
	cleaner_width_level += amount_to_raise
	on_width_modified.emit(cleaner_width_level)

func raise_speed_level(amount_to_raise : float) -> void:
	speed_modifier += amount_to_raise
	cleaner_speed_level += 1
	on_speed_modified.emit(speed_modifier, cleaner_speed_level)

func lower_necessary_cleanlyness_value(amount_to_lower : float) -> void:
	necessary_cleanlyness -= amount_to_lower

func lower_cleaner_explotion_times(amount_to_lower : float) -> void:
	if !cleaner_explotion_unlocked:
		cleaner_explotion_unlocked = true
		on_cleaner_explotion_unlocked.emit()
	else:
		cleaner_explotion_times -= amount_to_lower

func raise_cleaner_explotion_range(amount_to_raise : float) -> void:
	cleaner_explotion_range += amount_to_raise

func raise_cleaner_explotion_water_bomb_chance(amount_to_raise : float) -> void:
	cleaner_explotion_water_bomb_chance += amount_to_raise

func lower_pasive_water_bomb_max_cd(amount_to_lower : float) -> void:
	if pasive_water_bomb_unlocked:
		pasive_water_bomb_max_cd -= amount_to_lower
	else:
		pasive_water_bomb_unlocked = true
		on_pasive_water_bomb_unlocked.emit()

func raise_water_bomb_explotion_range(amount_to_raise : float) -> void:
	water_bomb_explotion_range += amount_to_raise

func raise_water_bomb_water_bomb_chance(amount_to_raise : float) -> void:
	water_bomb_water_bomb_chance += amount_to_raise

func raise_spots_explotion_chance(amount_to_raise : float) -> void:
	spots_trigger_explotion_unlocked = true
	spots_explotion_chance += amount_to_raise

func raise_water_bomb_instant_clean_chance(amount_to_raise : float) -> void:
	water_bomb_instant_clean_unlocked = true
	water_bomb_instant_clean_chance += amount_to_raise

func raise_water_bombs_per_frenesi(amount_to_raise : float) -> void:
	if !water_bomb_frenesi_enabled:
		water_bomb_frenesi_enabled = true
	water_bombs_per_frenesi += int(amount_to_raise)
	water_bomb_cd_on_frenesi = water_bomb_frenesi_time / water_bombs_per_frenesi

func stop_water_bomb_frenesi() -> void:
	current_windows_before_water_bomb_frenesi = windows_before_water_bomb_frenesi

func lower_max_pelican_time(amount_to_lower : float) -> void:
	max_time_pelican_spawn -= amount_to_lower

func lower_combo_timer_speed(amount_to_lower : float) -> void:
	combo_time_lowering_speed -= amount_to_lower

func raise_water_pelican_chance(amount_to_raise : float) -> void:
	water_pelican_chance += amount_to_raise

func raise_stun_resistance(amount_to_raise : float) -> void:
	stun_resistance += amount_to_raise

func raise_all_explotions_range_buff(amount_to_raise : float) -> void:
	all_explotions_range_buff += amount_to_raise

func enable_persistent_pelicans() -> void:
	persistent_pelicans_enabled = true

func enable_super_water_bomb() -> void:
	super_water_bomb_enabled = true

func raise_overtime_time(amount_to_raise : float) -> void:
	overtime_time += amount_to_raise

func raise_overtime_extra_coins_percentage(amount_to_raise : float) -> void:
	overtime_extra_coin_percentage += amount_to_raise

func enable_minimap_v1() -> void:
	if minimap_lvl < 1:
		minimap_lvl = 1
		InGameUi.enable_minimap()

func enable_minimap_v2() -> void:
	if minimap_lvl == 1:
		minimap_lvl = 2
		InGameUi.enable_minimap_text()

func enable_minimap_v3() -> void:
	if minimap_lvl == 2:
		minimap_lvl = 3
		InGameUi.enable_minimap_arrows()

func get_strength_modifier() -> float:
	return strength_modifier

func debug_force_end_run() -> void:
	gameplay_controller.end_cleaning_phase()

func get_map_h_limits() -> Vector2:
	if !limits_calculated:
		h_limit.y = (windows_amount[current_map].x / 2.0) * window_size.x
		h_limit.x = -h_limit.y
		limits_calculated = true
	return h_limit

func get_map_highest_point() -> float:
	return -(windows_amount[current_map].y * window_size.y)

func get_map_windows_amount() -> Vector2i:
	return windows_amount[current_map]

func raise_current_map_num() -> void:
	if current_map + 1 < windows_amount.size():
		current_map += 1
		limits_calculated = false
		gameplay_controller.update_map()

func enable_super_impulse() -> void:
	on_super_impulse_enabled.emit()

func request_floor_state() -> void:
	on_floors_state_required.emit()

func check_floors_state_for_objectives(floors_state : Array[bool]) -> void:
	on_floor_cleaned.emit(floors_cleaned, floors_state)

func check_windows_cleaned_for_objectives() -> void:
	on_window_cleaned.emit(run_windows_cleaned, 0)

func check_coins_earned_for_objectives() -> void:
	on_coins_changed.emit(total_coins, run_coins, 0)

func check_spots_cleaned_for_objectives() -> void:
	on_spot_cleaned.emit(run_spots_cleaned, 0)
