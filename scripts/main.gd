extends Node3D

const DroneControllerScript = preload("res://scripts/drone_controller.gd")
const TouchControlsScript = preload("res://scripts/touch_controls.gd")

var world_root: Node3D
var drone: Node3D
var touch_controls: Control
var hud_layer: CanvasLayer
var menu_layer: CanvasLayer
var thermal_rect: ColorRect
var hud_info: Label
var signal_overlay: Control
var selected_map := 0
var selected_drone := 0
var thermal_enabled := false
var signal_shown := false
var checkpoints: Array = []
var next_checkpoint := 0
var score := 0
var pause_button: Button

func _ready() -> void:
	_build_menu()

func _physics_process(_delta: float) -> void:
	if drone == null or not is_instance_valid(drone):
		return
	if touch_controls != null:
		drone.set_controls(touch_controls.left_stick, touch_controls.right_stick)
	if drone.crashed and not signal_shown:
		_show_signal_loss()
	_update_hud()

func _build_menu() -> void:
	_clear_children()
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(root)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.035, 0.055, 0.075, 1.0)
	root.add_child(backdrop)

	var glow := ColorRect.new()
	glow.position = Vector2(0, 0)
	glow.size = Vector2(520, 720)
	glow.color = Color(0.08, 0.22, 0.29, 0.38)
	root.add_child(glow)

	var panel := PanelContainer.new()
	panel.position = Vector2(58, 52)
	panel.size = Vector2(470, 610)
	root.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)

	var title := Label.new()
	title.text = "FPV  /  FLIGHT LAB"
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.35, 0.84, 0.96))
	column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "ARCADE FLIGHT SIMULATOR"
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.66, 0.75, 0.8))
	column.add_child(subtitle)

	_add_separator(column)
	_add_menu_label(column, "ВЫБОР ДРОНА")
	var drone_option := OptionButton.new()
	drone_option.add_item("Freestyle — универсальный")
	drone_option.add_item("Cinewhoop — плавный")
	drone_option.add_item("Long Range — скоростной")
	drone_option.select(selected_drone)
	drone_option.item_selected.connect(func(index: int): selected_drone = index)
	column.add_child(drone_option)

	_add_menu_label(column, "ТРЕНИРОВОЧНАЯ ЛОКАЦИЯ")
	var map_option := OptionButton.new()
	map_option.add_item("Открытое поле")
	map_option.add_item("Промышленная площадка")
	map_option.add_item("Лесной маршрут")
	map_option.select(selected_map)
	map_option.item_selected.connect(func(index: int): selected_map = index)
	column.add_child(map_option)

	_add_separator(column)
	var start_button := _make_button("НАЧАТЬ ПОЛЁТ", true)
	start_button.pressed.connect(_start_game)
	column.add_child(start_button)

	var settings_button := _make_button("УПРАВЛЕНИЕ И НАСТРОЙКИ", false)
	settings_button.pressed.connect(_show_controls_info)
	column.add_child(settings_button)

	var note := Label.new()
	note.text = "Свободный полёт  •  Контрольные ворота  •  Исследование карт"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", Color(0.62, 0.7, 0.75))
	column.add_child(note)

func _start_game() -> void:
	_clear_children()
	thermal_enabled = false
	signal_shown = false
	score = 0
	next_checkpoint = 0
	_build_world()
	drone = DroneControllerScript.new()
	drone.name = "PlayerDrone"
	world_root.add_child(drone)
	drone.position = Vector3(0, 5, 0)
	if selected_drone == 1:
		drone.acceleration = 12.5
		drone.max_speed = 17.0
	elif selected_drone == 2:
		drone.acceleration = 17.0
		drone.max_speed = 29.0
	else:
		drone.acceleration = 15.0
		drone.max_speed = 24.0
	_build_hud()

func _build_world() -> void:
	world_root = Node3D.new()
	world_root.name = "World"
	add_child(world_root)

	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.3, 0.48)
	sky_material.sky_horizon_color = Color(0.68, 0.77, 0.8)
	sky_material.ground_bottom_color = Color(0.09, 0.12, 0.1)
	sky_material.ground_horizon_color = Color(0.48, 0.54, 0.48)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.65, 0.72, 0.78)
	environment.ambient_light_energy = 0.65
	environment_node.environment = environment
	world_root.add_child(environment_node)

	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-52), deg_to_rad(-28), 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	world_root.add_child(sun)

	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(240, 240)
	ground.mesh = ground_mesh
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.18, 0.29, 0.19) if selected_map != 1 else Color(0.25, 0.28, 0.27)
	ground_material.roughness = 1.0
	ground.material_override = ground_material
	world_root.add_child(ground)

	_build_landmarks()
	_build_checkpoints()

func _build_landmarks() -> void:
	var trunk_mat := _material(Color(0.25, 0.16, 0.1))
	var leaf_mat := _material(Color(0.12, 0.32, 0.19))
	var building_mat := _material(Color(0.36, 0.41, 0.43))
	var roof_mat := _material(Color(0.16, 0.21, 0.25))
	if selected_map == 1:
		for i in range(7):
			var x := -34.0 + float(i) * 11.0
			_make_box(Vector3(x, 4.0, -32.0), Vector3(8, 8, 10), building_mat)
			_make_box(Vector3(x, 8.3, -32.0), Vector3(8.5, 0.6, 10.5), roof_mat)
		for i in range(8):
			_make_box(Vector3(-35.0 + i * 10.0, 1.1, 16.0), Vector3(2.2, 2.2, 2.2), roof_mat)
	elif selected_map == 2:
		for i in range(34):
			var x := sin(float(i) * 2.1) * 34.0
			var z := -55.0 + float(i) * 3.5
			_make_tree(Vector3(x, 0, z), trunk_mat, leaf_mat, 0.8 + float(i % 4) * 0.12)
	else:
		for i in range(20):
			var x := cos(float(i) * 1.7) * 42.0
			var z := -42.0 + float(i) * 5.0
			_make_tree(Vector3(x, 0, z), trunk_mat, leaf_mat, 0.75 + float(i % 3) * 0.18)
		_make_box(Vector3(-24, 1.2, -24), Vector3(9, 2.4, 7), building_mat)
		_make_box(Vector3(29, 1.2, -45), Vector3(8, 2.4, 8), building_mat)

func _make_tree(pos: Vector3, trunk_material: Material, leaf_material: Material, scale_factor: float) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.22 * scale_factor
	trunk_mesh.bottom_radius = 0.34 * scale_factor
	trunk_mesh.height = 2.7 * scale_factor
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 1.35 * scale_factor, 0)
	trunk.material_override = trunk_material
	world_root.add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.45 * scale_factor
	crown_mesh.height = 2.8 * scale_factor
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0, 3.0 * scale_factor, 0)
	crown.material_override = leaf_material
	world_root.add_child(crown)

func _make_box(pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.position = pos
	mesh_instance.material_override = material
	world_root.add_child(mesh_instance)

func _build_checkpoints() -> void:
	checkpoints = [
		Vector3(0, 5.5, -18),
		Vector3(14, 7.0, -42),
		Vector3(-13, 6.0, -66),
		Vector3(0, 8.0, -88)
	]
	var gate_material := _material(Color(0.12, 0.78, 0.91), true)
	for point in checkpoints:
		var gate := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 1.25
		torus.outer_radius = 1.42
		gate.mesh = torus
		gate.position = point
		gate.rotation.x = deg_to_rad(90)
		gate.material_override = gate_material
		world_root.add_child(gate)

func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(hud_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_layer.add_child(root)

	var top := PanelContainer.new()
	top.position = Vector2(18, 16)
	top.size = Vector2(550, 58)
	root.add_child(top)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	top.add_child(row)
	hud_info = Label.new()
	hud_info.text = "SPD 0.0  |  ALT 5.0  |  GATES 0/4"
	hud_info.add_theme_font_size_override("font_size", 17)
	row.add_child(hud_info)

	var buttons := HBoxContainer.new()
	buttons.position = Vector2(600, 18)
	buttons.size = Vector2(660, 54)
	buttons.add_theme_constant_override("separation", 8)
	root.add_child(buttons)
	var camera_button := _make_button("КАМЕРА", false)
	camera_button.pressed.connect(func(): drone.toggle_camera())
	buttons.add_child(camera_button)
	var thermal_button := _make_button("ТЕПЛОВИЗОР", false)
	thermal_button.pressed.connect(_toggle_thermal)
	buttons.add_child(thermal_button)
	pause_button = _make_button("ПАУЗА", false)
	pause_button.pressed.connect(_toggle_pause)
	buttons.add_child(pause_button)
	var menu_button := _make_button("МЕНЮ", false)
	menu_button.pressed.connect(_back_to_menu)
	buttons.add_child(menu_button)

	thermal_rect = ColorRect.new()
	thermal_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	thermal_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	thermal_rect.color = Color.WHITE
	var shader_material := ShaderMaterial.new()
	shader_material.shader = load("res://shaders/thermal_view.gdshader")
	thermal_rect.material = shader_material
	thermal_rect.visible = false
	root.add_child(thermal_rect)

	var thermal_tag := Label.new()
	thermal_tag.text = "ENVIRONMENT SCAN  /  THERMAL COLOR MODE"
	thermal_tag.position = Vector2(24, 86)
	thermal_tag.add_theme_font_size_override("font_size", 13)
	thermal_tag.add_theme_color_override("font_color", Color(0.95, 0.86, 0.65))
	thermal_tag.name = "ThermalTag"
	thermal_tag.visible = false
	root.add_child(thermal_tag)

	touch_controls = TouchControlsScript.new()
	touch_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(touch_controls)
	touch_controls.z_index = 5

func _toggle_thermal() -> void:
	thermal_enabled = not thermal_enabled
	if thermal_rect != null:
		thermal_rect.visible = thermal_enabled
	if hud_layer != null:
		var tag := hud_layer.find_child("ThermalTag", true, false)
		if tag != null:
			tag.visible = thermal_enabled

func _toggle_pause() -> void:
	get_tree().paused = not get_tree().paused
	if pause_button != null:
		pause_button.text = "ПРОДОЛЖИТЬ" if get_tree().paused else "ПАУЗА"

func _update_hud() -> void:
	if hud_info == null or drone == null:
		return
	var speed: float = drone.velocity.length()
	hud_info.text = "SPD %04.1f  |  ALT %04.1f  |  GATES %d/%d" % [speed, drone.global_position.y, score, checkpoints.size()]
	if not signal_shown and next_checkpoint < checkpoints.size():
		if drone.global_position.distance_to(checkpoints[next_checkpoint]) < 2.1:
			score += 1
			next_checkpoint += 1
			if next_checkpoint >= checkpoints.size():
				next_checkpoint = 0

func _show_signal_loss() -> void:
	signal_shown = true
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	hud_layer.add_child(root)
	var grey := ColorRect.new()
	grey.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grey.color = Color(0.34, 0.37, 0.39, 0.92)
	root.add_child(grey)
	var center := VBoxContainer.new()
	center.set_anchors_preset(Control.PRESET_CENTER)
	center.position = Vector2(-210, -95)
	center.size = Vector2(420, 190)
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(center)
	var title := Label.new()
	title.text = "НЕТ СИГНАЛА"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.96, 0.98, 0.99))
	center.add_child(title)
	var detail := Label.new()
	detail.text = "Полёт завершён  •  СИМУЛЯЦИЯ"
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.add_theme_color_override("font_color", Color(0.88, 0.91, 0.93))
	center.add_child(detail)
	var retry := _make_button("ПОВТОРИТЬ ПОЛЁТ", true)
	retry.pressed.connect(_start_game)
	center.add_child(retry)
	var back := _make_button("В ГЛАВНОЕ МЕНЮ", false)
	back.pressed.connect(_back_to_menu)
	center.add_child(back)

func _show_controls_info() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "УПРАВЛЕНИЕ"
	dialog.dialog_text = "Левый стик: газ и поворот.\nПравый стик: наклон вперёд/назад и крен.\nНа ПК: стрелки для базового управления.\nКнопка КАМЕРА переключает FPV и внешний вид."
	add_child(dialog)
	dialog.popup_centered()

func _back_to_menu() -> void:
	get_tree().paused = false
	_build_menu()

func _clear_children() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	world_root = null
	drone = null
	touch_controls = null
	hud_layer = null
	menu_layer = null
	hud_info = null
	thermal_rect = null

func _add_separator(parent: VBoxContainer) -> void:
	var separator := HSeparator.new()
	parent.add_child(separator)

func _add_menu_label(parent: VBoxContainer, value: String) -> void:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.55, 0.72, 0.78))
	parent.add_child(label)

func _make_button(value: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 46)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 14)
	if primary:
		button.add_theme_color_override("font_color", Color(0.04, 0.09, 0.12))
		button.add_theme_stylebox_override("normal", _stylebox(Color(0.3, 0.82, 0.93)))
		button.add_theme_stylebox_override("hover", _stylebox(Color(0.48, 0.9, 0.98)))
	else:
		button.add_theme_color_override("font_color", Color(0.86, 0.94, 0.97))
		button.add_theme_stylebox_override("normal", _stylebox(Color(0.12, 0.18, 0.22)))
		button.add_theme_stylebox_override("hover", _stylebox(Color(0.18, 0.3, 0.35)))
	return button

func _stylebox(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _material(color: Color, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	if emissive:
		material.emission_enabled = true
		material.emission = color * 0.35
	return material
