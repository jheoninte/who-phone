extends Control

const PhoneShellScript := preload("res://scripts/phone_shell.gd")


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.055, 0.07)
	bg.set_anchors_preset(PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var phone = PhoneShellScript.new()
	phone.name = "PhoneShell"
	add_child(phone)
	_fit_phone(phone)
	resized.connect(func() -> void: _fit_phone(phone))


func _fit_phone(phone: Control) -> void:
	var avail := size
	if avail.x < 2.0 or avail.y < 2.0:
		avail = get_viewport_rect().size
	var scale_factor := minf(avail.x / 390.0, avail.y / 844.0)
	phone.scale = Vector2(scale_factor, scale_factor)
	phone.size = Vector2(390, 844)
	phone.position = (avail - phone.size * scale_factor) * 0.5
