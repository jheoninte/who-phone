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
## The last call was picked up and then hung up before the other side had said everything.
var call_cut := false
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
## The ending being lived through on the phone, how far it has gone, and whose hands the phone is in:
## the player's when empty, or "held", "bag", "evidence", "off". See PhoneHands.
var scene := ""
var scene_step := 0
var hands := ""
## The replies every conversation had before the ending began. They come back with its card.
var scene_left := {}
## The conversation where someone is waiting for the player's own name.
var name_asked := ""
var told_name := false
## The story card on screen: "night", "branch", "morning" or none.
var card := ""
## The saved case at each question, "night" and "morning", for going back to answer differently.
var checkpoints := {}
## Analytics events that count once per playthrough. Saved, so a reload does not count them again.
var tracked := {}
## Places and app pages the player has opened. Both can be sent as records.
var place_read := {}
var pocket_read := {}
var recent_records: Array[String] = []


func remember_record(id: String) -> void:
	recent_records.erase(id)
	recent_records.push_front(id)
	if recent_records.size() > 24:
		recent_records.pop_back()
## The inquiry on screen: which moment, which step, and whether the answer still needs its record.
var inquiry_moment := ""
var inquiry_step := 0
var inquiry_open := false
var inquiry_proving := false
## The other choices while an answer is on its way, and the replies the thread had before the inquiry.
var inquiry_left: Array = []
var inquiry_kept: Array = []
var inquiry_solved := {}
var inquiry_misses := {}
## The light in the room where the phone is being read.
var room_dark := false
## Wrong codes typed into the bank. The fifth locks it for good.
var bank_tries := 0
## The notice about the reserved app has been shown, and how many calm minutes have passed before it.
var promo_told := false
var promo_calm := 0
## Beats heard in the first call, kept even after another call rings.
var first_call_beats: Array = []
var last_call_beats: Array[int] = []
## The question cannot come until the player has told them what it is about.
var inquiry_telling := false
## People who wrote after a call they did not take, so they do it once.
var dialed := {}
## The lowest battery warning already shown.
var low_told := 100


func _init() -> void:
	threads = CaseFile.current.threads()
	StoryClock.fill_thread_times(threads, CaseFile.current.clock[0])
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
	## A conversation added after this run was saved starts as it would in a new one.
	for thread in CaseFile.current.threads():
		if thread_by_id(thread["id"]).is_empty():
			threads.append(thread)
	StoryClock.fill_thread_times(threads, CaseFile.current.clock[0])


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


## Whether something is known: one of the flags above, or an app page that has been opened. Cases add their own.
func knows(key: String) -> bool:
	return pocket_read.has(key) if key.contains(":") else bool(get(key))


## A reply with "needs" is offered once that is known, and one with "until" only as long as it is not.
func fits(reply: Dictionary) -> bool:
	return (not reply.has("needs") or knows(reply["needs"])) and not (reply.has("until") and knows(reply["until"]))


## What the player can say in this conversation right now.
func open_replies(tid: String) -> Array:
	if thread_blocked(tid):
		return []
	return thread_by_id(tid).get("replies", []).filter(fits)


## What happens when the player rings someone: the words on the call screen, and a text from them afterwards.
func dial_answer(person_id: String, result: String) -> Dictionary:
	return {"result": CaseFile.current.call_results.get(person_id, result)}


## Words the owner typed and never sent. They stay in the field until this conversation goes on.
func draft(tid: String) -> String:
	return "" if replied.has(tid) else str(CaseFile.current.drafts.get(tid, ""))


static func same_reply(first: Dictionary, second: Dictionary) -> bool:
	var first_id := reply_id(first)
	var second_id := reply_id(second)
	return first_id != "" and first_id == second_id


static func reply_id(reply: Dictionary) -> String:
	return reply.get("choice_id", reply.get("id", ""))


func send_reply(tid: String, label: String, clock: String, selected := {}) -> void:
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return
	var entry := {"from": "me", "text": label, "time": clock, "day": StoryClock.day, "sort_minutes": StoryClock.sort_minutes()}
	var id := reply_id(selected)
	if id != "":
		entry["choice_id"] = id
	thread["messages"].append(entry)
	var choice := selected
	thread["replies"] = thread["replies"].filter(func(reply: Dictionary) -> bool: return reply.has("stays") and not same_reply(reply, choice))
	thread["preview"] = label
	thread["time"] = clock
	thread["day"] = StoryClock.day
	thread["sort_minutes"] = entry["sort_minutes"]
	thread["unread"] = false
	replied[tid] = label


## photo is an index into the case's received photos.
func deliver(tid: String, text: String, clock: String, photo := -1, record := "", line_id := "") -> void:
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return
	var entry := {"from": "them", "text": text, "time": clock, "day": StoryClock.day, "sort_minutes": StoryClock.sort_minutes()}
	if photo >= 0:
		entry["photo"] = photo
	if record != "":
		entry["record"] = record
	if line_id != "":
		entry["line_id"] = line_id
	thread["messages"].append(entry)
	thread["preview"] = text if photo < 0 else "사진 1장"
	thread["time"] = clock
	thread["day"] = StoryClock.day
	thread["sort_minutes"] = entry["sort_minutes"]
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
	var left := [3]
	thread["replies"] = (replies.duplicate(true) + kept).filter(func(reply: Dictionary) -> bool:
		if fits(reply):
			left[0] -= 1
			return left[0] >= 0
		return reply in replies)


## Records the player has opened and can send. Locked things stay out until they are opened.
func evidence() -> Array:
	var items := []
	var photo_ids := {}
	for photo in library():
		if str(photo["id"]).begins_with("shot") or str(photo["id"]).begins_with("life_") or str(photo["id"]).begins_with("me_"):
			continue
		items.append(_photo_item(photo, "사진"))
		photo_ids[photo["id"]] = true
	var seen := {}
	if CaseFile.current.camera.has("dark") or CaseFile.current.camera.has("records"):
		for shot in captures:
			if CaseFile.current.camera.has("records") and not shot["scene"] in CaseFile.current.camera["records"]:
				continue
			if not seen.has(shot["scene"]):
				seen[shot["scene"]] = true
				var item := _photo_item(shot, "방금 찍은 사진")
				var scene_id: String = shot["scene"]
				item["id"] = CaseFile.current.camera.get("record_ids", {}).get(scene_id, "cam:" + scene_id)
				items.append(item)
	var known := CaseFile.current.received_photos()
	for thread in threads:
		for entry in thread["messages"]:
			if entry.has("photo") and not seen.has(entry["photo"]):
				seen[entry["photo"]] = true
				var photo: Dictionary = known[entry["photo"]]
				if not photo_ids.has(photo["id"]):
					items.append(_photo_item(photo, "받은 사진"))
	if deleted_unlocked:
		for photo in deleted_library():
			items.append(_photo_item(photo, "삭제된 사진"))
	if hidden_unlocked:
		for photo in hidden_library():
			items.append(_photo_item(photo, "숨긴 사진"))
	for note in CaseFile.current.notes():
		if note["locked"] and not note_opened:
			continue
		items.append({"id": "note:" + str(note["id"]), "kind": "메모", "app_id": "notes", "title": note["title"], "body": note["body"]})
	for mail in inbox():
		if mail["locked"] and not mail_opened:
			continue
		if not read_mail.has(mail["id"]):
			continue
		items.append({"id": "mail:" + str(mail["id"]), "kind": "메일", "app_id": "mail", "title": mail["subject"], "body": mail["body"], "from": mail["from"]})
	for file in cloud_inventory():
		if not cloud_read.has(file["id"]):
			continue
		if file["locked"] and not cloud_opened:
			continue
		items.append({"id": "cloud:" + str(file["id"]), "kind": "클라우드", "app_id": "cloud", "title": file["title"], "body": file["body"], "scene": file.get("photo", "")})
	for place in CaseFile.current.places():
		if place_read.has(place["id"]):
			items.append({"id": "place:" + str(place["id"]), "kind": "지도", "app_id": "map", "title": place["name"], "body": "%s\n%s" % [place["when"], place["detail"]]})
	for kind in pocket_read:
		if kind == "calls":
			items.append({"id": "app:calls", "kind": "전화", "app_id": "phone", "title": "최근 통화", "body": _call_lines()})
		elif CaseFile.current.pockets.has(kind):
			var pocket: Dictionary = CaseFile.current.pockets[kind]
			if str(pocket.get("footer", "")) == "":
				continue
			items.append({"id": "app:" + str(kind), "kind": "앱 기록", "app_id": kind, "title": "%s 기록" % pocket["title"], "body": str(pocket.get("footer", ""))})
		else:
			var entry := CaseFile.current.pocket_entry(str(kind))
			if not entry.is_empty():
				items.append({"id": str(kind), "kind": entry["app"], "app_id": entry["app_id"], "title": entry["title"], "body": entry["record"], "scene": entry.get("scene", "")})
	for thread in threads:
		var said: Array = thread["messages"].filter(func(entry: Dictionary) -> bool: return entry["from"] == "them" and str(entry["text"]) != "")
		if said.is_empty() or thread["unread"] or thread.has("service"):
			continue
		items.append({"id": "talk:" + str(thread["id"]), "kind": "대화", "app_id": "messages", "title": "%s 대화" % thread["name"], "body": talk_line(thread, said)})
	## People can be asked about, but they are not clues, so they come after everything that is.
	for photo in CaseFile.current.life:
		if str(photo["id"]).begins_with("me_"):
			items.append(_photo_item(photo, "사진"))
	return items


## The line that stands for a whole conversation on its card.
func talk_line(_thread: Dictionary, heard_lines: Array) -> String:
	return heard_lines.back()["text"]


func _call_lines() -> String:
	var lines := PackedStringArray()
	for entry in calls.slice(0, 4):
		lines.append("%s %s %s" % [entry["time"], entry["name"], GamePreferences.ui("apps.phone.shortStatus." + str(entry["kind"]))])
	return "\n".join(lines)


func evidence_item(item_id: String) -> Dictionary:
	for item in evidence():
		if item["id"] == item_id:
			return item
	return {}


func has_sent_record() -> bool:
	return threads.any(func(thread: Dictionary) -> bool: return thread["messages"].any(func(entry: Dictionary) -> bool: return entry.has("evidence")))


func send_evidence(tid: String, item: Dictionary, clock: String) -> void:
	var thread := thread_by_id(tid)
	if thread.is_empty():
		return
	thread["messages"].append({"from": "me", "text": item["title"], "evidence": item["id"], "time": clock, "day": StoryClock.day,
		"sort_minutes": StoryClock.sort_minutes()})
	thread["preview"] = item["title"]
	thread["time"] = clock
	thread["day"] = StoryClock.day
	thread["sort_minutes"] = StoryClock.sort_minutes()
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
	return {"id": str(photo["id"]), "kind": kind, "app_id": "photos", "title": title, "body": photo["caption"], "scene": photo["scene"], "photo": photo}


func unread_count() -> int:
	return threads.reduce(func(sum: int, thread: Dictionary) -> int: return sum + int(thread["unread"]), 0)


func threads_by_time() -> Array:
	var sorted := threads.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return stamp(a) > stamp(b))
	return sorted


static func stamp(entry: Dictionary) -> int:
	return int(entry.get("sort_minutes", 0))


## Records without a day belong to the day the case opens on.
static func day_of(entry: Dictionary) -> int:
	return entry.get("day", CaseFile.current.clock[0])


func log_call(who: String, kind: String, person_id := "") -> void:
	calls.push_front({"name": who, "person_id": person_id, "kind": kind, "time": StoryClock.clock_text(), "day": StoryClock.day, "count": 1})
	if kind == "missed":
		missed += 1


func add_capture() -> Dictionary:
	var number: int = CaseFile.current.first_shot + captures.size()
	var reserved := str(CaseFile.current.morning_photo().get("file", "")).to_int()
	if reserved > 0 and number >= reserved:
		number += 1
	var view := camera_view()
	var photo := {
		"id": "shot%d" % number, "title": view["title"], "scene": view["scene"], "taken": "%s %s" % [StoryClock.date_of(StoryClock.day), StoryClock.clock_text()],
		"place": "위치 없음", "file": "IMG_%d.JPG" % number, "caption": view["caption"],
	}
	captures.append(photo)
	return photo


func has_room_light() -> bool:
	return CaseFile.current.camera.has("dark") and not morning


## What this phone's own camera sees right now.
func camera_view() -> Dictionary:
	var view: Dictionary = CaseFile.current.camera
	if morning and view.has("morning"):
		return view["morning"]
	return view["dark"] if room_dark and view.has("dark") else view


func library() -> Array:
	var photos := CaseFile.current.photos()
	photos.append_array(CaseFile.current.life)
	photos.append_array(captures)
	var late := CaseFile.current.morning_photo()
	if morning and not late.is_empty():
		photos.append(late)
	photos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["file"]) < str(b["file"]))
	return photos


func hidden_library() -> Array:
	return CaseFile.current.hidden_photos()


func deleted_library() -> Array:
	return CaseFile.current.deleted_photos()


func cloud_inventory() -> Array:
	return CaseFile.current.cloud_files()


func blocked_contacts() -> Array:
	return CaseFile.current.blocked


func thread_blocked(_tid: String) -> bool:
	return false

func inbox() -> Array:
	var mails := CaseFile.current.mails()
	if morning:
		mails.append(CaseFile.current.morning_mail())
	mails.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.get("sort_minutes", 0) > b.get("sort_minutes", 0))
	return mails


func unread_mail() -> int:
	return inbox().filter(func(mail: Dictionary) -> bool: return not read_mail.has(mail["id"])).size()


func call_followup(accepted: bool) -> Dictionary:
	call_handled = true
	call_accepted = accepted
	var follow: Dictionary = CaseFile.current.followup
	return {"thread": follow["thread"], "text": follow["declined" if not accepted else "cut" if call_cut else "accepted"]}


func mark_place(_place_id: String) -> void:
	pass


func can_offer_choice() -> bool:
	return false


# --- The inquiry ------------------------------------------------------------

## The night's records are in and everyone is in place. Each case decides.
func ready_for_inquiry() -> bool:
	return false


func can_start_inquiry() -> bool:
	var moment := "morning" if morning else "night"
	if not CaseFile.current.inquiry.has(moment) or inquiry_solved.has(moment) or inquiry_moment == moment:
		return false
	return _morning_records() if morning else ready_for_inquiry()


func solved(moment: String) -> bool:
	return not CaseFile.current.inquiry.has(moment) or inquiry_solved.has(moment)


func inquiry_thread() -> String:
	if inquiry_moment == "":
		return ""
	var thread: String = CaseFile.current.inquiry[inquiry_moment]["thread"]
	return str(current_step().get("thread", thread))


func inquiry_steps() -> Array:
	return CaseFile.current.inquiry[inquiry_moment]["steps"] if inquiry_moment != "" else []


## The step still waiting for an answer, or nothing.
func current_step() -> Dictionary:
	if inquiry_moment == "" or inquiry_solved.has(inquiry_moment):
		return {}
	return inquiry_steps()[inquiry_step]


func awaits_record(tid: String) -> bool:
	return inquiry_proving and inquiry_open and tid == inquiry_thread()


func start_inquiry() -> void:
	inquiry_moment = "morning" if morning else "night"
	inquiry_step = 0
	inquiry_proving = false
	inquiry_kept = thread_by_id(inquiry_thread())["replies"].duplicate(true)
	inquiry_misses[inquiry_moment] = 0


## The words of the question. A case changes them when the person asking has not been told something.
func question_of_step() -> String:
	return current_step()["ask"]


## Before some questions the player says what the other person cannot know yet.
func open_telling() -> void:
	inquiry_telling = true
	thread_by_id(inquiry_thread())["replies"] = current_step()["tell"].map(func(reply: Dictionary) -> Dictionary: return reply.merged({"told": true, "stays": true, "answer": ""}))


## Choices stay until the right one is sent, so a wrong answer can be corrected.
func open_step() -> void:
	inquiry_open = true
	inquiry_telling = false
	inquiry_proving = false
	var choices: Array = current_step()["choices"].duplicate(true)
	for choice in choices:
		choice["stays"] = true
		choice["deduce"] = choice.get("right", false)
	thread_by_id(inquiry_thread())["replies"] = choices


## Nothing else can be answered while they are reading this one.
func hold_choices(tid: String, selected: Dictionary) -> void:
	var group: String = selected.get("retry_group", selected.get("choice_id", ""))
	inquiry_left = thread_by_id(tid)["replies"].filter(func(reply: Dictionary) -> bool:
		if group != "" and reply.has("choice_id"):
			return reply.get("retry_group", reply["choice_id"]) != group
		return not same_reply(reply, selected))
	thread_by_id(tid)["replies"] = []


func judge(item_id: String) -> Dictionary:
	var step := current_step()
	inquiry_proving = false
	if item_id in step["proof"]:
		return {"answer": step.get("done_for", {}).get(item_id, step["done"]), "proved": true}
	return {"answer": step.get("near", {}).get(item_id, step["weak"]), "proved": false}


## True once the last step of this moment is solved.
func close_step() -> bool:
	inquiry_open = false
	inquiry_proving = false
	var previous := inquiry_thread()
	inquiry_step += 1
	if inquiry_step < inquiry_steps().size():
		var next := inquiry_thread()
		if next != previous:
			thread_by_id(previous)["replies"] = inquiry_kept
			inquiry_kept = thread_by_id(next)["replies"].duplicate(true)
		return false
	inquiry_solved[inquiry_moment] = true
	thread_by_id(previous)["replies"] = inquiry_kept
	inquiry_kept = []
	return true


func miss() -> void:
	inquiry_misses[inquiry_moment] = int(inquiry_misses.get(inquiry_moment, 0)) + 1


## How well the player read the phone, for the ending card.
func deduction_note() -> String:
	var asked := 0
	var missed_answers := 0
	for moment in inquiry_solved:
		asked += CaseFile.current.inquiry[moment]["steps"].size()
		missed_answers += int(inquiry_misses.get(moment, 0))
	if asked == 0:
		return ""
	if missed_answers == 0:
		return "헛짚지 않고 물음 %d개를 풀었습니다." % asked
	return "물음 %d개, 헛짚은 답 %d번" % [asked, missed_answers]


func total_misses() -> int:
	var sum := 0
	for moment in inquiry_misses:
		sum += int(inquiry_misses[moment])
	return sum


## Mail, places, cloud files, searches, posts and memos: how many were opened, and how many there are.
func records_found() -> Array:
	var case := CaseFile.current
	var ids: Array = []
	ids.append_array(case.mails().map(func(mail: Dictionary) -> bool: return read_mail.has(mail["id"])))
	ids.append_array(case.cloud_files().map(func(file: Dictionary) -> bool: return cloud_read.has(file["id"])))
	ids.append_array(case.places().map(func(place: Dictionary) -> bool: return place_read.has(place["id"])))
	ids.append_array(case.pocket_entry_ids().filter(func(id: String) -> bool: return not id.begins_with("store:")).map(func(id: String) -> bool: return pocket_read.has(id)))
	return [ids.count(true), ids.size()]


## How many of the case's secrets this run came across, in the case's own order.
func secrets_found() -> Array:
	return CaseFile.current.secrets.map(func(secret: Dictionary) -> bool:
		var by := str(secret["by"])
		if by.begins_with("read:"):
			return pocket_read.has(by.trim_prefix("read:"))
		return bool(get(by.trim_prefix("is:"))))


## What the player has learned so far, as [who, line]. Only things already read or heard on this phone.
func facts() -> Array:
	return []


## A first push in the right direction, shown before the full hint. Empty when there is only one hint.
func nudge() -> String:
	return str(current_step().get("nudge", "")) if inquiry_open else ""


## The hint for the question on screen comes before the case's own hint.
func hint(unlocked: bool) -> String:
	var step := current_step()
	if not unlocked or step.is_empty() or not inquiry_open:
		return hint_text(unlocked)
	if inquiry_proving:
		return str(step["hint"]) + "\n\n대화의 ＋ 를 눌러 그 기록을 보내면 됩니다. 앱에서 한 번 열어 본 기록만 보낼 수 있습니다."
	return str(step["hint"])


## Which hint is on offer. Answering a question and then proving it is one hint.
func hint_key(unlocked: bool) -> String:
	var step := current_step()
	return hint_text(unlocked) if not unlocked or step.is_empty() or not inquiry_open else str(step["hint"])


## Changes whenever something new is opened, answered, sent or received. Browsing leaves it alone.
func progress_mark() -> String:
	var parts := PackedStringArray([str(inquiry_step), str(inquiry_misses), str(unread_count())])
	for thread in threads:
		parts.append(str(thread["messages"].size()))
	for found: Dictionary in [read_mail, cloud_read, place_read, replied]:
		parts.append(str(found.size()))
	for property in get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and property["type"] == TYPE_BOOL:
			parts.append(str(int(get(property["name"]))))
	return ",".join(parts)


## Nothing is left to find on this path. Only the ending record can go further.
## An ending has begun and is waiting for the player to answer someone.
func scene_waits() -> bool:
	return scene != "" and (name_asked != "" or threads.any(func(thread: Dictionary) -> bool: return thread["replies"].any(func(reply: Dictionary) -> bool: return reply.has("goes_on"))))


func is_over() -> bool:
	return morning_ending != "" or (ending_id != "" and not morning)


func quiet_hint() -> Dictionary:
	if current_step().is_empty() or not (inquiry_open or inquiry_telling):
		return stall_hint()
	var who := str(thread_by_id(inquiry_thread())["name"])
	var does := who + ("가" if (who.unicode_at(who.length() - 1) - 0xAC00) % 28 == 0 else "이")
	if inquiry_telling:
		if open_replies(inquiry_thread()).is_empty():
			return stall_note("messages", "아직 읽지 않은 문자가 있어요.")
		return stall_note("messages", "%s 모르는 연락이 하나 있어요." % does, false, inquiry_thread())
	if inquiry_proving:
		return stall_note("messages", "%s 근거가 될 기록을 기다리고 있어요." % does, false, inquiry_thread())
	return stall_note("messages", "%s 답을 기다리고 있어요." % does, false, inquiry_thread())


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
		deliver(entry["thread"], entry.get("text", ""), entry.get("time", clock), entry.get("photo", -1), entry.get("record", ""), entry.get("line_id", ""))


func can_offer_morning() -> bool:
	return _morning_records() and solved("morning") and not morning_asked and morning_ending == ""


func _morning_records() -> bool:
	return morning and cloud_opened and morning_photo_seen and morning_mail_read


func offer_morning() -> void:
	morning_asked = true
	_ask("morning")


func choose_morning(ending: String) -> void:
	morning_ending = ending


func _ask(moment: String) -> void:
	var asked: Dictionary = CaseFile.current.moments[moment]
	thread_by_id(asked["thread"])["replies"] = asked["replies"].duplicate(true)


## What happens on the phone after this answer. A case that changes it with what the player did overrides this.
func scene_beats(ending: String) -> Array:
	return CaseFile.current.scene(ending)


## The words on an ending's card, for a case where one of them depends on what the player did.
func card_body(_ending: String, body: String) -> String:
	return body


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


## A reminder from the game itself, so it wears the game's own icon and name. Touching it opens the app it is about.
## wait is for a reply or a question the story will still ask about on its own.
func stall_note(app: String, body: String, wait := false, tid := "") -> Dictionary:
	var note := {"app": app, "icon": "game", "title": "수신인", "body": body, "wait": wait}
	return note if tid == "" else note.merged({"at": tid})
