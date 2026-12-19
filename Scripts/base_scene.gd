class_name BaseScene
extends Node

var loading_screen_res : PackedScene = preload("res://Scenes/loading_screen.tscn")
var loading_screen : LoadingScreen
var menu_scene : Node
static var instance : BaseScene

func _ready() -> void:
	if instance != null:
		queue_free()
		return
	else:
		instance = self
	var menu_scene_res = load("res://Scenes/main_menu.tscn")
	menu_scene = menu_scene_res.instantiate()
	add_child(menu_scene)

func load_game_scene() -> void:
	menu_scene.queue_free()
	loading_screen = loading_screen_res.instantiate()
	loading_screen.load_resource("res://Scenes/game.tscn")
	loading_screen.on_load_completed.connect(on_scene_loaded)
	add_child(loading_screen)

func on_scene_loaded(res_loaded : Resource) -> void:
	var res_instantiated = res_loaded.instantiate()
	add_child(res_instantiated)
	#probablemente despues quiera guardarme este nodo para borrarlo cuando salga de la game scene
	if loading_screen:
		loading_screen.queue_free()
