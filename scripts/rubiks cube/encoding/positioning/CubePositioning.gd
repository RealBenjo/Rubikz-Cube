extends Node
class_name CubePositioning

@export var rubiks_cube: RubiksCube

var arrays: Array[Array] = [[], [], []]


#func _ready() -> void:
	#arrays = sort_cubelet_axis(rubiks_cube.cubelets_arr)
#
#func sort_cubelet_axis(all_cubelets: Array) -> Array:
	#return all_cubelets
