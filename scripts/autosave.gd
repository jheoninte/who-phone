class_name AutoSave
extends Node
## Keeps the running case on disk, so closing the page or the app never loses progress.

## Raise this when saved cases stop matching the story data. Older files then start over.
const VERSION := 9

## Tests point this elsewhere so they never touch a real game.
static var folder := "user://"

var os: PhoneShell

var _last := PackedByteArray()
var _active := true


func _ready() -> void:
	add_to_group("autosave")
	var timer := Timer.new()
	timer.wait_time = 1.0
	timer.ignore_time_scale = true
	timer.timeout.connect(save)
	add_child(timer)
	timer.start()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		save()


func save() -> void:
	if not _active:
		return
	var bytes := var_to_bytes(snapshot(os))
	if bytes != _last and store(file_of(CaseFile.current), bytes):
		_last = bytes


func stop() -> void:
	_active = false


static func file_of(case: CaseFile) -> String:
	return folder + case.save_name


static func snapshot(shell: PhoneShell) -> Dictionary:
	return {"version": VERSION, "run": shell.run.state(), "clock": StoryClock.state(), "phone": shell.state()}


## Empty when there is nothing to continue, including a damaged or outdated file.
static func read(case: CaseFile) -> Dictionary:
	var path := file_of(case)
	if not FileAccess.file_exists(path):
		return {}
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.size() < 8 or bytes[0] != TYPE_DICTIONARY:
		return {}
	var state: Variant = bytes_to_var(bytes)
	if not state is Dictionary or state.get("version") != VERSION:
		return {}
	return state


## Writes an empty file instead of deleting: the browser only syncs its storage when a file is written.
static func erase(case: CaseFile) -> void:
	store(file_of(case), PackedByteArray())


static func store(target: String, bytes: PackedByteArray) -> bool:
	var draft := target + ".tmp"
	var file := FileAccess.open(draft, FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(bytes)
	file.close()
	return DirAccess.rename_absolute(draft, target) == OK
