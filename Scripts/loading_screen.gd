class_name LoadingScreen
extends Control

@export var min_pos : Vector2
@export var max_pos : Vector2
@export var outside_min_pos : Vector2
@export var outside_max_pos : Vector2
@export var frog_pivot : Node2D
@export var frog_animator : AnimationPlayer
@export var text_animator : AnimationPlayer
@export var frog_stun_sprite : Sprite2D
@export var frog_sprite : Sprite2D
var loading : bool = false
@export var min_loading_time : float
var timer : float = 0.0
var path_to_load : String
signal on_load_completed(loaded_res : Resource)

func _ready() -> void:
	text_animator.play("LoadingText")
	randomize_frogs_pos_and_rot()

func randomize_frogs_pos_and_rot() -> void:
	var x : float
	var y : float
	var flip_sprite : bool = false
	if randi_range(0,1) == 0:
		x = randf_range(min_pos.x, max_pos.x)
		flip_sprite = x > (max_pos.x + min_pos.x) / 2.0
		if randi_range(0,1) == 0:
			y = outside_max_pos.y
			frog_pivot.rotation_degrees = 270.0
		else:
			y = outside_min_pos.y
			frog_pivot.rotation_degrees = 90.0
	else:
		y = randf_range(min_pos.y, max_pos.y)
		if randi_range(0,1) == 0:
			x = outside_max_pos.x
			flip_sprite = true
			frog_pivot.rotation_degrees = 180.0
		else:
			x = outside_min_pos.x
			frog_pivot.rotation_degrees = 0.0
	frog_sprite.flip_v = flip_sprite
	frog_stun_sprite.flip_v = flip_sprite
	frog_pivot.position = Vector2(x, y)
	print("forward ",frog_pivot.transform.x)
	print("pos ", frog_pivot.position)
	frog_sprite.material.set_shader_parameter("modulate_color", Color.WHITE)
	frog_animator.play("FrogSneaks")

func _on_frog_pressed() -> void:
	frog_stun_sprite.visible = true
	frog_sprite.material.set_shader_parameter("modulate_color", Color.LIGHT_PINK)
	frog_sprite.self_modulate = Color.CADET_BLUE

func load_resource(resource_path : String) -> void:
	path_to_load = resource_path
	ResourceLoader.load_threaded_request(path_to_load)
	loading = true

func _process(delta: float) -> void:
	if loading:
		if timer < min_loading_time:
			timer += delta
		else: 
			if ResourceLoader.load_threaded_get_status(path_to_load) == ResourceLoader.ThreadLoadStatus.THREAD_LOAD_LOADED:
				loading = false
				on_load_completed.emit(ResourceLoader.load_threaded_get(path_to_load))
