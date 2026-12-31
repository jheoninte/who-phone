class_name SaveMigratorV1ToV2
extends RefCounted
## Compatibility for the original Korean saves. This is the only place that
## interprets the old keys and already persisted Korean captions.

const RECORDS := {
	"voicemail:night": "c5_ev_voicemail_night",
	"voicemail:clear": "c5_ev_voicemail_clear",
	"cam:lost_outside_typing": "c2_ev_window_bowed",
	"cam:lost_outside_look": "c2_ev_window_eye",
	"contact:윤재": "c1_ev_contact_yunjae",
	"contact:나영 언니": "contact:sister",
}
const REPLIES := {
	"c1": {
		"지금 저를 보고 있어요?": "c1_reply_opt_are_you_watching",
		"잘하셨어요. 문은 열지 마세요.": "c1_reply_opt_02",
		"탁자에 둔 걸 어떻게 아세요?": "c1_reply_opt_ask_table",
		"폰이 여기 있는 걸 어떻게 아세요?": "c1_reply_opt_04",
		"ending:door": "c1_night_opt_door",
		"ending:police": "c1_night_opt_police",
		"ending:light": "c1_night_opt_light",
		"ending:open": "c1_morning_opt_open",
		"ending:truth": "c1_morning_opt_truth",
		"ending:stay": "c1_morning_opt_stay",
		"누구세요?": "c1_reply_opt_11",
		"서윤 씨는 어디 있어요?": "c1_reply_opt_12",
		"윤재라는 분이 폰을 찾아요.": "c1_reply_opt_13",
		"윤재 씨가 폰을 찾으러 온대요.": "c1_reply_opt_14",
		"잘못 보낸 것 같아요.": "c1_reply_opt_15",
		"지금 열게요.": "c1_reply_opt_16",
	},
	"c2": {
		"터미널은 왜요?": "c2_reply_opt_ask_terminal",
		"역은 문을 닫았습니다.": "c2_reply_opt_station_closed",
		"여기 없습니다.": "c2_reply_opt_03",
		"방금 뭘 지우셨어요?": "c2_reply_opt_04",
		"신분증을 보여 주세요.": "c2_reply_opt_05",
		"ending:lost_hand": "c2_night_opt_lost_hand",
		"ending:lost_police": "c2_night_opt_lost_police",
		"ending:lost_keep": "c2_night_opt_lost_keep",
		"ending:lost_first": "c2_morning_opt_lost_first",
		"ending:lost_sister": "c2_morning_opt_lost_sister",
		"ending:lost_witness": "c2_morning_opt_lost_witness",
		"상담소라는 번호가 가영 씨가 내린 역을 물어요.": "c2_reply_opt_12",
		"상담소라는 번호가 가영 씨가 나간 출구를 물어요.": "c2_reply_opt_13",
		"위치를 어떻게 아세요?": "c2_reply_opt_14",
		"봉화산역에 보관 중입니다.": "c2_reply_opt_15",
		"본인 확인이 필요합니다.": "c2_reply_opt_16",
		"동생분 폰을 보관 중입니다.": "c2_reply_opt_17",
		"진짜 언니분 맞으세요?": "c2_reply_opt_18",
		"연락처 번호와 다르네요.": "c2_reply_opt_19",
		"봉화산역에 따님 폰이 있어요.": "c2_reply_opt_20",
		"남편이라는 서재현 씨가 역으로 온대요. 언니라는 분도 연락했고요.": "c2_reply_opt_21",
		"열네 살이었죠.": "c2_reply_opt_real_kongi_age",
	},
	"c3": {
		"숨긴 사진을 보고 연락드릴게요.": "c3_reply_opt_01",
		"경찰이 오기 전에는 못 드려요.": "c3_reply_opt_wait_for_police",
		"ending:room_wife": "c3_night_opt_room_wife",
		"ending:room_hold": "c3_night_opt_room_hold",
		"ending:room_keep": "c3_night_opt_room_keep",
		"ending:room_morning_first": "c3_morning_opt_room_morning_first",
		"ending:room_morning_wife": "c3_morning_opt_room_morning_wife",
		"ending:room_morning_police": "c3_morning_opt_room_morning_police",
		"폰을 보관 중입니다.": "c3_reply_opt_09",
		"정후 씨는 저녁에 퇴실하셨어요.": "c3_reply_opt_10",
		"정후 씨 폰을 보관 중입니다.": "c3_reply_opt_11",
		"누구세요?": "c3_reply_opt_12",
		"아직 방에 계세요.": "c3_reply_opt_stay_in_room",
	},
	"c4": {
		"영수증 시각을 보고 연락드릴게요.": "c4_reply_opt_01",
		"경찰이 오기 전에는 못 드려요.": "c4_reply_opt_wait_for_police",
		"ending:dorm_mate": "c4_night_opt_dorm_mate",
		"ending:dorm_police": "c4_night_opt_dorm_police",
		"ending:dorm_keep": "c4_night_opt_dorm_keep",
		"ending:dorm_morning_mate": "c4_morning_opt_dorm_morning_mate",
		"ending:dorm_morning_first": "c4_morning_opt_dorm_morning_first",
		"ending:dorm_morning_police": "c4_morning_opt_dorm_morning_police",
		"새봄 씨 폰을 보관 중입니다.": "c4_reply_opt_09",
		"새봄 씨 지금 어디 있어요?": "c4_reply_opt_10",
		"새봄 씨 상태를 확인해 주실 수 있어요?": "c4_reply_opt_11",
		"본인이 와야 드려요.": "c4_reply_opt_12",
		"정말 어머니세요?": "c4_reply_opt_13",
		"룸메이트는 잔다고 해요.": "c4_reply_opt_14",
		"왜 모르는 번호예요?": "c4_reply_opt_15",
		"네. 저예요.": "c4_reply_opt_16",
		"몸은 괜찮아요?": "c4_reply_opt_17",
	},
	"c5": {
		"네, 금방 가겠습니다.": "c5_reply_opt_safe_pickup",
		"기록에는 임지안입니다. 머리는요?": "c5_reply_opt_02",
		"손님은 합정에서 내렸습니다.": "c5_reply_opt_03",
		"임도경 씨죠? 하린이 아니에요.": "c5_reply_opt_04",
		"메모를 읽었어요.": "c5_reply_opt_read_note",
		"경찰이 오기 전에는 못 드려요.": "c5_reply_opt_wait_for_police",
		"ending:taxi_dokyeong": "c5_night_opt_taxi_dokyeong",
		"ending:taxi_police": "c5_night_opt_taxi_police",
		"ending:taxi_keep": "c5_night_opt_taxi_keep",
		"ending:taxi_morning_dokyeong": "c5_morning_opt_taxi_morning_dokyeong",
		"ending:taxi_morning_jian": "c5_morning_opt_taxi_morning_jian",
		"ending:taxi_morning_dark": "c5_morning_opt_taxi_morning_dark",
		"누구세요?": "c5_reply_opt_13",
		"합정에서 내려 드렸는데요.": "c5_reply_opt_hapjeong_dropoff",
		"제 차에 우산은 없었어요.": "c5_reply_opt_no_umbrella",
		"제가 태운 분은 임지안 씨였어요.": "c5_reply_opt_passenger_jian",
		"임도경 씨죠.": "c5_reply_opt_identify_dokyeong",
	},
}
const MESSAGE_IDS := {
	"unknown": {
		AddresseeCase.FINAL_TEXT: "c1_line_final_contact",
		AddresseeCase.FINAL_READ: "c1_line_final_contact",
		DormStory.ROLL_CALL_TEXT: "c4_line_roll_call",
		TaxiCase.HERE: "c5_line_pickup_arrived",
	},
	"seoha": {RoomCase.MORNING_ARRIVED: "c3_line_soyoung_arrived"},
	"wife": {"…그럼 누가 지워요?": "c3_line_who_deleted"},
	"watch": {"시계 충전됨. 메시지를 입력할 수 있습니다.": "c4_line_watch_charged"},
}
const CALL_PEOPLE := {
	"c1": {"엄마": "mom", "윤재": "yunjae", "알 수 없음": "unknown"},
	"c2": {"엄마": "mom", "서재현": "jaehyun", "나영 언니": "sister", "저장되지 않은 번호 1": "new", "저장되지 않은 번호 2": "center"},
	"c3": {"채원": "wife", "소영": "seoha", "저장되지 않은 번호": "unknown"},
	"c4": {"수아": "mate", "엄마": "minjae", "저장되지 않은 번호": "unknown"},
	"c5": {"정하린": "harin", "하린": "harin", "언니": "sister", "010-****-7741": "sister", "010-****-9012": "unknown"},
}
const CALL_KINDS := {"부재중": "missed", "수신": "incoming", "발신": "outgoing"}
const DIAL_REPLIES := {
	"엄마지금은 목소리가 안 나올 것 같아요. 문자로 해 주세요.": "dial_mom_text_only",
	"윤재지금은 소리를 낼 수가 없어요. 문자로 해 주세요.": "c1_dial_yunjae_dark",
	"윤재지금은 전화 받기가 어려워요. 문자로 해 주세요.": "c1_dial_yunjae_text",
	"알 수 없음지금은 목소리가 안 나올 것 같아. 문자로 할게.": "c1_dial_unknown_known",
	"알 수 없음전화로는 말 못 해. 문자로 해.": "c1_dial_unknown_text",
	"서재현전화 말고 나와서 얘기해요.": "c2_dial_jaehyun_outside",
}


static func migrate(saved: Dictionary, episode := "", case: CaseFile = null) -> Dictionary:
	if saved.get("schema_version", 1) >= 2:
		return saved
	_upgrade_run(saved.get("run", {}), episode, case)
	saved["schema_version"] = 2
	return saved


static func _upgrade_run(run: Dictionary, episode: String, case: CaseFile) -> void:
	if case != null:
		var first_call_beats := []
		for beat in case.call_lines.size():
			if case.call_lines[beat] in run.get("heard", []):
				first_call_beats.append(beat)
		run["first_call_beats"] = first_call_beats
	run.erase("heard")
	var opened: Dictionary = run.get("pocket_read", {})
	var shown: Dictionary = run.get("shown", {})
	var recent: Array = run.get("recent_records", [])
	for old in RECORDS:
		var current: String = RECORDS[old]
		if opened.has(old):
			opened[current] = opened[old]
			opened.erase(old)
		for key in shown.keys():
			if str(key).ends_with(":" + old):
				shown[str(key).trim_suffix(old) + current] = shown[key]
				shown.erase(key)
		for i in recent.size():
			if recent[i] == old:
				recent[i] = current
	var people: Dictionary = CALL_PEOPLE.get(episode, {})
	for call_entry: Dictionary in run.get("calls", []):
		if not call_entry.has("person_id") and people.has(call_entry.get("name")):
			call_entry["person_id"] = people[call_entry["name"]]
		if CALL_KINDS.has(call_entry.get("kind")):
			call_entry["kind"] = CALL_KINDS[call_entry["kind"]]
	var dialed: Dictionary = run.get("dialed", {})
	for key in dialed.keys():
		if DIAL_REPLIES.has(key):
			dialed[DIAL_REPLIES[key]] = dialed[key]
			dialed.erase(key)
	var catalog: Dictionary = REPLIES.get(episode, {}).duplicate()
	var inquiry := case.inquiry if case != null else {}
	var phase: String = run.get("inquiry_moment", "")
	var step: int = run.get("inquiry_step", 0)
	for choice in inquiry.get(phase, {}).get("steps", []).slice(step, step + 1):
		for option: Dictionary in choice.get("choices", []) + choice.get("tell", []):
			if option.has("choice_id"):
				catalog[option["label"]] = option["choice_id"]
	for field in ["inquiry_kept", "inquiry_left"]:
		_upgrade_choices(run.get(field, []), catalog)
	for replies: Array in run.get("scene_left", {}).values():
		_upgrade_choices(replies, catalog)
	for thread in run.get("threads", []):
		_upgrade_choices(thread.get("replies", []), catalog)
		for entry in thread.get("messages", []):
			if entry.get("from") == "me" and not entry.has("choice_id") and catalog.has(entry.get("text")):
				entry["choice_id"] = catalog[entry["text"]]
			var line_id: String = MESSAGE_IDS.get(thread["id"], {}).get(entry.get("text", ""), "")
			if line_id != "":
				entry["line_id"] = line_id
			if episode == "c5" and thread["id"] == "sister" and case != null:
				if entry.get("text", "") in [case.followup["cut"], case.followup["declined"]]:
					entry["record"] = "driver:first_call"
			if thread["id"] == "wife":
				_identify_restored_line(entry)
			for field in ["evidence", "record"]:
				if RECORDS.has(entry.get(field)):
					entry[field] = RECORDS[entry[field]]
			if thread["id"] in ["jaehyun", "new"] and entry.get("text", "") in [LostLines.AGE, LostLines.AGE_GONE]:
				entry["line_id"] = "c2_line_false_kongi_age"
			if thread["id"] == "mom" and entry["from"] == "me" and str(entry.get("text", "")).begins_with("따님 폰이"):
				entry["choice_id"] = "c1_mom_opt_phone_found"
	for checkpoint in run.get("checkpoints", {}).values():
		migrate(checkpoint, episode, case)


static func _identify_restored_line(entry: Dictionary) -> void:
	for line: Dictionary in RoomCase.MISSING_LINES:
		if line["text"] == entry.get("text", "") and line["time"] == entry.get("time", ""):
			entry["line_id"] = line["line_id"]
			return


static func _upgrade_choices(choices: Array, catalog: Dictionary) -> void:
	for choice: Dictionary in choices:
		if not choice.has("choice_id") and not choice.has("id"):
			var ending := CaseFile.ending_of(choice)
			var key: String = choice.get("label", "") if ending == "" else "ending:" + ending
			if choice.has("watch"):
				choice["choice_id"] = "c4_watch_opt_" + str(choice["watch"])
			elif catalog.has(key):
				choice["choice_id"] = catalog[key]
		_upgrade_choices(choice.get("next", []), catalog)
