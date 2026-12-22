class_name Player
extends RigidBody2D

const BASE_strength = 200000.0

var strength_modifier = 1.0
@export var swipe_base_cooldown : float
var swipe_modified_cooldown
var swipe_current_cooldown = 0.0
var ready_to_swipe : bool = true
var swiping = false
@export var height_checking_cooldown : float
var height_checking_timer = 0.0
@export var time_cleaning_after_swipe = 0.5
var cleaning_timer = 0.0
@export var cleanerPivot : Node2D
@export var cleaner : Cleaner
var initial_gravity_scale : float
var initial_damp : float
@export var damp_when_not_on_wall : float
var last_checked_height : float
var paused : bool = false
var initial_pos : Vector2
var cleaner_rot_speed_base = 17.5
var cleaner_cleaning_rot_speed_modifier : float
var unpaused_timer : float
@export var time_to_unpause : float
var waiting_to_unpause : bool = false
var last_pos : Vector2 

var super_impulse_unlocked = false
@export var impulse_strength_modifier : float
var time_charging_impulse : float = 0.0
@export var time_for_max_impulse : float
@export var time_for_min_impulse : float
var charging_impulse : bool = false
@export var impulse_cd_base : float
var impulse_cd : float
var impulse_flying : bool = false
var impulse_landing : bool = false
var time_impulse_flying : float = 0.0

var stunned : bool = false
var stun_timer : float = 0.0

var cleaner_explotions_unlocked : bool = false
var cleaner_swipes_left_before_explotion : int = 0

var pasive_water_bomb_unlocked : bool = false
var pasive_water_bomb_timer : float = 0.0
var on_water_bomb_frenesi : bool = false
var water_bomb_frenesi_timer : float

@export var cleaner_anim : AnimationPlayer
@export var lunge_end_anim_name : StringName
var swipe_anim_cooldown : float
var swipe_anim_timer : float = 0.0
var playing_swipe_anim : bool = false

@export var stun_anim : AnimationPlayer
@export var stun_sprite : Sprite2D

@export var splash_anim : AnimationPlayer

@export var camera : Camera2D
var camera_offest : Vector2

@export var sprite : Sprite2D

@export var explosive_cone : Explosive_cone

func _ready() -> void:
	#camera_offest = camera.position
	var floors_to_check : int = 15
	for i in floors_to_check:
		print(i)
	stun_sprite.visible = false
	stun_anim.stop()
	swipe_modified_cooldown = swipe_base_cooldown / Stats.speed_modifier
	unpaused_timer = time_to_unpause
	Stats.on_rotation_speed_changed.connect(update_rot_speed)
	Stats.on_speed_modified.connect(raise_cleaner_speed_level)
	Stats.on_width_modified.connect(raise_cleaner_width_level)
	Stats.on_cleaner_explotion_unlocked.connect(unlock_cleaner_explotions)
	Stats.on_pasive_water_bomb_unlocked.connect(unlock_pasive_water_bomb)
	Stats.on_water_bomb_frenesi_started.connect(on_water_bomb_frenesi_started)
	Stats.on_super_impulse_enabled.connect(unlock_super_impulse)
	cleaner_cleaning_rot_speed_modifier = Stats.rotation_speed
	initial_pos = global_position
	last_pos = initial_pos
	last_checked_height = global_position.y
	initial_gravity_scale = gravity_scale
	initial_damp = linear_damp
	Objectives.initiate_objective()
	height_checking_timer = height_checking_cooldown
	cleaner.on_stuck_on_spot.connect(start_cleaning_dirty_spot)
	strength_modifier = Stats.get_strength_modifier()
	swipe_anim_cooldown = cleaner_anim.get_animation("Swipe").length / cleaner_anim.speed_scale / 2.0 #CHECKEAR QUE NO SEA MAS LENTO ESTE CD QUE EL DEL SWIPE_COOLDOWN MEJORADO


func _process(delta: float) -> void:
	sprite.flip_v = cleanerPivot.transform.x.x < 0.0
	if paused:
		if waiting_to_unpause:
			unpaused_timer -= delta
			if unpaused_timer <= 0.0:
				paused = false
				gravity_scale = initial_gravity_scale
				waiting_to_unpause = false
				ready_to_swipe = true
				swipe_current_cooldown = 0.0
				playing_swipe_anim = false
		return
	
	if Input.is_action_just_pressed("DEBUGfinish_run"):
		Stats.debug_force_end_run()
	
	swiping = Input.is_action_pressed("clean") if !stunned && !paused && !impulse_flying else false
	
	if stunned:
		stun_timer -= delta
		if stun_timer <= 0.0:
			stun_timer = 0.0
			stunned = false
			stun_sprite.visible = false
			stun_anim.stop()
	
	var target_rot : float = cleanerPivot.get_angle_to(get_global_mouse_position())
	var rot_speed : float = (cleaner_rot_speed_base * delta * cleaner_cleaning_rot_speed_modifier) if cleaner.cleaning else cleaner_rot_speed_base * delta
	if !stunned && !paused && !impulse_flying:
		cleanerPivot.rotate(lerp(0.0, target_rot, rot_speed))
	
	cleaner.player_dir = linear_velocity.normalized()
	if swipe_current_cooldown > 0.0:
		swipe_current_cooldown -= delta
		if swipe_current_cooldown <= 0.0:
			cleaner_anim.play("StopLunge")
	if cleaner.cleaning:
		if cleaning_timer < time_cleaning_after_swipe:
			cleaning_timer += delta
		else:
			gravity_scale = initial_gravity_scale
			cleaner.stop_cleaning()
	
	if swiping && !charging_impulse:
		if ready_to_swipe:
			swipe_current_cooldown = swipe_base_cooldown / Stats.speed_modifier
			ready_to_swipe = false
			cleaner_anim.play("Swipe")
			gravity_scale = initial_gravity_scale / 3.0
			swipe_anim_timer = swipe_anim_cooldown
			playing_swipe_anim = true
	
	if playing_swipe_anim:
		swipe_anim_timer -= delta
		if swipe_anim_timer <= 0:
			if !cleaner.cleaning:
				cleaner.start_cleaning()
				splash_anim.play("Splash")
			#no cambiar de lugar con lo de arriba
			apply_force((cleanerPivot.global_position - cleaner.global_position).normalized() * BASE_strength * strength_modifier)
			if cleaner_explotions_unlocked:
				cleaner_swipes_left_before_explotion -= 1
				if cleaner_swipes_left_before_explotion <= 0:
					explosive_cone.reparent(get_parent())
					explosive_cone.start_animation()
					
					#var spawned_explotion = Stats.explotion_prefab.instantiate()
					#spawned_explotion.global_position = cleaner.global_position
					#add_sibling(spawned_explotion)
					#spawned_explotion.set_data(Stats.explotion_origin.regular_explotion)
					cleaner_swipes_left_before_explotion = Stats.cleaner_explotion_times as int
			playing_swipe_anim = false
			cleaning_timer = 0.0
	
	if impulse_flying:
		time_impulse_flying += delta
		if time_impulse_flying >= impulse_cd:
			cleaner.visible = true
			impulse_flying = false
			linear_damp = initial_damp
			gravity_scale = initial_gravity_scale
		#elif impulse_landing && time_impulse_flying >= impulse_cd:
			#stop_impulse_landing()
			#print("impulse end")
	
	if charging_impulse:
		time_charging_impulse += delta
		#print(time_charging_impulse)
		if time_charging_impulse >= time_for_max_impulse:
			sprite.material.set_shader_parameter("modulate_color", Color.INDIAN_RED)
		if Input.is_action_just_released("impulse"):
			charging_impulse = false
			gravity_scale = initial_gravity_scale / 3.0
			if time_charging_impulse > time_for_min_impulse:
				impulse_flying = true
				linear_damp = damp_when_not_on_wall
				time_impulse_flying = 0.0
				impulse_cd = impulse_cd_base * minf(time_charging_impulse / time_for_max_impulse, 1.0)
				apply_force((cleaner.global_position - cleanerPivot.global_position).normalized() * BASE_strength * impulse_strength_modifier * minf(time_charging_impulse / time_for_max_impulse, 1.0))
				sprite.material.set_shader_parameter("modulate_color", Color.WHITE)
			else:
				cleaner.visible = true
	
	if super_impulse_unlocked && !stunned && !cleaner.cleaning && !playing_swipe_anim && !charging_impulse && !impulse_flying &&Input.is_action_pressed("impulse"): #si queda aplicar stun
		charging_impulse = true
		cleaner.visible = false
		gravity_scale = 0.0
		time_charging_impulse = 0.0 
	
	if pasive_water_bomb_unlocked:
		pasive_water_bomb_timer -= delta
		if pasive_water_bomb_timer <= 0.0:
			throw_water_bomb()
	
	if on_water_bomb_frenesi:
		water_bomb_frenesi_timer -= delta
		if water_bomb_frenesi_timer <= 0.0:
			on_water_bomb_frenesi = false
			Stats.stop_water_bomb_frenesi()
	
	height_checking_timer -= delta
	if height_checking_timer < 0:
		height_checking_timer = height_checking_cooldown
		Stats.check_height(global_position.y, last_checked_height)
		last_checked_height = global_position.y
	
	if global_position != last_pos:
		InGameUi.update_minimap_pos(global_position - last_pos, global_position.y)
		last_pos = global_position

func stop_impulse_landing() -> void:
	linear_damp = initial_damp
	gravity_scale = initial_gravity_scale
	impulse_landing = false

func start_cleaning_dirty_spot() -> void:
	linear_velocity *= 0.7

func pause() -> void:
	paused = true
	gravity_scale = 0.0
	linear_velocity = Vector2.ZERO

func reset() -> void:
	stun_timer = 0.0
	sprite.material.set_shader_parameter("modulate_color", Color.WHITE)
	on_water_bomb_frenesi = false
	stunned = false
	stun_sprite.visible = false
	impulse_flying = false
	linear_damp = initial_damp
	cleaner.visible = true
	charging_impulse = false
	stun_anim.stop()
	global_position = initial_pos
	last_pos = initial_pos
	InGameUi.reset_minimap_pos(initial_pos)
	swipe_current_cooldown = 0.0
	ready_to_swipe = true
	strength_modifier = Stats.get_strength_modifier()
	cleaner_swipes_left_before_explotion = Stats.cleaner_explotion_times as int
	unpause()

func update_rot_speed(new_rot_speed : float) -> void:
	cleaner_cleaning_rot_speed_modifier = new_rot_speed

func unpause() -> void:
	if !paused:
		return
	waiting_to_unpause = true
	unpaused_timer = time_to_unpause

func raise_cleaner_speed_level(new_speed_modifier : float, new_speed_level : int) -> void:
	swipe_modified_cooldown = swipe_base_cooldown / new_speed_modifier
	cleaner.set_cleaner_speed_sprite(new_speed_level)

func raise_cleaner_width_level(new_width_level : int) -> void:
	cleaner.set_width(new_width_level)

func unlock_cleaner_explotions() -> void:
	cleaner_explotions_unlocked = true

func throw_water_bomb() -> void:
	var spawned_bomb = Stats.water_bomb_prefab.instantiate()
	spawned_bomb.global_position = global_position
	add_sibling(spawned_bomb)
	spawned_bomb.initialize()
	pasive_water_bomb_timer += Stats.water_bomb_cd_on_frenesi if on_water_bomb_frenesi else randf_range(0.5, Stats.pasive_water_bomb_max_cd)

func unlock_pasive_water_bomb() -> void:
	pasive_water_bomb_unlocked = true

func on_water_bomb_frenesi_started() -> void:
	on_water_bomb_frenesi = true
	water_bomb_frenesi_timer = Stats.water_bomb_frenesi_time
	pasive_water_bomb_timer = 0.0
	throw_water_bomb()

func stun(stun_time : float) -> void:
	var stun_resistance = Stats.stun_resistance
	if stun_resistance >= 1.0:
		return
	stun_time *= (1.0 - stun_resistance)
	if stun_timer < stun_time:
		if charging_impulse:
			charging_impulse = false
			cleaner.visible = true
			gravity_scale = initial_gravity_scale
		stun_timer = stun_time
		stunned = true
		stun_sprite.visible = true
		charging_impulse = false
		gravity_scale = initial_gravity_scale
		stun_sprite.flip_v = sprite.flip_v
		stun_anim.play("StunAnim")

func _on_stop_lunge_animation_finished(anim_name: StringName) -> void:
	if anim_name == lunge_end_anim_name:
		ready_to_swipe = true

func unlock_super_impulse() -> void:
	super_impulse_unlocked = true
