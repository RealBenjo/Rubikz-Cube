extends MeshInstance3D
class_name Cubelet

const MIN_ROTATION := 0
const MAX_ROTATION := 2

## This tracks the rotation of a [code]Cubelet[/code].[br]
## The value is constrained between [code]0[/code] and [code]2[/code] as there are only [code]3[/code] possible
## rotations of a [code]Cubelet[/code]
## For example, this does not matter for a [code]mid[/code]
## piece at all, as it cannot be rotated (they only have 1 facelet). But if a Cubelets is an [code]edge[/code] or
## [code]corner[/code] piece this is important.
var rotation_count: int = 0:
	set(new_rotation):
		clamp(new_rotation, MIN_ROTATION, MAX_ROTATION)
		rotation_count = new_rotation
