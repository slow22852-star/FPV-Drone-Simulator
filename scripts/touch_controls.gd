extends Control
class_name TouchControls

var left_stick := Vector2.ZERO
var right_stick := Vector2.ZERO
var _left_touch := -1
var _right_touch := -1
var _left_center := Vector2.ZERO
var _right_center := Vector2.ZERO
var _radius := 76.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_assign_touch(event.index, event.position)
		else:
			_release_touch(event.index)
	elif event is InputEventScreenDrag:
		_update_touch(event.index, event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_assign_touch(999, event.position)
		else:
			_release_touch(999)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_update_touch(999, event.position)

func _assign_touch(index: int, pos: Vector2) -> void:
	var size := get_viewport_rect().size
	if pos.y < size.y * 0.42:
		return
	if pos.x < size.x * 0.5 and _left_touch == -1:
		_left_touch = index
		_left_center = pos
	elif pos.x >= size.x * 0.5 and _right_touch == -1:
		_right_touch = index
		_right_center = pos
	_update_touch(index, pos)

func _update_touch(index: int, pos: Vector2) -> void:
	if index == _left_touch:
		left_stick = _normalized_stick(pos, _left_center)
	elif index == _right_touch:
		right_stick = _normalized_stick(pos, _right_center)
	queue_redraw()

func _release_touch(index: int) -> void:
	if index == _left_touch:
		_left_touch = -1
		left_stick = Vector2.ZERO
	if index == _right_touch:
		_right_touch = -1
		right_stick = Vector2.ZERO
	queue_redraw()

func _normalized_stick(pos: Vector2, center: Vector2) -> Vector2:
	var offset := pos - center
	if offset.length() > _radius:
		offset = offset.normalized() * _radius
	return Vector2(offset.x / _radius, offset.y / _radius)

func _draw() -> void:
	var size := get_viewport_rect().size
	var left_base := Vector2(size.x * 0.16, size.y * 0.79)
	var right_base := Vector2(size.x * 0.84, size.y * 0.79)
	if _left_touch != -1:
		left_base = _left_center
	if _right_touch != -1:
		right_base = _right_center
	_draw_stick(left_base, left_stick, "THROTTLE / YAW")
	_draw_stick(right_base, right_stick, "PITCH / ROLL")

func _draw_stick(center: Vector2, value: Vector2, caption: String) -> void:
	draw_circle(center, _radius, Color(0.05, 0.08, 0.11, 0.24))
	draw_arc(center, _radius, 0.0, TAU, 48, Color(0.75, 0.88, 0.92, 0.48), 2.0)
	draw_circle(center + value * _radius, 23.0, Color(0.28, 0.78, 0.91, 0.75))
	draw_string(ThemeDB.fallback_font, center + Vector2(-60, _radius + 24), caption, HORIZONTAL_ALIGNMENT_CENTER, 120, 11, Color(0.85, 0.93, 0.96, 0.75))
