class_name MedicalCard
extends RefCounted


static func build(parent: Node, top: float) -> void:
	Ui.panel(parent, Rect2(16, top, Ui.W - 32, 84), Color.WHITE, 14)
	Ui.avatar(parent, CaseFile.current.owner_short, Vector2(58, top + 42), 52)
	Ui.label(parent, CaseFile.current.owner, Rect2(98, top + 14, 240, 32), 22, Ui.INK, 700)
	Ui.label(parent, CaseFile.current.age, Rect2(98, top + 44, 240, 24), 15, Ui.GRAY)
	var y := top + 100.0
	y = _field(parent, y, "생년월일", CaseFile.current.birthday, Ui.INK)
	y = _field(parent, y, "알레르기 및 반응", "없음", Ui.INK)
	y = _field(parent, y, "의료 메모", CaseFile.current.medical_memo, Ui.INK)
	Ui.label(parent, "긴급 연락처", Rect2(30, y + 6, 300, 26), 15, Ui.RED, 700)
	_field(parent, y + 34, CaseFile.current.emergency_name, CaseFile.current.emergency_detail, Ui.BLUE)


static func _field(parent: Node, y: float, title: String, body: String, ink: Color) -> float:
	var tall := Ui.measure(body, 17, 400, Ui.W - 64).y + 42.0
	Ui.panel(parent, Rect2(16, y, Ui.W - 32, tall), Color.WHITE, 12)
	Ui.label(parent, title, Rect2(32, y + 8, Ui.W - 64, 20), 13, Ui.GRAY)
	Ui.para(parent, body, Vector2(32, y + 28), Ui.W - 64, 17, ink)
	return y + tall + 10.0
