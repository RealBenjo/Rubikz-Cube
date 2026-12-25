extends Node
class_name CubeMover

@export var rubiks_cube: RubiksCube
@export_group("Visuals")
@export_range(0.0, 1.0) var rotation_speed := 0.5
@export_group("Function")
## Codes are as follows:
## [code]X[/code],
## [code]Y[/code],
## [code]Z[/code],
## [code]x[/code],
## [code]y[/code],
## [code]z[/code],
## followed by any number that is greater than [code]0[/code].[br]
## Uppercase letters mean clockwise rotation of a row and lowercase letters mean counter clockwise rotation.[br]
## As an example, for a [code]3x3x3[/code] cube a valid code would be: [code]X1y1Z2x1[/code] which consists of exactly [code]4[/code] moves.
@export var move_code: String

@onready var rotation_node: Node3D = $"../RotationNode"

var can_move := true

func _on_rubiks_cube_cube_ready() -> void:
	execute_move_code(move_code)


func execute_move_code(move: String) -> void:
	if not can_move:
		print("can't move right now")
		return
	
	can_move = false
	
	# Parse moves using RegEx (matches letters X, Y, Z (case-insensitive) followed by digits)
	var regex := RegEx.new()
	regex.compile("([XYZxyz])(\\d+)")
	var matches := regex.search_all(move)
	
	if matches.is_empty():
		can_move = true
		return
	
	# Execute each matched move sequentially in the string (e.g., X1, y4, Z2)
	for mtch in matches:
		var letter: String = mtch.get_string(1)
		var layer_index: int = mtch.get_string(2).to_int()
		
		var axis: String = letter.to_lower()
		var is_clockwise: bool = (letter == letter.to_upper())
		
		await rotate_layer_generalized(rotation_node, axis, layer_index, is_clockwise, rotation_speed)
		
	can_move = true


# Generalized helper function supporting any NxNxN cube size with absolute rotation directions
func rotate_layer_generalized(pivot: Node3D, axis: String, layer_index: int, is_clockwise: bool, speed: float) -> void:
	# 1. Dynamically gather and sort all unique coordinate positions along this axis
	var unique_coords: Array[float] = []
	for cubelet in rubiks_cube.cubelets_arr:
		var val := cubelet.global_position[axis] - rubiks_cube.global_position[axis]
		var found := false
		for c in unique_coords:
			if is_equal_approx(c, val):
				found = true
				break
		if not found:
			unique_coords.append(val)
	unique_coords.sort()
	
	# Validate layer index (1-based: 1 is lowest/min, N is highest/max)
	if layer_index < 1 or layer_index > unique_coords.size():
		print("Layer index out of range: ", layer_index)
		return
		
	var target_coord := unique_coords[layer_index - 1]
	
	# 2. Reparent all cubelets matching this layer coordinate
	for cubelet in rubiks_cube.cubelets_arr:
		var val := cubelet.global_position[axis] - rubiks_cube.global_position[axis]
		if is_equal_approx(val, target_coord) and cubelet != pivot:
			cubelet.reparent(pivot)
	
	# 3. Calculate rotation angle and absolute direction sign (independent of layer position)
	var angle := PI / 2.0
	var sign_multiplier := 1.0 if is_clockwise else -1.0
		
	var target_rot: float = pivot.rotation[axis] + (angle * sign_multiplier)
	
	# 4. Smoothly tween the rotation
	var tween := get_tree().create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(pivot, "rotation:" + axis, target_rot, speed)
	
	await tween.finished
	
	# 5. Cleanup hierarchy and reset pivot rotation
	for cubelet in rubiks_cube.cubelets_arr:
		if cubelet.get_parent() == pivot:
			cubelet.reparent(rubiks_cube)
			
	pivot.rotation = Vector3.ZERO
