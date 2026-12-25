extends Node3D
class_name RotatorCamera

@onready var helper: Node3D = $Helper
@onready var camera: Camera3D = $Helper/Camera3D

@export_range(0.001, 0.1) var mouse_sensitivity: float = 0.005  # Adjusted for event.relative scale

var fourth_rad := PI * 0.5

var zoom_amount := 0.2
var default_camera_zoom := 1.5
var speed := 0.2
var cam_zoom := {
	min = 1.2,
	max = 3.0
}

var zoom_tween: Tween

func _ready() -> void:
	camera.position.z = default_camera_zoom

func _input(event: InputEvent) -> void:
	# Smooth Zoom In
	if Input.is_action_just_pressed("zoom_in"):
		var target_z = clamp(camera.position.z - zoom_amount, cam_zoom.min, cam_zoom.max)
		if target_z != camera.position.z:
			if zoom_tween and zoom_tween.is_valid():
				zoom_tween.kill()
			zoom_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			zoom_tween.tween_property(camera, "position:z", target_z, speed)
	
	# Smooth Zoom Out
	elif Input.is_action_just_pressed("zoom_out"):
		var target_z = clamp(camera.position.z + zoom_amount, cam_zoom.min, cam_zoom.max)
		if target_z != camera.position.z:
			if zoom_tween and zoom_tween.is_valid():
				zoom_tween.kill()
			zoom_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			zoom_tween.tween_property(camera, "position:z", target_z, speed)
	
	# Instant Camera Rotation using event.relative
	if event is InputEventMouseMotion and Input.is_action_pressed("rotate_cam"):
		var rotation_delta: Vector2 = event.relative * mouse_sensitivity
		
		# Rotate the camera
		rotation.y -= rotation_delta.x
		helper.rotation.x -= rotation_delta.y
		
		# Clamp vertical rotation cleanly
		helper.rotation.x = clamp(helper.rotation.x, -fourth_rad, fourth_rad)
