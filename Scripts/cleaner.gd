class_name Cleaner
extends Area2D

enum direction { up , down, left, right}

class mediatrix_data:
	var cornerH1V1 : Vector2
	var cornerH1V2 : Vector2
	var cornerH2V1 : Vector2
	var cornerH2V2 : Vector2
	var last_cornerH1V1 : Vector2
	var last_cornerH1V2 : Vector2
	var last_cornerH2V1 : Vector2
	var last_cornerH2V2 : Vector2
	var up : Vector2
	var down : Vector2
	var right : Vector2
	var left : Vector2
	var last_up : Vector2
	var last_down : Vector2
	var last_right : Vector2
	var last_left : Vector2
	var cleaner_dir : direction

@export var sprite : Sprite2D
@export var cleaners : Array[Rect2]
@export var cleaner_width_type_distance : float
@export var splash_sprite_pivot : Node2D
var splash_pivot_initial_scale : float
var current_speed_type : int = 0
var current_width_type : int = 0
const cleaner_speed_region_offset : float = 64.0
var cleaner_base_width : float

var initial_pos : Vector2
var current_mediatrix_data : mediatrix_data
@export var collider : CollisionShape2D
var cleaning = false
var first_frame_cleaning = false
var last_pos : Vector2
var curr_pos : Vector2
var player_dir : Vector2
var mediatrix_data_updated : bool
var spots_colliding : Array[Node]
signal on_stuck_on_spot
@export var explosive_cone : Explosive_cone

func _ready() -> void:
	initial_pos = position
	splash_pivot_initial_scale = splash_sprite_pivot.scale.x
	collider = get_node("CollisionShape2D")
	cleaner_base_width = collider.shape.size.x
	set_cleaner_type()
	current_mediatrix_data = mediatrix_data.new()
	get_mediatrix_data()

func _process(delta: float) -> void:
	mediatrix_data_updated = false
	last_pos = global_position
	curr_pos = global_position
	if cleaning:
		first_frame_cleaning = false
		#set_cleaner_dir()

func get_mediatrix_data() -> mediatrix_data: 
	if mediatrix_data_updated:
		return current_mediatrix_data
	var forward_vec = Vector2(global_transform.y).normalized() #eventualmente
	var up_vec = Vector2(forward_vec.y, -forward_vec.x) #arreglar
	
	current_mediatrix_data.last_cornerH1V1 = current_mediatrix_data.cornerH1V1
	current_mediatrix_data.last_cornerH1V2 = current_mediatrix_data.cornerH1V2
	current_mediatrix_data.last_cornerH2V1 = current_mediatrix_data.cornerH2V1
	current_mediatrix_data.last_cornerH2V2 = current_mediatrix_data.cornerH2V2
	
	var mediatrixV1 = -forward_vec * ((collider.shape.get_rect().size.y * global_scale.y) / 2.0) #cambiar a usar posicion de collider en vez de area y en el drawing tambien
	var mediatrixV2 = forward_vec * ((collider.shape.get_rect().size.y * global_scale.y) / 2.0)
	var mediatrixH1 = up_vec * ((collider.shape.get_rect().size.x * global_scale.x) / 2.0)
	var mediatrixH2 = -up_vec * ((collider.shape.get_rect().size.x * global_scale.x) / 2.0)
	
	#print("fw: ", forward_vec)
	#print("up: ", up_vec)
	#print("H1: ", mediatrixH1)
	#print("H2: ", mediatrixH2)
	#print("V1: ", mediatrixV1)
	#print("V2: ", mediatrixV2)
	
	current_mediatrix_data.last_up = current_mediatrix_data.up      #esto funciona por el if de arriba que asegura
	current_mediatrix_data.last_down = current_mediatrix_data.down  #que solo se updatee una vez por frame
	current_mediatrix_data.last_right = current_mediatrix_data.right
	current_mediatrix_data.last_left = current_mediatrix_data.left
	current_mediatrix_data.up = mediatrixV2 - mediatrixV1
	current_mediatrix_data.down = -current_mediatrix_data.up
	current_mediatrix_data.right = mediatrixH1 - mediatrixH2
	current_mediatrix_data.left = -current_mediatrix_data.right
	
	current_mediatrix_data.cornerH1V1 = mediatrixH1 - current_mediatrix_data.up / 2.0 #cambiar esto para no calcular las mediatrices
	current_mediatrix_data.cornerH1V2 = mediatrixH1 + current_mediatrix_data.up / 2.0 #, en vez de eso calcular las esquinas directamente
	current_mediatrix_data.cornerH2V1 = mediatrixH2 - current_mediatrix_data.up / 2.0
	current_mediatrix_data.cornerH2V2 = mediatrixH2 + current_mediatrix_data.up / 2.0
	
	
	mediatrix_data_updated = true
	return current_mediatrix_data

#func set_cleaner_dir() -> void:
	#current_mediatrix_data.cleaner_dir = direction.up
	#var highest_dot_product = player_dir.dot(current_mediatrix_data.up)
	#var aux = player_dir.dot(current_mediatrix_data.down)
	#if highest_dot_product < aux:
		#highest_dot_product = aux
		#current_mediatrix_data.cleaner_dir = direction.down
	#aux = player_dir.dot(current_mediatrix_data.right)
	#if highest_dot_product < aux:
		#highest_dot_product = aux
		#current_mediatrix_data.cleaner_dir = direction.right
	#aux = player_dir.dot(current_mediatrix_data.left)
	#if highest_dot_product < aux:
		#highest_dot_product = aux
		#current_mediatrix_data.cleaner_dir = direction.left	

func start_cleaning() -> void:
	cleaning = true
	first_frame_cleaning = true
	if !spots_colliding.is_empty():
		for i in spots_colliding:
			i.start_cleaning(Stats.get_cleaning_power())
		on_stuck_on_spot.emit()
	#set_cleaner_dir()
	get_mediatrix_data() #??

func stop_cleaning() -> void:
	cleaning = false
	stop_cleaning_dirty_spot()

func collide_with_dirty_spot(dirty_spot : Node) -> float:
	spots_colliding.append(dirty_spot)
	if !cleaning:
		return -1.0
	on_stuck_on_spot.emit()
	return Stats.get_cleaning_power()

func stop_colliding_with_dirty_spot(dirty_spot : Node) -> void:
	dirty_spot.pause_cleaning()
	spots_colliding.erase(dirty_spot)

func stop_cleaning_dirty_spot() -> void:
	if !spots_colliding.is_empty():
		for i in spots_colliding:
			i.pause_cleaning()

func set_cleaner_speed_sprite(type : int) -> void:
	current_speed_type = type
	set_cleaner_type()

func set_width(type : int) -> void:
	current_width_type = type
	set_cleaner_type()

func set_cleaner_type() -> void:
	var rect_to_use : Rect2 = cleaners[current_width_type]
	rect_to_use.position.y += cleaner_speed_region_offset * current_speed_type
	sprite.region_rect = rect_to_use
	var width_multiplier = rect_to_use.size.x / cleaners[0].size.x
	var last_width : float = collider.shape.size.x
	collider.shape.size.x = cleaner_base_width * width_multiplier
	explosive_cone.update_width((collider.shape.size.x * global_scale.x - last_width * global_scale.x))
	splash_sprite_pivot.scale = Vector2.ONE * splash_pivot_initial_scale * width_multiplier
	position.x = initial_pos.x + cleaner_width_type_distance * current_width_type
