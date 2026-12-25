@tool
extends Node3D
class_name RubiksCube

@export_group("Rubik's cube")
@export var base_color: Color
@export_range(2, 10, 1) var cube_size: int = 3

@export_group("Facelets")
@export_range(0.0, 0.33) var thickness: float = 0.05
@export_range(0.0, 0.2) var width: float = 0.3
@export var color1: Color
@export var color2: Color
@export var color3: Color
@export var color4: Color
@export var color5: Color
@export var color6: Color

signal cube_ready() ## emits when the [code]RubiksCube[code] is fully built and ready to use

## object which holds all [code]cubelets[/code] and their [code]facelet[/code] children as
## [code]corner[/code], [code]edge[/code] and [code]mid[/code] pieces 
var cubelets := Cubelets.new()

## array of all [code]cubelets[/code] and their [code]facelet[/code] children
var cubelets_arr: Array[Cubelet] = []
#var mid_cubelets := {
	#left = Cubelet,
	#right = Cubelet,
	#up = Cubelet,
	#down = Cubelet,
	#front = Cubelet,
	#back = Cubelet,
#}

## holds the 6 colors of a rubik's cube which are selected in the editor and placed into this Array
var colors: Array[Color] = []
## holds all the [code]facelets[/code] and assigns each their respective material and consequentially
## their color which are taken fron the [code]colors[/code] Array 
var faces: Array[Array] = [[], [], [], [], [], []]

func _ready() -> void:
	# Populate colors here so the exported inspector values are read correctly
	colors = [color1, color2, color3, color4, color5, color6]
	
	create_rubiks_cube(base_color, cube_size)
	_apply_face_colors()
	
	cube_ready.emit()

func create_rubiks_cube(color: Color, size: int) -> void:
	var displacement := 1.0 / size
	var mesh := BoxMesh.new()
	mesh.size = Vector3(displacement, displacement, displacement)
	
	for x in range(size):
		for y in range(size):
			for z in range(size):
				# Skips the middle cubelet (and all internal pieces to save performance)
				var is_internal := (x > 0 and x < size - 1) and (y > 0 and y < size - 1) and (z > 0 and z < size - 1)
				if is_internal:
					continue
				
				# create cubelet
				var half_last_pos := (size - 1) * displacement / 2
				var cubelet_pos := Vector3(
					x * displacement - half_last_pos, 
					y * displacement - half_last_pos, 
					z * displacement - half_last_pos
				)
				var cubelet := create_cubelet(cubelet_pos, mesh, color)
				# create and place facelets
				var cubelet_index: Vector3i = Vector3i(x,y,z)
				create_facelets(cubelet, width, thickness, cubelet_index, size, displacement)
				_fill_cubelets_dict(cubelet, cubelet_index)
				
				# place cubelet
				add_child(cubelet)
	
	# this is assuming we are never adding a center cubelet (it's useless right?)
	#mid_cubelets.left = cubelets_arr[4]
	#mid_cubelets.down = cubelets_arr[10]
	#mid_cubelets.back = cubelets_arr[12]
	#mid_cubelets.front = cubelets_arr[13]
	#mid_cubelets.up = cubelets_arr[15]
	#mid_cubelets.right = cubelets_arr[21]

func create_cubelet(pos: Vector3, mesh: BoxMesh, color: Color) -> Cubelet:
	var cubelet := Cubelet.new()
	cubelet.mesh = mesh
	cubelet.position = pos
	
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	cubelet.material_override = material
	return cubelet

func create_facelets(cubelet: Cubelet, face_width: float, face_thickness: float, cubelet_index: Vector3i, size: int, displacement: float) -> void:
	# X-axis facelet
	if cubelet_index.x == 0 or cubelet_index.x == size - 1:
		var facelet1 := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(face_thickness, face_width, face_width)
		var x_pos := -displacement / 2.0 if cubelet_index.x == 0 else displacement / 2.0
		var pos := Vector3(x_pos, 0, 0)
		
		_configure_facelet(facelet1, mesh, cubelet, pos)
		
		if cubelet_index.x == 0:
			faces[0].append(facelet1) # face1
		else:
			faces[1].append(facelet1) # face2
		
	# Y-axis facelet
	if cubelet_index.y == 0 or cubelet_index.y == size - 1:
		var facelet2 := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(face_width, face_thickness, face_width)
		var y_pos := -displacement / 2.0 if cubelet_index.y == 0 else displacement / 2.0
		var pos := Vector3(0, y_pos, 0)
		
		_configure_facelet(facelet2, mesh, cubelet, pos)
		
		if cubelet_index.y == 0:
			faces[2].append(facelet2) # face3
		else:
			faces[3].append(facelet2) # face4
		
	# Z-axis facelet
	if cubelet_index.z == 0 or cubelet_index.z == size - 1:
		var facelet3 := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(face_width, face_width, face_thickness)
		var z_pos := -displacement / 2.0 if cubelet_index.z == 0 else displacement / 2.0
		var pos := Vector3(0, 0, z_pos)
		
		_configure_facelet(facelet3, mesh, cubelet, pos)
		
		if cubelet_index.z == 0:
			faces[4].append(facelet3) # face5
		else:
			faces[5].append(facelet3) # face6

func _configure_facelet(facelet: MeshInstance3D, mesh: BoxMesh, cubelet: Cubelet, pos: Vector3) -> void:
	facelet.position = pos
	facelet.mesh = mesh
	cubelet.add_child(facelet)

func _apply_face_colors() -> void:
	for i in range(faces.size()):
		var material := StandardMaterial3D.new()
		material.albedo_color = colors[i]
		
		for facelet in faces[i]:
			# material_override ensures the color renders cleanly on the facelet
			facelet.material_override = material

func _fill_cubelets_dict(cubelet: Cubelet, _pos: Vector3i) -> void:
	# first fill the appropriate cubelets dictionary entry
	var count := cubelet.get_child_count()
	
	var red_mat := StandardMaterial3D.new()
	red_mat.albedo_color = Color.RED
	
	var pink_mat := StandardMaterial3D.new()
	pink_mat.albedo_color = Color.HOT_PINK
	
	var blue_mat := StandardMaterial3D.new()
	blue_mat.albedo_color = Color.BLUE
	
	match count:
		1: 
			cubelets.mid.append(cubelet)
			cubelet.material_override = blue_mat
		2: 
			cubelets.edge.append(cubelet)
			cubelet.material_override = pink_mat
		3:
			cubelets.corner.append(cubelet)
			cubelet.material_override = red_mat
	
	# also place all cubelets into this one array for convenience
	cubelets_arr.append(cubelet)
