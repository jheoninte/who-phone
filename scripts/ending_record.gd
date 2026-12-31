class_name EndingRecord
extends RefCounted
## Endings the player has reached. Kept apart from the cases, so starting over does not erase it.

const FILE := "endings.save"
const TALLY := "tally.save"
const PLATE := "plate.save"
const LETTERS := "letters.save"

static var _plate_from := ""
static var _plate := ""


static func seen() -> PackedStringArray:
	if FileAccess.file_exists(AutoSave.folder + FILE):
		var bytes := FileAccess.get_file_as_bytes(AutoSave.folder + FILE)
		var saved: Variant = bytes_to_var(bytes) if bytes.size() >= 8 else null
		if saved is PackedStringArray:
			return saved
	return PackedStringArray()


static func add(ending_id: String) -> void:
	var ids := seen()
	if not ids.has(ending_id):
		ids.append(ending_id)
		AutoSave.store(AutoSave.folder + FILE, var_to_bytes(ids))


## How the player read the phone in the run that reached the case's true ending.
static func keep_tally(case_id: String, misses: int, found: int, total: int) -> void:
	var all := _tallies()
	all[case_id] = [misses, found, total]
	AutoSave.store(AutoSave.folder + TALLY, var_to_bytes(all))


static func tally(case: CaseFile) -> String:
	var endings := "결말 %d/%d" % [seen_in(case).size(), case.ending_ids().size()]
	var kept: Array = _tallies().get(case.id, [])
	if kept.size() < 3:
		return endings
	return "헛짚은 답 %d번 · %s\n찾아 읽은 기록 %d/%d" % [kept[0], endings, kept[1], kept[2]]


## The name the player put on the last nameplate. It stays on this device and is never sent anywhere.
static func plate_name() -> String:
	if _plate_from != AutoSave.folder:
		_plate_from = AutoSave.folder
		_plate = FileAccess.get_file_as_string(AutoSave.folder + PLATE) if FileAccess.file_exists(AutoSave.folder + PLATE) else ""
	return _plate


static func keep_plate(name: String) -> void:
	_plate_from = AutoSave.folder
	_plate = name
	AutoSave.store(AutoSave.folder + PLATE, name.to_utf8_buffer())


static func _tallies() -> Dictionary:
	if FileAccess.file_exists(AutoSave.folder + TALLY):
		var bytes := FileAccess.get_file_as_bytes(AutoSave.folder + TALLY)
		var saved: Variant = bytes_to_var(bytes) if bytes.size() >= 8 else null
		if saved is Dictionary:
			return saved
	return {}


static func seen_in(case: CaseFile) -> PackedStringArray:
	var ids := PackedStringArray()
	for id in seen():
		if case.ending_ids().has(id):
			ids.append(id)
	return ids


## The case's last letter comes only to someone who has seen every ending.
static func has_letter(case: CaseFile) -> bool:
	return not case.letter("").is_empty() and seen_in(case).size() == case.ending_ids().size()


## It has come, and nobody has opened it yet.
static func letter_waiting(case: CaseFile) -> bool:
	return has_letter(case) and not _letters().has(case.id)


static func open_letter(case: CaseFile) -> void:
	var ids := _letters()
	if not ids.has(case.id):
		ids.append(case.id)
		AutoSave.store(AutoSave.folder + LETTERS, var_to_bytes(ids))


static func series_finale_waiting(cases: Array[CaseFile]) -> bool:
	if _letters().has("series_finale"):
		return false
	var endings := seen()
	return cases.all(func(case: CaseFile) -> bool:
		return endings.has(case.epilogue["ending"]))


static func finish_series_finale() -> void:
	var ids := _letters()
	if not ids.has("series_finale"):
		ids.append("series_finale")
		AutoSave.store(AutoSave.folder + LETTERS, var_to_bytes(ids))


static func _letters() -> PackedStringArray:
	if FileAccess.file_exists(AutoSave.folder + LETTERS):
		var bytes := FileAccess.get_file_as_bytes(AutoSave.folder + LETTERS)
		var saved: Variant = bytes_to_var(bytes) if bytes.size() >= 8 else null
		if saved is PackedStringArray:
			return saved
	return PackedStringArray()


## Going back is earned: the first run has to live with its answer.
static func can_rewind() -> bool:
	return not seen_in(CaseFile.current).is_empty()
