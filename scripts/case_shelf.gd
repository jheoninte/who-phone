class_name CaseShelf
extends RefCounted
## Which cases exist, which one is open, and whether the player may open it.

const FILE := "shelf.save"


static func cases() -> Array[CaseFile]:
	return [AddresseeCase.new(), LostCase.new(), RoomCase.new(), DormCase.new(), TaxiCase.new()]


## The case left open last time, or null when the player put the phone down.
static func open_case() -> CaseFile:
	var target := AutoSave.folder + FILE
	if FileAccess.file_exists(target):
		var id := FileAccess.get_file_as_string(target)
		for case in cases():
			if case.id == id and can_open(case):
				return case
	return null


static func remember(id: String) -> void:
	AutoSave.store(AutoSave.folder + FILE, id.to_utf8_buffer())


## The only place that decides whether a case is available. A purchase check belongs here.
static func can_open(_case: CaseFile) -> bool:
	return true
