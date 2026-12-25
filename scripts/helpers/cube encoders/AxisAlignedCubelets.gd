extends Node
## stores all of X layers of the rubik's cube.[br]
## So basically layer [code]x[1][/code] in a 3x3x3 cube would hold these [code]Cubelets[/code]:
## 0, 1, 2, 3, 4, 5, 6, 7, 8 in this exact order.[br]
## layer [code]z[1][/code] would hold these [code]Cubelets[/code]:
## 0, 9, 17, 3, 12, 20, 6, 14, 23 in this exact order.
class_name AxisAlignedCubelets

## refer to the actual class for info about this variable.
var x: Array[Array] = []
## refer to the actual class for info about this variable.
var y: Array[Array] = []
## refer to the actual class for info about this variable.
var z: Array[Array] = []
