@tool
extends Sprite2D

var image : Image
var imageToBlend : Image
@export var textureForBlend : Texture2D
@export var make_image_activator : bool = false
@export var window_spawn_origin : Vector2
@export var current_map : int = 0
var window_prefab = preload("res://Scenes/window_square.tscn")
func make_image() -> void:
	var image_size = Stats.window_size
	texture = ImageTexture.create_from_image(Image.create_empty(image_size.x,image_size.y,false, Image.FORMAT_RGBA8))
	imageToBlend = textureForBlend.get_image()
	imageToBlend.resize(image_size.x, image_size.y, Image.INTERPOLATE_NEAREST) #usar 0 interpolation porque sino se destruye la calidad
	image = texture.get_image()
	image.blend_rect(imageToBlend, Rect2i(0,0,image_size.x,image_size.y),Vector2i(0,0))
	texture.set_image(image)

func generate_windows() -> void:
	window_prefab = load("res://Scenes/window_square.tscn")
	print("Stats window size ", Stats.windows_amount[current_map])
	var columns_and_rows : Vector2i = Stats.windows_amount[current_map]
	var spawned_window : Node2D
	var window_interval : Vector2i = Stats.window_size
	window_spawn_origin = Vector2(-(Stats.windows_amount[current_map].x / 2.0) * window_interval.x, window_spawn_origin.y)
	for rows in columns_and_rows.y:
		for columns in columns_and_rows.x:
			spawned_window = window_prefab.instantiate()
			spawned_window.global_position = window_spawn_origin + Vector2 (window_interval.x * columns + window_interval.x / 2.0, -window_interval.y * rows)
			add_child(spawned_window)
			spawned_window.owner = get_tree().edited_scene_root

func _process(delta: float) -> void:
	if make_image_activator:
		make_image_activator = false
		generate_windows()
