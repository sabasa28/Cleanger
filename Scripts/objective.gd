class_name objective
extends Resource

@export var text : String
@export var condition : objective_manager.possible_objectives #HACER DICTIONARIO DE OBJ + FUNCTION?
@export var coins_to_award : int ##Only for MINOR objs
@export var upgrade_to_unlock : String ##Only for MAYOR objs, only cosmetic
var function : Callable
var check_instacomplete_function : Callable
var completed : bool = false
var signal_ref : Signal
