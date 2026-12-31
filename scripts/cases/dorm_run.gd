class_name DormRun
extends CaseRuntime

var saw_receipt := false
var saw_roof := false
var named_minjae := false
var mate_saw_roof := false
var asked_roof := false
var arrived := false
var ignored := 0
var step := 0
var step_at := 0
var nudge_at := 0
var morning_at := 0

const NEVER := -1


var anomaly_notified := false
var mate_wrote := false
var watch_connected_at := 0
var watch_readings_ready := false
var confession_call_pending := false
var roof_call_pending := false
var confession_heard := false
var rescue_route := ""
var watch_linked := false
var watch_steps := 2140
var watch_pulse_peak := 0
var watch_pulse_at := 0
var watch_followups: Array = []
var watch_confirmed := false
var manager_took_phone := false
var roll_call_corrected := false
var saw_hall := false
var finder_notice_read := false
var duty_log_signed := false
var revised_log_signed := false
var completion_reopened := false
var report_filed_again := false
var final_roll_call := false


var confession_delivered := false
func call_followup(accepted: bool) -> Dictionary:
	var response := super(accepted)
	if accepted and call_cut and 2 in last_call_beats:
		response["text"] = "새봄이가 이상한 문자를 보내서 생활관으로 가고 있어요. 문자로 할게요."
	return response


func facts() -> Array:
	var found := super()
	if confession_delivered or confession_heard:
		found.append(["수아", "수아가 새봄 대신 점호를 올렸습니다."])
	if watch_confirmed:
		found.append(["옥상", "시계로 말을 건넨 뒤 옥상 문 너머에서 새봄의 노크가 들렸습니다."])
	return found


func _morning_records() -> bool:
	return morning


func begin_morning(clock: String) -> void:
	super(clock)
	var watch_origins := {}
	for source: Dictionary in CaseFile.current.morning_messages:
		if source.has("watch_origin"):
			watch_origins[source["line_id"]] = source["watch_origin"]
	for entry: Dictionary in thread_by_id(DormCase.WATCH_THREAD)["messages"]:
		var id: String = entry.get("line_id", "")
		if watch_origins.has(id):
			entry["watch_origin"] = watch_origins[id]
	var greeting := "처음에 어디냐고 물어서 좀 막막했어요. 걸음으로 어떻게 대답해요." if watch_followups.has("where") else "걸음으로 대답할 수 있게 물어봐 주셔서 다행이었어요."
	suggest(DormCase.WATCH_THREAD, [
		{"choice_id": "c4_reply_opt_16", "label": "네. 저예요.", "answer": greeting, "stays": true},
		{"choice_id": "c4_reply_opt_17", "label": "몸은 괜찮아요?", "answer": "손가락이 아직 뻣뻣해요. 병실은 24도예요.", "stays": true},
	])


func inbox() -> Array:
	var mails := super()
	if completion_reopened:
		for i in mails.size():
			if mails[i]["id"] == "roof_done":
				mails[i] = mails[i].merged({"status_text": "조치 여부 재확인 중"}, true)
	return mails


func scene_beats(ending: String) -> Array:
	var beats := super(ending)
	if ending == "dorm_morning_police":
		beats[0][2]["rows"] = [
			_submission_row("01:21 시계가 폰을 찾음", finder_notice_read),
			_submission_row("01:40 관측함 이상값", pocket_read.has("observatory:anomaly")),
			_submission_row("열 걸음", watch_confirmed),
			_submission_row("점호 사진 속 이어폰", saw_hall),
			_submission_row("재사용된 완료 사진", cloud_read.has("facility_report")),
			_submission_row("01:00 당직일지", true),
		]
	return beats


func _submission_row(title: String, found: bool) -> Array:
	return [title, "확보", "check"] if found else [title, "미확인"]


func library() -> Array:
	var photos := super()
	return photos.filter(func(photo: Dictionary) -> bool: return photo["id"] != "roof_button") if manager_took_phone else photos


func deleted_library() -> Array:
	var photos := super()
	return photos.filter(func(photo: Dictionary) -> bool: return photo["id"] != "roof") if manager_took_phone else photos


func ready_for_inquiry() -> bool:
	return call_handled and not choice_offered and ending_id == "" and thread_by_id("unknown")["messages"].any(
		func(entry: Dictionary) -> bool: return entry["text"] == DormStory.ROLL_CALL_TEXT)


func watch_pulse() -> int:
	var baseline := maxi(64, 104 - maxi(0, StoryClock.total() - watch_connected_at))
	return maxi(baseline, watch_pulse_peak - maxi(0, StoryClock.total() - watch_pulse_at) * 4)


func photo_marks(pid: String) -> void:
	if pid == "hall":
		saw_hall = true
	if pid == "receipt":
		saw_receipt = true
	if pid == "roof" or pid == "morningroof":
		saw_roof = true


func mark_place(place_id: String) -> void:
	if place_id == "dorm" or place_id == "store" or place_id == "kitchen":
		saw_map = true


func has_everything() -> bool:
	return call_handled and note_opened and mail_opened


func can_offer_choice() -> bool:
	return solved("night") and watch_confirmed and not choice_offered and ending_id == ""


func clue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	if call_handled:
		lines.append("새봄 어머니의 연락")
	if saw_receipt:
		lines.append("편의점 영수증")
	if saw_roof:
		lines.append("옥상 문")
	if named_minjae:
		lines.append("윤미경이라는 이름")
	if mate_saw_roof:
		lines.append("룸메이트에게 보낸 점호 사진")
	if asked_roof:
		lines.append("모른다는 대답")
	if note_opened:
		lines.append("수아에게")
	if saw_map:
		lines.append("생활관 위치")
	if mail_opened:
		lines.append("나가기 전에")
	if deleted_seen:
		lines.append("삭제된 사진")
	if cloud_opened:
		lines.append("시설 신고 백업")
	if arrived:
		lines.append("로비의 사진")
	if morning_photo_seen:
		lines.append("아침의 옥상")
	for id in [ending_id, morning_ending]:
		if id != "":
			lines.append(CaseFile.current.ending(id)["title"])
	return lines


func hint_text(unlocked: bool) -> String:
	if not unlocked:
		return CaseFile.current.passcode_hint
	if morning_ending != "" or (ending_id != "" and ending_id != CaseFile.current.continues):
		return "이 선택은 기록에 남았습니다. 시계를 길게 눌러 결말 기록을 열면 물음으로 돌아가 다른 답을 고를 수 있습니다."
	if morning:
		if not cloud_read.has("facility_report"):
			return "클라우드의 ‘시설 신고’를 보세요. 보안 질문은 처음 신고한 날입니다."
		if not duty_log_signed and not solved("morning"):
			return "당직일지를 카메라로 찍고 새봄에게 보여 주세요."
		return "‘윤새봄 (나에게)’의 마지막 물음에 답해 보세요."
	if not call_handled:
		return "저장되지 않은 번호의 전화가 옵니다. 통화가 끝나면 도착한 문자를 보세요."
	if inquiry_moment == "night" and inquiry_step == 2 and not solved("night"):
		return "시계가 보내는 기록과 수아의 연락을 기다려 보세요."
	if not solved("night"):
		return "저장되지 않은 번호와의 대화를 확인하세요."
	return "수아가 옥상 문 앞에서 기다립니다. 누가 문을 열지 답해 주세요."


func stall_hint() -> Dictionary:
	if morning_ending != "" or (ending_id != "" and ending_id != CaseFile.current.continues):
		return {}
	if morning:
		if morning_asked:
			return stall_note("messages", "새봄의 마지막 물음에 답해 보세요.", true)
		if not cloud_read.has("facility_report"):
			return stall_note("cloud", "고쳤다는 사진은 언제 찍혔을까요?")
		return stall_note("camera", "당직일지를 촬영해 새봄에게 보여 주세요.")
	if choice_offered:
		return stall_note("messages", "수아에게 옥상 문을 어떻게 열지 알려 주세요.", true)
	if not call_handled:
		return {}
	return {}
