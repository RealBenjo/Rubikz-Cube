## this class holds all important cubelets and their exact positioning
class_name Cubelets

var corner: Array[MeshInstance3D] = [] ## Only the 8 corner cubelets are stored here.[br] (all cubes ever only have 8 corners)
var edge: Array[MeshInstance3D] = [] ## Only the cubelets in between 2 corners are stored here.[br] For a 3x3x3 cube this would hold 12 cubelets
var mid: Array[MeshInstance3D] = [] ## All the cubelets that are left are stored here.[br] for a 3x3x3 cube this would hold 6 cubelets
