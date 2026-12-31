extends Node
## Tracks game IDs and milestones. Firebase/GA4 supplies the anonymous client identity.

signal tracked(event_name: String, case_id: String, detail: String)
signal reported(event_name: String, params: Dictionary)

const FILE := "analytics_progress.save"
const IOS_BRIDGE := "PoingGodotAdMob"
const EVENT_TOKEN := "^[a-zA-Z0-9_.:-]{1,100}$"

var collecting := false
var _native: Object
var _token := RegEx.create_from_string(EVENT_TOKEN)
var _folder := ""
var _best := {}
var _sent := {}
var _profiles := {}


func _ready() -> void:
	if OS.has_feature("web"):
		collecting = JavaScriptBridge.eval("typeof window.susininEvent", true) == "function"
	elif OS.has_feature("ios") and Engine.has_singleton(IOS_BRIDGE):
		_native = Engine.get_singleton(IOS_BRIDGE)
		collecting = _native.has_method("firebase_analytics_ready") and bool(_native.call("firebase_analytics_ready"))


func track(event_name: String, case_id: String = "", detail: String = "") -> void:
	var safe_detail := detail if _token.search(detail) != null else ""
	tracked.emit(event_name, case_id, safe_detail)
	var edition := CaseFile.current.edition_id if CaseFile.current != null and CaseFile.current.id == case_id else GamePreferences.edition
	_send(event_name, {"case_id": case_id, "detail": safe_detail, "edition": edition})


func snapshot_profile() -> void:
	_load()
	access_changed("snapshot")
	var edition := GamePreferences.edition
	if _profiles.has(edition):
		return
	_profiles[edition] = true
	for case: CaseFile in CaseShelf.cases():
		var saved := AutoSave.read(case)
		if not saved.is_empty():
			saved_progress(case, saved)
		for id: String in EndingRecord.seen_in(case):
			ending_seen(case, id, _is_morning_ending(case, id), "saved")
		var key := edition + ":" + case.id
		if _best.has(key):
			_publish_progress(case, _best[key])


func access_changed(source: String) -> void:
	_load()
	for id: String in CaseFile.STORY_IDS:
		var status := CaseShelf.access_for(id)
		# Entitlements are shared across editions. Report a change once for the installation.
		var fields := {"case_id": id, "detail": status, "access_state": status,
			"access_source": source, "edition": GamePreferences.edition}
		if source != "snapshot" and _sent.get("case_access:" + id, "") == "locked" and status != "locked":
			_send("case_unlocked", fields)
		_send_once("case_access", id, fields, status)


func saved_progress(case: CaseFile, saved: Dictionary) -> void:
	var run: Dictionary = saved.get("run", {})
	var phase := "morning" if bool(run.get("morning", false)) else "night"
	var start := 80 if phase == "morning" else 20
	var locked: bool = saved.get("phone", {}).get("locked", true)
	var stage := "morning_start" if phase == "morning" else ("phone_locked" if locked else "phone_opened")
	var order := 10 if stage == "phone_locked" else start
	if phase == "night" and run.get("call_handled", false):
		stage = "first_call_handled"
		order = 25

	var steps: Array = case.inquiry.get(phase, {}).get("steps", [])
	if not steps.is_empty():
		var solved: bool = phase in run.get("inquiry_solved", {})
		var next := clampi(int(run.get("inquiry_step", 0)), 0, steps.size() - 1)
		if solved:
			stage = phase + "_deduction_done"
			order = start + 30
		elif run.get("inquiry_moment", "") == phase:
			stage = str(steps[next].get("step_id", phase + "_%d" % (next + 1)))
			order = start + 10 + next
	if run.get("morning_asked" if phase == "morning" else "choice_offered", false):
		stage = phase + "_choice"
		order = start + 36
	_keep_progress(case, order, stage)


func ending_seen(case: CaseFile, id: String, morning: bool, source := "played") -> void:
	if id not in case.ending_ids():
		return
	_load()
	var true_ending := str(case.epilogue.get("ending", "")) == id
	var phase := "morning" if morning else "night"
	_send_once("case_ending_seen", case.edition_id + ":" + case.id + ":" + id,
		{"case_id": case.id, "detail": id, "edition": case.edition_id, "phase": phase,
		"ending_type": "true_ending" if true_ending else "branch", "record_source": source}, id)
	_keep_progress(case, 140 if true_ending else (130 if morning else 70),
		"true_ending" if true_ending else phase + "_ending")


func _is_morning_ending(case: CaseFile, id: String) -> bool:
	for reply: Variant in case.moments.get("morning", {}).get("replies", []):
		if reply is Dictionary and reply.get("ending", "") == id:
			return true
	return false


func _keep_progress(case: CaseFile, order: int, stage: String) -> void:
	_load()
	var key := case.edition_id + ":" + case.id
	if order > int(_best.get(key, {}).get("order", -1)):
		_best[key] = {"order": order, "stage": stage}
		AutoSave.store(AutoSave.folder + FILE, var_to_bytes(_best))
	_publish_progress(case, _best[key])


func _publish_progress(case: CaseFile, value: Dictionary) -> void:
	var stage := str(value.get("stage", ""))
	_send_once("case_progress", case.edition_id + ":" + case.id,
		{"case_id": case.id, "detail": stage, "edition": case.edition_id, "progress_stage": stage,
		"progress_order": int(value.get("order", 0))}, stage)


func _load() -> void:
	if _folder == AutoSave.folder:
		return
	_folder = AutoSave.folder
	_best = {}
	_sent.clear()
	_profiles.clear()
	var path := _folder + FILE
	if FileAccess.file_exists(path):
		var bytes := FileAccess.get_file_as_bytes(path)
		var saved: Variant = bytes_to_var(bytes) if bytes.size() >= 8 and bytes[0] == TYPE_DICTIONARY else null
		if saved is Dictionary:
			for key: Variant in saved:
				if key is String and saved[key] is Dictionary:
					_best[key] = saved[key]


func _send_once(event: String, key: String, params: Dictionary, value: String) -> void:
	var slot := event + ":" + key
	if _sent.has(slot) and _sent[slot] == value:
		return
	_sent[slot] = value
	_send(event, params)


func _send(event: String, params: Dictionary) -> void:
	if event.length() > 40 or _token.search(event) == null:
		return
	var safe := {}
	for key: String in params:
		var value: Variant = params[key]
		if value is int or (value is String and _token.search(value) != null):
			safe[key] = value
	reported.emit(event, safe.duplicate())
	if not collecting:
		return
	if _native != null:
		_native.call("firebase_log_event", event, JSON.stringify(safe))
	elif OS.has_feature("web"):
		JavaScriptBridge.eval("window.susininEvent(%s,%s)" % [JSON.stringify(event), JSON.stringify(safe)], true)
