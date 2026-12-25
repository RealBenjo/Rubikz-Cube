extends Control
class_name CubeUserInput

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
signal move_code(move: String)

var is_alt_move := false

func _input(_event: InputEvent) -> void:
	if Input.is_action_pressed("alt_move"):
		is_alt_move = true
	else:
		is_alt_move = false

func _on_left_pressed() -> void:
	if is_alt_move:
		move_code.emit(Globals.code.left_alt)
	else:
		move_code.emit(Globals.code.left)


func _on_right_pressed() -> void:
	if is_alt_move:
		move_code.emit(Globals.code.right_alt)
	else:
		move_code.emit(Globals.code.right)


func _on_up_pressed() -> void:
	if is_alt_move:
		move_code.emit(Globals.code.up_alt)
	else:
		move_code.emit(Globals.code.up)


func _on_down_pressed() -> void:
	if is_alt_move:
		move_code.emit(Globals.code.down_alt)
	else:
		move_code.emit(Globals.code.down)


func _on_front_pressed() -> void:
	if is_alt_move:
		move_code.emit(Globals.code.front_alt)
	else:
		move_code.emit(Globals.code.front)


func _on_back_pressed() -> void:
	if is_alt_move:
		move_code.emit(Globals.code.back_alt)
	else:
		move_code.emit(Globals.code.back)
