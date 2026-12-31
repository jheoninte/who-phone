class_name StoryDirector
extends Node
## Turns what the player has seen into the next call, message or ending. A case adds its own turns.

var os: PhoneShell
var run: CaseRuntime

var _call_armed := false


## For effects only. Anything the story depends on goes through later().
func after(seconds: float, action: Callable) -> void:
	create_tween().tween_callback(action).set_delay(seconds)


## Runs one of this node's own methods later. It is saved until it runs, so a reload cannot lose it.
func later(seconds: float, beat: Callable) -> void:
	var entry := {"beat": beat.get_method(), "args": beat.get_bound_arguments(), "seconds": seconds}
	run.beats.append(entry)
	after(seconds, func() -> void:
		run.beats.erase(entry)
		beat.call())


func is_coming(beat: Callable) -> bool:
	return run.beats.any(func(entry: Dictionary) -> bool: return entry["beat"] == beat.get_method())


func start() -> void:
	later(3.0, message.bind(CaseFile.current.first_thread, CaseFile.current.first_text))


func resume() -> void:
	var waiting := run.beats
	run.beats = []
	for entry in waiting:
		later(entry["seconds"], Callable(self, entry["beat"]).bindv(entry["args"]))
	_call_armed = is_coming(_try_call)
	os.hands.set_to(run.hands)
	_paper_again()
	var goes_on := is_coming(_beat) or is_coming(_answer) or is_coming(_show_card) or _scene_goes_on()
	if run.scene != "" and run.card == "" and not goes_on:
		later(1.0, _beat.bind(run.scene_step))
	if run.card != "":
		_show_card(run.card)


func unlocked() -> void:
	run.track_once("unlock_ok")
	if _call_armed or run.call_handled:
		return
	_call_armed = true
	later(9.0, _try_call)


## photo is an index into the case's received photos.
func message(tid: String, text: String, photo := -1, line_id := "") -> void:
	os.show_typing(tid, false)
	run.deliver(tid, text, StoryClock.clock_text(), photo, "", line_id)
	var thread := run.thread_by_id(tid)
	if thread.is_empty():
		return
	if os.is_reading(tid):
		thread["unread"] = false
		os.sound.alert("receive_here")
	else:
		os.notify({"app": "messages", "title": thread["name"], "body": thread["preview"], "thread": tid})
	os.refresh_app("messages")
	os.home.refresh()
	thread_seen(tid)


## The same, after a moment of typing dots for a player who has the conversation open.
func type_message(tid: String, text: String) -> void:
	os.show_typing(tid, true)
	later(1.4 + minf(text.length() * 0.06, 2.0), message.bind(tid, text))


## Takes back the last message they sent. Its notification goes with it.
func take_back(tid: String) -> void:
	run.take_back(tid)
	os.withdraw(tid)
	os.refresh_app("messages")


## Called once every story minute. Cases use it for people who act on their own.
func minute_passed() -> void:
	watch_promo()


## The case's reserved app comes out once, two quiet minutes in a row after the night has begun: nobody is about
## to write or ring, no question is waiting, and the player is not in the middle of a conversation or a photo.
func watch_promo() -> void:
	if CaseFile.current.promo.is_empty() or run.promo_told:
		return
	var busy := story_waiting() or os.locked or os.switching or os.has_banner() or os.alert.visible or os.ending.visible or os.phone_call.visible
	if busy or run.room_dark or run.morning or run.choice_offered or run.inquiry_proving or run.unread_count() > 0 or os.front in ["messages", "camera", "store"]:
		run.promo_calm = 0
		return
	run.promo_calm += 1
	if run.promo_calm >= 2:
		run.promo_told = true
		run.track_once("promo_shown")
		os.notify(CaseFile.current.promo.duplicate())


## True while a call, message, or scheduled visit is still on its way.
func story_waiting() -> bool:
	if not run.beats.is_empty():
		return true
	if not run.call_handled and run.ending_id == "":
		return true
	return false


# --- What the player does ---------------------------------------------------

## Called after anything that may have completed the picture. Cases decide what comes next.
func progressed() -> void:
	check_inquiry()
	check_choice()
	check_morning()


func thread_seen(tid: String) -> void:
	if os.is_reading(tid):
		run.remember_record("talk:" + tid)
	for entry in run.thread_by_id(tid)["messages"]:
		if entry.has("record"):
			pocket_seen(entry["record"])


## The player went home or left a conversation.
func stepped_away() -> void:
	pass


func call_finished(accepted: bool) -> void:
	if run.call_handled:
		return
	run.first_call_beats = run.last_call_beats.duplicate()
	run.track_once("call_done", "accepted" if accepted else "declined")
	var follow := run.call_followup(accepted)
	later(4.0, _follow_up.bind(follow["thread"], follow["text"]))


func _follow_up(tid: String, text: String) -> void:
	message(tid, text)
	progressed()


func photo_seen(pid: String) -> void:
	run.remember_record(pid)
	if pid == CaseFile.current.morning_photo_id:
		run.morning_photo_seen = true
	for photo in run.deleted_library():
		if photo["id"] == pid:
			run.deleted_seen = true
	for photo in run.hidden_library():
		if photo["id"] == pid:
			run.hidden_seen = true
	progressed()


func place_seen(place_id: String) -> void:
	run.remember_record("place:" + place_id)
	run.place_read[place_id] = true
	run.mark_place(place_id)


## An installed app, or the call list, that can be sent as a record from now on.
func pocket_seen(kind: String) -> void:
	if not run.pocket_read.has(kind) and not CaseFile.current.pocket_entry(kind).is_empty():
		os.sound.haptic("hap_tap_soft")
	run.pocket_read[kind] = true
	run.remember_record(kind if kind.contains(":") else "app:" + kind)


## The player switched the light of their own room from the camera.
func room_light(on: bool) -> void:
	run.room_dark = not on
	os.sound.play("switch", -3.0)
	os.sound.haptic("hap_double_tick")
	os.refresh_app("camera")
	progressed()


## The phone has just started charging, from the player's own charger or the one in the story.
func plugged_in() -> void:
	pass


func note_seen(note_id: String) -> void:
	run.remember_record("note:" + note_id)


func note_opened() -> void:
	run.note_opened = true
	progressed()


func mail_seen(mail: Dictionary) -> void:
	run.read_mail[mail["id"]] = true
	run.remember_record("mail:" + str(mail["id"]))
	if mail["locked"]:
		run.mail_opened = true
	if mail["id"] == "morning":
		run.morning_mail_read = true
	progressed()
	os.home.refresh()


func cloud_opened() -> void:
	run.cloud_opened = true
	progressed()


func cloud_seen(file_id: String) -> void:
	run.cloud_read[file_id] = true
	run.remember_record("cloud:" + file_id)


func evidence_sent(tid: String, item_id: String) -> void:
	var item := run.evidence_item(item_id)
	if item.is_empty():
		return
	Analytics.track("evidence_sent", CaseFile.current.id, item_id)
	var again := run.already_shown(tid, item_id)
	run.send_evidence(tid, item, StoryClock.clock_text())
	os.sound.play("sent", -9.0)
	os.refresh_app("messages")
	## Nobody has time for a record while the ending is happening.
	if run.scene != "":
		return
	var judged := run.awaits_record(tid)
	var reply := run.judge(item_id) if judged else CaseFile.current.reaction(tid, item_id, run, again)
	if judged:
		os.refresh_app("messages")
	var answer := str(reply.get("answer", ""))
	if answer == "":
		_after_answer(reply)
		return
	if not judged:
		run.mark_shown(tid, item_id)
	_write_back(tid, reply)


func reply_sent(tid: String, reply: Dictionary) -> void:
	run.track_once("reply_sent", tid)
	run.send_reply(tid, reply["label"], StoryClock.clock_text(), reply)
	if reply.has("deduce"):
		run.hold_choices(tid, reply)
	os.sound.play("sent", -9.0)
	os.refresh_app("messages")
	var answer := str(reply["answer"])
	if answer == "":
		_after_answer(reply)
		return
	_write_back(tid, reply)


## They read, then write. An answer that opens with "…" starts, stops and starts again before it comes.
## A reply with a slip sends those words first and takes them back.
func _write_back(tid: String, reply: Dictionary) -> void:
	var answer := str(reply["answer"])
	var wait := 1.1
	after(wait, func() -> void: os.show_typing(tid, true))
	if reply.has("slip"):
		later(wait + 1.3, message.bind(tid, reply["slip"]))
		later(wait + 2.6, take_back.bind(tid))
		wait += 3.6
		after(wait, func() -> void: os.show_typing(tid, true))
	elif answer.begins_with("…"):
		after(wait + 1.3, func() -> void: os.show_typing(tid, false))
		wait += 2.5
		after(wait, func() -> void: os.show_typing(tid, true))
	later(wait + 1.3 + minf(answer.length() * 0.05, 1.8), _answer.bind(tid, reply))


func _answer(tid: String, reply: Dictionary) -> void:
	os.show_typing(tid, false)
	if reply.has("next"):
		run.thread_by_id(tid)["replies"].append_array(reply["next"].duplicate(true))
	message(tid, reply["answer"])
	_after_answer(reply)


func _after_answer(reply: Dictionary) -> void:
	if reply.has("deduce"):
		_judge_answer(reply)
	elif reply.has("proved"):
		_judge_record(reply["proved"])
	elif reply.has("morning"):
		run.choose_morning(reply["morning"])
		_live_through(reply["morning"], "morning")
	elif reply.has("ending"):
		run.choose_ending(reply["ending"])
		_live_through(reply["ending"], "branch")
	elif reply.has("goes_on"):
		_next_beat()
	elif reply.has("told"):
		run.inquiry_telling = false
		run.thread_by_id(run.inquiry_thread())["replies"] = []
		os.refresh_app("messages")
		later(1.6, _ask_step)
	else:
		progressed()


# --- The ending, on the phone -------------------------------------------------

## A case may let its ending happen on the phone first. The card then only says what the phone could not show.
func _live_through(ending_id: String, kind: String) -> void:
	var beats := run.scene_beats(ending_id)
	if beats.is_empty():
		later(3.0, _show_card.bind(kind))
		return
	run.scene = ending_id
	for thread in run.threads:
		run.scene_left[thread["id"]] = thread["replies"]
		thread["replies"] = []
	os.refresh_app("messages")
	later(beats[0][0], _beat.bind(0))


## say, take_back: [thread, text]. typing: [thread, on]. hear: [sound, caption, gain, vibration]. voice: [words].
## clock: [day, hour, minute]. ask: [thread, reply], waits for the player. name: [thread], waits for a name.
## dial: [who, lines]. ring: [who]. missed: []. hands: [whose]. wipe: [app, title, text]. off: [], or [thread, text, seconds] for
## words that arrive while the finger is on the slider. unsend: [thread], everything of today, one by one.
## dark: [picture, [[day, hour, minute], …], dawn], hours in front of the glass.
## paper: [sheet], stays until paper_off and waits for the player if it has a button.
## Anything else goes to the case's own _own_beat().
func _beat(step: int) -> void:
	run.scene_step = step
	var beat: Array = run.scene_beats(run.scene)[step]
	var busy: bool = os.phone_call.visible and beat[1] != "missed" or os.alert.visible and beat[1] in ["dial", "ring", "hands", "clock", "wipe", "dark", "paper", "off"]
	if busy or os.hint_ad.visible or os.ending.visible:
		later(1.0, _beat.bind(step))
		return
	match beat[1]:
		"say":
			message(beat[2], beat[3])
		"take_back":
			take_back(beat[2])
		"typing":
			os.show_typing(beat[2], beat[3])
		"hear":
			var case := CaseFile.current
			var authored := GamePreferences.language == "ko" or (case is AddresseeCase and case.edition_id == "jp")
			os.sound_cue(beat[2], beat[3] if authored else "", beat[4])
		"voice":
			os.hear(beat[2], 1.6 + beat[2].length() * 0.09)
		"clock":
			os.hands.pass_time(StoryClock.skip_to(beat[2]))
		"ask":
			run.suggest(beat[2], [beat[3].merged({"goes_on": true, "answer": ""})])
			os.refresh_app("messages")
			return
		"name":
			run.name_asked = beat[2]
			os.refresh_app("messages")
			return
		"dial":
			run.log_call(beat[2], "outgoing")
			os.phone_call.closed.connect(_next_beat, CONNECT_ONE_SHOT)
			os.phone_call.speak_to(beat[2], beat[3])
			return
		"ring":
			os.ring(beat[2], func(_accepted: bool) -> void: pass)
		"missed":
			os.phone_call.give_up()
			run.log_call(beat[2], "missed")
			os.home.refresh()
		"hands":
			run.hands = beat[2]
			os.taken()
			if run.hands == "asleep":
				os.sound.play("lock", -6.0)
			os.hands.set_to(run.hands)
		"wipe":
			_wipe(beat)
		"off":
			run.hands = "off"
			if beat.size() > 2:
				_off_with(beat)
			else:
				os.hands.set_to("off")
		"unsend":
			_unsend(beat[2])
			return
		"dark":
			os.sound.play("key", -14.0)
			var hours: Array = beat[3].map(StoryClock.skip_to)
			os.hands.lie_dark(beat[2], hours, beat[4])
			after(PhoneHands.dark_time(hours), _next_beat)
			return
		"paper":
			os.paper.lay(beat[2])
			if beat[2].has("button"):
				os.paper.pressed_button.connect(_next_beat, CONNECT_ONE_SHOT)
				return
		"paper_off":
			os.paper.take_away()
		_:
			if _long_beat(beat):
				return
			if not _own_beat(beat):
				later(3.0, _beat.bind(step))
				return
	_next_beat()


## The beat after the one that has just happened, or the card.
func _next_beat() -> void:
	var beats := run.scene_beats(run.scene)
	var step := run.scene_step + 1
	if step < beats.size():
		later(beats[step][0], _beat.bind(step))
	else:
		later(3.4, _show_card.bind("morning" if run.scene == run.morning_ending else "branch"))


## What someone sent today disappears line by line while the player looks at it.
func _unsend(tid: String) -> void:
	if run.scene == "":
		return
	var left: Array = run.thread_by_id(tid)["messages"].filter(func(entry: Dictionary) -> bool: return entry["from"] == "them" and not entry.has("unsent") and entry.get("day", StoryClock.day) == StoryClock.day)
	if left.is_empty():
		_next_beat()
		return
	take_back(tid)
	after(0.34, _unsend.bind(tid))


func _off_with(beat: Array) -> void:
	os.banners_in_front(true)
	os.hands.set_to("off", beat[4])
	after(1.7, message.bind(beat[2], beat[3]))
	after(1.7 + beat[4], func() -> void: os._hide_banner())
	after(3.4 + beat[4], func() -> void: os.banners_in_front(false))


## The sheet that was lying there when the game was closed.
func _paper_again() -> void:
	if run.scene == "":
		return
	var sheet := {}
	for beat: Array in run.scene_beats(run.scene).slice(0, run.scene_step + 1):
		if beat[1] == "paper":
			sheet = beat[2]
		elif beat[1] == "paper_off":
			sheet = {}
	if not sheet.is_empty() and not sheet.has("button"):
		os.paper.lay(sheet)


## A case whose own beat was half done when the game was closed.
func _scene_goes_on() -> bool:
	return false


## False keeps the scene waiting at this beat.
func _own_beat(_beat_now: Array) -> bool:
	return true


## True when the case will call _next_beat() itself, once this beat is over.
func _long_beat(_beat_now: Array) -> bool:
	return false


## Someone else's finger opens an app, and answers its question about deleting everything.
func _wipe(beat: Array) -> void:
	os.open_app(beat[2])
	after(1.1, func() -> void: os.alert.present(beat[3], beat[4], [["취소", Callable()], ["삭제", Callable()]]))
	after(2.0, func() -> void:
		os.hands.press(Vector2(Ui.W * 0.5 + 72, os.alert.last_button())))
	after(2.35, func() -> void:
		os.alert.visible = false
		os.sound.play("key", -8.0)
		os.go_home())


## The player's own name, or nothing. It is kept on this device only.
func name_given(name: String) -> void:
	var tid: String = run.name_asked
	if tid == "":
		return
	run.name_asked = ""
	run.told_name = name != ""
	EndingRecord.keep_plate(name, CaseFile.current.edition_id)
	var asked: Array = run.scene_beats(run.scene)[run.scene_step]
	run.send_reply(tid, name if name != "" else asked[3], StoryClock.clock_text())
	os.sound.play("sent", -9.0)
	os.refresh_app("messages")
	_write_back(tid, {"answer": asked[4] % name if name != "" else asked[5], "goes_on": true})


# --- The inquiry ------------------------------------------------------------

func check_inquiry() -> void:
	if run.can_start_inquiry() and not is_coming(_start_inquiry):
		later(7.0, _start_inquiry)


func _start_inquiry() -> void:
	if os.ending.visible or os.phone_call.visible or is_coming(_answer):
		later(2.0, _start_inquiry)
		return
	run.start_inquiry()
	_lead_in()


func _lead_in() -> void:
	var wait := 0.2
	for line in run.current_step().get("lead", []):
		later(wait, message.bind(run.inquiry_thread(), line))
		wait += 2.4
	if run.current_step().has("tell"):
		later(wait, _wait_to_be_told)
		return
	later(wait, _ask_step)


func _wait_to_be_told() -> void:
	run.open_telling()
	os.refresh_app("messages")


func _ask_step() -> void:
	if run.current_step().is_empty():
		return
	run.open_step()
	message(run.inquiry_thread(), run.question_of_step())


func _judge_answer(reply: Dictionary) -> void:
	var tid := run.inquiry_thread()
	if not reply["deduce"]:
		if not reply.get("no_miss", false):
			run.miss()
		run.thread_by_id(tid)["replies"] = run.inquiry_left
		os.refresh_app("messages")
	elif run.current_step().get("proof", []).is_empty():
		_judge_record(true)
	else:
		run.inquiry_proving = true
		os.refresh_app("messages")


func _judge_record(proved: bool) -> void:
	if not proved:
		run.miss()
		run.inquiry_proving = true
		os.refresh_app("messages")
		return
	Analytics.track("deduction", CaseFile.current.id, "%s_%d" % [run.inquiry_moment, run.inquiry_step + 1])
	if not run.close_step():
		later(2.6, _lead_in)
		return
	os.refresh_app("messages")
	inquiry_closed(run.inquiry_moment)
	progressed()


## Everything has been answered. Cases use it for what that changes.
func inquiry_closed(_moment: String) -> void:
	pass


# --- The two questions ------------------------------------------------------

func check_choice() -> void:
	if run.can_offer_choice() and not is_coming(_offer_choice):
		later(8.0, _offer_choice)


func check_morning() -> void:
	if run.can_offer_morning() and not is_coming(_ask_morning):
		later(6.0, _ask_morning)


func _offer_choice() -> void:
	if os.ending.visible or is_coming(_answer):
		later(2.0, _offer_choice)
		return
	run.offer_choice()
	run.track_once("night_question")
	_put_question("night")


func _ask_morning() -> void:
	if is_coming(_answer):
		later(2.0, _ask_morning)
		return
	run.offer_morning()
	_put_question("morning")


func _put_question(moment: String) -> void:
	var asked: Dictionary = CaseFile.current.moments[moment]
	message(asked["thread"], run.question(moment))
	var saved := AutoSave.snapshot(os).duplicate(true)
	saved["run"].erase("checkpoints")
	run.checkpoints[moment] = saved


func _try_call() -> void:
	if run.call_handled:
		return
	if not os.can_ring():
		later(2.0, _try_call)
		return
	place_call(CaseFile.current.caller, CaseFile.current.call_lines, call_finished, CaseFile.current.caller_id)


## They did not take the player's call, and write instead.
func call_unanswered(person_id: String) -> void:
	var answer := run.dial_answer(person_id, "no_answer")
	var reply_id: String = answer.get("reply_id", "")
	if reply_id.is_empty() or run.dialed.has(reply_id) or run.scene != "":
		return
	run.dialed[reply_id] = true
	type_message(answer["thread"], answer["text"])


## Nothing may depend on the call being heard: whoever was refused or cut off writes the part that matters.
## Rings now. done(accepted) runs once the call is over, so check os.can_ring() first.
func place_call(who: String, lines: Array, done: Callable, person_id := "") -> void:
	os.ring(who, func(accepted: bool) -> void:
		run.log_call(who, "incoming" if accepted else "missed", person_id)
		os.home.refresh()
		os.refresh_app("phone")
		if accepted:
			os.phone_call.closed.connect(func() -> void:
				run.last_call_beats = os.phone_call.heard_beats.duplicate()
				run.call_cut = run.last_call_beats.size() < lines.size()
				done.call(true), CONNECT_ONE_SHOT)
			os.phone_call.talk(lines)
		else:
			run.last_call_beats.clear()
			run.call_cut = false
			done.call(false))


# --- Story cards ------------------------------------------------------------

const LETTER_COMES := "편지 한 통이 도착했습니다"


## The card is remembered until it is dismissed, so it is still there after a reload.
func _show_card(kind: String) -> void:
	run.card = kind
	run.scene = ""
	for tid in run.scene_left:
		run.thread_by_id(tid)["replies"] = run.scene_left[tid]
	run.scene_left = {}
	run.name_asked = ""
	run.hands = ""
	os.paper.take_away()
	after(1.3, func() -> void: os.hands.set_to(run.hands))
	match kind:
		"night":
			var night := CaseFile.current.ending("")
			night["body"] = run.card_body("", night["body"])
			os.ending.present(night, "계속 보기", _after_night_card)
		"branch":
			_show_ending(run.ending_id)
		"morning":
			_show_ending(run.morning_ending)
		"plate":
			if EndingRecord.letter_waiting(CaseFile.current):
				os.ending.name_plate(CaseFile.current.plate, LETTER_COMES, _show_card.bind("letter"))
			else:
				os.ending.name_plate(CaseFile.current.plate, "기록 하나가 더 있습니다", _show_card.bind("epilogue"))
		"letter":
			## The night that leads on to a morning still has its morning.
			if run.ending_id == CaseFile.current.continues and not run.morning:
				os.ending.letter(on_to_the_next, CaseFile.current.continue_label, _begin_morning)
			else:
				os.ending.letter(on_to_the_next, "기록 다시 보기", _after_last_card)
		"epilogue":
			var last: Dictionary = CaseFile.current.epilogue
			os.ending.present(last, last["next"], on_to_the_next, true, "기록 다시 보기", _after_last_card)


func _show_ending(ending_id: String) -> void:
	EndingRecord.add(ending_id, CaseFile.current.edition_id)
	Analytics.ending_seen(CaseFile.current, ending_id, run.morning)
	var card := CaseFile.current.ending(ending_id)
	var moment := "morning" if run.morning else "night"
	if ending_id != CaseFile.current.continues and run.checkpoints.has(moment):
		card["rewind"] = moment
	card["body"] = run.card_body(ending_id, card["body"]) + run.closing_note(ending_id)
	var note := run.deduction_note()
	var tally := "결말 %d/%d" % [EndingRecord.seen_in(CaseFile.current).size(), CaseFile.current.ending_ids().size()]
	card["note"] = tally if note == "" else note + " · " + tally
	if CaseFile.current.people.any(func(person: Dictionary) -> bool: return person.get("tally", false) and person["needs"] == ending_id):
		var found := run.records_found()
		EndingRecord.keep_tally(CaseFile.current.id, run.total_misses(), found[0], found[1], CaseFile.current.edition_id)
	var plated: bool = CaseFile.current.plate.get("ending", "") == ending_id
	if EndingRecord.letter_waiting(CaseFile.current) and not plated:
		if ending_id != CaseFile.current.continues:
			run.track_once("case_complete", ending_id)
		os.ending.present(card, LETTER_COMES, _show_card.bind("letter"))
	elif ending_id == CaseFile.current.continues:
		os.ending.present(card, CaseFile.current.continue_label, _begin_morning)
	else:
		run.track_once("case_complete", ending_id)
		if plated:
			os.ending.present(card, "작은 문패 보기", _show_card.bind("plate"), true)
		elif _epilogue_after(ending_id):
			os.ending.present(card, "기록 하나가 더 있습니다", _show_card.bind("epilogue"), true)
		else:
			os.ending.present(card, "기록 다시 보기", _after_last_card, true)


## After the ending it belongs to, and after whichever last ending the player reaches first.
func _epilogue_after(ending_id: String) -> bool:
	var case := CaseFile.current
	if case.epilogue.is_empty():
		return false
	if case.epilogue.get("only", false):
		return ending_id == case.epilogue["ending"]
	var others := Array(EndingRecord.seen_in(case)).filter(func(id: String) -> bool: return id != ending_id and id != case.continues)
	return others.is_empty() or ending_id == case.epilogue["ending"]


func on_to_the_next() -> void:
	run.card = ""
	CaseShelf.next_up = CaseFile.current.epilogue.get("case", "")
	os.put_down()


func _after_last_card() -> void:
	run.card = ""
	os.go_home()


func _after_night_card() -> void:
	run.card = ""
	os.go_home()
	check_choice()


func _begin_morning() -> void:
	run.card = ""
	run.track_once("morning_start")
	StoryClock.begin_morning()
	os.notices.clear()
	run.begin_morning(StoryClock.clock_text())
	var told := {}
	for entry in CaseFile.current.morning_messages:
		told[entry["thread"]] = true
	for tid in told:
		var thread := run.thread_by_id(tid)
		os.notices.push_front({"app": "messages", "title": thread["name"], "body": thread["preview"], "thread": tid, "time": thread["time"]})
	os.notices.append_array(CaseFile.current.morning_notices.duplicate(true))
	if not run.promo_told and not CaseFile.current.promo.is_empty():
		run.promo_told = true
		os.notices.append(CaseFile.current.promo.merged({"time": "7:00"}))
	var mail := CaseFile.current.morning_mail()
	os.notices.push_front({"app": "mail", "title": mail["from"], "body": mail["subject"], "mail": mail["id"], "time": str(mail["time"]).get_slice(" ", 2).trim_prefix("0")})
	## Newest on top, the way a phone stacks what came in overnight.
	var minutes := func(notice: Dictionary) -> int: return int(str(notice["time"]).get_slice(":", 0)) * 60 + int(str(notice["time"]).get_slice(":", 1))
	var order: Array = os.notices.duplicate()
	os.notices.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var gap: int = minutes.call(a) - minutes.call(b)
		return gap > 0 if gap != 0 else order.find(a) < order.find(b))
	os.start_morning()
