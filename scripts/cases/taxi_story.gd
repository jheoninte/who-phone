class_name TaxiStory
extends StoryDirector

const RELATION_QUESTION := "서류에 적어야 해서요. 임지안 씨하고는 어떤 관계십니까?"
## 010-****-9012 comes for the phone. 010-****-7741 asks for it from Mangwon.

enum Step { TEXTS, COME, SILENCE, ARRIVE, DONE }

const NEVER := -1


func start() -> void:
	_call_armed = true
	later(0.6, _preview_driver_log)
	later(4.6, _try_call)


func _preview_driver_log() -> void:
	if os.driver_seat != null:
		os.driver_seat.preview()
		later(3.8, _dismiss_driver_log)


func _dismiss_driver_log() -> void:
	if os.driver_seat != null:
		os.driver_seat.dismiss_preview()


const REPORT_WORDS := "(나) 상수동 오피스텔 402호에 사람이 쓰러져 있을 수 있습니다."


func driver_line_confirmed(index: int) -> void:
	if index == 3:
		later(1.5, _offer_driver_report)
	progressed()


func _offer_driver_report() -> void:
	if run.report_made or run.morning or run.ending_id != "":
		return
	if not os.can_ring() or os.paper.showing:
		later(1.0, _offer_driver_report)
		return
	os.paper.lay({"title": "402호 신고", "office": "상수동 오피스텔",
		"foot": "402호에 사람이 쓰러져 있을 수 있습니다. 먼저 알려야 합니다.", "button": "119에 연락하기"})
	os.paper.pressed_button.connect(_dial_driver_report, CONNECT_ONE_SHOT)


func _dial_driver_report() -> void:
	os.paper.take_away()
	run.log_call("119", "outgoing")
	os.phone_call.closed.connect(_driver_report_closed, CONNECT_ONE_SHOT)
	os.phone_call.speak_to("119", ["네, 119입니다. 어디세요?", REPORT_WORDS,
		"신고자분은 지금 현장에 계세요?", "(나) 아니요. 택시 안입니다.", "바로 보내겠습니다. 이 번호로 다시 연락드릴게요."])


func _driver_report_closed() -> void:
	if 1 not in os.phone_call.heard_beats:
		later(1.0, _offer_driver_report)
		return
	run.report_made = true
	progressed()


func thread_seen(tid: String) -> void:
	super(tid)
	if tid == "ondam" and os.is_reading(tid):
		run.bank_return_read = true
	if tid == "sister" and os.is_reading(tid):
		if run.thread_by_id(tid)["messages"].any(func(entry: Dictionary) -> bool:
			return entry.get("record", "") == "driver:first_call"):
			pocket_seen("driver:first_call")


func _follow_up(tid: String, text: String) -> void:
	super(tid, text)
	if tid == "sister" and (not run.call_accepted or run.call_cut):
		run.thread_by_id(tid)["messages"].back()["record"] = "driver:first_call"
		if os.is_reading(tid):
			pocket_seen("driver:first_call")


func resume() -> void:
	super()
	if run.morning and run.ending_id == CaseFile.current.continues:
		run.engine_off = true
		progressed()
	elif not run.morning and run.ending_id == "" and run.driver_lines.size() == 4 and not run.report_made and not is_coming(_offer_driver_report):
		later(1.0, _offer_driver_report)


func _begin_morning() -> void:
	super()
	progressed()


func _offer_choice() -> void:
	if StoryClock.total() < 23 * 1440 + 235:
		StoryClock.skip_to([23, 3, 55])
	super()


func _ask_morning() -> void:
	if is_coming(_final_choice_prompt) or is_coming(_open_final_choice) or run.morning_asked:
		return
	if StoryClock.total() < 23 * 1440 + 470:
		StoryClock.skip_to([23, 7, 50])
	message("detective", "하린 씨 책상에 ‘아침에 낼 것, 9월 22일 영상’이라고 적힌 쪽지가 있었습니다. 봉투는 없습니다. 그날 조수석에 있던 사람이 말해 주지 않으면 사고는 지금 적힌 이름 그대로 남습니다.")
	later(5.0, _final_choice_prompt)


func _final_choice_prompt() -> void:
	os.hear("(지안) 기사님. 저 이제 어디로 가야 돼요?")
	later(4.2, _open_final_choice)


func _open_final_choice() -> void:
	super._ask_morning()


func _own_beat(beat: Array) -> bool:
	match beat[1]:
		"taxi_engine_off":
			run.engine_off = true
			os.darken_screen_glass(4.0)
			os.sound.stop_song()
			os.sound.set_air("taxi_roof_rain")
			os.sound_cue("taxi_engine_off")
		"taxi_reserved_message":
			if not run.reservation_delivered:
				run.reservation_delivered = true
				message("harin", "일어났어? 혼자 가면 무섭잖아. 오늘 같이 가 줄게. 택시비는 내가 낸다.")
				run.thread_by_id("harin")["messages"].back()["scheduled"] = "12월 22일 23:10에 예약한 메시지"
				os.open_app("messages", {"thread": "harin"})
		"taxi_unlock_notice":
			os.notify({"app": "settings", "title": "02:39 · 어젯밤 알림", "body": "화면 잠금 암호가 꺼졌습니다."})
		"taxi_insurance_update":
			run.correction_received = true
			os.refresh_app("mail")
			os.notify({"app": "mail", "title": "다온손해보험", "body": "운전자 정정 요청이 접수되었습니다. 상태: 확인 중", "mail": "insurance_correction"})
		"taxi_final_reply":
			run.send_reply("detective", "방금 내린 손님입니다.", StoryClock.clock_text())
			os.open_app("messages", {"thread": "detective"})
		"taxi_show_insurance":
			os.open_app("mail", {"mail": "insurance"})
		"taxi_delete_voicemail":
			run.voicemail_erased = true
			run.pocket_read.erase("c5_ev_voicemail_night")
			run.pocket_read.erase("c5_ev_voicemail_clear")
			os.open_app("voicemail")
		"taxi_delete_chat":
			run.restored_chat_erased = true
			run.cloud_read.erase("vault")
			run.pocket_read.erase("taxi:restored_chat")
			os.open_app("photos", {"album": "deleted"})
		"taxi_look_at_note":
			os.open_app("notes", {"note": "leave"})
		"taxi_overwritten":
			run.footage_overwritten = true
			os.driver_seat.show_overwritten()
	return true


func _long_beat(beat: Array) -> bool:
	match beat[1]:
		"taxi_headlights":
			if run.headlights_progress >= 1.0:
				_next_beat()
				return true
			var view := TaxiHeadlights.new()
			os.add_child(view)
			os.move_child(view, os.ending.get_index())
			view.setup(run)
			view.finished.connect(func() -> void:
				view.queue_free()
				_next_beat(), CONNECT_ONE_SHOT)
			return true
		"taxi_relation_call":
			if not os.can_ring():
				later(1.0, _beat.bind(run.scene_step))
				return true
			place_call("남 형사", [RELATION_QUESTION], _relation_call_closed)
			return true
	return false


func _relation_call_closed(accepted: bool) -> void:
	if not accepted or run.call_cut:
		message("detective", RELATION_QUESTION)
	_next_beat()


func _show_card(kind: String) -> void:
	if os.driver_seat != null:
		os.driver_seat.hide()
	super(kind)


func _lead_in() -> void:
	if run.inquiry_moment == "morning" and run.inquiry_step == 1:
		os.hear("(지안) 하린이라고 떠 있네요. …저 눈 감고 있었어요.")
		if not run.voicemail_clear:
			later(5.5, _ask_for_voicemail)
		later(10.0, _ask_step)
		return
	super()


func inquiry_closed(moment: String) -> void:
	if moment == "morning":
		message("detective", "임도경 씨는 지금 저희 서 1층에 앉아 있습니다. 임지안 씨는 이제 피의자가 아닙니다.")
		os.hear("(지안) 언니가 늦었다고 했어요. 제가 어떻게 안 믿어요.")


func _ask_for_voicemail() -> void:
	os.hear("(지안) 음성 메시지도 와 있던데요. 기사님이 한번 들어 봐 주실래요?")


func photo_seen(pid: String) -> void:
	run.photo_marks(pid)
	super(pid)
	_refresh_questions()


func note_opened() -> void:
	super()
	_refresh_questions()
	_refresh_pickup_replies()


func call_finished(accepted: bool) -> void:
	if accepted and 2 in run.last_call_beats:
		pocket_seen("driver:first_call")
	super(accepted)
	later(5.0, _watch)


func progressed() -> void:
	_refresh_questions()
	if run.has_everything() and not run.arrived and run.step <= Step.ARRIVE:
		run.step = Step.ARRIVE
		run.step_at = StoryClock.total()
	super()


func _after_answer(reply: Dictionary) -> void:
	if reply.has("expose"):
		run.expose_truth = true
	if reply.has("caught_name"):
		run.caught_name = true
	if reply.has("caught_drop"):
		run.caught_drop = true
	if reply.has("sister_saw_secret"):
		run.sister_saw_secret = true
	if reply.has("asked_secret"):
		run.asked_secret = true
	if reply.has("waits"):
		run.step_at += int(reply["waits"])
	super(reply)


func story_waiting() -> bool:
	if super():
		return true
	if run.morning:
		return run.morning_ending == "" and run.morning_at != NEVER
	if run.ending_id != "":
		return false
	if run.choice_offered:
		return run.nudge_at != NEVER
	return run.step < Step.DONE


func minute_passed() -> void:
	if not run.call_handled or not run.beats.is_empty() or os.ending.visible or os.phone_call.visible:
		return
	var now := StoryClock.total()
	if run.morning:
		_wait_in_the_morning(now)
	elif run.ending_id != "":
		return
	elif run.choice_offered:
		_wait_for_the_answer(now)
	elif run.step_at == 0:
		run.step_at = now + 2
	elif now >= run.step_at:
		_take_step()


func _take_step() -> void:
	match run.step:
		Step.TEXTS:
			_next(3)
			later(0.4, type_message.bind("unknown", TaxiCase.FIRST_JIAN))
			later(4.2, type_message.bind("unknown", TaxiCase.JIAN_LINES[0]))
			later(8.0, type_message.bind("unknown", TaxiCase.JIAN_LINES[1]))
			later(11.6, type_message.bind("unknown", TaxiCase.JIAN_LINES[2]))
		Step.COME:
			_next(4)
			message("unknown", TaxiCase.HERE, -1, "c5_line_pickup_arrived")
		Step.SILENCE:
			_notice_silence()
		Step.ARRIVE:
			_arrive()


func _next(minutes: int) -> void:
	run.step += 1
	run.step_at = StoryClock.total() + minutes


func _notice_silence() -> void:
	var thread: Dictionary = run.thread_by_id("unknown")
	if thread["unread"]:
		if os.can_ring():
			place_call("010-****-9012", TaxiCase.SECOND_CALL, _second_call_over)
		return
	_next(5)
	if run.thread_by_id("unknown")["messages"].any(func(entry: Dictionary) -> bool: return entry["from"] == "me"):
		return
	run.ignored += 1
	type_message("unknown", TaxiCase.READ_NO_ANSWER)


func _second_call_over(accepted: bool) -> void:
	_next(5)
	if not accepted:
		run.ignored += 1
	var after_all: String = TaxiCase.SECOND_CUT if run.call_cut else TaxiCase.SECOND_TAKEN
	later(3.0, message.bind("unknown", after_all if accepted else TaxiCase.SECOND_DECLINED))


func _arrive() -> void:
	run.step = Step.DONE
	run.arrived = true
	_refresh_pickup_replies()
	if not run.thread_by_id("unknown")["messages"].any(func(entry: Dictionary) -> bool: return entry.get("line_id", "") == "c5_line_pickup_arrived"):
		message("unknown", TaxiCase.HERE, -1, "c5_line_pickup_arrived")
	var close := TaxiCase.SISTER_CLOSE if run.expose_truth else "기사님, 지금 어디세요? 망원 골목으로 오고 계시죠?"
	later(1.6, message.bind("sister", close))

	progressed()


func _wait_for_the_answer(now: int) -> void:
	if run.nudge_at == 0:
		run.nudge_at = now + 4
	elif run.nudge_at != NEVER and now >= run.nudge_at:
		run.nudge_at = NEVER
		var unread: bool = run.thread_by_id("sister")["unread"]
		type_message("sister", TaxiCase.SISTER_WAIT if unread else TaxiCase.SISTER_WAIT_READ)


func _wait_in_the_morning(now: int) -> void:
	if run.morning_at == 0:
		run.morning_at = now + 4
	elif run.morning_at != NEVER and now >= run.morning_at and run.morning_ending == "":
		run.morning_at = NEVER
		type_message("unknown", TaxiCase.MORNING_PUSH)


func _refresh_pickup_replies() -> void:
	if not run.arrived or run.choice_offered or run.morning or run.ending_id != "":
		return
	var replies: Array = []
	for i in TaxiCase.HERE_REPLIES.size():
		var reply: Dictionary = TaxiCase.HERE_REPLIES[i]
		if (i != 0 or run.note_opened) and not _said("unknown", reply["choice_id"]):
			replies.append(reply)
	run.suggest("unknown", replies)
	os.refresh_app("messages")


## Contradiction questions appear only after the matching record has been opened.
func _refresh_questions() -> void:
	if run.choice_offered or run.morning or run.ending_id != "" or not run.call_handled:
		return
	var thread := run.thread_by_id("sister")
	if thread.is_empty():
		return
	var next: Array = []
	var earned := [
		{"choice_id": "c5_reply_opt_hapjeong_dropoff", "label": "합정에서 내려 드렸는데요.", "answer": "네? 아… 내려서 망원까지 걸어왔어요. 제가 정신이 없어서요."},
		{"choice_id": "c5_reply_opt_no_umbrella", "label": "제 차에 우산은 없었어요.", "answer": "아, 우산은 안 가져왔나 봐요. 폰만 가져다 주세요."},
		{"choice_id": "c5_reply_opt_passenger_jian", "label": "제가 태운 분은 임지안 씨였어요.", "answer": "…그분 이름까지 보셨어요? 기사님. 지금은 제 말을 들어 주세요."},
		{"choice_id": "c5_reply_opt_identify_dokyeong", "label": "임도경 씨죠.", "answer": "번호까지 보셨구나. 저는 지안이 언니예요.", "expose": true},
	]
	for i in range(mini(earned.size(), run.driver_lines.size()) - 1, -1, -1):
		if not _said("sister", earned[i]["choice_id"]):
			next.append(earned[i])
	if next.size() < 3 and not _said("sister", TaxiCase.SAFE_REPLY["choice_id"]):
		next.append(TaxiCase.SAFE_REPLY.duplicate(true))
	next = next.slice(0, 3)
	if _same_choices(thread["replies"], next):
		return
	thread["replies"] = next
	os.refresh_app("messages")


func _said(tid: String, choice_id: String) -> bool:
	for entry in run.thread_by_id(tid)["messages"]:
		if entry["from"] == "me" and entry.get("choice_id", "") == choice_id:
			return true
	return false


func _same_choices(have: Array, want: Array) -> bool:
	if have.size() != want.size():
		return false
	for i in have.size():
		if not CaseRuntime.same_reply(have[i], want[i]):
			return false
	return true


## Location sharing stays on, so opening a hidden record draws a text.
func _watch() -> void:
	if run.shared_watch or not run.call_handled or run.ending_id != "" or run.morning:
		return
	run.shared_watch = true
	os.notify({"app": "settings", "title": "위치 공유", "body": "위치 공유 중 · 현재 합정"})
