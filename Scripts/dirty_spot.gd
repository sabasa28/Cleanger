extends Node2D

var being_cleaned_by_cleaner : bool = false

@export var cleaning_resistance : int = 10
var dirt_left : float
var cleaner_ref
var window_ref
@export var sprite : Node2D

var type : Stats.spot_type

func _ready() -> void:
	dirt_left = cleaning_resistance

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("Explotion"):
		if area.instacleans:
			fully_clean()
		else:
			clean_once()
	if area.is_in_group("ConeExplotion"):
		clean_once()
	if !being_cleaned_by_cleaner && area.is_in_group("Cleaner"):
		cleaner_ref = area
		var is_cleaning : bool = cleaner_ref.collide_with_dirty_spot(self)
		if is_cleaning:
			start_cleaning()

func _on_area_2d_area_exited(area: Area2D) -> void:
	if area.is_in_group("Cleaner"):
		cleaner_ref = area # por si acaso
		cleaner_ref.stop_colliding_with_dirty_spot(self)

func initialize(new_type : Stats.spot_type) -> void:
	type = new_type

func start_cleaning() -> void:
	being_cleaned_by_cleaner = true
	clean_once()

func clean_once() -> void:
	match type:
		Stats.spot_type.dirt: 
			if !Stats.has_dirt_spot_remover: #optimizable, se pueden setear en una variables aca tanto el hasremover como el removalpower cuando sea que se compra un upgrade y cuando se crea un nuevo stage
				return
		Stats.spot_type.gold: 
			if !Stats.has_gold_spot_remover:
				return
		Stats.spot_type.uv: 
			if !Stats.has_uv_spot_remover: 
				return
	
	if dirt_left == cleaning_resistance: ##si es la primera vez que la limpiamos
		if Stats.spots_trigger_explotion_unlocked:
			if randf() < Stats.spots_explotion_chance:
				var spawned_explotion = Stats.explotion_prefab.instantiate()
				spawned_explotion.global_position = global_position
				spawned_explotion.set_data(Stats.explotion_origin.regular_explotion)
				add_sibling(spawned_explotion)
				dirt_left = 0.0
	if dirt_left > 0.0:
		var divisor_dirt_to_remove : float = (cleaning_resistance - Stats.spot_removal_power)
		var dirt_to_remove : float = (cleaning_resistance / divisor_dirt_to_remove)
		if dirt_left < cleaning_resistance:
			dirt_left = floor(dirt_left / dirt_to_remove) * dirt_to_remove #en caso de que haya sido limpiado con otro removal power lo redondeamos al nivel de limpio mas cercano dentro de las fracciones del nuevo removal power
		if divisor_dirt_to_remove > 1.0:
			dirt_left -= (cleaning_resistance / divisor_dirt_to_remove)
		else:
			dirt_left = 0.0
		sprite.scale = Vector2.ONE * (dirt_left / cleaning_resistance)
	if dirt_left <= 0.00001: #in case we rounded the division so it doesn't
		window_ref.on_spot_cleaned()
		Stats.add_dirty_spot_cleaned(self)
		if cleaner_ref != null:
			cleaner_ref.stop_colliding_with_dirty_spot(self)
		queue_free()

func fully_clean() -> void:
	dirt_left = 0.0
	window_ref.on_spot_cleaned()
	Stats.add_dirty_spot_cleaned(self)
	if cleaner_ref != null:
		cleaner_ref.stop_colliding_with_dirty_spot(self)
	queue_free()

func pause_cleaning() -> void:
	being_cleaned_by_cleaner = false
