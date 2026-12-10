extends Sprite2D

var image_size : Vector2i
@export var collision : CollisionShape2D
var body_inside : Array[Node2D]
var image : Image
var initialImage : Image
@export var textureForMask : Texture2D
var imageToPutOver : Image
var imageToPutOverMask : Image
var super_pixels_interval : Vector2i 
var super_pixels_state : Array[bool]
var super_pixels_cleaned : int = 0
var min_super_pixels_to_clear : int
@export var amount_of_window_before_fullclean : float
var super_pixels_per_side : Vector2i
var cleaned = false
@export var window : WindowParent
var has_spot_on : bool = false

class limit:
	var pos : Vector2
	var dot : float

var aux_limits : Array[limit]

func _ready() -> void:
	image_size = Stats.window_size
	aux_limits.resize(4)
	for i in aux_limits.size():
		aux_limits[i] = limit.new()
	super_pixels_cleaned = 0
	super_pixels_state.resize(super_pixels_per_side.x * super_pixels_per_side.y)
	super_pixels_interval = image_size / super_pixels_per_side
	texture = ImageTexture.create_from_image(Image.create_empty(image_size.x,image_size.y,false, Image.FORMAT_RGBA8))
	imageToPutOver = textureForMask.get_image()
	imageToPutOver.resize(image_size.x, image_size.y, 0) #usar 0 interpolation porque sino se destruye la calidad
	image = texture.get_image()
	image.blend_rect(imageToPutOver, Rect2i(0,0,image_size.x,image_size.y),Vector2i(0,0))
	#image.fill(Color.SADDLE_BROWN)
	texture.set_image(image)
	collision.scale = Vector2(image_size.x / 20.0, image_size.y /20.0)

func initialize(new_super_pixels_per_side : Vector2i, new_min_super_pixels_to_clear : int) -> void:
	super_pixels_per_side = new_super_pixels_per_side
	set_min_super_pixels_to_clear(new_min_super_pixels_to_clear)

func set_min_super_pixels_to_clear(new_min_super_pixels_to_clear : int) -> void:
	min_super_pixels_to_clear = new_min_super_pixels_to_clear

func _paint_texture(pos: Vector2, body : Node2D) -> void:
	var mediatrix_data : Cleaner.mediatrix_data = body.get_mediatrix_data()
	var up = Vector2 (mediatrix_data.up.x, mediatrix_data.up.y) #? porque los rearmo
	var down = Vector2 (mediatrix_data.down.x, mediatrix_data.down.y)
	var right = Vector2 (mediatrix_data.right.x, mediatrix_data.right.y)
	var left = Vector2 (mediatrix_data.left.x, mediatrix_data.left.y)
	
	var up_limit = pos - up / 2.0
	var down_limit = pos - down / 2.0
	var right_limit = pos - right / 2.0
	var left_limit = pos - left / 2.0
	#ESTO PODRIA SER 2 ESQUINAS EN VEZ DE 4 LADOS
	
	var pos_test : Vector2 = body.curr_pos - global_position - offset + get_rect().size/2.0
	var poss_test : Vector2 = body.global_position - global_position - offset + get_rect().size/2.0
	var last_pos : Vector2 = body.last_pos - global_position - offset + get_rect().size/2.0 #puede ponerse en una variable en el cleaner probly
	var pos_frame_delta = (pos - last_pos).normalized()
	
	var limit1_options : Array[limit]
	var limit2_options : Array[limit]
	
	var limit1_curr : Vector2
	var limit2_curr : Vector2
	var limit1_prev : Vector2
	var limit2_prev : Vector2
	
	var dir1 : Vector2
	var dir2 : Vector2
	var dir3 : Vector2
	var dir4 : Vector2
	
	var curr_mediatrix0 : Vector2
	var curr_mediatrix1 : Vector2
	var curr_mediatrix2 : Vector2
	var curr_mediatrix3 : Vector2
	
	
	if !body.first_frame_cleaning and pos != last_pos:
		var side_checker_dir = (pos - last_pos).normalized()
		side_checker_dir = Vector2(side_checker_dir.y, -side_checker_dir.x)
		
		aux_limits[0].pos = pos + mediatrix_data.cornerH1V1
		aux_limits[1].pos = pos + mediatrix_data.cornerH1V2
		aux_limits[2].pos = pos + mediatrix_data.cornerH2V1
		aux_limits[3].pos = pos + mediatrix_data.cornerH2V2
		curr_mediatrix0 = aux_limits[0].pos
		curr_mediatrix1 = aux_limits[1].pos
		curr_mediatrix2 = aux_limits[2].pos
		curr_mediatrix3 = aux_limits[3].pos
		
		
		#image.fill_rect(Rect2i(aux_limits[0].pos, super_pixels_interval), Color.DEEP_PINK)
		#image.fill_rect(Rect2i(aux_limits[1].pos, super_pixels_interval), Color.DEEP_PINK)
		#image.fill_rect(Rect2i(aux_limits[2].pos, super_pixels_interval), Color.DEEP_PINK)
		#image.fill_rect(Rect2i(aux_limits[3].pos, super_pixels_interval), Color.DEEP_PINK)
		
		
		for i in aux_limits.size(): #ASEGURARSE DE QUE HAYAN 2 COSAS EN CADA LIMITE
			aux_limits[i].dot = pos_frame_delta.dot(aux_limits[i].pos - last_pos)
			if is_point_in_front(aux_limits[i].pos, side_checker_dir, last_pos):
				limit1_options.append(aux_limits[i])
			else:
				limit2_options.append(aux_limits[i])
		
		limit1_curr = limit1_options[0].pos if limit1_options[0].dot < limit1_options[1].dot else limit1_options[1].pos #probablemente peligroso, hacer safe
		limit2_curr = limit2_options[0].pos if limit2_options[0].dot < limit2_options[1].dot else limit2_options[1].pos
		
		#print("limit curr 1", limit1_curr)
		#print("limit curr 2", limit2_curr)
		
		limit1_options.clear()
		limit2_options.clear()
		
		pos_frame_delta = -pos_frame_delta
		aux_limits[0].pos = last_pos + mediatrix_data.last_cornerH1V1
		aux_limits[1].pos = last_pos + mediatrix_data.last_cornerH1V2
		aux_limits[2].pos = last_pos + mediatrix_data.last_cornerH2V1
		aux_limits[3].pos = last_pos + mediatrix_data.last_cornerH2V2
		
		for i in aux_limits.size(): #ASEGURARSE DE QUE HAYAN 2 COSAS EN CADA LIMITE
			aux_limits[i].dot = pos_frame_delta.dot(aux_limits[i].pos - pos)
			if is_point_in_front(aux_limits[i].pos, side_checker_dir, pos): #deberia ser lo mismo last_pos y pos porque estan en la misma linea
				limit1_options.append(aux_limits[i])
			else:
				limit2_options.append(aux_limits[i])
		
		limit1_prev = limit1_options[0].pos if limit1_options[0].dot < limit1_options[1].dot else limit1_options[1].pos
		limit2_prev = limit2_options[0].pos if limit2_options[0].dot < limit2_options[1].dot else limit2_options[1].pos
		
		#print("limit prev 1", limit1_prev)
		#print("limit prev 2", limit2_prev)
		#print("-")
		
		dir1 = (limit1_curr - limit1_prev).normalized()
		dir1 = Vector2(-dir1.y, dir1.x)
		dir2 = (limit2_curr - limit2_prev).normalized()
		dir2 = Vector2(dir2.y, -dir2.x)
		dir3 = (limit1_curr - limit2_curr).normalized()
		dir3 = Vector2(-dir3.y, dir3.x)
		dir4 = (limit1_prev - limit2_prev).normalized()
		dir4 = Vector2(dir4.y, -dir4.x)
		if (pos_frame_delta.dot(dir3) < 0): #necesario o podria invertirlos de una? minimo que empiecen al reves e invertir la condicion
			dir3 = -dir3
			dir4 = -dir4
		#print("dir 1", dir1)
		#print("dir 2", dir2)
		#print("dir 3", dir3)
		#print("dir 4", dir4)
		
		#image.fill_rect(Rect2i(limit1_curr, super_pixels_interval), Color.YELLOW)
		#image.fill_rect(Rect2i(limit2_curr, super_pixels_interval), Color.YELLOW)
		#image.fill_rect(Rect2i(limit1_prev, super_pixels_interval), Color.GREEN)
		#image.fill_rect(Rect2i(limit2_prev, super_pixels_interval), Color.GREEN)
		#image.fill_rect(Rect2i(pos, super_pixels_interval), Color.YELLOW)
		#image.fill_rect(Rect2i(last_pos, super_pixels_interval), Color.GREEN)
		
	for columna in super_pixels_per_side.y:
		for fila in super_pixels_per_side.x:
			var super_pixel_num = columna * super_pixels_per_side.x + fila
			if super_pixels_state[super_pixel_num] == true:
				continue
			if is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y),up, up_limit) && \
			is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y),down, down_limit) && \
			is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y), right, right_limit) && \
			is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y), left, left_limit):
				image.fill_rect(Rect2i(fila * super_pixels_interval.x, columna * super_pixels_interval.y,super_pixels_interval.x,super_pixels_interval.y), Color.TRANSPARENT)
				super_pixels_state.set(super_pixel_num, true)
				super_pixels_cleaned += 1
				if try_clean_window():
					return
				continue
			
			if body.first_frame_cleaning or pos == last_pos:
				continue
			
			#ACA CAMBIAR LOS LIMITES SEGUN LA DIR, EL LADO DE ENFRENTE DEL FRAME PASADO Y EL DE ATRAS DEL ACTUAL
			if is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y), dir3, limit1_curr) && \
				is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y), dir4, limit1_prev) && \
				is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y), dir1, limit1_prev) && \
				is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y), dir2, limit2_prev):
					image.fill_rect(Rect2i(fila * super_pixels_interval.x, columna * super_pixels_interval.y,super_pixels_interval.x,super_pixels_interval.y), Color.TRANSPARENT)
					super_pixels_state.set(super_pixel_num, true)
					super_pixels_cleaned += 1
					if try_clean_window():
						return
	texture.update(image)#cambiar para que sea una vez por frame?

func is_point_in_front(point : Vector2, dir : Vector2, orig : Vector2) -> bool:
	return dir.dot((point - orig).normalized()) > 0

func try_clean_window() -> bool:
	if !has_spot_on && super_pixels_cleaned > min_super_pixels_to_clear:
		image.fill(Color.TRANSPARENT)
		cleaned = true
		window.on_window_cleaned()
		texture.update(image)
		return true
	else:
		return false

func on_spot_removed() -> void:
	has_spot_on = false
	try_clean_window()

func clean_from_distance(point : Vector2, range : float) -> void:
	var pos : Vector2
	for columna in super_pixels_per_side.y:
		for fila in super_pixels_per_side.x:
			var super_pixel_num = columna * super_pixels_per_side.x + fila
			if super_pixels_state[super_pixel_num] == true:
				continue
			pos = Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y)
			if (pos - point).length() < range:
				image.fill_rect(Rect2i(fila * super_pixels_interval.x, columna * super_pixels_interval.y,super_pixels_interval.x,super_pixels_interval.y), Color.TRANSPARENT)
				super_pixels_state.set(super_pixel_num, true)
				super_pixels_cleaned += 1
				if try_clean_window():
					return
	texture.update(image) #cambiar para que sea una vez por frame?

func clean_truncated_cone(pos: Vector2, mediatrix_data : Explosive_cone.cone_mediatrix_data) -> void:
	
	var up = mediatrix_data.up
	var down = mediatrix_data.down
	var right = mediatrix_data.right
	var left = mediatrix_data.left
	
	var up_limit = pos + up
	var down_limit = pos + down
	var right_limit = pos + right + up
	var left_limit = pos + left + up
	
	print("Rotated diagonal_dir", mediatrix_data.right_diagonal_dir)
	print("right", mediatrix_data.right)
	print("left", mediatrix_data.left)
	print("up", mediatrix_data.up)
	print("down", mediatrix_data.down)
	print("right_limit", right_limit)
	print("left_limit", left_limit)
	print("up_limit", up_limit)
	print("down_limit", down_limit)
	
	for columna in super_pixels_per_side.y:
		for fila in super_pixels_per_side.x:
			var super_pixel_num = columna * super_pixels_per_side.x + fila
			if super_pixels_state[super_pixel_num] == true:
				continue
			if is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y),down, left_limit) && \
			is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y),up, down_limit) && \
			is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y), mediatrix_data.right_diagonal_dir, right_limit) && \
			is_point_in_front(Vector2(fila * super_pixels_interval.x, columna * super_pixels_interval.y), mediatrix_data.left_diagonal_dir, left_limit):
				image.fill_rect(Rect2i(fila * super_pixels_interval.x, columna * super_pixels_interval.y,super_pixels_interval.x,super_pixels_interval.y), Color.TRANSPARENT)
				super_pixels_state.set(super_pixel_num, true)
				super_pixels_cleaned += 1
				if try_clean_window():
					return
		if cleaned:
			break
		
	texture.update(image)#cambiar para que sea una vez por frame?

func _process(delta: float) -> void:
	if cleaned:
		return
	for i in body_inside:
		if i.cleaning == true:
			var pos = i.global_position - global_position - offset + get_rect().size/2.0 #usar center position en vez de i.globalposition
			_paint_texture(pos, i)

func _on_area_2d_area_entered(area: Area2D) -> void:
	if cleaned:
		return
	if area.is_in_group("Cleaner"):
		body_inside.append(area)
	if area.is_in_group("Explotion"):
		clean_from_distance(area.global_position - global_position - offset + get_rect().size/2.0, area.get_range())
	if area.is_in_group("ConeExplotion"):
		if area.collider.disabled != true:
			clean_truncated_cone(area.get_center_pos() - global_position - offset + get_rect().size/2.0, area.get_mediatrix_data())

func _on_area_2d_area_exited(area: Area2D) -> void:
	if cleaned:
		return
	if area.is_in_group("Cleaner"):
		body_inside.remove_at(body_inside.find(area))
