class_name WindowParent #si le ponia window escondia otra clase
extends Node2D

var stage_manager
var window_num
var has_spot : bool = false
@export var drawing_ref : Node2D
@export var clean_sprite : Sprite2D
@export var clean_anim_sprite : Sprite2D
@export var clean_anim_time : float
var clean_anim_timer : float = 0.0
var playing_clean_anim : bool = false
var spot : Node2D
var spot_pos_offset : Vector2

var cleaned : bool = false

func _ready() -> void:
	if has_spot:
		spot_pos_offset = drawing_ref.image_size / 4.0
		drawing_ref.has_spot_on = true
		spot = Stats.spot_prefab.instantiate()
		var versorX = 1.0 if randi() % 2 else -1.0
		var versorY = 1.0 if randi() % 2 else -1.0
		var spot_vector_offset = Vector2(versorX, versorY) * spot_pos_offset
		spot.global_position = global_position + spot_vector_offset
		spot.window_ref = self
		spot.initialize(Stats.spot_type.dirt)
		add_sibling(spot)

func initialize(new_super_pixels_per_side : Vector2i, new_min_super_pixels_to_clear : int) -> void:
	drawing_ref.initialize(new_super_pixels_per_side, new_min_super_pixels_to_clear)

func update_min_super_pixels_to_clear(new_min_super_pixels_to_clear : int) -> void:
	drawing_ref.set_min_super_pixels_to_clear(new_min_super_pixels_to_clear)

func _process(delta: float) -> void:
	if playing_clean_anim:
		if clean_anim_timer < clean_anim_time:
			clean_anim_timer += delta
			var anim_frame_time = clean_anim_time / 8.0 # i like my numbers like i like my mikes
			clean_anim_sprite.frame = int(clean_anim_timer / anim_frame_time)
		else:
			playing_clean_anim = false
			clean_anim_sprite.visible = false

func on_spot_cleaned() -> void:
	has_spot = false
	drawing_ref.on_spot_removed()

func on_window_cleaned() -> void:
	stage_manager.on_window_cleaned(window_num, global_position)
	playing_clean_anim = true
	clean_anim_sprite.visible = true
	# HERE WE PLAY SATISFYING CLEAN GLASS -ANIMATION- + SOUND

func change_clean_sprite(new_sprite : Texture2D) -> void:
	clean_sprite.texture = new_sprite

func delete_window() -> void:
	if spot != null:
		spot.queue_free()
	queue_free()
