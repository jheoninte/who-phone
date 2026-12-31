class_name OsThemeManager
extends RefCounted

const SURFACE := Color("f3f6f9")
const PRIMARY := Color("3d5a73")
const ON_PRIMARY := Color("142636")
const CONTAINER := Color("cfe0ef")
const DARK := Color("13181e")
const TILE := Color("26303b")
const ACTIVE := Color("9ec2e6")
const NAV_TOP := Ui.H - 36.0


static func android(device: Dictionary) -> bool:
	return device.get("osThemePreset", "ios_like") == "android_pixel"


static func at_a_glance() -> String:
	return StoryClock.date_text() + "  ·  " + str(CaseFile.current.weather.get("now", "")).trim_suffix("°") + "°C"


static func preview(parent: Node, rect: Rect2, clock: Dictionary, seed: String) -> Control:
	var zoom := minf(rect.size.x / Ui.W, rect.size.y / Ui.H)
	var face := Ui.panel(parent, rect, Color.from_string(seed, PRIMARY).darkened(0.26), rect.size.x * 0.13)
	for row in 2:
		var value: int = clock["hour"] if row == 0 else clock["minute"]
		Ui.label(face, "%02d" % value, Rect2(0, rect.size.y * (0.22 + row * 0.21), rect.size.x, 182 * zoom), int(152 * zoom), CONTAINER, 600, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 4:
		var dot := rect.size.x * 0.1
		Ui.panel(face, Rect2(rect.size.x * (0.18 + 0.18 * i), rect.size.y * 0.78, dot, dot), Color(ACTIVE, 0.76), dot * 0.5)
	return face
