class_name CaseRuntime
extends RefCounted
## What has happened on the open phone so far. A case adds its own facts, hints and closing lines.

var threads: Array = []
var calls: Array = []
var missed := 0
var captures: Array = []
var read_mail := {}
## Cloud files the player has opened, by id. Locked backups stay out until the vault is open.
var cloud_read := {}
var replied: Dictionary = {}
var call_handled := false
var call_accepted := false
var saw_medical := false
var note_opened := false
var saw_map := false
var mail_opened := false
var cloud_opened := false
var deleted_seen := false
var deleted_unlocked := false
var hidden_seen := false
var hidden_unlocked := false
var choice_offered := false
var ending_id := ""
var morning := false
var morning_photo_seen := false
var morning_mail_read := false
var morning_asked := false
var morning_ending := ""
## Records already sent, as "thread:item", so a second send gets a shorter answer.
var shown := {}
## Story events still on their way, as {beat, args, seconds}. StoryDirector.later() fills this.
var beats: Array = []
## The story card on screen: "night", "branch", "morning" or none.
var card := ""
## The saved case at each question, "night" and "morning", for going back to answer differently.
var checkpoints := {}
## Analytics events that count once per playthrough. Saved, so a reload does not count them again.
var tracked := {}


func _init() -> void:
	threads = CaseFile.current.threads()
	calls = CaseFile.current.calls()
	missed = CaseFile.current.missed
	for mail in CaseFile.current.read_mail:
		read_mail[mail] = true


## Every variable above is plain data, so new ones are saved without being listed here.
func state() -> Dictionary:
	var saved := {}
	for property in get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			saved[property["name"]] = get(property["name"])
	return saved


func restore(saved: Dictionary) -> void:
	for key in saved:
		if key in self:
			set(key, saved[key])


func track_once(event_name: String, detail := "") -> void:
	if tracked.has(event_name):
		return
	tracked[event_name] = true
	Analytics.track(event_name, CaseFile.current.id, detail)


func thread_by_id(tid: String) -> Dictionary:
	for thread in threads:
		if thread["id"] == tid:
			return thread
	return {}


func send_reply(tid: String, label: String, clock: String) -> void:
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return
	thread["messages"].append({"from": "me", "text": label, "time": clock, "day": StoryClock.day})
	thread["replies"] = thread["replies"].filter(func(reply: Dictionary) -> bool: return reply.has("stays") and reply["label"] != label)
	thread["preview"] = label
	thread["time"] = clock
	thread["day"] = StoryClock.day
	thread["unread"] = false
	replied[tid] = label


## photo is an index into the case's received photos.
func deliver(tid: String, text: String, clock: String, photo := -1) -> void:
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return
	var entry := {"from": "them", "text": text, "time": clock, "day": StoryClock.day}
	if photo >= 0:
		entry["photo"] = photo
	thread["messages"].append(entry)
	thread["preview"] = text if photo < 0 else "사진 1장"
	thread["time"] = clock
	thread["day"] = StoryClock.day
	thread["unread"] = true


func take_back(tid: String) -> void:
	var thread := thread_by_id(tid)
	for i in range(thread["messages"].size() - 1, -1, -1):
		var entry: Dictionary = thread["messages"][i]
		if entry["from"] == "them" and not entry.has("unsent"):
			entry["text"] = ""
			entry["unsent"] = true
			thread["preview"] = "메시지 전송을 취소했습니다."
			return


## Puts new replies ahead of older ones that still make sense.
func suggest(tid: String, replies: Array) -> void:
	var thread := thread_by_id(tid)
	var kept: Array = thread["replies"].filter(func(reply: Dictionary) -> bool: return reply.has("stays"))
	thread["replies"] = (replies.duplicate(true) + kept).slice(0, 3)


## Records the player has opened and can send. Locked things stay out until they are opened.
func evidence() -> Array:
	var items := []
	for photo in library():
		if str(photo["id"]).begins_with("shot") or str(photo["id"]).begins_with("life_"):
			continue
		items.append(_photo_item(photo, "사진"))
	var known := CaseFile.current.received_photos()
	var seen := {}
	for thread in threads:
		for entry in thread["messages"]:
			if entry.has("photo") and not seen.has(entry["photo"]):
				seen[entry["photo"]] = true
				items.append(_photo_item(known[entry["photo"]], "받은 사진"))
	if deleted_unlocked:
		for photo in CaseFile.current.deleted_photos():
			items.append(_photo_item(photo, "삭제된 사진"))
	if hidden_unlocked:
		for photo in CaseFile.current.hidden_photos():
			items.append(_photo_item(photo, "숨긴 사진"))
	for note in CaseFile.current.notes():
		if note["locked"] and not note_opened:
			continue
		items.append({"id": "note:" + str(note["id"]), "kind": "메모", "title": note["title"], "body": note["body"]})
	for mail in inbox():
		if mail["locked"] and not mail_opened:
			continue
		if not read_mail.has(mail["id"]):
			continue
		items.append({"id": "mail:" + str(mail["id"]), "kind": "메일", "title": mail["subject"], "body": mail["body"], "from": mail["from"]})
	for file in CaseFile.current.cloud_files():
		if not cloud_read.has(file["id"]):
			continue
		if file["locked"] and not cloud_opened:
			continue
		items.append({"id": "cloud:" + str(file["id"]), "kind": "클라우드", "title": file["title"], "body": file["body"], "scene": file.get("photo", "")})
	return items


func evidence_item(item_id: String) -> Dictionary:
	for item in evidence():
		if item["id"] == item_id:
			return item
	return {}


func send_evidence(tid: String, item: Dictionary, clock: String) -> void:
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return
	thread["messages"].append({"from": "me", "text": item["title"], "evidence": item["id"], "time": clock, "day": StoryClock.day})
	thread["preview"] = item["title"]
	thread["time"] = clock
	thread["day"] = StoryClock.day
	thread["unread"] = false
	if not replied.has(tid):
		replied[tid] = str(item["title"])


## Only a record they actually answered counts as already shown.
func mark_shown(tid: String, item_id: String) -> void:
	shown[tid + ":" + item_id] = true


func already_shown(tid: String, item_id: String) -> bool:
	return shown.has(tid + ":" + item_id)


func _photo_item(photo: Dictionary, kind: String) -> Dictionary:
	var title := str(photo.get("title", ""))
	if title == "":
		title = str(photo["caption"]).get_slice(".", 0)
	return {"id": str(photo["id"]), "kind": kind, "title": title, "body": photo["caption"], "scene": photo["scene"], "photo": photo}


func unread_count() -> int:
	return threads.reduce(func(sum: int, thread: Dictionary) -> int: return sum + int(thread["unread"]), 0)


func threads_by_time() -> Array:
	var sorted := threads.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return stamp(a) > stamp(b))
	return sorted


static func stamp(entry: Dictionary) -> int:
	var parts := str(entry["time"]).split(":")
	if parts.size() < 2:
		return 0
	return day_of(entry) * 1440 + int(parts[0]) * 60 + int(parts[1])


## Records without a day belong to the day the case opens on.
static func day_of(entry: Dictionary) -> int:
	return entry.get("day", CaseFile.current.clock[0])


func log_call(who: String, kind: String) -> void:
	calls.push_front({"name": who, "kind": kind, "time": StoryClock.clock_text(), "day": StoryClock.day, "count": 1})
	if kind == "부재중":
		missed += 1


func add_capture() -> Dictionary:
	var number: int = CaseFile.current.first_shot + captures.size()
	var reserved := str(CaseFile.current.morning_photo().get("file", "")).to_int()
	if reserved > 0 and number >= reserved:
		number += 1
	var view: Dictionary = CaseFile.current.camera
	var photo := {
		"id": "shot%d" % number, "title": view["title"], "scene": view["scene"], "taken": "%s %s" % [StoryClock.date_of(StoryClock.day), StoryClock.clock_text()],
		"place": "위치 없음", "file": "IMG_%d.JPG" % number, "caption": view["caption"],
	}
	captures.append(photo)
	return photo


func library() -> Array:
	var photos := CaseFile.current.photos()
	photos.append_array(CaseFile.current.life)
	photos.append_array(captures)
	var late := CaseFile.current.morning_photo()
	if morning and not late.is_empty():
		photos.append(late)
	photos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["file"]) < str(b["file"]))
	return photos


func inbox() -> Array:
	var mails := CaseFile.current.mails()
	if morning:
		mails.append(CaseFile.current.morning_mail())
	mails.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _written(a["time"]) > _written(b["time"]))
	return mails


## "12월 9일 09:00" as a number that sorts by date.
static func _written(when: String) -> int:
	var parts := when.split(" ")
	return (parts[0].to_int() * 100 + parts[1].to_int()) * 10000 + parts[2].replace(":", "").to_int()


func unread_mail() -> int:
	return inbox().filter(func(mail: Dictionary) -> bool: return not read_mail.has(mail["id"])).size()


func call_followup(accepted: bool) -> Dictionary:
	call_handled = true
	call_accepted = accepted
	var follow: Dictionary = CaseFile.current.followup
	return {"thread": follow["thread"], "text": follow["accepted" if accepted else "declined"]}


func mark_place(_place_id: String) -> void:
	pass


func can_offer_choice() -> bool:
	return false


func question(moment: String) -> String:
	return CaseFile.current.moments[moment]["question"]


func offer_choice() -> void:
	choice_offered = true
	_ask("night")


func choose_ending(ending: String) -> void:
	ending_id = ending
	Analytics.track("ending_chosen", CaseFile.current.id, ending)


func begin_morning(clock: String) -> void:
	morning = true
	for entry in CaseFile.current.morning_messages:
		deliver(entry["thread"], entry.get("text", ""), clock, entry.get("photo", -1))


func can_offer_morning() -> bool:
	return morning and cloud_opened and morning_photo_seen and morning_mail_read and not morning_asked and morning_ending == ""


func offer_morning() -> void:
	morning_asked = true
	_ask("morning")


func choose_morning(ending: String) -> void:
	morning_ending = ending


func _ask(moment: String) -> void:
	var asked: Dictionary = CaseFile.current.moments[moment]
	thread_by_id(asked["thread"])["replies"] = asked["replies"].duplicate(true)


## Extra closing lines earned by what the player noticed.
func closing_note(_ending: String) -> String:
	return ""


func clue_lines() -> PackedStringArray:
	return PackedStringArray()


func hint_text(_unlocked: bool) -> String:
	return ""


## A short pointer when the night has gone quiet because a record is still unopened.
## Empty while the story is still about to speak, or when the next step is already on screen.
func stall_hint() -> Dictionary:
	return {}


## wait is for a reply or a question the story will still ask about on its own.
func stall_note(app: String, title: String, body: String, wait := false) -> Dictionary:
	return {"app": app, "title": title, "body": body, "wait": wait}
