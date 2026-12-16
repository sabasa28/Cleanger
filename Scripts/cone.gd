class_name Explosive_cone
extends Area2D

class cone_mediatrix_data:
	var up : Vector2
	var down : Vector2
	var right : Vector2
	var left : Vector2
	var right_diagonal_dir : Vector2
	var left_diagonal_dir : Vector2

var mediatrix_data_updated : bool = false
var current_mediatrix_data : cone_mediatrix_data 
@export var collider : CollisionPolygon2D
@export var sprite_polygon : Polygon2D #BORRAR, DEJO PARA VISUALISAR RANGO MEJOR POR TESTING
var bounds_rect : Rect2
var base_diagonal_dir : Vector2
var initial_parent : Node2D
var initial_pos : Vector2
var initial_rot : float
@export var time_before_despawn : float = 0.5
var timer : float = 0.0
var one_physics_frame_passed = false
var animating = false
@export var sprite_scale_pivot : Node2D
@export var animation_player : AnimationPlayer
var base_range : float
var base_size : Vector2 = Vector2.ZERO

func _ready() -> void:
	Stats.on_run_started.connect(update_range)
	initial_parent = get_parent()
	initial_pos = position
	initial_rot = rotation
	base_diagonal_dir = (collider.polygon[2] - collider.polygon[1]).normalized()
	base_diagonal_dir = Vector2(-base_diagonal_dir.y, base_diagonal_dir.x)
	current_mediatrix_data = cone_mediatrix_data.new()
	collider.disabled = true
	visible = false
	base_range = collider.polygon[3].y
	calculate_size()
	get_mediatrix_data()

func update_width(x_delta : float) -> void:
	x_delta /= 2.0
	var polygon_modified = collider.polygon
	polygon_modified[0] = Vector2(polygon_modified[0].x + x_delta, polygon_modified[0].y)
	polygon_modified[3] = Vector2(polygon_modified[3].x + x_delta, polygon_modified[3].y)
	polygon_modified[1] = Vector2(polygon_modified[1].x - x_delta, polygon_modified[1].y)
	polygon_modified[2] = Vector2(polygon_modified[2].x - x_delta, polygon_modified[2].y)
	collider.polygon = polygon_modified
	sprite_polygon.polygon = collider.polygon
	calculate_size()

func update_range() -> void:
	var polygon_modified = collider.polygon
	var range_multiplier : float = Stats.cleaner_explotion_range + Stats.all_explotions_range_buff
	var final_range : float = base_range * range_multiplier
	var last_range : float = polygon_modified[2].y
	var x_offset_to_keep_diagonal = (base_diagonal_dir.y / base_diagonal_dir.x) * (final_range - last_range)
	polygon_modified[2] = Vector2(polygon_modified[2].x - x_offset_to_keep_diagonal, final_range)
	polygon_modified[3] = Vector2(polygon_modified[3].x + x_offset_to_keep_diagonal, final_range)
	collider.polygon = polygon_modified
	sprite_polygon.polygon = collider.polygon
	calculate_size()

func calculate_size() -> void:
	bounds_rect.position = Vector2.ZERO
	bounds_rect.size = Vector2(collider.polygon[3].x - collider.polygon[2].x, collider.polygon[2].y - collider.polygon[1].y)
	if base_size == Vector2.ZERO:
		base_size = bounds_rect.size
	else:
		sprite_scale_pivot.scale = Vector2.ONE * (bounds_rect.size / base_size)

func start_animation() -> void:
	animating = true
	visible = true
	animation_player.play("Cone_Splash")

func enable_collision_one_frame() -> void:
	collider.disabled = false

func disable_collision() -> void:
	collider.disabled = true

func reattatch_to_player() -> void:
	visible = false
	reparent(initial_parent)
	position = initial_pos
	rotation = initial_rot

func _physics_process(_delta: float) -> void:
	if !collider.disabled:
		if !one_physics_frame_passed:
			one_physics_frame_passed = true
		else:
			one_physics_frame_passed = false
			disable_collision()

func get_mediatrix_data() -> cone_mediatrix_data: 
	if mediatrix_data_updated: 
		return current_mediatrix_data
	
	var up_vec = global_transform.y.normalized()
	var forward_vec = Vector2(-up_vec.y, up_vec.x).normalized()
	
	var rotation_angle : float = forward_vec.angle()
	current_mediatrix_data.right_diagonal_dir = base_diagonal_dir.rotated(rotation_angle)
	current_mediatrix_data.left_diagonal_dir = Vector2(-base_diagonal_dir.x, base_diagonal_dir.y).rotated(rotation_angle)
	
	var mediatrixV1 = -up_vec * ((bounds_rect.size.y * global_scale.y) / 2.0) #cambiar a usar posicion de collider en vez de area y en el drawing tambien
	var mediatrixV2 = up_vec * ((bounds_rect.size.y * global_scale.y) / 2.0)
	var mediatrixH1 = -forward_vec * ((bounds_rect.size.x * global_scale.x) / 2.0)
	var mediatrixH2 = forward_vec * ((bounds_rect.size.x * global_scale.x) / 2.0)
	
	current_mediatrix_data.up = mediatrixV2
	current_mediatrix_data.down = mediatrixV1
	current_mediatrix_data.right = mediatrixH2 
	current_mediatrix_data.left = mediatrixH1
	
	mediatrix_data_updated = true
	return current_mediatrix_data

func get_center_pos() -> Vector2:
	return global_position + (global_transform.y * (bounds_rect.size.y / 2.0))

func _process(delta: float) -> void:
	mediatrix_data_updated = false
	if animating:
		timer += delta
		if timer >= time_before_despawn:
			timer = 0.0
			animating = false
			reattatch_to_player()
