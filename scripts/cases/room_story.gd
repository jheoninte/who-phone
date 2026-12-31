class_name RoomStory
extends StoryDirector
## 한소영 comes for the phone. 문채원 waits in the lobby and asks that the hidden album stay closed.

enum Step { COME, SILENCE, ARRIVE, DONE }

const NEVER := -1


func start() -> void:
	# The opening notification arrives on the story clock at 23:43.
	pass


func photo_seen(pid: String) -> void:
	run.photo_marks(pid)
	super(pid)
	if run.saw_hidden_photo and not run.hidden_asked and run.call_handled and run.ending_id == "":
		run.hidden_asked = true
		later(2.4, type_message.bind("wife", RoomCase.HIDDEN_ASK))


func _after_answer(reply: Dictionary) -> void:
	if reply.get("morning", "") == "room_morning_police":
		var confirmed := mini(7 * 60 + 58, StoryClock.hour * 60 + StoryClock.minute + 5)
		run.submission_time = "네. %02d시 %02d분까지 계셨습니다." % [confirmed / 60, confirmed % 60]
	if reply.has("named"):
		run.named_seoha = true
	if reply.has("wife_saw_photo"):
		run.wife_saw_photo = true
	if reply.has("asked_photo"):
		run.asked_photo = true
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
	if run.morning and run.morning_ending == "" and StoryClock.total() >= RoomCase.MORNING_ARRIVAL:
		var soyoung := run.thread_by_id("seoha")
		if not soyoung["messages"].any(func(entry: Dictionary) -> bool: return entry.get("line_id", "") == "c3_line_soyoung_arrived"):
			var text: String = CaseFile.current.pilot_story.get("variants", {}).get("msg_wife_arrived", RoomCase.MORNING_ARRIVED)
			message("seoha", text, -1, "c3_line_soyoung_arrived")
			progressed()
	var stranger := run.thread_by_id("unknown")
	if not run.morning and run.ending_id == "" and not run.choice_offered and stranger["messages"].is_empty() and StoryClock.total() >= (18 * 24 + 23) * 60 + 43:
		message("unknown", CaseFile.current.first_text)
		progressed()
	if not run.call_handled or not run.beats.is_empty() or os.ending.visible or os.phone_call.visible:
		return
	var now := StoryClock.total()
	if run.morning:
		_wait_in_the_morning(now)
	elif run.ending_id != "":
		return
	elif run.choice_offered:
		_wait_for_the_answer(now)
	elif run.inquiry_moment == "night":
		return
	elif run.step_at == 0:
		run.step_at = now + 3
	elif now >= run.step_at:
		_take_step()


func _take_step() -> void:
	match run.step:
		Step.COME:
			_next(5)
			type_message("unknown", RoomCase.COMING if run.replied.has("wife") else RoomCase.COMING_IGNORED)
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
			place_call("저장되지 않은 번호", RoomCase.SECOND_CALL, _second_call_over, "unknown")
		return
	_next(6)
	run.ignored += 1
	type_message("unknown", RoomCase.READ_NO_ANSWER)


func _second_call_over(accepted: bool) -> void:
	_next(6)
	if not accepted:
		run.ignored += 1
	var after_all: String = RoomCase.SECOND_CUT if run.call_cut else RoomCase.SECOND_TAKEN
	later(3.0, message.bind("unknown", after_all if accepted else RoomCase.SECOND_DECLINED))


func _arrive() -> void:
	run.step = Step.DONE
	run.arrived = true
	run.suggest("unknown", RoomCase.HERE_REPLIES)
	message("unknown", RoomCase.HERE)
	later(2.2, message.bind("unknown", "", RoomCase.LOBBY_PHOTO))
	progressed()


func _wait_for_the_answer(now: int) -> void:
	if run.nudge_at == 0:
		run.nudge_at = now + 4
	elif run.nudge_at != NEVER and now >= run.nudge_at:
		run.nudge_at = NEVER
		var unread: bool = run.thread_by_id("wife")["unread"]
		type_message("wife", RoomCase.WIFE_WAIT if unread else RoomCase.WIFE_WAIT_READ)


func _wait_in_the_morning(now: int) -> void:
	if run.morning_at == 0:
		run.morning_at = now + 4
	elif run.morning_at != NEVER and now >= run.morning_at and run.morning_ending == "":
		run.morning_at = NEVER
		if not run.cloud_opened:
			type_message("seoha", RoomCase.MORNING_PUSH)

func _lead_in() -> void:
	if run.inquiry_moment == "morning" and run.inquiry_step == 0:
		run.send_reply("seoha", "채원 씨가 보내 준 화면이 남편분 폰의 대화와 달라요.", StoryClock.clock_text())
		os.refresh_app("messages")
	if _needs_room_call():
		if os.phone_call.active():
			_open_call_question()
		elif not is_coming(_ring_room_call):
			later(0.5, _ring_room_call)
		return
	if run.inquiry_moment == "night" and run.inquiry_step == 2 and not is_coming(_finish_chat_deletion):
		message("wife", "그 폰에 저랑 한 문자 있죠. 제 폰에 있는 거 보낼게요. 비교해 보세요.")
		for index in range(1, 4):
			message("wife", "", index)
		later(30.0, _wait_to_delete_chat)
		return
	super()


func thread_seen(tid: String) -> void:
	super(tid)
	if tid == "realtor" and os.is_reading(tid):
		run.realtor_seen = true
	if tid in ["realtor", "ondam"] and os.is_reading(tid):
		_explain_morning_records()
	if tid == "wife" and run.waiting_for_chat_deletion and os.is_reading(tid):
		_start_chat_deletion()


func inquiry_closed(moment: String) -> void:
	if moment == "morning":
		_explain_morning_records(true)


func cloud_seen(file_id: String) -> void:
	super(file_id)
	_explain_morning_records()


func _explain_morning_records(at_verdict := false) -> void:
	if not run.morning or not run.solved("morning") or run.morning_ending != "":
		return
	var read_transfer := not bool(run.thread_by_id("ondam").get("unread", true))
	if not run.finance_explained and run.realtor_seen and read_transfer and run.cloud_read.has("futures"):
		run.finance_explained = true
		run.send_reply("seoha", "잔금 8천만 원. 손실 5천만 원과 채원 씨에게 보낸 3천만 원을 더하면 액수가 맞아요.", StoryClock.clock_text())
		message("seoha", "…그 돈을 어디에 썼는지 저한텐 한마디도 안 했어요.")
	elif at_verdict and not run.finance_explained:
		message("seoha", "월요일이 잔금 날이에요. 부동산 문자, 은행 이체 문자, 백업의 은행 기록을 같이 보면 그 돈이 어디로 갔는지 알 수 있을 것 같아요.")
	if not run.lease_explained and run.cloud_read.has("lease"):
		run.lease_explained = true
		message("seoha", "계약서에 입주일이 오늘로 적혀 있네요. 잔금 날이 오기 전에 강릉으로 갈 생각이었나 봐요.")

func _wait_to_delete_chat() -> void:
	run.waiting_for_chat_deletion = true
	if os.is_reading("wife"):
		_start_chat_deletion()
	else:
		os.notify({"app": "messages", "title": "문자", "body": "채원과의 대화에서 메시지 3개가 삭제되었습니다.", "thread": "wife"})


func _start_chat_deletion() -> void:
	run.waiting_for_chat_deletion = false
	_remove_chat_photo(1)
	later(2.0, _remove_chat_photo.bind(2))
	later(4.0, _remove_chat_photo.bind(3))
	later(7.0, message.bind("wife", "왜 지우세요?"))
	later(9.0, _deny_deleting_chat)
	var text: String = CaseFile.current.pilot_story.get("variants", {}).get("msg_who_deleted", "…그럼 누가 지워요?")
	later(13.0, message.bind("wife", text, -1, "c3_line_who_deleted"))
	later(16.0, _remove_chat_question)
	later(19.0, _finish_chat_deletion)


func _remove_chat_photo(index: int) -> void:
	for entry: Dictionary in run.thread_by_id("wife")["messages"]:
		if entry.get("photo", -1) == index:
			entry["synced_deleted"] = true
			break
	_refresh_deleted_chat()
	if index == 3:
		GamePreferences.vibrate(45)


func _deny_deleting_chat() -> void:
	run.send_reply("wife", "제가 지운 게 아니에요.", StoryClock.clock_text())
	os.refresh_app("messages")


func _remove_chat_question() -> void:
	for entry: Dictionary in run.thread_by_id("wife")["messages"]:
		if entry.get("line_id", "") == "c3_line_who_deleted":
			entry["text"] = ""
			entry["synced_deleted"] = true
			break
	_refresh_deleted_chat()


func _refresh_deleted_chat() -> void:
	run.thread_by_id("wife")["preview"] = "메시지가 삭제되었습니다."
	os.withdraw("wife")
	os.refresh_app("messages")


func _finish_chat_deletion() -> void:
	run.room_call_ready = true
	_ring_room_call()


func resume() -> void:
	if run.inquiry_moment == "night" and run.inquiry_step in [2, 3] and run.inquiry_open:
		run.room_call_ready = true
		run.thread_by_id("wife")["replies"] = []
	super()
	if _needs_room_call() and not is_coming(_ring_room_call):
		later(1.0, _ring_room_call)


func _needs_room_call() -> bool:
	return run.room_call_ready and not run.linked_phone_rung and run.inquiry_moment == "night" and run.inquiry_step in [2, 3] and run.ending_id == ""


func _ring_room_call() -> void:
	if not _needs_room_call() or os.phone_call.active():
		return
	if not os.can_ring() or os.locked:
		later(2.0, _ring_room_call)
		return
	os.ring("채원", _answer_room_call)


func _answer_room_call(accepted: bool) -> void:
	run.log_call("채원", "incoming" if accepted else "missed", "wife")
	os.refresh_app("phone")
	if not accepted:
		message("wife", "문자로는 안 되겠어요. 다시 전화할게요.")
		later(6.0, _ring_room_call)
		return
	os.phone_call.closed.connect(_room_call_closed, CONNECT_ONE_SHOT)
	if not run.inquiry_open:
		_open_call_question()
	os.phone_call.begin_interactive(_show_room_call)


func _room_call_closed() -> void:
	if _needs_room_call() and not is_coming(_ring_room_call):
		message("wife", "하던 얘기부터 다시 할게요.")
		later(4.0, _ring_room_call)


func _open_call_question() -> void:
	run.open_step()
	# The same question must not also be answerable in Messages.
	run.thread_by_id("wife")["replies"] = []
	_show_room_call()


func _show_room_call(caption := "") -> void:
	if not _needs_room_call() or not run.inquiry_open:
		return
	var step: Dictionary = run.current_step()
	if not run.inquiry_proving:
		os.phone_call.show_call_options(caption if caption != "" else step["ask"], step["choices"], _answer_room_question)
	elif run.inquiry_step == 3:
		os.phone_call.show_call_options(caption if caption != "" else "614호 문 앞이에요. 설정에서 두 번째 폰을 울려 보세요.", [], Callable())
	else:
		os.phone_call.show_call_records(caption if caption != "" else "왜 그렇게 생각하세요? 기록을 읽어 주세요.", run.evidence(), _read_call_record)


func _answer_room_question(index: int) -> void:
	if not _needs_room_call() or not run.inquiry_open or run.inquiry_proving:
		return
	var choice: Dictionary = run.current_step()["choices"][index]
	if choice.get("right", false):
		run.inquiry_proving = true
	else:
		run.miss()
	_show_room_call(choice["answer"])


func _read_call_record(item_id: String) -> void:
	if not _needs_room_call() or run.inquiry_step != 2 or not run.inquiry_proving:
		return
	var record := run.evidence_item(item_id)
	if record.is_empty():
		return
	Analytics.track("evidence_sent", CaseFile.current.id, item_id)
	var reading := str(run.current_step().get("read_aloud", {}).get(item_id, record["title"]))
	var result := run.judge(item_id)
	if not result["proved"]:
		run.miss()
		run.inquiry_proving = true
		_show_room_call("나: " + reading + "
채원: " + result["answer"])
		return
	os.phone_call.show_call_options("나: " + reading + "
채원: " + result["answer"], [], Callable())
	_judge_record(true)


func ring_linked_phone() -> void:
	if run.linked_phone_rung or run.morning or run.ending_id != "":
		return
	if not _needs_room_call() or run.inquiry_step != 3 or not run.inquiry_proving or not os.phone_call.active():
		os.alert.present("새 기기", "채원과 통화를 연결한 뒤 소리가 어디서 나는지 물어보세요.", [["확인", Callable()]])
		return
	run.linked_phone_rung = true
	os.phone_call.show_interactive()
	os.phone_call.show_call_options("로비는 조용합니다.", [], Callable())
	later(2.0, _bell_line.bind("[문 너머에서 짧게 울리는 벨] …나요.", true))
	later(5.0, _bell_line.bind("안에서 나요. 614호 안에서.", false))
	later(10.0, _bell_line.bind("…끊겼어요.", false))
	later(18.0, _bell_line.bind("문 밑으로 불이 보였거든요. 지금 꺼졌어요.", false))
	later(22.0, _bell_line.bind("나: 방으로 들어가서 문 잠그세요.", false))
	later(26.0, _finish_linked_phone)


func _bell_line(line: String, sound: bool) -> void:
	if sound and os.phone_call.active():
		os.sound.play("room_bell", -17.0)
	if os.phone_call.active():
		var caption := GamePreferences.ui("soundCue.room_bell") if sound else line
		os.phone_call.show_call_options(caption, [], Callable())
	elif sound:
		os.sound_cue("room_bell", "", -17.0)
	else:
		os.hear(line)


func _finish_linked_phone() -> void:
	if os.phone_call.active():
		os.phone_call.hang_up("end")
	later(3.0, message.bind("wife", "문 잠갔어요. 아까 614호 앞에서 찍었어요.", RoomCase.DOOR_LIGHT_PHOTO))
	later(6.0, _reveal_jeonghoo_after_bell)


func _reveal_jeonghoo_after_bell() -> void:
	if not run.linked_phone_rung or RoomRun.LINKED_PHONE_PROOF not in run.current_step().get("proof", []):
		return
	run.thread_by_id("unknown")["name"] = "배정후"
	message("unknown", "…그 소리는 생각 못 했네요. 네. 배정후입니다.")
	_judge_record(true)

func _long_beat(beat: Array) -> bool:
	if beat[1] != "room_unblock" or not run.thread_blocked("seoha"):
		return super(beat)
	os.open_app("phone", {"page": "blocked"})
	return true


func unblock_soyoung() -> void:
	if not run.thread_blocked("seoha"):
		return
	run.soyoung_unblocked = true
	os.sound.play("key", -9.0)
	var beats := run.scene_beats(run.scene)
	if run.scene_step < beats.size() and beats[run.scene_step][1] == "room_unblock":
		_next_beat()

func _own_beat(beat: Array) -> bool:
	match beat[1]:
		"room_open_hidden", "room_remove_hidden":
			if beat[1] == "room_remove_hidden":
				run.hidden_photos_removed = maxi(run.hidden_photos_removed, int(beat[2]))
				os.sound.play("key", -18.0)
			os.open_app("photos", {"album": "hidden"})
		"room_open_deleted", "room_empty_deleted":
			if beat[1] == "room_empty_deleted":
				run.recently_deleted_emptied = true
			os.open_app("photos", {"album": "deleted"})
		"room_erase_chat":
			var thread := run.thread_by_id("wife")
			thread["messages"].clear()
			thread["replies"].clear()
			thread["preview"] = ""
			thread["unread"] = false
			os.withdraw("wife")
			os.open_app("messages")
		"room_open_draft":
			os.open_app("mail", {"mail": "sealed"})
		"room_send_draft":
			if run.letter_sent_at == "":
				run.letter_sent_at = "%s %s" % [StoryClock.date_of(StoryClock.day), StoryClock.clock_text()]
				run.read_mail["room_sent_letter"] = true
				os.sound.play("sent", -9.0)
			os.open_app("mail", {"mail": "room_sent_letter"})
		"room_open_new_home":
			os.open_app("notes", {"note": "new_home"})
		"room_erase_backup":
			run.backup_erased = true
			run.cloud_opened = false
			os.open_app("cloud")
		"room_contact_soyoung":
			run.send_reply("seoha", "성수 호텔 프런트입니다. 배정후 씨 폰을 보관하고 있습니다. 일어나시면 연락 주세요.", StoryClock.clock_text())
		"room_open_chaewon":
			os.open_app("messages", {"thread": "wife"})
		"room_open_jeonghoo":
			os.open_app("messages", {"thread": "unknown"})
		"room_restore_line":
			var messages: Array = run.thread_by_id("wife")["messages"]
			var line: Dictionary = beat[2].duplicate()
			StoryClock.fill_sort_minutes(line, CaseFile.current.clock[0])
			if not messages.any(func(entry: Dictionary) -> bool: return entry.get("line_id", "") == line["line_id"]):
				var index := messages.find_custom(func(entry: Dictionary) -> bool: return CaseRuntime.stamp(entry) > CaseRuntime.stamp(line))
				messages.insert(index if index >= 0 else messages.size(), line.duplicate())
				os.sound.play("key", -20.0)
				os.refresh_app("messages")
	return true
