class_name EndingRecord
extends RefCounted
## Endings the player has reached. Kept apart from the case, so starting over does not erase it.

static var path := "user://endings.save"


static func seen() -> PackedStringArray:
	if FileAccess.file_exists(path):
		var bytes := FileAccess.get_file_as_bytes(path)
		var saved: Variant = bytes_to_var(bytes) if bytes.size() >= 8 else null
		if saved is PackedStringArray:
			return saved
	return PackedStringArray()


static func add(ending_id: String) -> void:
	var ids := seen()
	if not ids.has(ending_id):
		ids.append(ending_id)
		AutoSave.store(path, var_to_bytes(ids))


static func total() -> int:
	return CaseRuntime.CHOICE_REPLIES.size() + CaseRuntime.MORNING_REPLIES.size()


## Going back is earned: the first run has to live with its answer.
static func can_rewind() -> bool:
	return not seen().is_empty()
