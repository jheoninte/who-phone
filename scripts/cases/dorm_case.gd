class_name DormCase
extends CaseFile
## Case 4, "기숙사 518": a student's phone is on the shared kitchen counter,
## a curfew check-in is already filed, and a store receipt is eighteen minutes later.

const COMING := "당직실로 갈게요. 그 폰으로 점호를 다시 올리면 안 돼요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 당직실로 갈게요."
const LOBBY_PHOTO := 0
const BED_PHOTO := 1
const MORNING_DOOR_PHOTO := 2
const RECEIPT_PHOTO := 3
const WATCH_THREAD := "watch"
const WATCH_OPENERS := {"where": "지금 어디 있어요?", "okay": "괜찮아요?", "ten": "들리면 열 걸음 걸어요."}
const WATCH_FOLLOWUPS := {"roof": "옥상이에요?", "hurt": "다쳤어요?", "button": "버튼은 눌러 봤어요?"}
const ANOMALY_AT := 22 * 1440 + 100
const DUTY_LOG := "12월 22일 (화)\n00:57 518호 재실 2. 문밖에서 대답 확인\n01:00 전원 재실로 순찰 생략. 정문, 세탁실, 옥상 잠금\n01:24 5층 주방에서 폰 1대 습득\n특이 사항: 이상 없음"
const HERE := "당직실 앞이에요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"choice_id": "c4_reply_opt_01", "label": "영수증 시각을 보고 연락드릴게요.", "answer": "그 시각까지 봤으면 수아 씨한테는 주지 마세요.", "waits": 3},
	{"choice_id": "c4_reply_opt_wait_for_police", "label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 점호 사진은 제가 설명할게요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 계단 아래에서 기다릴게요."
const SECOND_CALL := ["저 새봄 엄마예요.", "새봄이 폰, 아직 당직실에 있죠.", "1시 10분 문자는 우리 애가 보낸 게 아니에요."]
const SECOND_DECLINED := "안 받으셔도 돼요. 저 새봄 엄마예요. 1시 10분 문자는 우리 애가 보낸 게 아니에요. 저는 아직 생활관 앞에 있어요."
const SECOND_CUT := "끊으셨네요. 저 새봄 엄마예요. 1시 10분 문자는 우리 애가 보낸 게 아니에요. 폰은 수아 씨한테 주지 마세요."
const SECOND_TAKEN := "새봄이가 아니네요. 그 폰은 수아 씨한테 주지 마세요."
const MATE_WAIT := "아직이에요? 옥상 문 앞에서 기다리고 있어요."
const MATE_WAIT_READ := "새봄이가 문 안쪽에 있어요. 문은 어떻게 열어요?"
const MORNING_PUSH := "아침이에요. 옥상 문은 보셨나요. 그 폰은요."


func _init(edition := "kr") -> void:
	id = "dorm"
	air = ["dorm_air", "air_morning"]
	save_name = "case_dorm.save"
	title = "점호는 끝났습니다"
	blurb = "당신은 생활관 야간 당직입니다. 점호가 끝난 뒤 주방에 남은 폰을 두고, 룸메이트와 보호자가 서로 다른 말을 합니다."
	notice = "조난과 구조를 다룹니다."
	genre = "폐쇄 공간"
	level = "보통"
	tags = ["실종", "대리 점호"]
	price = "₩5,500"
	prologue = [
		{"scene": "dorm_door518", "title": "점호는 끝났습니다", "body": "12월 22일 화요일, 비.\n당신은 대학 생활관의 야간 당직입니다.\n새벽 0시 57분, 518호 문을 두드렸습니다.\n룸메이트가 문 안에서 말했습니다.\n새봄이 자요.\n당신은 두 명 재실이라고 적었습니다."},
		{"scene": "dorm_office", "title": "새벽 1시", "body": "1시 정각.\n생활관 앱에 전원 재실이 떴습니다.\n늘 하던 대로\n정문, 세탁실, 옥상을 잠갔습니다.\n오늘 밤도 이상 없음입니다."},
		{"scene": "dorm_kitchen", "title": "주방에서 울린 폰", "body": "1시 21분, 5층 복도 불을 끄러 갔을 때\n공용 주방에서 휴대폰이 울렸습니다.\n한참 울리다 멈췄습니다.\n사람은 없고\n식은 컵 옆에 폰 하나가 있었습니다."},
		{"scene": "dorm_office", "title": "같은 방 사람", "body": "당직실에서 분실물로 등록했습니다.\n곧 518호 송수아 씨가 뛰어 내려왔습니다.\n머리가 조금 젖어 있었습니다.\n새봄이는 방에 있어요.\n폰만 주세요."},
		{"scene": "dorm_wallpaper", "title": "1시 28분", "body": "본인이 와야 준다고 했습니다.\n수아 씨는 뭔가 말하려다 올라갔습니다.\n손에 든 폰이 다시 울립니다.\n저장되지 않은 번호입니다."},
	]
	clock = [22, 1, 28, 47]
	night_until = [22, 2, 11]
	morning_clock = [22, 7, 20, 28]
	morning_until = [22, 7, 58]
	wallpaper = "dorm_wallpaper"
	home_dim = 0.22

	owner = "윤새봄"
	owner_short = "새봄"
	age = "만 20세"
	birthday = "2006년 5월 2일"
	passcode = "0815"
	passcode_hint = "의료 정보를 보세요. 방 번호를 거꾸로 읽고 앞에 0을 붙입니다."
	medical_memo = "수아야, 내 폰 암호 또 까먹었지.\n우리 방을 거꾸로 읽어. 앞에 0 붙이고.\n알람 좀 대신 꺼 줘."
	emergency_name = "어머니"
	emergency_detail = "윤미경 · 휴대전화"
	strangers = ["저장되지 않은 번호"]
	contacts = [
		{"name": "수아", "thread": "mate"},
		{"name": "엄마", "thread": "minjae"},
	]
	call_results = {"mate": "busy", "unknown": "busy"}

	first_thread = "unknown"
	first_text = "새봄이가 ‘들어왔어. 잘게.’라고 보냈어요. 우리 애는 그렇게 안 써요."
	caller = "저장되지 않은 번호"
	caller_id = "unknown"
	call_lines = ["여보세요? 새봄이니?", "…누구세요. 우리 새봄이 폰 아니에요?", "저 새봄이 엄마예요. 제 폰을 집에 두고 나와서 택시 기사님 걸 빌렸어요.", "새봄이가 이상한 문자를 보내서요. 지금 가고 있어요. 문자로 할게요."]
	followup = {
		"thread": "unknown",
		"accepted": first_text,
		"declined": "새봄이 엄마예요. 제 폰을 두고 나와서 택시 기사님 폰을 빌렸어요. 이 폰 갖고 계신 분, 새봄이 어디 있는지 아세요?",
		"cut": "저 새봄이 엄마예요. 택시 기사님 폰을 빌렸어요. 새봄이한테 이상한 문자가 와서 생활관으로 가고 있어요.",
	}
	missed = 2
	read_mail = ["curfew", "store"]

	inquiry = {
		"night": {"thread": "unknown", "steps": _night_questions()},
		"morning": {"thread": WATCH_THREAD, "steps": _morning_questions()},
	}
	moments = {
		"night": {"thread": "mate", "question": "문, 누가 열어요? 빨리요.", "replies": [
			{"choice_id": "c4_night_opt_dorm_mate", "label": "수아 씨가 열어 주세요.", "answer": "네. 승강기로 열쇠 올려 주세요. 여기서 받을게요.", "ending": "dorm_mate"},
			{"choice_id": "c4_night_opt_dorm_police", "label": "팀장님이 열어 주세요.", "answer": "그 사람이요? …알았어요. 기다릴게요.", "ending": "dorm_police"},
			{"choice_id": "c4_night_opt_dorm_keep", "label": "119 부르고 올라갈게요.", "answer": "네. 저 문 앞에 있을게요. 빨리 오세요.", "ending": "dorm_keep"},
		]},
		"morning": {"thread": WATCH_THREAD, "question": "08시에 학교에서 조사하러 온대요. 팀장님은 제 폰을 운영팀에 맡기래요. 어떻게 하실 거예요?", "replies": [
			{"choice_id": "c4_morning_opt_dorm_morning_mate", "label": "팀장님께 드릴게요.", "answer": "…네. 선생님이 그렇게 정하신 거면요.", "morning": "dorm_morning_mate"},
			{"choice_id": "c4_morning_opt_dorm_morning_first", "label": "새봄 씨께 돌려줄게요.", "answer": "고마워요. 제가 다시 신고해 볼게요.", "morning": "dorm_morning_first"},
			{"choice_id": "c4_morning_opt_dorm_morning_police", "label": "제 일지와 같이 낼게요.", "answer": "선생님 일지도요? …그거 내면 선생님도 곤란하잖아요.", "morning": "dorm_morning_police"},
		]},
	}
	continues = "dorm_keep"
	continue_label = "아침 문자 열기"
	morning_photo_id = "morningroof"
	morning_messages = [
		{"thread": "mate", "time": "07:04", "text": "새봄이 짐 챙기러 잠깐 왔어요. 옥상 문은 안 닫히게 받쳐 놨어요. 또 누가 갇힐까 봐."},
		{"thread": "mate", "time": "07:04", "photo": MORNING_DOOR_PHOTO},
		{"thread": "mate", "time": "07:04", "text": "저 다시 병원 가요."},
		{"thread": "warden", "time": "07:16", "text": "고생하셨습니다. 학생은 저체온으로 하루 입원하고, 건강에는 문제없다고 들었습니다."},
		{"thread": "warden", "time": "07:16", "text": "보고서는 학생의 무단 옥상 출입과 룸메이트의 대리 점호로 정리하겠습니다. 선생님 일지는 ‘01:00 자동 잠금’으로 고쳐 두면 됩니다. 폰은 운영팀에 맡겨 주세요."},
		{"thread": WATCH_THREAD, "time": "07:20", "line_id": "c4_line_watch_charged", "text": "시계 충전됨. 메시지를 입력할 수 있습니다."},
		{"thread": WATCH_THREAD, "time": "07:20", "line_id": "c4_line_watch_reply_here", "watch_origin": "시계에서", "text": "여기요."},
		{"thread": WATCH_THREAD, "time": "07:20", "line_id": "c4_line_watch_reply_charge", "watch_origin": "시계에서", "text": "아 이제 써진다. 충전하니까 되네요."},
		{"thread": WATCH_THREAD, "time": "07:20", "line_id": "c4_line_watch_reply_identity", "watch_origin": "시계에서", "text": "저 윤새봄이에요. 어젯밤에 열 걸음 걸으라고 한 분 맞죠?"},
	]
	epilogue = {"ending": "dorm_morning_police", "only": true, "case": "taxi", "title": "빌려준 폰", "next": "다음 폰 보기",
		"body": "그날 밤 어머니가 쓰던 번호는 야간 택시 기사의 것이었습니다. 그는 폰을 빌려주고 신호마다 곧 도착한다고 말해 줬습니다. 요금은 받지 않았다고 합니다.\n\n다음 날 새벽, 그 택시 뒷좌석에 휴대폰 하나가 남습니다."}

	note_passcode = "0227"
	note_prompt = "이 메모는 잠겨 있습니다.\n수아와 룸메이트가 된 날을 네 자리로 입력하세요."
	cloud_passcode = "1208"
	cloud_question = "처음 신고한 날"
	cloud_status = "자동 백업 · 12월 21일 23:50"

	map = {
		"image": "dorm_map", "focus": "dorm", "route": ["campus", "station", "dorm"], "status": "위치 서비스 켜짐",
		"names": [["생활관", Vector2(0.34, 0.28)], ["편의점", Vector2(0.72, 0.46)], ["캠퍼스", Vector2(0.52, 0.78), Color("6b7f92")], ["당직실", Vector2(0.40, 0.34), Color("8d4b3a"), 12]],
	}
	weather = {
		"place": "관악구", "now": "2°", "sky": "비", "range": "최고 5°  최저 0°", "note": "새벽 5시쯤 비가 그칠 전망입니다.",
		"hours": [2, 2, 1, 1, 1, 0, 0, 1, 2, 3, 4, 4, 5, 5], "lows": [0, -1, 1, 2, 0, 1], "highs": [5, 4, 6, 7, 5, 4], "clear_days": [3, 5],
	}
	memory = {"scene": "dorm_hall", "over": "오늘 밤", "title": "5층"}
	note_widget = {"title": "관측 요령", "body": "정각에 재기. 손으로 잡지 말기.\n1시 전에 내려오기."}
	agenda = "오전 수업 10:00"
	camera = {"scene": "dorm_duty_log", "title": "당직일지", "caption": DUTY_LOG, "records": ["dorm_duty_log"]}
	first_shot = 540
	wifi = {
		"name": "DORM_5F",
		"rows": [{"title": "DORM_5F", "sub": "마지막 연결 12월 22일 01:16"}, {"title": "자동 연결", "value": "켬"}, {"title": "수아폰", "value": "저장됨"}],
		"footer": "생활관 와이파이에 연결되어 있습니다.",
	}
	charged = "12월 22일 01:10까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 찾기", "value": "켬"}], "footer": "시계에서 이 폰을 찾았습니다. 마지막 사용 12월 22일 01:21."}
	account = "saebom.yoon@메일 · 클라우드"
	storage = "128GB 중 72GB 사용"
	extras = ["residence", "observatory", "health", "music", "calendar", "delivery", "shared_wallet", "browser", "clock", "news", "bank"]
	home_pages = [
		["photos", "notes", "residence", "observatory", "health", "cloud", "settings", "map"],
		["calendar", "weather", "browser", "clock", "music", "news", "shared_wallet", "delivery", "bank", "contacts"],
	]
	life = [
		{"id": "life_notes", "title": "노트", "scene": "life_sr_notes", "taken": "12월 20일 16:22", "place": "관악구", "file": "IMG_0477.JPG", "caption": "덮어 둔 노트와 형광펜."},
		{"id": "life_snack", "title": "책상", "scene": "life_sr_snack", "taken": "12월 19일 23:48", "place": "관악구", "file": "IMG_0460.JPG", "caption": "기숙사 책상의 과자와 생수."},
		{"id": "life_campus", "title": "캠퍼스", "scene": "life_sr_campus", "taken": "12월 18일 16:55", "place": "관악구", "file": "IMG_0442.JPG", "caption": "수업이 끝난 뒤의 캠퍼스 길."},
		{"id": "life_card", "title": "식당", "scene": "life_sr_card", "taken": "12월 17일 12:08", "place": "관악구", "file": "IMG_0429.JPG", "caption": "다 먹은 그릇과 구겨 둔 냅킨."},
	]
	pockets = {
		"residence": {"title": "생활관", "records": {
			"residence:roll_call": {"title": "점호", "summary": "12월 22일 · 518호", "status": "✓ 2명 재실",
				"record": "00:54 윤새봄 · 재실\n00:55 송수아 · 재실"},
			"residence:access": {"title": "출입 기록", "summary": "정문 카드 기록", "record": "12월 21일\n08:41 나감\n22:52 들어옴\n\n이후 기록 없음. 정문은 01:00에 잠깁니다."},
			"residence:reports": {"title": "시설 신고", "summary": "옥상 비상 버튼", "status": "✓ 12월 21일 조치 완료", "scene": "dorm_button",
				"record": "12월 8일 접수\n12월 14일 접수\n12월 18일 접수\n12월 21일 조치 완료"},
			"residence:rules": {"title": "규칙", "summary": "출입 및 점호 안내",
				"record": "정문은 들어올 때와 나갈 때 모두 카드를 찍습니다. 01:00부터 잠기며, 안에서 비상으로 열면 당직실에 경보가 울립니다.\n\n점호는 본인이 01:00까지 합니다. 대리 점호가 확인되면 두 사람 모두 퇴사합니다. 전원 재실이면 잠금 전 순찰을 생략할 수 있습니다."},
		}},
		"observatory": {"title": "관측함", "records": {
			"observatory:anomaly": {"title": "관측함 이상값", "record": "01:30 2.0 °C · 정상\n01:40 7.6 °C · 이상값\n10분 사이 5.6 °C 상승. 센서를 확인하세요."},
		}},
		"music": {"title": "음악", "now": "우산 하나", "detail": "과제할 때", "elapsed": "1:34", "length": "3:24",
			"covers": {"과제할 때": "dorm_station", "집에 갈 때": "life_sr_campus"},
			"songs": {"우산 하나": "one_umbrella", "창틀": "window_frame", "밤 버스": "night_bus"},
			"rows": [["과제할 때", "재생 목록 · 2곡", "우산 하나\n창틀"], ["집에 갈 때", "재생 목록 · 1곡", "밤 버스"]],
			"played_at": {"과제할 때": "12월 22일 00:31"}, "footer": "12월 22일 00:31 · 우산 하나"},
		"browser": {"title": "브라우저", "open_tabs": ["web:dorm_work", "web:dorm_curfew", "web:dorm_sensor"],
			"bookmarks": ["web:dorm_sensor"], "days": [
			{"day": "12월 21일", "date_parts": {"month": 12, "day": 21}, "entries": [
				{"id": "web:dorm_curfew", "time": "21:10", "title": "생활관 퇴사 기준", "hits": [["생활관 입사생 수칙", "대리 점호가 확인되면 본인과 대리인 모두 퇴사 대상입니다. 사유가 있으면 운영팀에 미리 문의하세요."]]},
				{"id": "web:dorm_work", "time": "20:42", "title": "늦게 들어오는 아르바이트 점호 예외", "hits": [["생활관 외박과 지연 입실", "귀가가 늦어질 경우 미리 당직실에 연락하세요. 당일 현장 확인이 필요한 경우가 있습니다."]]},
			]},
			{"day": "12월 20일", "date_parts": {"month": 12, "day": 20}, "entries": [
				{"id": "web:dorm_sensor", "time": "11:22", "title": "손이 시릴 때 온도계 읽는 법", "hits": [["기온 센서 다루기", "측정 중에는 센서 본체를 손으로 감싸지 마세요. 손의 열이 전달되면 주변 기온보다 높게 표시됩니다."]]},
			]},
		]},
		"clock": {"title": "알람", "footer": "", "alarms": [
			{"half": "오전", "time": "0:50", "time_minutes": 50, "name": "올라가기", "when": "12월 22일", "on": true},
			{"half": "오전", "time": "7:00", "time_minutes": 420, "name": "수아 깨우기", "when": "12월 22일", "on": true},
		]},
		"shared_wallet": {"title": "같이 쓰는 지갑", "rows": [
			["518호", "윤새봄 · 송수아"],
			["12월 22일 01:12", "생수 1,200원", "생활관 앞 편의점 · 생수 한 병. 같이 쓰는 지갑으로 결제했습니다."],
			["12월 22일 00:10", "라면 두 개 3,000원", "생활관 앞 편의점 · 라면 두 개."],
			["12월 1일", "윤미경 50,000원 충전", "윤미경 님이 518호 지갑에 보낸 충전금입니다."],
		], "footer": "518호 · 윤새봄과 송수아가 함께 사용합니다."},
		"bank": {"title": "온담은행", "brand": "온담은행", "login": "윤*봄", "text": "ondam"},
		"news": _campus_news(),
		"calendar": {"title": "캘린더", "rows": [["2월 27일", "수아랑 룸메 된 날"], ["12월 21일", "관측 끝!"], ["12월 22일 10:00", "마지막 수업"], ["12월 23일", "집에 가기"]], "footer": "2월 27일 수아랑 룸메이트가 됨."},
		"delivery": {"title": "배달", "address": "생활관 정문 픽업존", "note": "정문 픽업존에서 받아 주세요.",
			"account": {"name": "윤새봄", "payment": "등록 카드", "relay": "사용", "ask": "생활관 정문 픽업존에 도착하면 전화 주세요."},
			"favorites": ["관악 떡볶이", "낙성대 덮밥", "봉천 치킨"],
			"days": [
				{"day": "12월 16일 수요일", "date_parts": {"month": 12, "day": 16, "weekday_id": "wed"}, "entries": [
					{"time": "21:20", "time_minutes": 1280, "delivered": "21:54", "delivered_minutes": 1314, "title": "관악 떡볶이", "menu": "순한맛 떡볶이 1, 순대 1", "state": "배달 완료", "tile": ["letter", "떡", "#aa482e"], "items": [["순한맛 떡볶이와 순대", 12500]], "total": 12500, "to": "생활관 정문 픽업존", "shop_ask": "안 매운 거 맞죠?", "ask": "정문 픽업존에 도착하면 전화 주세요."},
				]},
				{"day": "12월 13일 일요일", "date_parts": {"month": 12, "day": 13, "weekday_id": "sun"}, "entries": [
					{"time": "18:30", "time_minutes": 1110, "delivered": "19:08", "delivered_minutes": 1148, "title": "낙성대 덮밥", "menu": "연어덮밥 1, 가츠동 1", "state": "배달 완료", "tile": ["letter", "덮", "#85693f"], "items": [["연어덮밥과 가츠동", 21000]], "total": 21000, "to": "생활관 정문 픽업존", "shop_ask": "수저 2개 챙겨 주세요.", "ask": "정문 픽업존에서 받을게요."},
				]},
				{"day": "12월 6일 일요일", "date_parts": {"month": 12, "day": 6, "weekday_id": "sun"}, "entries": [
					{"time": "20:10", "time_minutes": 1210, "delivered": "20:42", "delivered_minutes": 1242, "title": "봉천 치킨", "menu": "순살 반마리 1인분", "state": "배달 완료", "tile": ["letter", "닭", "#995b33"], "items": [["순살 반마리 1인분", 13500]], "total": 13500, "to": "생활관 정문 픽업존", "ask": "정문 픽업존에서 받을게요."},
				]},
			], "footer": "기숙사 앞에서는 정문 수령으로 되어 있습니다."},
		"health": {"title": "건강", "records": {
			"health:stairs": {"title": "오른 층 3", "record": "12월 22일 00:50 · 오른 층 3. 내려간 층 0."},
		}},
	}


	if edition == "jp":
		preload("res://scripts/cases/japanese_case_apps.gd").load_pilot(self)
		home_pages[1].append_array(["transit", "feed"])
		var forecast: Dictionary = pilot_story["weatherContext"]
		weather.merge({"place": "文京区", "now": "%d°" % int(forecast["tempC"]), "sky": "雨・強風",
			"range": "体感 %d°" % int(forecast["feelsLikeC"]), "note": forecast["alertLabel"]}, true)
		var notice: Dictionary = pilot_story["systemMessageIds"]["charge_notice_0720"]
		for entry: Dictionary in morning_messages:
			if entry.get("line_id", "") == notice["id"]:
				entry["text"] = notice["text"]
				entry["time"] = LifeApp.display_time(notice["minutes"])
			elif entry.has("watch_origin"):
				entry["watch_origin"] = "腕時計から"


func _campus_news() -> Dictionary:
	return {"title": "뉴스", "compact_feed": true, "articles": [
		{"id": "news:dorm_rain", "paper": "관악생활신문", "section": "날씨", "by": "오다은 기자", "when": "12월 21일 22:10", "near": true,
			"title": "관악구 새벽까지 비", "scene": "dorm_office", "caption": "밤비가 내리는 관악구.",
			"body": "관악구에 내리는 비는 22일 오전 5시 전후로 그칠 전망이다. 새벽 기온은 2도 안팎으로, 캠퍼스 안 경사진 길과 계단은 아침까지 젖어 있을 수 있다.\n\n대학은 야간에 계단 대신 큰길을 이용하고, 미끄러운 구간을 발견하면 경비실에 알려 달라고 안내했다."},
		{"id": "news:dorm_lease", "paper": "대학가소식", "section": "주거", "by": "류혜진 기자", "when": "12월 21일 16:30", "near": true,
			"title": "대학가 연말 방 구하기", "body": "기말고사가 끝나면서 대학가의 방학 단기 임대 문의가 늘었다. 학생 주거 상담소는 보증금과 관리비 외에 난방 방식과 방학 중 계약 기간을 함께 확인하라고 당부했다.\n\n생활관은 짐 보관과 방학 잔류 신청을 따로 받는다. 신청 기간은 건물마다 다르다."},
		{"id": "news:dorm_checks", "paper": "관악생활신문", "section": "안전", "by": "한동수 기자", "when": "12월 20일 18:40", "near": true,
			"title": "겨울철 옥상 안전 점검, 서류만 보고 끝내지 않으려면", "body": "시설 담당자들이 겨울철 옥상 출입문 점검 항목을 공유했다. 잠금 시간 안내와 함께, 밖에서 안으로 돌아오는 비상 개방 장치가 실제로 작동하는지 확인하도록 권고했다.\n\n점검 사진은 촬영 시각과 실제 확인한 항목을 함께 남기고, 같은 자리에서 반복되는 신고는 현장을 다시 보기로 했다."},
		{"id": "news:dorm_club", "paper": "대학가소식", "section": "캠퍼스", "by": "김희수 기자", "when": "12월 19일 15:50",
			"title": "별 보는 동아리의 마지막 관측", "body": "대학 천문 동아리가 방학 전 마지막 관측을 이번 주에 한다. 구름이 많으면 실내에서 관측 노트를 정리하고, 기록하지 못한 날에는 그 사유를 함께 적기로 했다."},
	]}


func new_run() -> CaseRuntime:
	return DormRun.new()


func _night_questions() -> Array:
	return [
		{
			"ask": "재실이라는 거, 누가 확인한 거예요?",
			"step_id": "c4_night_s1",
			"choices": [
				{"choice_id": "c4_night_s1_opt_saebom", "label": "새봄 씨가 올렸어요.", "answer": "새봄이가 올렸으면 저한테 온도도 보냈을 거예요. 매일 그 시간이거든요."},
				{"choice_id": "c4_night_s1_opt_staff", "label": "당직인 제가 했어요.", "answer": "얼굴을 보신 거예요? …문밖에서요. 그럼 사진은 누가 올렸어요?"},
				{"choice_id": "c4_night_s1_opt_sua", "label": "수아 씨가 대신 올렸을 수 있어요.", "answer": "수아가요? 왜요. 그걸 어떻게 아세요?", "right": true},
			],
			"proof": ["hall"],
			"done": "바닥에 흰 이어폰이 있네요. 새봄이 건 까만 거예요. 제가 사 줬거든요. 저게 수아 거라면, 수아한테 확인해 봐야겠어요.",
			"weak": "그걸로는 모르겠어요. 점호 사진 같은 건 없어요?",
			"hint": "사진의 ‘5층 복도’에 새봄의 것이 아닌 물건이 찍혀 있습니다.",
		},
		{
			"ask": "그럼 우리 애, 밖에 나간 거예요? 이 비에?",
			"step_id": "c4_night_s2",
			"choices": [
				{"choice_id": "c4_night_s2_opt_store", "label": "편의점에 간 것 같아요.", "answer": "돌아왔으면 방에 있겠죠. 1층에 아직 있어요?"},
				{"choice_id": "c4_night_s2_opt_outside", "label": "밖으로 나갔어요.", "answer": "어디로요. 나간 시간이 있어요?"},
				{"choice_id": "c4_night_s2_opt_search_inside", "label": "건물 안부터 찾아봐야 해요.", "answer": "나갔는지 확인할 기록이 있어요?", "right": true},
			],
			"proof": ["residence:access"],
			"done": "22시 52분에 들어온 뒤 나간 기록은 없네요. 건물 안부터 찾아봐 주세요.",
			"weak": "문을 드나든 기록 같은 건 없을까요?",
			"hint": "생활관 앱에서 ‘출입 기록’을 열고 엄마에게 보내세요.",
		},
		{
			"thread": "mate",
			"ask": "건물 안이라면서요. 다 봤는데, 어디 있는 거예요?",
			"step_id": "c4_night_s3",
			"choices": [
				{"choice_id": "c4_night_s3_opt_other_room", "label": "다른 방에 있는 것 같아요.", "answer": "걔 친구 저밖에 없어요. 있었으면 저한테 왔을 거예요."},
				{"choice_id": "c4_night_s3_opt_basement", "label": "지하에 있는 것 같아요.", "answer": "세탁실은 잠겨서 유리로 봤어요. 불 꺼져 있었어요."},
				{"choice_id": "c4_night_s3_opt_check_roof", "label": "옥상부터 확인해 봐요.", "answer": "옥상이요? 관측은 어제 끝났다고 했는데. 거기 1시에 잠기잖아요.", "right": true},
			],
			"proof": ["health:stairs", "observatory:anomaly", "note:leave"],
			"done": "저 지금 올라갈게요.",
			"done_for": {
				"health:stairs": "5층에서 세 층이면 옥상 쪽이에요. 저 지금 올라가 볼게요.",
				"observatory:anomaly": "비 오는데 온도가 올랐네요. 새봄이가 관측함 쪽에 있는지 확인해 볼게요.",
				"note:leave": "하루 더 한다고요? 그럼 옥상에 갔을 수도 있어요. 저 지금 올라가 볼게요.",
			},
			"weak": "그걸로는 모르겠어요. 걔 시계나 관측함은요?",
			"hint": "건강 앱의 ‘오른 층 3’이나 관측함 이상값을 수아에게 보내세요.",
		},
	]


func _morning_questions() -> Array:
	return [
		{
			"lead": ["버튼 고쳤다고 해서 그날은 1시까지 있었던 거거든요. 다섯 번 눌렀어요."],
			"ask": "버튼, 고쳤다면서 왜 안 열렸어요?",
			"step_id": "c4_morning_s1",
			"choices": [
				{"choice_id": "c4_morning_s1_opt_rain", "label": "비에 젖어 고장 났어요.", "answer": "원래 비 맞는 데 있는 버튼인데요. 고친 날에 또 고장 났다고요?"},
				{"choice_id": "c4_morning_s1_opt_unrepaired", "label": "고친 적이 없어요.", "answer": "안내 메일도 왔는데요. 사진까지 붙어서.", "right": true},
				{"choice_id": "c4_morning_s1_opt_sua", "label": "수아 씨가 막았어요.", "answer": "수아는 제가 거기 있는 것도 몰랐어요. 그러지 마세요."},
			],
			"proof": ["cloud:facility_report"],
			"near": {"mail:roof_done": "거기 붙은 사진, 언제 찍은 거예요? 제 신고 폴더에 원본이 있어요. 암호는 처음 신고한 날이에요.",
				"roof_button": "이건 처음 신고할 때 찍은 거예요. 완료 사진이랑 비교해 봐 주세요.",
				"roof": "이건 처음 신고할 때 찍은 거예요. 완료 사진이랑 비교해 봐 주세요."},
			"done": "이거 제가 찍은 사진이네요. 잘라 붙인 거예요. 세 번이나 신고했는데. 저는 그걸 믿고 올라갔어요.",
			"weak": "그건 버튼 얘기가 아닌 것 같아요.",
			"hint": "고쳤다는 사진의 촬영 시각을 확인하세요. 클라우드 ‘시설 신고’의 암호는 처음 신고한 날입니다.",
		},
		{
			"lead": ["하나만 더요. 수아도 모른다고 하고, 운영팀은 자동이라고 해요. 엄마도 말을 안 해 줘요."],
			"ask": "문은 누가 잠근 거예요?",
			"step_id": "c4_morning_s2",
			"choices": [
				{"choice_id": "c4_morning_s2_opt_automatic", "label": "저절로 잠겼어요.", "answer": "운영팀도 그렇게 말했어요. 정말이에요?"},
				{"choice_id": "c4_morning_s2_opt_manager", "label": "팀장님이 잠갔어요.", "answer": "그 시간에 그분은 집에 계셨대요."},
				{"choice_id": "c4_morning_s2_opt_i_locked_it", "label": "제가 잠갔어요.", "answer": "…확인하고 잠그신 거예요?", "right": true},
			],
			"proof": ["cam:dorm_duty_log"],
			"near": {"mail:roof_permit": "1시에 당직실에서 잠근다고 적혀 있네요. 어젯밤 누가 어떻게 잠갔는지 적힌 거 있어요?"},
			"done": "…그랬구나. 확인은 안 하셨구나. 저 거기서 진짜 무서웠어요. 그건 괜찮다고 못 하겠어요.",
			"weak": "그건 문 얘기가 아니에요. 1시에 누가 있었는지 적힌 거 없어요?",
			"hint": "카메라로 책상 위 당직일지를 찍어서 새봄에게 보내세요.",
		},
	]


func new_story() -> StoryDirector:
	return DormStory.new()


func notices() -> Array:
	return [
		{"app": "residence", "icon": "home", "title": "생활관", "status": "normal", "body": "점호는 끝났습니다. 518호 2명 재실", "time": "01:00"},
		{"app": "messages", "title": "편의점", "status": "normal", "body": "결제가 완료되었습니다. 생수 1", "thread": "store", "time": "01:12"},
		{"app": "phone", "title": "엄마", "body": "부재중 전화 2", "time": "01:15"},
		{"app": "health", "title": "나의 찾기", "status": "error", "body": "시계에서 이 폰을 찾았습니다", "time": "01:21", "record": "watch_finder"},
	]


func threads() -> Array:
	return [
		{"id": "warden", "name": "운영팀장", "preview": "당직 중 시설 문제가 생기면 이 번호로 연락 주세요.", "time": "18:00", "day": 21, "unread": false,
			"messages": [{"from": "them", "text": "당직 중 시설 문제가 생기면 이 번호로 연락 주세요. 운영팀 최경호입니다.", "time": "18:00", "day": 21}], "replies": []},
		{"id": WATCH_THREAD, "name": "윤새봄 (나에게)", "preview": "버튼 고쳤대!! 이제 55분에 안 뛰어 내려와도 됨", "time": "09:26", "day": 21, "unread": false,
			"messages": [
				{"from": "me", "text": "건전지 사기 (관측함)", "time": "09:12", "day": 19},
				{"from": "me", "text": "새벽에 못 잰 거 이유 쓰기. 지어내지 말기", "time": "11:05", "day": 20},
				{"from": "me", "text": "버튼 고쳤대!! 이제 55분에 안 뛰어 내려와도 됨", "time": "09:26", "day": 21},
			], "replies": []},
		{
			"id": "mate",
			"name": "수아",
			"preview": "응. 물 끓여.",
			"time": "00:20",
			"day": 22,
			"unread": true,
			"messages": [
				{"from": "them", "text": "나 막차야. 점호 부탁해ㅠ", "time": "23:52", "day": 15},
				{"from": "me", "text": "올렸어. 이어폰 또 복도에 떨어뜨렸더라. 흰 거.", "time": "23:53", "day": 15},
				{"from": "them", "text": "그거 맨날 흘려… 고마워", "time": "23:54", "day": 15},
				{"from": "me", "text": "나 먼저 잘게. 내일 내 알람 또 먼저 들리면 꺼 줘. 폰 잠겨 있으면 잠금 화면에서 의료 정보 들어가 봐. 거기 적어 놨어.", "time": "23:58", "day": 15},
				{"from": "them", "text": "어제 호텔에 불 켜진 방 있었거든. 퇴실한 방인데. 경찰이 왔대.", "time": "13:20", "day": 19},
				{"from": "them", "text": "나 메모만 붙이고 왔는데. 두드려 볼걸.", "time": "13:21", "day": 19},
				{"from": "me", "text": "메모라도 붙였잖아.", "time": "13:24", "day": 19},
				{"from": "them", "text": "그러게. 메모만 붙였어.", "time": "13:25", "day": 19},
				{"from": "them", "text": "나 이제 들어왔어. 주방이야?", "time": "00:19", "day": 22},
				{"from": "me", "text": "응. 물 끓여.", "time": "00:20", "day": 22},
			],
			"replies": [
				{"choice_id": "c4_reply_opt_09", "label": "새봄 씨 폰을 보관 중입니다.", "answer": "고마워요. 열어 보지는 말아 주세요. 제가 로비에서 기다릴게요.", "stays": true},
				{"choice_id": "c4_reply_opt_10", "label": "새봄 씨 지금 어디 있어요?", "answer": "518호에서 자고 있어요. 제가 방에 들어가서 확인할 수 있어요.", "stays": true, "before_confession": true,
					"next": [{"choice_id": "c4_reply_opt_11", "label": "새봄 씨 상태를 확인해 주실 수 있어요?", "answer": "잠깐만요.", "show_bed": true, "stays": true, "before_confession": true}]},
				{"choice_id": "c4_reply_opt_12", "label": "본인이 와야 드려요.", "answer": "네. 새봄이한테 전할게요.", "stays": true},
			],
		},
		{
			"id": "minjae",
			"name": "엄마",
			"preview": "새봄이 맞아?",
			"time": "01:11",
			"day": 22,
			"unread": true,
			"messages": [
				{"from": "me", "text": "1도", "time": "00:59", "day": 19},
				{"from": "them", "text": "춥다. 이불 덮고 자.", "time": "01:00", "day": 19},
				{"from": "me", "text": "5도. 비 많이 옴", "time": "00:58", "day": 20},
				{"from": "them", "text": "우산 쓰고 다녀.", "time": "00:59", "day": 20},
				{"from": "me", "text": "3도", "time": "00:58", "day": 21},
				{"from": "them", "text": "응. 잘 자.", "time": "00:59", "day": 21},
				{"from": "them", "text": "오늘은 온도가 안 오네?", "time": "01:04", "day": 22},
				{"from": "me", "text": "들어왔어. 잘게.", "time": "01:10", "day": 22},
				{"from": "them", "text": "새봄이 맞아?", "time": "01:11", "day": 22},
			],
			"replies": [
				{"choice_id": "c4_reply_opt_09", "label": "새봄 씨 폰을 보관 중입니다.", "answer": "1시 10분 문자는 새봄이 말투가 아니에요. 그 폰, 수아 씨한테 주지 마세요. 제가 생활관으로 갈게요.", "stays": true},
			],
		},
		{
			"id": "dorm",
			"name": "생활관",
			"preview": "점호는 끝났습니다. 518호 2명 재실",
			"time": "01:00",
			"day": 22,
			"unread": false,
			"messages": [
				{"from": "them", "text": "윤새봄 님, 신고하신 옥상 비상 버튼 건이 조치 완료되었습니다.", "time": "09:20", "day": 21},
				{"from": "them", "text": "윤새봄 님, 점호가 접수되었습니다. 확인 사진: 5층 복도", "time": "00:54", "day": 22},
				{"from": "them", "text": "점호는 끝났습니다. 518호 2명 재실", "time": "01:00", "day": 22},
			],
			"replies": [],
		},
		{
			"id": "store",
			"name": "편의점",
			"preview": "생활관 앞 편의점 영수증. 계산 시각 01:12.",
			"time": "01:12",
			"day": 22,
			"unread": false,
			"messages": [
				{"from": "them", "text": "", "photo": RECEIPT_PHOTO, "time": "01:12", "day": 22},
				{"from": "them", "text": "생활관 앞 편의점 결제 완료. 생수 한 병 1,200원. 518호 같이 쓰는 지갑.", "time": "01:12", "day": 22},
			],
			"replies": [],
		},
		{
			"id": "unknown",
			"name": "저장되지 않은 번호",
			"preview": "",
			"time": "01:28",
			"day": 22,
			"unread": false,
			"messages": [],
			"replies": [
				{"choice_id": "c4_reply_opt_13", "label": "정말 어머니세요?", "answer": "네. 새봄이는 밤마다 온도만 보내요. 어제는 3도라고 왔어요. 폰에 있을 거예요.", "named": true, "stays": true},
				{"choice_id": "c4_reply_opt_14", "label": "룸메이트는 잔다고 해요.", "answer": "수아가요? …직접 보셨어요? 새봄이 얼굴이요.", "stays": true},
				{"choice_id": "c4_reply_opt_15", "label": "왜 모르는 번호예요?", "answer": "놀라서 뛰어나오다 폰을 두고 왔어요. 기사님이 빌려주셨어요.", "stays": true},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "수아", "person_id": "mate", "kind": "missed", "time": "1:25", "day": 22, "count": 3},
		{"name": "엄마", "person_id": "minjae", "kind": "missed", "time": "1:14", "day": 22, "count": 2},
		{"name": "수아", "person_id": "mate", "kind": "incoming", "time": "00:41", "day": 22, "count": 1},
	]


func photos() -> Array:
	return [
		{"id": "station", "title": "관측함", "scene": "dorm_station", "taken": "12월 1일 15:30", "place": "관악구", "file": "IMG_0452.JPG", "caption": "이름은 ‘봄이’."},
		{"id": "roof_button", "title": "비상 버튼", "scene": "dorm_button", "taken": "12월 8일 00:57", "place": "관악구", "file": "IMG_0457.JPG", "caption": "눌러도 그대로."},
		{"id": "hall", "title": "5층 복도", "scene": "dorm_hall", "taken": "12월 22일 00:54", "place": "관악구", "file": "IMG_0508.JPG", "caption": "입실 확인에 올라간 사진. 복도 바닥에 흰 이어폰이 떨어져 있다. 촬영은 00:54."},
	]


func received_photos() -> Array:
	return [
		{"id": "lobby", "title": "로비", "scene": "dorm_office", "taken": "", "place": "위치 없음", "file": "IMG_2208.JPG", "camera": "모델 15", "caption": "저장되지 않은 번호가 보낸 사진. 아직 당직실 앞이다."},
		{"id": "room518_bed", "title": "518호 침대", "scene": "dorm_bed", "taken": "", "place": "위치 없음", "file": "IMG_2210.JPG", "caption": "수아가 보낸 사진. 이불이 볼록하다. 책상 위 시계 충전대는 비어 있다."},
		morning_photo(),
		{"id": "receipt", "title": "편의점 영수증", "scene": "dorm_receipt", "taken": "", "place": "관악구", "file": "IMG_0511.JPG",
			"caption": "생활관 앞 편의점. 01:12 · 생수 한 병 1,200원. 518호 같이 쓰는 지갑으로 결제되었다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "roof", "title": "옥상 문", "scene": "dorm_roof", "taken": "12월 8일 00:57", "place": "위치 없음", "file": "IMG_0517.JPG", "left": "16일", "caption": "시설 신고에 넣으려고 찍은 사진. 버튼이 안 켜진다."},
	]


func notes() -> Array:
	return [
		{"id": "leave", "title": "수아에게", "when": "12월 21일 21:30", "month": 12, "day": 21, "locked": true,
			"body": "말로 하면 또 화낼 것 같아서 먼저 적어 본다.\n\n점호 대신 올리는 거, 이제 못 하겠어. 네가 미워서가 아니라 무서워서. 네가 정말 없어진 날에도 나는 재실이라고 올릴 거잖아.\n\n운영팀에 늦는 날 미리 말할 수 있는지 같이 물어보자. 내가 같이 갈게.\n\n20일에 비가 많이 와서 관측을 하루 빼먹었어. 오늘 한 번만 더 올라갔다 올게. 내려오면 라면 먹자."},
		{"id": "study", "title": "이어폰", "when": "12월 16일 08:10", "month": 12, "day": 16, "locked": false,
			"body": "수아 흰 이어폰 복도에서 또 주움. 세 번째.\n생일에 선 없는 걸로 사 주기. 4월."},
		{"id": "observation_rules", "title": "관측 요령", "when": "12월 2일 00:40", "month": 12, "day": 2, "locked": false,
			"body": "정각에 재기. 손으로 잡지 말기. 잡으면 온도가 올라간다.\n1시 전에 내려오기. 1시에는 문이 잠긴다."},
	]


func places() -> Array:
	return [
		{"id": "dorm", "name": "생활관", "when": "12월 22일 01:28", "detail": "폰이 있는 곳. 층은 기록되지 않는다.", "x": 0.36, "y": 0.32},
		{"id": "campus", "name": "캠퍼스", "when": "12월 21일 09:05", "detail": "자연과학관. 하루 종일 머물렀다.", "x": 0.70, "y": 0.48},
		{"id": "station", "name": "서울대입구역", "when": "12월 21일 22:31", "detail": "버스를 갈아탔다.", "x": 0.58, "y": 0.70},
	]


func mails() -> Array:
	return [
		{"id": "roof_permit", "locked": false, "from": "생활관 운영팀", "subject": "옥상 출입 허가", "time": "12월 1일 14:00", "sort_minutes": 555240,
			"body": "윤새봄 님, 관측 과제를 위한 옥상 출입을 허가합니다.\n기간: 12월 1일부터 12월 22일까지.\n옥상 문은 매일 01:00에 당직실에서 잠급니다. 문은 저절로 닫히며, 그 뒤에는 문 밖의 비상 버튼을 누르면 열립니다.\n출입 명단은 당직실에도 전달하겠습니다."},
		{"id": "roof_report", "locked": false, "from": "생활관 운영팀", "subject": "신고 접수", "time": "12월 8일 01:12", "sort_minutes": 564552,
			"body": "‘옥상 비상 버튼이 눌러도 불이 들어오지 않아요’ 접수되었습니다."},
		{"id": "roof_done", "locked": false, "from": "생활관 운영팀", "subject": "조치 완료 안내", "time": "12월 21일 09:20", "sort_minutes": 583760, "attachment": "dorm_button_done",
			"body": "신고하신 옥상 비상 버튼 건을 조치 완료하였습니다.\n조치 사진 1장 첨부. 담당 최경호.\n본 건은 12월 21일 마감인 동계 시설 안전 점검 결과에 포함되었습니다."},
		{"id": "observation", "locked": false, "from": "대기관측실습 조교", "subject": "관측 과제 안내", "time": "12월 14일 10:00", "sort_minutes": 573720,
			"body": "마감은 12월 22일 정오입니다. 빠진 날이 있으면 빈칸으로 두고 이유를 적으세요. 채워 넣지 마세요."},
		{
			"id": "curfew",
			"from": "생활관",
			"subject": "점호 안내",
			"time": "12월 21일 18:02", "sort_minutes": 584282,
			"locked": false,
			"body": "윤새봄 님, 오늘 밤 입실 확인은 01:00 전까지입니다.\n확인 사진은 본인 휴대전화로 올려 주세요.\n다른 사람이 대신 올리면 결석으로 처리될 수 있습니다.",
		},
		{
			"id": "store",
			"from": "생활관 앞 편의점",
			"subject": "구매 영수증",
			"time": "12월 22일 01:12", "sort_minutes": 584712,
			"locked": false,
			"body": "생수 1\n계산 시각 01:12\n카드 끝자리 518.",
		},
		{
			"id": "class",
			"from": "학과 사무실",
			"subject": "내일 수업",
			"time": "12월 21일 17:40", "sort_minutes": 584260,
			"locked": false,
			"body": "12월 22일 10시 수업 자료입니다.\n오늘 밤 보충 수업은 없습니다.",
		},
	]


func cloud_files() -> Array:
	return [
		{"id": "share", "size": "텍스트 · 1KB", "title": "백업 안내", "locked": false,
			"body": "자동 백업 켬. 마지막 백업 12월 21일 23:50.\n폴더 ‘시설 신고’는 잠겨 있습니다. 보안 질문은 처음 신고한 날입니다."},
		{"id": "facility_report", "size": "사진 2장 · 신고 기록", "title": "시설 신고", "locked": true,
			"photos": [
				{"scene": "dorm_button", "title": "내가 보낸 신고 사진", "facts": "12월 8일 00:57\n찍은 기기: 이 폰"},
				{"scene": "dorm_button_done", "title": "운영팀 완료 사진", "facts": "12월 8일 00:57\n찍은 기기: 이 폰"},
			],
			"body": "12월 8일. 버튼 불 안 들어옴. 사진 첨부.\n12월 14일. 아직 그대로. 답 없음.\n12월 18일. 아직 그대로. ‘확인하겠습니다.’\n12월 21일. 조치 완료라고 옴. 드디어!\n\n신고 사진과 완료 사진 모두 12월 8일 00:57에 이 폰으로 촬영되었습니다."},
	]


func morning_photo() -> Dictionary:
	return {
		"id": "morningroof",
		"title": "아침의 옥상",
		"scene": "dorm_morning",
		"taken": "12월 22일 07:04",
		"place": "관악구",
		"file": "IMG_0530.JPG",
		"caption": "수아가 보낸 사진. 옥상 문이 닫히지 않게 받쳐 놓았다.",
	}


func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "생활관",
		"subject": "점호 재확인",
		"time": "12월 22일 06:48", "sort_minutes": 585048,
		"locked": false,
		"body": "윤새봄 님의 12월 22일 입실 확인은 00:54에 접수되었으나, 당직실에서 518호 상태를 확인 중으로 변경했습니다.\n01:12에 이 폰으로 편의점 결제가 접수되었습니다.\n확인 사진의 원본은 같은 방 송수아 님의 휴대전화 앨범에도 있습니다.\n\n새봄 님은 아침까지 518호에서 확인되지 않았습니다.\n아침 점검 때 옥상 문이 열려 있었고, 옥상은 비어 있었습니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": "아까 보내 주신 기록이네요."}
	var dorm := run as DormRun
	match tid:
		"unknown", "minjae":
			return {"answer": _mother_reaction(item, dorm)}
		"mate":
			return {"answer": _roommate_reaction(item, dorm)}
		"warden":
			var lines := {
				"observatory:anomaly": "센서 오류로 보입니다.",
				"health:stairs": "시계는 분실물 대상이 아닙니다.",
				"mail:roof_done": "네. 조치 완료된 건입니다.",
				"cloud:facility_report": "…이건 학생 개인 자료입니다. 열람하지 않으시는 게 좋겠습니다.",
				"cam:dorm_duty_log": "잘 적으셨습니다. 규정대로입니다.",
			}
			return {"answer": lines.get(item, "확인했습니다.")}
		WATCH_THREAD:
			if not run.morning:
				return {}
			var lines := {
				"observatory:anomaly": "그거 제가 센서를 품에 넣어서 그래요. 과제에는 못 쓰겠다.",
				"health:stairs": "저 세면서 걸었어요. 중간에 한 번 미끄러졌고요.",
				"hall": "수아 이어폰이네요. 맨날 흘려요.",
				"talk:minjae": "‘들어왔어. 잘게.’라니. 수아 너무하다. 온도라도 써 주지.",
				"note:leave": "아… 읽으셨어요? 수아한테는 제가 말할게요.",
				"receipt": "그 물, 제 책상에 있대요. 수아가 그랬어요.",
			}
			return {"answer": lines.get(item, "그건 그냥 두세요.")}
	return {"answer": "확인했습니다."}


func _mother_reaction(item: String, run: DormRun) -> String:
	var lines := {
		"talk:minjae": "네, 그거예요. 우리 애는 온도만 써요.",
		"mail:roof_permit": "과제로 온도를 잰다고는 들었어요. 옥상에서 재는 줄은 몰랐어요.",
		"note:leave": "…수아한테 쓴 거네요. 이건 수아가 읽어야겠어요.",
		"health:stairs": "계단을 오른 기록이네요. 몇 시에 찍힌 거예요?",
		"observatory:anomaly": "온도가 올라가요? 저는 봐도 모르겠어요. 새봄이는 알 텐데.",
		"mail:roof_done": "고쳤다는 거네요. 뭐가 고장 나 있었어요?",
		"cam:dorm_duty_log": "…1시에 옥상을 잠갔다고 적혀 있네요.",
		"hall": "그 점호 사진의 이어폰은 새봄이 것이 아니에요.",
		"receipt": "수아도 그 지갑 쓰잖아요. 새봄이가 산 건 맞아요?",
	}
	return lines.get(item, "그건 나중에 볼게요." if run.morning else "그건 나중에 볼게요. 새봄이가 어디 있는지만 알려 주세요.")


func _roommate_reaction(item: String, run: DormRun) -> String:
	var confessed := run.watch_linked or run.morning or run.confession_delivered
	match item:
		"hall":
			return "이어폰… 제 거예요. 찍고 나서 알았어요." if confessed else "점호 사진이에요. 새봄이가 올린 거예요."
		"receipt":
			return "제가 샀어요. 1층에 있나 보러 갔다가 그냥 나오기 이상해서요." if confessed else "새봄이가요. 목마르다고 해서."
		"talk:minjae":
			if confessed:
				return "‘잘게’는 제가 썼어요. 어머니가 물어보셔서. 온도를 보내는 줄은 몰랐어요."
		"note:leave":
			return "이거 지금 못 읽겠어요. 나오면 직접 들을게요." if run.watch_linked and not run.morning else "새봄이한테 직접 들을게요."
		"mail:roof_done":
			return "버튼 고쳤대요? 그럼 밖에서 열 수 있잖아요. 왜 안 나와요." if confessed and not run.morning else "고쳤다는 안내는 저도 봤어요."
		"cloud:facility_report":
			if run.morning:
				return "안 고쳤네요. 새봄이한테도 이 기록을 보여 주세요."
			if run.solved("night"):
				return "안 고쳤네요. 그럼 새봄이가 안에서 열기 어려웠겠어요."
			return "완료라고 해 놓고 아직 안 고친 거예요? 옥상 문 얘기죠?"
		"cam:dorm_duty_log":
			return "1시에 잠그셨네요." if confessed else "1시에 잠그셨네요. 네. 새봄이는 방에 있어요."
	return "저 그건 봐도 몰라요. 걔 어디 있는지만요." if confessed and not run.morning else "그 기록은 지금 봐도 잘 모르겠어요."


func scene(ending_id: String) -> Array:
	match ending_id:
		"dorm_mate":
			return [
				[0.5, "clock", [22, 2, 12]],
				[0.6, "say", "mate", "받았어요. 핫스팟 끊기면 안 되니까 폰은 계단에 둘게요."],
				[2.4, "hear", "key", "[열쇠가 돌아가는 소리]", -10.0, 0],
				[0.5, "dorm_pulse", 102],
				[2.0, "voice", "(수아) 새봄아."],
				[2.5, "hear", "door", "[철문이 저절로 닫힌다. 문고리가 덜컹거리다 멈춘다]", -8.0, 0],
				[2.5, "clock", [22, 2, 20]],
				[2.5, "clock", [22, 2, 30]],
				[2.5, "clock", [22, 2, 38]],
				[1.0, "off"],
			]
		"dorm_police":
			return [
				[0.5, "clock", [22, 2, 12]],
				[0.5, "say", "warden", "승인 중입니다. 잠시 기다려 주세요."],
				[2.0, "paper", {"title": "옥상 문 원격 해제", "office": "생활관 운영팀", "rows": [["상태", "승인 중"]]}],
				[2.5, "clock", [22, 2, 20]],
				[2.5, "clock", [22, 2, 29]],
				[0.5, "paper_off"],
				[0.4, "say", "warden", "직접 가고 있습니다. 119에는 연락했습니다."],
				[1.8, "hear", "door", "[당직실 문이 열리는 소리]", -8.0, 0],
				[1.2, "voice", "(최경호) 폰부터 주시죠."],
				[1.3, "dorm_manager_disconnect"],
				[1.8, "clock", [22, 2, 38]],
				[0.5, "paper", {"title": "옥상 비상 버튼", "office": "생활관 운영팀", "rows": [["조치 완료", "12월 22일 02:38", "check"]]}],
				[3.0, "paper_off"],
				[0.5, "clock", [22, 2, 41]],
				[0.8, "voice", "(최경호) 네, 119죠. 지금 막 발견했습니다."],
				[2.5, "clock", [22, 2, 51]],
				[0.5, "hear", "siren", "[구급차 소리]", -11.0, 0],
				[2.2, "off"],
			]
		"dorm_keep":
			return [
				[0.6, "dorm_rescue_prompt"],
				[0.4, "paper_off"],
				[0.4, "dorm_rescue_connect"],
				[1.0, "say", "warden", "승인 중입니다. 자리에 계시죠?"],
				[2.5, "voice", "[계단을 뛰어 올라가는 발소리]"],
				[2.6, "hear", "key", "[열쇠가 돌아간다. 빗소리가 커진다]", -10.0, 0],
				[1.5, "voice", "(수아) 문 제가 잡고 있을게요. 이거 저절로 닫혀요."],
				[0.5, "dorm_steps", 3],
				[3.2, "voice", "(새봄) …열 걸음 넘었는데."],
				[3.2, "hear", "siren", "[구급차 소리]", -12.0, 0],
				[1.4, "say", "unknown", "저 1층이에요. 구급차가 보여요."],
				[0.5, "dorm_correct_roll_call"],
				[1.6, "paper", {"title": "518호 점호 수정", "office": "생활관 당직실", "rows": [["윤새봄", "재실 → 확인 중"]]}],
				[3.0, "paper_off"],
				[0.5, "dark", "dorm_office", [[22, 4, 0], [22, 6, 0], [22, 7, 20]], true],
			]
		"dorm_morning_mate":
			return [
				[0.7, "say", "warden", "감사합니다. 정리하겠습니다."],
				[2.0, "paper", {"title": "새 당직일지", "office": "생활관 운영팀",
					"rows": [["01:00", "자동 잠금"], ["518호", "학생 무단 옥상 출입"], ["시설", "이상 조치 완료"]], "button": "서명하기"}],
				[0.4, "paper_off"],
				[0.6, "dorm_sign_revised"],
				[1.8, "say", "mate", "저 오늘까지 방 빼래요. 새봄이는 경고래요."],
				[2.2, "dorm_watch_text", "선생님도 자동이라고 하셨어요?"],
				[2.5, "dorm_manager_disconnect"],
				[1.0, "paper", {"title": "시설 신고 종결", "office": "생활관 운영팀", "rows": [["옥상 비상 버튼", "정상 처리", "check"]]}],
				[2.6, "paper_off"],
				[0.8, "off"],
			]
		"dorm_morning_first":
			return [
				[0.7, "voice", "[병실의 가습기 소리]"],
				[2.2, "dorm_temperature"],
				[1.5, "paper", {"title": "옥상 비상 버튼", "office": "생활관 시설 신고", "rows": [["신고 내용", "버튼이 고장 나 있습니다. 어젯밤 제가 갇혔습니다."], ["상태", "접수 완료", "check"]]}],
				[1.0, "dorm_report_again"],
				[3.0, "paper_off"],
				[0.7, "dark", "dorm_office", [[23, 9, 0], [24, 9, 0], [25, 9, 0]], false],
				[1.0, "paper", {"title": "네 번째 신고", "office": "생활관 시설 신고", "rows": [["처리 상태", "확인 중"]]}],
				[3.0, "paper_off"],
			]
		"dorm_morning_police":
			return [
				[0.7, "paper", {"title": "제출 목록", "office": "생활관 조사 자료", "rows": [], "button": "일지 확인하기"}],
				[0.5, "paper", {"title": "당직일지", "office": "12월 22일 · 야간 당직", "rows": [["01:00", "전원 재실로 순찰 생략"], ["특이 사항", "이상 없음"]], "button": "확인하지 않고 잠갔습니다."}],
				[0.5, "dorm_sign_original"],
				[0.5, "paper", {"title": "당직일지", "office": "정정본 · 조사에 제출", "rows": [["특이 사항", "이상 없음", "strike"], ["01:00", "확인하지 않고 잠갔습니다."]]}],
				[2.8, "paper_off"],
				[0.4, "say", "mate", "저도 낼게요. 점호 제가 올렸다고. 이번에는 메모 말고 직접 말할게요."],
				[1.6, "typing", "warden", true],
				[2.8, "typing", "warden", false],
				[0.5, "dorm_reopen_completion"],
				[1.7, "say", "mate", "여기요. 병원 복도요."],
				[1.8, "dorm_watch_text", "여기요. 24도."],
				[1.8, "paper", {"title": "재점호 확인표", "office": "518호 · 12월 22일", "rows": [["송수아", "확인", "check"], ["윤새봄", "확인", "check"], ["당직", ""]], "button": "여기 있습니다"}],
				[0.5, "dorm_final_roll_call"],
				[0.5, "paper", {"title": "점호는 끝났습니다", "office": "전원 확인", "rows": [["송수아", "확인", "check"], ["윤새봄", "확인", "check"], ["당직", "확인", "check"]]}],
				[2.8, "paper_off"],
				[0.5, "dorm_temperature"],
				[1.6, "say", "minjae", "옆집에서 제 폰을 가져다줬어요. 새봄이가 온도를 보냈네요. 24도래요."],
			]
	return []


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"dorm_mate":
			return {"title": "대신 올라간 사람", "body": "열쇠는 문 안쪽에 꽂혀 있었습니다. 두 사람은 외투 하나를 같이 덮고 있었습니다. 당신이 올라가기까지 스물여섯 분이 걸렸습니다."}
		"dorm_police":
			return {"title": "조치 완료", "body": "버튼은 02:38에 고쳐졌습니다. 119 신고는 02:41에 접수되었습니다. 그는 02:29에 이미 연락했다고 했습니다. 그 사이의 열두 분은 어디에도 적혀 있지 않습니다."}
		"dorm_keep":
			return {"title": "다시 하는 점호", "body": "새봄은 구급대원에게 인계되었습니다. 당직실로 돌아와 518호의 재실 표시를 고쳤습니다. 이번에는 문 너머에서 대답만 듣고 적지 않았습니다."}
		"dorm_morning_mate":
			return {"title": "깨끗한 일지", "body": "당신의 일지에는 틀린 글자가 하나도 없습니다. 다음 달 당직표에도 당신의 이름이 있습니다. 새벽 1시, 옥상."}
		"dorm_morning_first":
			return {"title": "네 번째 신고", "body": "폰은 주인에게 돌아갔습니다. 신고는 네 건이 되었습니다. 조사에서는 문을 누가 잠갔는지 묻지 않았고, 당신도 말하지 않았습니다."}
		_:
			return {"title": "점호는 끝났습니다", "body": "구조 신호는 세 번 왔습니다. 세 번 다 오류라고 떴습니다. 그날 밤 이상 없음이라고 적은 사람은 셋이었고, 그중 한 사람이 지웠습니다."}
