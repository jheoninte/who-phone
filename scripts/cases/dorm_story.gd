class_name DormStory
extends StoryDirector
## 윤미경 comes down for the phone on the story clock. The roommate waits in the lobby.

const NEVER := -1
const ROOM_CALL := ["잠겼어요. 안 열려요.", "새봄아! 새봄아!", "…대답이 없어요. 빗소리밖에 안 나요.", "정말 여기 있어요? 시계에 뭐라고 보낼 수 있어요? 제 핫스팟 켤게요."]
const CONFESSION := ["…방에 없어요.", "싸웠어요. 주방에서. 제가 점호 또 부탁했더니, 이제 그만하자고 했어요.",
	"폰도 두고 나가서 금방 올 줄 알았어요. 그래서 제가 올렸어요.", "1층도 보고 세탁실도 봤어요. 없어요."]
const ROLL_CALL_TEXT := "생활관에서도 재실이라고 문자가 왔어요. 그런데 전화를 안 받아요."


func start() -> void:
	_call_armed = true
	later(1.8, _try_call)


func resume() -> void:
	super()
	_update_watch_status()
	if run.morning and not run.morning_asked and run.morning_ending == "":
		progressed()
	if run.call_handled and not run.morning and run.ending_id == "" and not run.choice_offered and run.inquiry_moment == "" and run.beats.is_empty():
		if run.ready_for_inquiry():
			progressed()
		else:
			later(2.0, _roll_call_message)
	if not run.morning and run.ending_id == "" and not run.choice_offered and run.solved("night") and (run.roof_call_pending or not run.watch_linked) and not is_coming(_watch_at_the_door):
		later(1.0, _watch_at_the_door)
	if _scene_goes_on():
		_show_rescue_prompt()
	if run.confession_call_pending and not is_coming(_try_confession_call):
		later(0.5, _try_confession_call)


func _follow_up(tid: String, text: String) -> void:
	super(tid, text)
	if not run.call_accepted or run.call_cut:
		later(2.4, message.bind(tid, CaseFile.current.first_text))
	later(16.0, _roll_call_message)


func _roll_call_message() -> void:
	if not run.thread_by_id("unknown")["messages"].any(func(entry: Dictionary) -> bool: return entry.get("line_id", "") == "c4_line_roll_call"):
		var text: String = CaseFile.current.pilot_story.get("variants", {}).get("msg_dorm_rollcall_notice", ROLL_CALL_TEXT)
		message("unknown", text, -1, "c4_line_roll_call")
	progressed()


func _lead_in() -> void:
	if run.inquiry_moment == "night" and run.inquiry_step == 2 and run.watch_connected_at == 0:
		later(37.4, _reconnect_watch)
		return
	super()


func _reconnect_watch() -> void:
	if StoryClock.total() < 22 * 1440 + 94:
		StoryClock.skip_to([22, 1, 34])
	run.watch_connected_at = StoryClock.total()
	os.notify({"app": "health", "title": "건강", "body": "시계가 다시 연결되었습니다. 신호 약함"})
	os.refresh_app("health")
	later(4.0, _show_watch_reading)


func _show_watch_reading() -> void:
	run.watch_readings_ready = true
	_update_watch_status()
	os.refresh_app("health")
	var text := "새봄 씨 심박이 떠요. %d예요." % run.watch_pulse()
	run.send_reply("unknown", text, StoryClock.clock_text())
	message("unknown", "심장이 뛴다는 거죠. 살아 있는 거죠.")
	run.send_reply("mate", text + " 방에서 자고 있나요?", StoryClock.clock_text())
	os.refresh_app("messages")
	later(10.0, _try_confession_call)


func _try_confession_call() -> void:
	if not os.can_ring():
		later(2.0, _try_confession_call)
		return
	run.confession_call_pending = true
	var lines := _call_lines("roommate_confession", CONFESSION)
	place_call(_mate_name(), lines, _confession_finished.bind(lines), "mate")


func _confession_finished(accepted: bool, lines: Array) -> void:
	run.confession_call_pending = false
	run.confession_delivered = true
	var mate := run.thread_by_id("mate")
	mate["replies"] = mate["replies"].filter(func(reply: Dictionary) -> bool:
		return not reply.get("before_confession", false) and not reply.has("show_bed"))
	os.refresh_app("messages")
	run.confession_heard = accepted and 2 in run.last_call_beats
	var prefix := "電話で伝わらなかったことを書きます。" if CaseFile.current.edition_id == "jp" else "전화 못 받으시면 여기다 쓸게요."
	_text_unheard(lines, accepted, prefix)
	if StoryClock.total() < DormCase.ANOMALY_AT:
		StoryClock.skip_to([22, 1, 40])
	later(2.0, _lead_in)


func inquiry_closed(moment: String) -> void:
	if moment == "night":
		later(3.0, _watch_at_the_door)
	elif moment == "morning":
		_watch_report("근데 다들 자동이래요. 아무도 안 잠근 거면 그냥 제가 운이 없었던 거잖아요. 말해 줘서 고마워요.")
		_watch_report("폰 울리는 거 듣고 온 사람도 선생님이잖아요. 그거 누르면서, 울려도 아무도 안 오면 어쩌나 했거든요.")


func _text_unheard(lines: Array, accepted: bool, prefix := "") -> void:
	var missing := PackedStringArray()
	for i in lines.size():
		if not accepted or i not in run.last_call_beats:
			missing.append(lines[i])
	if not missing.is_empty():
		var space := "" if CaseFile.current.edition_id == "jp" else " "
		var content := space.join(missing)
		message("mate", content if prefix == "" else prefix + "\n" + content)


func _watch_at_the_door() -> void:
	if not os.can_ring():
		later(2.0, _watch_at_the_door)
		return
	run.roof_call_pending = true
	var lines := _call_lines("rooftop", ROOM_CALL)
	place_call(_mate_name(), lines, _roof_call_finished.bind(lines), "mate")


func _roof_call_finished(accepted: bool, lines: Array) -> void:
	run.roof_call_pending = false
	_text_unheard(lines, accepted)
	run.watch_linked = true
	_watch_choices(WatchStage.OPENING)
	message(DormCase.WATCH_THREAD, "수아폰으로 시계가 연결되었습니다. 여기에 보내는 문자는 시계 화면에 뜹니다. 시계에서 문자를 입력할 수 없습니다.")


func _call_lines(key: String, fallback: Array) -> Array:
	var beats: Array = CaseFile.current.pilot_story.get("callLineTracking", {}).get(key, [])
	return fallback if beats.is_empty() else beats.map(func(beat: Dictionary) -> String: return beat["text"])


func _mate_name() -> String:
	return CaseFile.current.pilot_story.get("characters", {}).get("chr_roommate", {}).get("name", "수아")


enum WatchStage { OPENING, FOLLOWUP }


func _watch_choices(stage: WatchStage) -> void:
	var options := DormCase.WATCH_OPENERS if stage == WatchStage.OPENING else DormCase.WATCH_FOLLOWUPS
	var replies: Array = []
	for id: String in options:
		if not run.watch_followups.has(id):
			replies.append({"choice_id": "c4_watch_opt_" + id, "label": options[id], "answer": "", "watch": id})
	run.thread_by_id(DormCase.WATCH_THREAD)["replies"] = replies
	os.refresh_app("messages")


func reply_sent(tid: String, reply: Dictionary) -> void:
	if tid == DormCase.WATCH_THREAD and reply.get("watch") == "keep":
		run.send_reply(tid, "맞으면 다섯 걸음, 아니면 가만히 있어요.", StoryClock.clock_text())
		run.thread_by_id(tid)["messages"].back()["watch_origin"] = "폰에서"
		_watch_choices(WatchStage.FOLLOWUP)
		return
	super(tid, reply)


func _watch_answer(id: String) -> void:
	var thread := run.thread_by_id(DormCase.WATCH_THREAD)
	thread["messages"].back()["watch_origin"] = "폰에서"
	os.refresh_app("messages")
	match id:
		"where", "okay":
			run.watch_followups.append(id)
			_watch_peak(87)
			if id == "okay":
				later(3.0, _watch_add_steps.bind(1))
			later(5.0, _watch_unclear.bind(id))
		"ten":
			later(3.0, _watch_peak.bind(96))
			for seconds: float in [6.0, 8.0, 8.6, 11.0, 15.0, 15.5, 16.0, 19.0, 19.6, 21.0]:
				later(seconds, _watch_add_steps.bind(1))
			later(25.0, _watch_ten_done)
		"roof", "hurt", "button":
			run.watch_followups.append(id)
			if id != "hurt":
				later(3.0, _watch_add_steps.bind(5))
			if id == "button":
				later(6.0, _watch_add_steps.bind(5))
			later(7.5 if id == "button" else 5.0, _watch_followup_done.bind(id))


func _watch_peak(pulse: int) -> void:
	run.watch_pulse_peak = pulse
	run.watch_pulse_at = StoryClock.total()
	_watch_refresh()


func _watch_add_steps(count: int) -> void:
	run.watch_steps += count
	_watch_refresh()


func _update_watch_status() -> void:
	os.status.watch_bpm = run.watch_pulse() if run.watch_readings_ready and not run.morning else 0


func _watch_refresh() -> void:
	_update_watch_status()
	if os.cards.has("messages"):
		os.cards["messages"].view.refresh_watch_reading()
	os.refresh_app("health")


func _watch_report(text: String) -> void:
	message(DormCase.WATCH_THREAD, text)
	run.thread_by_id(DormCase.WATCH_THREAD)["messages"].back()["watch_origin"] = "시계에서"
	os.refresh_app("messages")


func _watch_unclear(id: String) -> void:
	_watch_report("표시됨. 답장 없음." if id == "where" else "걸음 +1. 더 오르지 않습니다.")
	if run.watch_followups.size() == 1:
		message("mate", "걔 지금 대답을 못 하는 거 아니에요?")
	_watch_choices(WatchStage.OPENING)


func _watch_ten_done() -> void:
	_watch_report("걸음 +10. 더 오르지 않습니다.")
	os.notify({"app": "health", "title": "건강", "status": "error", "body": "걸음 수 오류: 짧은 시간에 같은 간격이 반복됨. 기록에서 제외할까요?"})
	run.thread_by_id(DormCase.WATCH_THREAD)["replies"] = [{"choice_id": "c4_watch_opt_keep", "label": "남겨 두기", "answer": "", "watch": "keep"}]
	os.refresh_app("messages")


func _watch_followup_done(id: String) -> void:
	if id == "hurt":
		_watch_report("시계 연결됨 · 추가 걸음 없음")
		run.send_reply("mate", "다쳤냐고 물었는데 안 올라요.", StoryClock.clock_text())
		message("mate", "가만히 있으라는 말은 들은 걸까요? 다시 확인할 수 없어요?")
	else:
		_watch_report("걸음 +5. 이어서 +5." if id == "button" else "걸음 +5.")
	if run.watch_followups.filter(func(key: String) -> bool: return DormCase.WATCH_FOLLOWUPS.has(key)).size() < 2:
		_watch_choices(WatchStage.FOLLOWUP)
		return
	run.send_reply(DormCase.WATCH_THREAD, "지금 갈게요. 문 쪽으로 와요.", StoryClock.clock_text())
	run.thread_by_id(DormCase.WATCH_THREAD)["messages"].back()["watch_origin"] = "폰에서"
	os.refresh_app("messages")
	later(3.0, _watch_add_steps.bind(3))
	later(6.0, _watch_at_the_handle)


func _scene_goes_on() -> bool:
	return run.scene == "dorm_keep" and run.scene_step == 0 and run.rescue_route == "" and is_coming(_rescue_timeout)


func _long_beat(beat: Array) -> bool:
	match beat[1]:
		"dorm_rescue_prompt":
			later(20.0, _rescue_timeout)
			_show_rescue_prompt()
			return true
		"dorm_rescue_connect":
			if run.rescue_route == "sua":
				message("mate", "제가 119에 신고했어요. 열쇠 가지고 올라와 주세요.")
				_next_beat()
			else:
				run.log_call("119", "outgoing")
				os.phone_call.closed.connect(_next_beat, CONNECT_ONE_SHOT)
				os.phone_call.speak_to("119", ["의식은 있습니까?", "(나) 네. 방금 열 걸음 걸었어요. 옥상 문이 잠겨 있습니다."])
			return true
	return false


func _show_rescue_prompt() -> void:
	os.paper.lay({"title": "긴급 전화", "office": "생활관 옥상 구조 요청", "button": "119"})
	if not os.paper.pressed_button.is_connected(_rescue_dial):
		os.paper.pressed_button.connect(_rescue_dial, CONNECT_ONE_SHOT)


func _rescue_timeout() -> void:
	_rescue_decided("sua")


func _rescue_dial() -> void:
	_rescue_decided("player")


func _rescue_decided(route: String) -> void:
	if run.scene != "dorm_keep" or run.scene_step != 0 or run.rescue_route != "":
		return
	run.rescue_route = route
	run.beats = run.beats.filter(func(entry: Dictionary) -> bool: return entry["beat"] != "_rescue_timeout")
	if os.paper.pressed_button.is_connected(_rescue_dial):
		os.paper.pressed_button.disconnect(_rescue_dial)
	_next_beat()


func _own_beat(beat: Array) -> bool:
	match beat[1]:
		"dorm_pulse":
			_watch_peak(beat[2])
		"dorm_steps":
			_watch_add_steps(beat[2])
		"dorm_manager_disconnect":
			run.manager_took_phone = true
			run.watch_linked = false
			run.watch_readings_ready = false
			_update_watch_status()
			os.refresh_app("photos")
			os.refresh_app("messages")
			os.refresh_app("health")
		"dorm_correct_roll_call":
			run.roll_call_corrected = true
		"dorm_watch_text":
			_watch_report(beat[2])
		"dorm_temperature":
			run.send_reply("minjae", "24도", StoryClock.clock_text())
			os.refresh_app("messages")
		"dorm_sign_original":
			run.duty_log_signed = true
		"dorm_sign_revised":
			run.revised_log_signed = true
		"dorm_report_again":
			run.report_filed_again = true
		"dorm_reopen_completion":
			run.completion_reopened = true
			os.refresh_app("mail")
		"dorm_final_roll_call":
			run.final_roll_call = true
			os.notify({"app": "residence", "icon": "home", "title": "생활관", "status": "normal", "body": "점호는 끝났습니다. 전원 확인."})
	return true


func _watch_at_the_handle() -> void:
	os.sound_cue("dorm_knock", "", -12.0)
	message("mate", "…두드려요. 지금 두드렸어요. 새봄아.")
	run.watch_confirmed = true
	message("warden", "원격으로 열겠습니다. 제 승인이면 1분입니다.")
	message("mate", "저 바로 문 앞이에요. 열쇠만 있으면 제가 제일 빨라요.")
	message("unknown", "십 분이면 도착해요. 제발 지금 열어 주세요.")
	progressed()


func photo_seen(pid: String) -> void:
	run.photo_marks(pid)
	super(pid)

func _answer(tid: String, reply: Dictionary) -> void:
	if tid == "mate" and run.confession_delivered and reply.get("before_confession", false):
		os.show_typing(tid, false)
		return
	super(tid, reply)


func _after_answer(reply: Dictionary) -> void:
	if reply.has("watch"):
		_watch_answer(reply["watch"])
		return
	if reply.get("ending") == "dorm_police":
		run.send_reply("warden", "팀장님이 열어 주세요.", StoryClock.clock_text())
		os.refresh_app("messages")
	if reply.has("show_bed") and not run.thread_by_id("mate")["messages"].any(func(entry: Dictionary) -> bool: return entry.get("photo") == DormCase.BED_PHOTO):
		later(2.4, message.bind("mate", "", DormCase.BED_PHOTO))
		later(3.1, message.bind("mate", "봐요. 자요."))
	if reply.has("named"):
		run.named_minjae = true
	if reply.has("mate_saw_roof"):
		run.mate_saw_roof = true
	if reply.has("asked_roof"):
		run.asked_roof = true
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
	return not run.watch_confirmed


func _begin_morning() -> void:
	super()
	_update_watch_status()


func minute_passed() -> void:
	_update_watch_status()
	if run.watch_linked and not run.morning and run.ending_id == "":
		_watch_refresh()
	if not run.morning and run.ending_id == "" and run.call_handled and not run.mate_wrote and StoryClock.total() >= 22 * 1440 + 90:
		run.mate_wrote = true
		message("mate", "새봄이 폰이요. 열어 보지는 말아 주세요.")
	if not run.morning and run.ending_id == "" and not run.anomaly_notified and StoryClock.total() >= DormCase.ANOMALY_AT:
		run.anomaly_notified = true
		os.notify({"app": "observatory", "icon": "weather", "title": "관측함", "status": "error", "body": "이상값. 10분 사이 5.6도 상승. 센서를 확인하세요."})
	if not run.call_handled or not run.beats.is_empty() or os.ending.visible or os.phone_call.visible:
		return
	var now := StoryClock.total()
	if run.morning:
		_wait_in_the_morning(now)
	elif run.ending_id != "":
		return
	elif run.choice_offered:
		_wait_for_the_answer(now)


func _wait_for_the_answer(now: int) -> void:
	if run.nudge_at == 0:
		run.nudge_at = now + 4
	elif run.nudge_at != NEVER and now >= run.nudge_at:
		run.nudge_at = NEVER
		var unread: bool = run.thread_by_id("mate")["unread"]
		type_message("mate", DormCase.MATE_WAIT if unread else DormCase.MATE_WAIT_READ)


func _wait_in_the_morning(now: int) -> void:
	if run.morning_at == 0:
		run.morning_at = now + 4
	elif run.morning_at != NEVER and now >= run.morning_at and run.morning_ending == "":
		run.morning_at = NEVER
		type_message(DormCase.WATCH_THREAD, "처음 신고했을 때 사진이 백업에 있어요. 폴더 이름은 시설 신고예요.")
