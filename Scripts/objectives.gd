class_name objective_manager
extends Node

@export var objectives : Array[ObjectiveSet]

enum possible_objectives 
{
	clean_floors_1,
	clean_windows_today_1,
	clean_spots_1,
	coins_today_1,
	coins_1,
	spots_today_1,
	clean_floors_2,
	clean_windows_1,
	M_clean_first_3_floors_today,
	coins_mission_1,
	clean_windows_2,
	climb_meters_1,
	M_earn_coins_today_1,
	clean_windows_3,
	reach_floor_1,
	clean_spots_2,
	M_clean_floors_in_zones_1_2_and_3,
	clean_golden_spots_1,
	clean_windows_4,
	coins_mission_12,
	M_clean_floors_today_1,
	clean_windows_with_bombs_1,
	travel_meters_1,
	clean_spots_and_golden_spots_1,
	M_clean_floor_on_zone_5_only,
	reach_peak,
	kill_yourself
}

var current_obj_set = 0
var player_stats_ref : Stats

var window_spawn_y : float
var window_height : float
var first_3_floors_clean_state : Array[bool]
var run_windows_cleaned_since_mission : int = 0
var spots_cleaned_since_mission : int = 0
var golden_spots_cleaned_since_mission : int = 0
var coins_earned_since_mission : int = 0
var distance_climbed_since_mission : float = 0.0

func _ready() -> void:
	first_3_floors_clean_state.resize(3)
	Stats.on_run_ended.connect(reset_run_vars)
	for i in objectives:
		set_obj_function(i.minor_objective)
		set_obj_function(i.mayor_objective)

func set_obj_function(obj : objective) -> void:
	match obj.condition:
		possible_objectives.clean_floors_1:
			obj.function = Callable(check_clean_first_floors_1)
			obj.check_instacomplete_function = Stats.request_floor_state
			obj.signal_ref = Stats.on_floor_cleaned
		
		possible_objectives.clean_windows_today_1:
			obj.function = Callable(check_cleaned_windows_today_1)
			obj.check_instacomplete_function = Stats.check_windows_cleaned_for_objectives
			obj.signal_ref = Stats.on_window_cleaned
		
		possible_objectives.clean_spots_1:
			obj.function = Callable(check_clean_spots_1)
			obj.signal_ref = Stats.on_spot_cleaned
		
		possible_objectives.coins_today_1:
			obj.function = Callable(check_coins_today_1)
			obj.check_instacomplete_function = Stats.check_coins_earned_for_objectives
			obj.signal_ref = Stats.on_coins_changed
		
		possible_objectives.coins_1:
			obj.function = Callable(check_coins_since_mission_1)
			obj.signal_ref = Stats.on_coins_changed
		
		possible_objectives.spots_today_1:
			obj.function = Callable(check_spots_today_1)
			obj.check_instacomplete_function = Stats.check_spots_cleaned_for_objectives
			obj.signal_ref = Stats.on_spot_cleaned
		
		possible_objectives.reach_floor_1:
			obj.function = Callable(check_player_reach_floor_1)
			#no usamos una check_instacomplete_function porque igualmente se va a estar checkeando todo el tiempo
			obj.signal_ref = Stats.on_height_changed
		
		possible_objectives.clean_floors_2:
			obj.function = Callable(check_clean_first_floors_2)
			obj.check_instacomplete_function = Stats.request_floor_state
			obj.signal_ref = Stats.on_floor_cleaned


func on_objective_completed(condition_met : Callable) -> void:
	var obj : objective
	var obj_set : ObjectiveSet = objectives[current_obj_set]
	var is_mayor : bool = false
	
	if obj_set.minor_objective.function == condition_met:
		obj = obj_set.minor_objective
	elif obj_set.mayor_objective.function == condition_met:
		is_mayor = true
		obj = obj_set.mayor_objective
	else:
		print("WE COMPLETED AN OBJECTIVE THAT WE DIDN'T HAVE, WTF!!!!1!!")
		return
	
	
	obj.completed = true
	obj.signal_ref.disconnect(obj.function)
	
	if is_mayor:
		Stats.add_run_upgrade_unlocked_name(obj.upgrade_to_unlock)
		InGameUi.cross_out_mayor_objective()
	else:
		Stats.add_objective_coins_to_total(obj.coins_to_award)
		InGameUi.cross_out_minor_objective()
	
	if obj_set.minor_objective.completed && obj_set.mayor_objective.completed:
		current_obj_set += 1
		if current_obj_set < objectives.size():
			initiate_objective()

func initiate_objective() -> void:
	connect_objective_callbacks(objectives[current_obj_set].minor_objective)
	connect_objective_callbacks(objectives[current_obj_set].mayor_objective)
	InGameUi.update_objectives_text(objectives[current_obj_set].minor_objective.text, objectives[current_obj_set].mayor_objective.text)
	try_call_autocomplete_callbacks(objectives[current_obj_set].minor_objective)
	try_call_autocomplete_callbacks(objectives[current_obj_set].mayor_objective)

func connect_objective_callbacks(obj : objective) -> void:
	obj.signal_ref.connect(obj.function)

func try_call_autocomplete_callbacks(obj : objective) -> void:
	if !obj.check_instacomplete_function.is_null():
		obj.check_instacomplete_function.call()

func check_clean_first_floors_1(_total_floors_cleaned : int, floors_state : Array[bool]) -> void:
	if floors_state[0] == true:
		on_objective_completed(check_clean_first_floors_1)

func check_clean_first_floors_2(_total_floors_cleaned : int, floors_state : Array[bool]) -> void:
	var floors_to_check : int = 15
	for i in floors_to_check:
		if !floors_state[i]:
			return
	on_objective_completed(check_clean_first_floors_2)

func check_cleaned_windows_today_1(run_windows_cleaned : int, _windows_just_cleaned : int) -> void:
	if run_windows_cleaned >= 6:
		on_objective_completed(check_cleaned_windows_today_1)

func check_clean_windows_1(_run_windows_cleaned) -> void:
	run_windows_cleaned_since_mission += 1 #el parametro nos da las limpias este dia, para las limpias desde que obtuvimos la mision (o sea que tambien puede ser entre dias) usamos esta var
	if run_windows_cleaned_since_mission >= 15:
		on_objective_completed(check_clean_windows_1)

func check_clean_windows_2(_run_windows_cleaned) -> void:
	run_windows_cleaned_since_mission += 1 #el parametro nos da las limpias este dia, para las limpias desde que obtuvimos la mision (o sea que tambien puede ser entre dias) usamos esta var
	if run_windows_cleaned_since_mission >= 40:
		on_objective_completed(check_clean_windows_2)

func check_clean_windows_3(_run_windows_cleaned) -> void:
	run_windows_cleaned_since_mission += 1 #el parametro nos da las limpias este dia, para las limpias desde que obtuvimos la mision (o sea que tambien puede ser entre dias) usamos esta var
	if run_windows_cleaned_since_mission >= 80:
		on_objective_completed(check_clean_windows_3)

func check_clean_windows_4(_run_windows_cleaned) -> void:
	run_windows_cleaned_since_mission += 1 #el parametro nos da las limpias este dia, para las limpias desde que obtuvimos la mision (o sea que tambien puede ser entre dias) usamos esta var
	if run_windows_cleaned_since_mission >= 200:
		on_objective_completed(check_clean_windows_4)

func check_clean_windows_today_1(run_windows_cleaned) -> void:
	if run_windows_cleaned >= 10:
		on_objective_completed(check_clean_windows_today_1)

func check_clean_spots_1(_run_spots_cleaned, spots_just_cleaned : int) -> void:
	spots_cleaned_since_mission += spots_just_cleaned
	if spots_cleaned_since_mission >= 12:
		spots_cleaned_since_mission = 0
		on_objective_completed(check_clean_spots_1)

func check_clean_spots_2(_run_spots_cleaned) -> void:
	spots_cleaned_since_mission += 1
	if spots_cleaned_since_mission >= 50:
		spots_cleaned_since_mission = 0
		on_objective_completed(check_clean_spots_2)

func check_spots_today_1(run_spots_cleaned, _spots_just_cleaned : int) -> void:
	if run_spots_cleaned >= 8:
		on_objective_completed(check_spots_today_1)

func check_clean_golden_spots_1(_spots_cleaned) -> void:
	golden_spots_cleaned_since_mission += 1
	if golden_spots_cleaned_since_mission >= 1:
		on_objective_completed(check_clean_golden_spots_1)

func check_player_reach_floor_1(player_y : float, _last_player_y : float, current_map : int) -> void:
	var current_floor = abs((player_y - window_spawn_y) / window_height) + 1 #para no empezar en piso 0 
	if current_floor >= 20 || current_map > 0:
		on_objective_completed(check_player_reach_floor_1)

func check_coins_since_mission_1(_total_coins, _run_coins, coins_earned) -> void:
	coins_earned_since_mission += coins_earned
	if coins_earned_since_mission > 3000:
		on_objective_completed(check_coins_since_mission_1)

func check_coins_today_1(_total_coins, run_coins, _coins_just_earned) -> void:
	if run_coins >= 350:
		on_objective_completed(check_coins_today_1)

func check_meters_climbed_1(player_y : float, last_player_y : float) -> void:
	if player_y > last_player_y: 
		distance_climbed_since_mission += player_y - last_player_y
		if distance_climbed_since_mission > 100:
			on_objective_completed(check_meters_climbed_1)

func reset_run_vars() -> void:
	for i in first_3_floors_clean_state.size():
		first_3_floors_clean_state[i] = false
