extends Node3D
class_name DroneController

@export var acceleration := 15.0
@export var max_speed := 24.0
@export var drag := 0.985
@export var turn_speed := 1.65
@export var tilt_speed := 1.9
@export var gravity := 5.5

var velocity := Vector3.ZERO
var throttle := 0.0
var yaw_input := 0.0
var pitch_input := 0.0
var roll_input := 0.0
var crashed := false
var visual: Node3D
var propellers: Array[MeshInstance3D] = []
var camera_fpv: Camera3D
var camera_external: Camera3D
var external_view := false

func _ready() -> void:
	_build_visual()
	_build_cameras()

func _build_visual() -> void:
	visual = Node3D.new()
	add_child(visual)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.72, 0.18, 0.9)
	body.mesh = body_mesh
	body.position.y = 0.05
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.12, 0.16, 0.2)
	body_mat.metallic = 0.55
	body_mat.roughness = 0.35
	body.material_override = body_mat
	visual.add_child(body)

	var accent := StandardMaterial3D.new()
	accent.albedo_color = Color(0.35, 0.82, 0.95)
	accent.emission_enabled = true
	accent.emission = Color(0.08, 0.28, 0.4)
	for side_x in [-1.0, 1.0]:
		for side_z in [-1.0, 1.0]:
			var arm := MeshInstance3D.new()
			var arm_mesh := BoxMesh.new()
			arm_mesh.size = Vector3(0.11, 0.09, 0.95)
			arm.mesh = arm_mesh
			arm.position = Vector3(side_x * 0.34, 0.0, side_z * 0.32)
			arm.rotation.y = side_x * side_z * 0.42
			arm.material_override = accent
			visual.add_child(arm)

			var motor := MeshInstance3D.new()
			var motor_mesh := CylinderMesh.new()
			motor_mesh.top_radius = 0.12
			motor_mesh.bottom_radius = 0.12
			motor_mesh.height = 0.12
			motor.mesh = motor_mesh
			motor.position = Vector3(side_x * 0.62, 0.13, side_z * 0.62)
			motor.material_override = body_mat
			visual.add_child(motor)

			var prop := MeshInstance3D.new()
			var prop_mesh := BoxMesh.new()
			prop_mesh.size = Vector3(0.78, 0.025, 0.09)
			prop.mesh = prop_mesh
			prop.position = Vector3(side_x * 0.62, 0.22, side_z * 0.62)
			prop.material_override = accent
			visual.add_child(prop)
			propellers.append(prop)

	var camera_mount := MeshInstance3D.new()
	var mount_mesh := SphereMesh.new()
	mount_mesh.radius = 0.16
	mount_mesh.height = 0.22
	camera_mount.mesh = mount_mesh
	camera_mount.position = Vector3(0, 0.02, -0.43)
	camera_mount.material_override = accent
	visual.add_child(camera_mount)

func _build_cameras() -> void:
	camera_fpv = Camera3D.new()
	camera_fpv.name = "FPVCamera"
	camera_fpv.position = Vector3(0, 0.2, -0.35)
	camera_fpv.rotation.x = deg_to_rad(-5.0)
	camera_fpv.fov = 105.0
	add_child(camera_fpv)
	camera_external = Camera3D.new()
	camera_external.name = "ExternalCamera"
	camera_external.position = Vector3(0, 2.8, 6.5)
	camera_external.fov = 75.0
	add_child(camera_external)
	camera_external.current = false

func set_controls(left_stick: Vector2, right_stick: Vector2) -> void:
	throttle = clamp(0.58 - left_stick.y * 0.42, 0.0, 1.0)
	yaw_input = left_stick.x
	pitch_input = right_stick.y
	roll_input = right_stick.x

func _physics_process(delta: float) -> void:
	if crashed:
		return
	var keyboard_throttle := Input.get_action_strength("ui_up") - Input.get_action_strength("ui_down")
	var keyboard_yaw := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	if abs(keyboard_throttle) > 0.01:
		throttle = clamp(throttle + keyboard_throttle * delta * 0.45, 0.0, 1.0)
	if abs(keyboard_yaw) > 0.01:
		yaw_input = keyboard_yaw

	rotation.y += yaw_input * turn_speed * delta
	var target_tilt := Vector3(-pitch_input * 0.48, 0.0, -roll_input * 0.48)
	visual.rotation.x = lerp_angle(visual.rotation.x, target_tilt.x, tilt_speed * delta)
	visual.rotation.z = lerp_angle(visual.rotation.z, target_tilt.z, tilt_speed * delta)

	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var lift := throttle * acceleration
	velocity += Vector3.UP * (lift - gravity) * delta
	velocity += forward * (-pitch_input * acceleration * 0.72) * delta
	velocity += right * (roll_input * acceleration * 0.58) * delta
	velocity *= pow(drag, delta * 60.0)
	if velocity.length() > max_speed:
		velocity = velocity.normalized() * max_speed
	global_position += velocity * delta

	if global_position.y < 0.65:
		global_position.y = 0.65
		velocity.y = maxf(velocity.y, 0.0)
		if throttle < 0.08 and velocity.length() > 5.0:
			crashed = true

	for prop in propellers:
		prop.rotate_y(delta * (18.0 + throttle * 45.0))

	if external_view:
		camera_external.global_position = global_position + global_transform.basis * Vector3(0, 2.8, 6.5)
		camera_external.look_at(global_position, Vector3.UP)

func toggle_camera() -> void:
	external_view = not external_view
	camera_fpv.current = not external_view
	camera_external.current = external_view

func reset_flight() -> void:
	global_position = Vector3(0, 5, 0)
	rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	throttle = 0.58
	crashed = false
	camera_fpv.current = not external_view
	camera_external.current = external_view
