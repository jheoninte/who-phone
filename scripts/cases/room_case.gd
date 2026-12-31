class_name RoomCase
extends CaseFile
## Case 3, "아직 방에 계세요": a guest checked out at dusk, his phone is back on the front desk,
## and a woman in the lobby says she is his wife. The phone says otherwise.

const COMING := "호텔 앞으로 갈게요. 그 여자한테 폰을 주지 마세요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 호텔 앞으로 갈게요."
const BLOCKED_TEXTS := "22:52  아직이야? 찌개 세 번째 데웠어.\n23:10  전화가 계속 안 되네. 배터리 없다더니.\n23:31  먼저 누울게. 찌개는 냉장고에 넣어 뒀어. 들어오면 깨워."
const FRONT_NOTE := "614호. 퇴실인데 문 밑으로 불 켜져 있음.
손님 아직 방에 계세요? 확인 부탁드립니다.
— 송수아"
const LOBBY_PHOTO := 0
const DOOR_LIGHT_PHOTO := 4
const TAXI_WINDOW_PHOTO := 5
const MORNING_ARRIVAL := (19 * 24 + 7) * 60 + 25
const MORNING_ARRIVED := "저 로비에 도착했어요. 프런트 앞에 있을게요."
const MISSING_LINES := [
	{"line_id": "c3_line_restored_01", "from": "them", "text": "너 이혼 안 했더라.", "time": "22:18", "day": 15},
	{"line_id": "c3_line_restored_02", "from": "me", "text": "정리하는 중이었어. 미안해.", "time": "22:19", "day": 15},
	{"line_id": "c3_line_restored_03", "from": "them", "text": "봄에 끝났다며. 나 여덟 달을 속은 거네.", "time": "22:20", "day": 15},
	{"line_id": "c3_line_restored_04", "from": "them", "text": "소영 씨한테 네 입으로 말해.", "time": "22:22", "day": 15},
	{"line_id": "c3_line_restored_05", "from": "them", "text": "이 돈 뭐야?", "time": "09:52", "day": 17},
	{"line_id": "c3_line_restored_06", "from": "me", "text": "잠깐만 맡아 줘. 회사 일이라 내 통장에 두면 안 돼.", "time": "09:55", "day": 17},
	{"line_id": "c3_line_restored_07", "from": "them", "text": "싫어. 계좌 불러, 바로 돌려보낼게.", "time": "09:58", "day": 17},
	{"line_id": "c3_line_restored_08", "from": "me", "text": "614호는 뺐어. 612호로 하나만 잡아 줘. 확인 메일은 내 주소로 넣어 줘. 돈은 내가 줄게.", "time": "20:40", "day": 18},
	{"line_id": "c3_line_restored_09", "from": "them", "text": "오늘 소영 씨한테 전화하는 거, 내 앞에서 해.", "time": "21:30", "day": 18},
	{"line_id": "c3_line_restored_10", "from": "them", "text": "전화하고 온다더니 어디 갔어?", "time": "22:31", "day": 18},
	{"line_id": "c3_line_restored_11", "from": "them", "text": "무슨 일 있는 거 아니지? 걱정되니까 답 좀 해.", "time": "22:58", "day": 18},
	{"line_id": "c3_line_restored_12", "from": "them", "text": "614호 불 켜져 있던데. 너 거기 있어?", "time": "23:19", "day": 18},
]
const HERE := "호텔 앞이에요. 로비로 들어갈게요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"choice_id": "c3_reply_opt_01", "label": "숨긴 사진을 보고 연락드릴게요.", "answer": "그 사진까지 봤으면 그 여자한테는 주지 마세요.", "waits": 3},
	{"choice_id": "c3_reply_opt_wait_for_police", "label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 612호 이야기는 제가 할게요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 호텔 앞에서 기다릴게요."
const SECOND_CALL := ["저 소영이에요.", "정후 씨 폰, 아직 프런트에 있죠.", "로비의 여자는 정후 씨 아내가 아니에요."]
const SECOND_DECLINED := "안 받으셔도 돼요. 저 소영이에요. 로비의 여자는 정후 씨 아내가 아니에요. 저는 아직 호텔 앞에 있어요."
const SECOND_CUT := "끊으셨네요. 저 소영이에요. 로비의 여자는 정후 씨 아내가 아니에요. 폰은 그 여자한테 주지 마세요."
const SECOND_TAKEN := "정후 씨가 아니네요. 그 폰은 그 여자한테 주지 마세요."
const WIFE_WAIT := "아직이에요? 612호에 있어요."
const WIFE_WAIT_READ := "혹시 폰은 아직 프런트에 있나요?"
const HIDDEN_ASK := "폰 열었어요? 숨긴 앨범은 보지 마세요."
const MORNING_PUSH := "가족 앱에서 열람을 허용해 뒀어요. 백업을 한번 봐 주세요."


func _init(edition := "kr") -> void:
	id = "room"
	device_visual = {"osThemePreset": "android_pixel", "accentSeed": "#3d5a73", "navStyle": "three_button"}
	save_name = "case_room.save"
	title = "아직 방에 계세요"
	blurb = "당신은 호텔 야간 프런트입니다. 저녁에 퇴실한 손님의 폰이 다시 놓여 있고, 아내라는 사람이 열어 보지 말라고 합니다."
	notice = "불륜과 사칭을 다룹니다."
	genre = "심리 누아르"
	level = "보통"
	tags = ["불륜", "호텔"]
	price = "₩5,500"
	prologue = [
		{"scene": "room_desk", "title": "퇴실한 614호", "body": "12월 18일 금요일, 비.\n유리문 밖으로 빗줄기만 내리는 밤,\n당신은 성수 호텔의 야간 프런트를\n아침까지 혼자 지킵니다.\n프런트에 남은 614호 기록에는\n저녁 6시 2분 퇴실로 표시돼 있습니다."},
		{"scene": "room_hall", "title": "인계 메모", "body": "카운터 모니터 끝에\n저녁 청소 담당의 메모가 붙어 있습니다.\n" + FRONT_NOTE},
		{"scene": "room_desk", "title": "비워 둔 2분", "body": "3층에 수건을 가져다주고\n2분 만에 로비로 돌아왔습니다.\n아무도 없는 카운터 위에\n휴대폰 하나가 놓여 있었습니다.\n주인을 찾으려 긴급 연락처를 보니\n‘아내 한소영’이라고 적혀 있습니다."},
		{"scene": "room_lobby", "title": "로비 끝의 여자", "body": "잠시 뒤 한 여자가 내려왔습니다.\n남편 폰이라며,\n열어 보지 말고 달라고 했습니다.\n본인이 오셔야 한다고 하자\n여자는 아무 말 없이\n로비 끝 소파에 앉았습니다."},
		{"scene": "room_lobby", "title": "밤 11시 41분", "body": "로비 끝에서\n여자가 휴대전화를 듭니다.\n바로 그때, 카운터 위 폰이 울렸습니다.\n화면에 뜬 이름은\n긴급 연락처에서 본 한소영 대신\n채원입니다."},
	]
	clock = [18, 23, 41, 82]
	morning_clock = [19, 7, 15, 27]
	night_until = [19, 1, 50]
	morning_until = [19, 7, 53]
	air = ["hotel_air", "hotel_air"]
	wallpaper = "room_lock"
	home_wallpaper = "room_wallpaper"
	home_dim = 0.28

	owner = "배정후"
	owner_short = "정후"
	age = "만 34세"
	birthday = "1992년 7월 9일"
	passcode = "1802"
	passcode_hint = "의료 정보를 보세요. 생일과 614호는 암호가 아닙니다. 잠금 화면에 남은 퇴실 안내의 시각을 네 자리로 넣습니다."
	medical_memo = "이 폰을 찾으신 분께.\n암호는 제가 퇴실한 시각입니다.\n먼저 열어 보고, 제 아내에게 전해 주세요."
	emergency_name = "아내"
	emergency_detail = "한소영 · 휴대전화"
	strangers = ["저장되지 않은 번호", "채원"]
	contacts = [
		{"name": "채원", "thread": "wife"},
		{"name": "소영", "thread": "seoha"},
		{"name": "박 과장", "thread": "manager"},
		{"name": "새집 부동산", "thread": "realtor"},
	]
	call_results = {"wife": "busy", "unknown": "busy"}

	first_thread = "unknown"
	first_text = "아내입니다. 지금 로비에 있는 여자에게 절대 주지 마세요."
	caller = "채원"
	caller_id = "wife"
	call_lines = ["저예요. 방금 로비에서 말씀드린 사람.", "그 폰, 열어 보지 말아 주세요.", "그 사람 614호에 있을 거예요. 문을 두드려도 대답을 안 해요.", "여기서 좀 더 기다릴게요. 올라가면 612호에 있을 거예요."]
	followup = {
		"thread": "wife",
		"accepted": "통화 고마워요. 폰은 열지 말고 프런트에 둬 주세요. 저는 612호에 있을게요.",
		"declined": "방금 로비에서 말씀드린 사람이에요. 폰은 열어 보지 말아 주세요. 올라가면 612호에 있을 거예요.",
		"cut": "전화가 끊겼네요. 그 폰은 열어 보지 말아 주세요. 올라가면 612호에 있을 거예요.",
	}
	missed = 3
	read_mail = ["folio", "bar"]

	moments = {
		"night": {"thread": "unknown", "question": "채원이가 무서워서 숨은 거예요. 폰만 주시면 제가 경찰에 갈게요. 어떻게 하실래요?", "replies": [
			{"choice_id": "c3_night_opt_room_wife", "label": "채원 씨에게 드릴게요.", "answer": "그럼 그 폰은 채원이가 마지막으로 가진 거네요.", "ending": "room_wife"},
			{"choice_id": "c3_night_opt_room_hold", "label": "내려오세요. 드릴게요.", "answer": "지금 내려가겠습니다.", "ending": "room_hold"},
			{"choice_id": "c3_night_opt_room_keep", "label": "아침까지 제가 보관합니다.", "answer": "그러세요. 저도 기다리겠습니다.", "ending": "room_keep"},
		]},
		"morning": {"thread": "seoha", "question": "경찰이 왔어요. 이 폰, 어떻게 하실 거예요?", "replies": [
			{"choice_id": "c3_morning_opt_room_morning_first", "label": "경찰에 이 폰만 낼게요.", "answer": "네. 여기 계세요.", "morning": "room_morning_first"},
			{"choice_id": "c3_morning_opt_room_morning_wife", "label": "소영 씨께 드릴게요.", "answer": "제가 받을게요.", "morning": "room_morning_wife"},
			{"choice_id": "c3_morning_opt_room_morning_police", "label": "세 기록을 같이 낼게요.", "answer": "같이 내요. 제가 본 것도 말씀드릴게요.", "morning": "room_morning_police"},
		]},
	}
	epilogue = {
		"ending": "room_morning_police", "only": true, "case": "dorm", "title": "생활관 518호", "next": "다음 폰 보기",
		"body": "송수아는 614호의 불빛을 가장 먼저 알아본 사람이었습니다.

나흘 뒤, 생활관 518호의 점호는 두 명 모두 재실로 끝납니다. 그런데 윤새봄의 폰이 공용 주방에서 울립니다.

새봄이는 방에 있어요. 폰만 주세요.",
	}
	inquiry = {"night": {"thread": "unknown", "steps": _night_questions()}, "morning": {"thread": "seoha", "steps": _morning_questions()}}
	continues = "room_keep"
	continue_label = "아침 문자 열기"
	morning_photo_id = "morning612"
	morning_messages = [
		{"thread": "seoha", "text": "", "photo": TAXI_WINDOW_PHOTO},
		{"thread": "seoha", "text": "저는 한소영이에요. 남편 폰을 갖고 계시다고요? 지금 성수 호텔로 가는 택시 안이에요. 비는 그쳤네요."},
		{"thread": "unknown", "text": "경찰에는 제가 신고했어요. 협박당해서 숨어 있었다고요."},
	]

	mail_passcode = "0522"
	mail_home = "메일"
	mail_sealed = "암호로 보호된 메모"
	mail_prompt = "이 메일은 잠겨 있습니다.\n두 사람의 결혼기념일을 네 자리로 입력하세요."
	cloud_passcode = "1102"
	cloud_question = "우리가 처음 만난 날"
	cloud_status = "자동 백업 · 12월 17일 23:00"
	cloud_wait = "새 기기 연결 이후 보관본 열람에 가족 확인이 필요합니다."

	map = {
		"image": "room_map", "focus": "hotel", "route": ["home", "hotel", "bar"], "status": "위치 서비스 켜짐",
		"names": [["성수", Vector2(0.28, 0.30)], ["서울숲", Vector2(0.70, 0.30)], ["한강", Vector2(0.52, 0.86), Color("6b7f92")], ["호텔", Vector2(0.58, 0.36), Color("8d4b3a"), 12]],
	}
	weather = {
		"place": "성동구", "now": "1°", "sky": "비", "range": "최고 4°  최저 -1°", "note": "새벽까지 비가 이어집니다.",
		"hours": [1, 1, 0, 0, 0, -1, -1, 0, 1, 2, 3, 3, 4, 4], "lows": [-1, -2, 0, 1, -1, 0], "highs": [4, 3, 5, 6, 4, 3], "clear_days": [2, 4],
	}
	memory = {"scene": "life_dh_coffee", "over": "12월 13일", "title": "아침 커피"}
	note_widget = {"title": "새집", "body": "잔금 12월 21일 월요일.\n커튼은 소영이가 고르기로."}
	agenda = "월요일 오전 10시 · 새집 잔금"
	camera = {"scene": "room_front_note", "title": "프런트", "caption": FRONT_NOTE, "records": ["room_front_note"]}
	first_shot = 772
	wifi = {
		"name": "HOTEL_614",
		"rows": [{"title": "HOTEL_614", "sub": "마지막 연결 12월 18일 23:26"}, {"title": "자동 연결", "value": "켬"}, {"title": "HOTEL_612", "value": "저장 안 됨"}],
		"footer": "퇴실 뒤에도 이 폰은 614호 와이파이에 다시 연결되었습니다.",
	}
	charged = "12월 18일 23:06까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 찾기", "value": "켬"}], "footer": "저녁에 집에 들렀다가, 마지막 위치는 다시 호텔입니다. 방 번호까지는 남지 않습니다."}
	account = "jeonghu.bae@메일 · 클라우드"
	storage = "256GB 중 147GB 사용"
	home_pages = [
		["photos", "notes", "map", "cloud", "settings", "contacts"],
		["calendar", "browser", "voice", "clock", "music", "news", "weather"],
		["bank", "securities", "lodging", "navigation", "delivery", "property", "private_chat"],
	]
	life = [
		{"id": "life_coffee", "title": "커피", "scene": "life_dh_coffee", "taken": "12월 13일 11:12", "place": "성동구", "file": "IMG_0712.JPG", "caption": "테이블 위의 커피와 접어 둔 영수증."},
		{"id": "life_jacket", "title": "의자", "scene": "life_dh_jacket", "taken": "11월 27일 22:40", "place": "위치 없음", "file": "IMG_0698.JPG", "caption": "의자에 걸쳐 둔 재킷과 시계."},
		{"id": "life_desk", "title": "책상", "scene": "life_dh_desk", "taken": "12월 11일 17:28", "place": "강남구", "file": "IMG_0681.JPG", "caption": "퇴근 전의 책상."},
		{"id": "life_parking", "title": "지하 주차장 기둥", "scene": "room_parking_pillar", "taken": "12월 14일 15:08", "place": "성수 호텔", "file": "IMG_0688.JPG", "caption": ""},
		{"id": "life_dinner", "title": "저녁 식탁", "scene": "room_dinner_table", "taken": "12월 6일 19:35", "place": "광진구 자양동", "file": "IMG_0614.JPG", "caption": "일요일 저녁. 소영이 김치찌개."},
		{"id": "life_kitchen", "title": "새집 부엌 창", "scene": "room_kitchen_window", "taken": "11월 8일 14:20", "place": "광진구 자양동", "file": "IMG_0581.JPG", "caption": "부엌 창이 커서 소영이가 마음에 들어 했다."},
		{"id": "life_first_meeting", "title": "처음 만난 날", "scene": "room_first_meeting", "taken": "2019년 11월 2일 15:40", "place": "서울숲", "file": "IMG_0238.JPG", "caption": "소영이가 찍어 줬다. 내 뒷모습."},
	]
	pockets = {
		"bank": {"title": "온담은행", "brand": "온담은행", "login": "배*후", "visited": "12월 18일 12:20", "text": "ondam"},
		"calendar": {"title": "캘린더", "rows": [["5월 22일", "결혼기념일 · 매년"], ["12월 14~18일", "부산 출장"], ["12월 18일", "저녁 집"], ["12월 21일", "새집 잔금"]], "footer": "5월 22일은 매년 반복되는 결혼기념일입니다."},
		"browser": {"title": "브라우저", "open_tabs": ["web:room_report", "web:room_soup", "web:room_key"],
			"bookmarks": ["web:room_parking"], "days": [
			{"day": "12월 18일", "date_parts": {"month": 12, "day": 18}, "entries": [
				{"id": "web:room_report", "time": "17:20", "title": "협박 신고하면 배우자도 알게 되나요", "hits": [["신고할 때 준비할 자료", "당시 받은 메시지나 거래 내역을 보관하고 신고할 때 제출할 수 있습니다."]]},
				{"id": "web:room_soup", "time": "12:05", "title": "성수동 국밥집", "hits": [["성수 골목 국밥", "점심 영업 11:00~15:00. 순댓국 8,500원."]]},
			]},
			{"day": "12월 17일", "date_parts": {"month": 12, "day": 17}, "entries": []},
			{"day": "12월 16일", "date_parts": {"month": 12, "day": 16}, "entries": []},
			{"day": "12월 15일", "date_parts": {"month": 12, "day": 15}, "entries": [{"id": "web:room_key", "time": "23:50", "title": "조기 퇴실 카드키 언제까지", "hits": [["카드키 반납 안내", "모바일로 정산한 뒤에도 실물 키는 프런트에 반납해 주세요. 키의 만료 시각은 숙소에 문의할 수 있습니다."]]}]},
			{"day": "12월 14일", "date_parts": {"month": 12, "day": 14}, "entries": [{"id": "web:room_parking", "time": "14:30", "title": "성수 호텔 주차장 입구", "hits": [["성수 호텔 차량 출입", "지하 주차장 입구는 건물 뒤편에 있습니다."]]}]},
		]},
		"clock": {"title": "알람", "alarms": [
			{"half": "오전", "time": "5:40", "time_minutes": 340, "name": "셔터", "when": "12월 19일", "on": true},
			{"half": "오전", "time": "7:00", "time_minutes": 420, "name": "출근", "when": "월~금", "on": false},
		], "footer": ""},
		"music": {"title": "음악", "now": "아직 켜진 집", "detail": "혼자 있을 때", "elapsed": "1:12", "length": "3:08", "covers": {"혼자 있을 때": "room_hall", "드라이브": "room_parking_pillar"}, "songs": {"아직 켜진 집": "still_lit", "밤 버스": "night_bus", "창틀": "window_frame"}, "rows": [
			["혼자 있을 때", "재생 목록 · 2곡", "아직 켜진 집\n창틀"],
			["드라이브", "재생 목록 · 1곡", "밤 버스"],
		], "played_at": {"혼자 있을 때": "12월 18일 23:20"}, "footer": "12월 18일 23:20 · 아직 켜진 집"},
		"voice": {"title": "음성 메모", "footer": "", "memos": [
			{"id": "voice:room_meeting", "title": "회의", "when": "12월 15일 10:31", "seconds": 14, "sound": "memo_room_meeting", "lines": [
				[0.5, "(자판 소리)"], [4.6, "(벽 너머) 응, 언니. 이제 나가."], [9.0, "(가방 바퀴 소리)"],
			]},
		]},
		"news": _news_feed(),
		"delivery": {"title": "배달", "address": "성수 호텔 614호", "note": "주문 내역은 석 달 동안 보관됩니다.",
			"account": {"name": "배정후", "payment": "등록 카드", "relay": "사용", "ask": "문 앞에 두세요."},
			"favorites": ["성수 돈가스", "자양 족발", "구의 짬뽕"],
			"addresses": [["최근 배송지", "성수 호텔 614호"], ["우리집", "광진구 자양동"]],
			"days": [
				{"day": "12월 15일 화요일", "date_parts": {"month": 12, "day": 15, "weekday_id": "tue"}, "entries": [
					{"time": "21:10", "time_minutes": 1270, "delivered": "21:38", "delivered_minutes": 1298, "title": "성수 돈가스", "menu": "돈가스 1인분", "state": "배달 완료", "tile": ["letter", "돈", "#a96339"], "items": [["등심 돈가스 1인분", 13500]], "total": 13500, "to": "성수 호텔 614호", "ask": "1층 배달 존에 두고 문자만 주세요."},
				]},
				{"day": "12월 11일 금요일", "date_parts": {"month": 12, "day": 11, "weekday_id": "fri"}, "entries": [
					{"time": "19:30", "time_minutes": 1170, "delivered": "20:04", "delivered_minutes": 1204, "title": "자양 족발", "menu": "앞다리 중", "state": "배달 완료", "tile": ["letter", "족", "#854a43"], "items": [["앞다리 중", 36000]], "total": 36000, "to": "광진구 자양동", "ask": "문 앞에 두고 벨 눌러 주세요."},
				]},
				{"day": "11월 29일 일요일", "date_parts": {"month": 11, "day": 29, "weekday_id": "sun"}, "entries": [
					{"time": "12:40", "time_minutes": 760, "delivered": "13:12", "delivered_minutes": 792, "title": "구의 짬뽕", "menu": "짬뽕 2, 미니 탕수육 1", "state": "배달 완료", "tile": ["letter", "짬", "#a65336"], "items": [["짬뽕 두 그릇과 미니 탕수육", 29000]], "total": 29000, "to": "광진구 자양동", "ask": "문 앞에 두세요."},
				]},
			], "footer": "12월 15일 21:10 · 성수 호텔 614호 · 돈가스 1인분"},
		"lodging": {"title": "숙박 예약", "rows": [["11월 20일", "성수 호텔", "11월 20일 체크인 · 11월 21일 체크아웃. 지난 이용 내역입니다."], ["12월 14~19일", "성수 호텔", "12월 14일 체크인 · 12월 19일 체크아웃. 실물 카드키는 나가실 때 프런트에 반납해 주세요."]], "footer": "최근 이용: 성수 호텔 (11월 20일, 12월 14~19일)"},
		"securities": {"title": "증권", "rows": [["로그인", "소유자 생체 인증이 필요합니다."], ["최근 접속", "12월 18일 17:50"]], "footer": "최근 접속: 12월 18일 17:50"},
		"private_chat": {"title": "비밀 메신저", "rows": [["앱 잠금", "소유자 생체 인증이 필요합니다."]]},
		"navigation": {"title": "내비게이션", "rows": [["최근 목적지", "12월 17일 18:15 삭제됨", "이 휴대전화의 최근 목적지 목록이 비워졌습니다. 저장된 즐겨찾기는 남아 있습니다."], ["즐겨찾기", "집 · 회사", "집: 광진구 자양동. 회사: 강남구."]], "footer": "최근 목적지 기록이 삭제되었습니다. (12월 17일 18:15)"},
		"property": {"title": "부동산", "rows": [["관심 일정", "12월 21일 · 자양동 잔금", "월요일 오전 10시 · 도장과 신분증 챙기기. 커튼 길이는 입주 전에 한 번 더 재기로 했다."]], "footer": "자양동 잔금 일정: 12월 21일"},
	}


	if edition == "jp":
		preload("res://scripts/cases/japanese_case_apps.gd").load_pilot(self)
		home_pages[2].append_array(["transit", "home"])
		camera["caption"] = pilot_story["photoTextOverlays"]["front_handover_memo"]["text"]
		prologue[1]["body"] = "フロントのモニターに引き継ぎメモが付いています。\n\n" + camera["caption"]


func _news_feed() -> Dictionary:
	return {"title": "뉴스", "compact_feed": true, "articles": [
		{"id": "news:room_rain", "paper": "성동생활신문", "section": "날씨", "by": "정유진 기자", "when": "12월 18일 22:30", "near": true,
			"title": "성동구 밤비", "scene": "room_news_rain", "caption": "유리창에 맺힌 밤비 · 자료 사진",
			"body": "금요일 밤 서울 동쪽에 예보됐던 눈이 비로 바뀌었다. 해가 진 뒤에도 지상 기온이 영상권에 머물면서 성수와 자양동 일대에는 약한 비가 이어지고 있다.\n\n비는 토요일 새벽 5시쯤 그칠 전망이다. 강변도로와 지하 주차장 진입로는 아침에도 젖어 있을 수 있다."},
		{"id": "news:room_moving", "paper": "동서울경제", "section": "주거", "by": "오수민 기자", "when": "12월 18일 16:40", "near": true, "saved": "12월 18일 17:02에 저장",
			"title": "연말 잔금 앞둔 이사철",
			"body": "연말 이사 일정이 평일 오전에 몰리면서 잔금과 열쇠 인계를 같은 날 잡는 가구가 늘었다. 자양동의 한 중개업소는 계약금을 치른 뒤에도 잔금 시간과 준비 서류를 문자로 한 번 더 확인해 준다고 말했다.\n\n집을 처음 보러 갔을 때는 비어 있던 창가에 커튼을 다는 일부터 의논하는 가족도 있다. 이사 전에 창 높이와 폭을 재 두면 입주 당일 다시 집을 비울 필요가 줄어든다."},
		{"id": "news:room_capture", "paper": "생활기록", "section": "디지털", "by": "한도윤 기자", "when": "12월 18일 14:10",
			"title": "문자 캡처는 증거가 될까", "body": "같은 대화라도 캡처에는 누가 어느 구간을 잘랐는지 드러나지 않는다. 이체 직전과 직후의 말이 빠지면 같은 송금도 다른 뜻으로 읽힌다.\n\n두 사람의 기기에서 대화 순서를 맞춰 보고, 삭제 전 백업이 있다면 겹치는 날짜를 함께 확인하는 편이 좋다. 백업이 끝난 날짜보다 나중에 오간 말은 그 백업으로 확인할 수 없다.",
			"talk": 2, "comments": [["퇴근중", "캡처에 날짜가 없어서 받은 순서를 한참 뒤에야 알았어요.", 11, "12월 18일 15:01"], ["성수주민", "앞뒤가 한 줄씩 더 있는 것만으로도 다르게 읽히더라고요.", 7, "12월 18일 16:22"]]},
		{"id": "news:room_futures", "paper": "동서울경제", "section": "금융", "by": "이윤아 기자", "when": "12월 18일 11:20",
			"title": "해외선물 손실 상담 늘어", "body": "연말을 앞두고 투자 손실로 생활비나 주거 비용 마련에 어려움을 겪는다는 상담이 이어지고 있다. 상담에는 월별 거래 내역과 입출금 기록을 함께 가져오면 지출 시점을 파악하기 쉽다.\n\n상담 담당자는 손실을 만회하겠다며 추가로 돈을 넣기 전에 남아 있는 자금과 예정된 납부액부터 확인하라고 당부했다."},
		{"id": "news:room_housekeeping", "paper": "성동생활신문", "section": "사람", "by": "김한솔 기자", "when": "12월 17일 15:20", "near": true,
			"title": "호텔 객실 청소 노동자의 하루",
			"body": "저녁 교대 때 남기는 인계 메모에는 수건 요청, 반납되지 않은 물건, 청소를 미뤄 달라는 부탁이 함께 적힌다. 퇴실 표시가 떠도 객실 상황이 다를 수 있어 바로 문을 열지는 않는다.\n\n한 청소 담당자는 문 밑으로 불이 새거나 안에서 소리가 나면 프런트에 먼저 문의한다고 말했다. 다음 날 오전에는 그 메모를 보고 청소 순서를 정한다."},
	]}

func _night_questions() -> Array:
	return [
		{
			"lead": ["로비에 있는 그 여자, 누구인지 알고 싶어요."],
			"ask": "로비에 있던 여자는 누구예요?",
			"step_id": "c3_night_s1",
			"choices": [
				{"choice_id": "c3_night_s1_opt_wife", "label": "정후 씨 아내분이요.", "answer": "아내는 저예요. 긴급 연락처를 봐 주세요."},
				{"choice_id": "c3_night_s1_opt_chaewon", "label": "문채원 씨예요.", "answer": "그 이름을 어디서 보셨어요?", "right": true},
				{"choice_id": "c3_night_s1_opt_staff", "label": "호텔 직원 같아요.", "answer": "직원은 아닌 것 같아요. 예약 내역을 봐 주세요."},
			],
			"proof": ["mail:stay612", "mail:bar", "pairbar", "chaewon", "bedface", "bedside"],
			"done": "문채원. 처음 듣는 이름이에요. 덕분에 알았어요.",
			"weak": "그건 그 여자 이야기가 아닌 것 같아요. 메일이나 숨긴 앨범을 봐 주세요.",
			"hint": "메일 「612호 예약」이나 채원의 숨긴 사진을 보낸다.",
		},
		{
			"lead": ["메일 보셨어요? 저는 무서워서 못 읽겠어요."],
			"ask": "정후 씨, 왜 사라진 것 같으세요?",
			"step_id": "c3_night_s2",
			"choices": [
				{"choice_id": "c3_night_s2_opt_blackmailed", "label": "협박당한 것 같아요.", "answer": "협박이요? 그렇게 볼 만한 게 있어요?", "right": true},
				{"choice_id": "c3_night_s2_opt_hid_himself", "label": "스스로 숨은 것 같아요.", "answer": "그런 소리 하지 마세요. 숨을 이유가 없는 사람이에요.", "no_miss": true},
				{"choice_id": "c3_night_s2_opt_left_with_someone", "label": "다른 여자와 떠났어요.", "answer": "그 여자는 아까까지 로비에 있었잖아요."},
			],
			"proof": ["room_bank_transfer", "talk:wife", "mail:sealed"],
			"done": "역시 그랬군요. 그 여자가 돈을 뜯었고, 정후 씨는 무서워서 피한 거예요. 이제 다 맞네요.",
			"weak": "그걸로는 잘 모르겠어요. 은행 문자나 편지를 보여 주세요.",
			"hint": "메일 임시 보관함에서 「소영에게」를 열고 보낸다.",
		},
		{
			"thread": "wife",
			"lead": ["그 폰을 같이 보는 사람이 있는 것 같아요."],
			"ask": "그 번호, 대체 누구예요?",
			"step_id": "c3_night_s3",
			"choices": [
				{"choice_id": "c3_night_s3_opt_soyoung", "label": "진짜 한소영 씨예요.", "answer": "소영 씨랑 그 번호가 하는 말이 다르잖아요."},
				{"choice_id": "c3_night_s3_opt_prank", "label": "누가 장난치는 거예요.", "answer": "그 사람은 이 폰에 있는 걸 너무 잘 알아요."},
				{"choice_id": "c3_night_s3_opt_jeonghoo", "label": "배정후 씨 본인이에요.", "answer": "정후요? 왜 그렇게 생각하세요?", "right": true},
			],
			"proof": ["talk:unknown", "talk:seoha", "bed", "mail:new_device"],
			"read_aloud": {
				"talk:unknown": "임시 보관함에 편지가 있다는 걸 먼저 알고 있었어요.",
				"talk:seoha": "아내한테는 배터리가 없다고 했는데, 그 번호는 넉넉하다고 했어요.",
				"bed": "이 폰으로 찍은 사진인데, 베개 위에 폰이 하나 더 있어요.",
				"mail:new_device": "16일 새벽에 새 기기가 로그인해서 문자가 동기화됐어요.",
			},
			"done": "소영 씨인 척을 했다고요. 그럼 저를 협박범으로 만든 것도 걔네요.",
			"weak": "그 번호가 알 수 없는 걸 말한 적 없어요?",
			"near": {"room_blocked_texts": "그럼 소영 씨는 아니네요. 그런데 누가 소영 씨인 척한 거예요?"},
			"hint": "아내라는 번호와의 대화를 읽은 다음 채원에게 보낸다.",
		},
		{
			"thread": "wife",
			"ask": "그 사람 퇴실했다면서요. 지금 어디 있는데요?",
			"step_id": "c3_night_s4",
			"choices": [
				{"choice_id": "c3_night_s4_opt_went_home", "label": "집으로 돌아갔어요.", "answer": "집에 갈 사람이 저한테 방을 잡아 달라고 했겠어요?"},
				{"choice_id": "c3_night_s4_opt_left_hotel", "label": "호텔을 떠났어요.", "answer": "카드키도 안 냈고 아까 614호에 불도 켜져 있었잖아요."},
				{"choice_id": "c3_night_s4_opt_still_in_room", "label": "아직 방에 계세요.", "answer": "…614호요? 저 지금 그 방 앞이에요. 그 폰을 울려 볼 수 있어요?", "right": true},
			],
			"proof": [RoomRun.LINKED_PHONE_PROOF],
			"done": "614호 안에서 났어요. 문 밑으로 불이 보였는데, 지금 꺼졌어요.",
			"weak": "그 기록만으로 지금 어디 있는지는 모르겠어요. 두 번째 폰을 울려 보세요.",
			"hint": "설정의 위치 서비스에서 기기 찾기를 열고 소리 울리기를 누른다.",
		},
	]

func _morning_questions() -> Array:
	return [
		{
			"lead": ["두 화면이 다르다고요? 제가 켜 둔 자동 백업에 예전 대화가 남아 있을 거예요."],
			"ask": "17일까지의 대화 중, 백업과 일치하는 건 어느 쪽이에요?",
			"step_id": "c3_morning_s1",
			"choices": [
				{"choice_id": "c3_morning_s1_opt_original_phone", "label": "정후 씨 폰이요.", "answer": "이 폰에 남은 줄만 보면 그렇게 보이네요. 17일 백업과 대조해 보면 어떨까요?"},
				{"choice_id": "c3_morning_s1_opt_chaewon_screen", "label": "채원 씨 화면이요.", "answer": "백업의 어떤 기록에서 확인하셨어요?", "right": true},
				{"choice_id": "c3_morning_s1_opt_both_edited", "label": "둘 다 고친 것 같아요.", "answer": "17일 백업과 두 화면을 나란히 볼 수 있을까요?"},
			],
			"proof": ["cloud:chat_backup"],
			"done": "돈을 돌려보내겠다고 했네요. 이 폰에는 그 말이 빠져 있었어요.",
			"weak": "17일까지의 대화가 그대로 남은 기록이 있을까요?",
			"hint": "서울숲 사진의 촬영 날짜로 클라우드를 열고 「대화 백업」을 보낸다.",
		},
		{
			"lead": ["대화에서 빠진 말은 확인했어요. 저한테 남긴 편지도 처음 쓴 시점을 확인하고 싶어요."],
			"ask": "정후 씨가 편지 초안을 처음 쓴 건 언제예요?",
			"step_id": "c3_morning_s2",
			"choices": [
				{"choice_id": "c3_morning_s2_opt_last_night", "label": "어젯밤에 썼어요.", "answer": "마지막으로 저장한 때 말고 처음 쓴 때를 볼 수 있을까요?"},
				{"choice_id": "c3_morning_s2_opt_two_days_before", "label": "이틀 먼저 쓴 거예요.", "answer": "먼저요? 집 앞에 온 건 어제저녁인데요. 보여 주세요.", "right": true},
				{"choice_id": "c3_morning_s2_opt_this_morning", "label": "오늘 아침에 썼어요.", "answer": "어제 마지막 저장보다 더 앞에 기록이 있을 것 같아요."},
			],
			"proof": ["cloud:letter_history"],
			"done": "16일 새벽에 처음 저장했네요. 집 앞에 왔다가 호텔로 돌아가기 이틀 전이에요. 편지까지 미리 써 뒀군요.",
			"weak": "그걸로는 처음 쓴 시각을 모르겠어요.",
			"hint": "12월 17일 보관본의 「초안 기록」을 열어 보낸다.",
		},
	]

func home_scene() -> String:
	return "room_hall"


func new_run() -> CaseRuntime:
	return RoomRun.new()


func new_story() -> StoryDirector:
	return RoomStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "성수 호텔", "body": "614호 모바일 퇴실이 18:02에 완료되었습니다.", "thread": "hotel", "time": "18:02"},
		{"app": "phone", "title": "채원", "body": "부재중 전화 (2)", "time": "23:12"},
		{"app": "messages", "title": "채원", "body": "나 로비야. 여기서 기다릴게.", "thread": "wife", "time": "23:34"},
	]


func threads() -> Array:
	return [
		{
			"id": "wife",
			"name": "채원",
			"preview": "나 로비야. 여기서 기다릴게.",
			"time": "23:34",
			"day": 18,
			"unread": true,
			"messages": [
				{"from": "them", "text": "안 하면 내가 할 거야.", "time": "22:23", "day": 15},
				{"from": "me", "text": "시간을 좀 줘.", "time": "22:24", "day": 15},
				{"from": "them", "text": "금요일까지야.", "time": "22:26", "day": 15},
				{"from": "them", "text": "돈으로 끝낼 생각 하지 마.", "time": "10:02", "day": 17},
				{"from": "me", "text": "알았어. 내일 얼굴 보고 얘기하자.", "time": "10:03", "day": 17},
				{"from": "them", "text": "이번엔 도망가지 마.", "time": "10:05", "day": 17},
				{"from": "them", "text": "612호 잡았어.", "time": "20:44", "day": 18},
				{"from": "them", "text": "1층 바에 있을게. 내려와.", "time": "21:46", "day": 18},
				{"from": "them", "text": "전화 받아. 숨지 말고.", "time": "23:12", "day": 18},
				{"from": "them", "text": "나 로비야. 여기서 기다릴게.", "time": "23:34", "day": 18},
			],
			"replies": [
				{"choice_id": "c3_reply_opt_09", "label": "폰을 보관 중입니다.", "answer": "고마워요. 열어 보지는 말아 주세요. 제가 로비에서 기다릴게요.", "stays": true},
				{"choice_id": "c3_reply_opt_10", "label": "정후 씨는 저녁에 퇴실하셨어요.", "answer": "퇴실이요? 그 사람은 아직 방에 있는데요. 폰만 가지러 온 거예요.", "stays": true},
			],
		},
		{
			"id": "seoha",
			"name": "소영",
			"preview": "도착하면 전화해. 오늘은 집에 온다고 했잖아.",
			"time": "19:12",
			"day": 18,
			"unread": true,
			"messages": [
				{"from": "them", "text": "내일 성수 미팅 끝나고 바로 와? 김치찌개 끓여 둘게.", "time": "19:40", "day": 17},
				{"from": "me", "text": "응, 6시 전에 정리될 것 같아. 늦어지면 연락할게.", "time": "19:46", "day": 17},
				{"from": "them", "text": "요즘 계속 출장이네. 도착하면 저녁 같이 먹자.", "time": "19:47", "day": 17},
				{"from": "them", "text": "퇴실 끝났어? 저녁은 집에서 하자.", "time": "17:40", "day": 18},
				{"from": "me", "text": "6시 전에 끝낼게. 바로 갈게.", "time": "17:46", "day": 18},
				{"from": "them", "text": "도착하면 전화해. 오늘은 집에 온다고 했잖아.", "time": "19:12", "day": 18},
				{"from": "me", "text": "퇴실했어. 지금 집 가는 중. 배터리 없어서 곧 꺼질 듯.", "time": "19:16", "day": 18},
				{"from": "them", "text": "알았어. 조심히 와. 엘리베이터 타면 말해.", "time": "19:17", "day": 18},
			],
			"replies": [
				{"choice_id": "c3_reply_opt_11", "label": "정후 씨 폰을 보관 중입니다.", "answer": "그 폰, 로비에 있는 여자한테 주지 마세요. 정후 씨는 집에 없어요. 제가 호텔로 갈게요.", "stays": true},
			],
		},
		{
			"id": "realtor",
			"service": true,
			"name": "새집 부동산",
			"preview": "자양동 잔금 8,000만 원 일정 확인차 연락드립니다.",
			"time": "10:15",
			"day": 18,
			"unread": false,
			"messages": [
				{"from": "them", "text": "배정후 님, 12월 21일 월요일 오전 10시 자양동 잔금 8,000만 원 일정 확인차 연락드립니다. 도장과 신분증 지참해 주세요.", "time": "10:15", "day": 18},
			],
			"replies": [],
		},
		{
			"id": "manager",
			"service": true,
			"name": "박 과장",
			"preview": "정후 씨, 다음 주 월~금 연차 승인됐어.",
			"time": "16:40",
			"day": 11,
			"unread": false,
			"messages": [
				{"from": "them", "text": "정후 씨, 다음 주 월~금 연차 승인됐어. 푹 쉬고 21일 출근하면 보고서만 정리해 줘.", "time": "16:40", "day": 11},
			],
			"replies": [],
		},
		{
			"id": "hotel",
			"name": "성수 호텔",
			"preview": "배정후 님, 614호 퇴실이 18:02에 처리되었습니다.",
			"time": "18:02",
			"day": 18,
			"unread": false,
			"messages": [
				{"from": "them", "text": "배정후 님, 614호 모바일 퇴실이 18:02에 완료되었습니다. 카드키는 아직 반납되지 않았습니다.", "time": "18:02", "day": 18},
			],
			"replies": [],
		},
		{
			"id": "unknown",
			"name": "저장되지 않은 번호",
			"preview": "",
			"time": "23:43",
			"day": 18,
			"unread": false,
			"messages": [],
			"replies": [
				{"choice_id": "c3_reply_opt_12", "label": "누구세요?", "answer": "한소영이에요. 정후 씨 아내예요. 그 사람 폰은 저한테 주세요.", "named": true, "stays": true},
			],
		},
		{
			"id": "ondam",
			"service": true,
			"name": "온담은행",
			"preview": "출금 8,500원. 국밥. 잔액 4,201,500원",
			"time": "12:20",
			"day": 18,
			"unread": true,
			"messages": [
				{"from": "them", "text": "출금 30,000,000원. 받는 분 문채원. 메모: 이제 그만. 잔액 4,210,000원", "time": "09:41", "day": 17},
				{"from": "them", "text": "출금 8,500원. 국밥. 잔액 4,201,500원", "time": "12:20", "day": 18},
			],
			"replies": [],
		},
	]


func calls() -> Array:
	return [
		{"name": "채원", "person_id": "wife", "kind": "missed", "time": "23:12", "day": 18, "count": 1},
		{"name": "채원", "person_id": "wife", "kind": "missed", "time": "22:55", "day": 18, "count": 1},
		{"name": "소영", "person_id": "seoha", "kind": "missed", "time": "21:43", "day": 18, "count": 1},
		{"name": "새집 부동산", "kind": "incoming", "time": "10:22", "day": 18, "count": 1, "long": "1분 14초"},
		{"name": "박 과장", "kind": "incoming", "time": "16:45", "day": 11, "count": 1, "long": "36초"},
	]


func photos() -> Array:
	return [
		{"id": "bar", "title": "바", "scene": "room_bar", "taken": "12월 18일 22:14", "place": "성동구 성수동", "file": "IMG_0761.JPG", "caption": "바 테이블. 와인 잔이 두 개 있고, 영수증과 카드 전표가 놓여 있다. 사람은 없다."},
		{"id": "hall", "title": "6층 복도", "scene": "room_hall", "taken": "12월 18일 22:51", "place": "성동구 성수동", "file": "IMG_0764.JPG", "caption": "왼쪽 문에 612, 오른쪽 문에 614가 보인다. 두 문 모두 닫혀 있다."},
	]


func hidden_photos() -> Array:
	return [
		{"id": "pairbar", "title": "바의 두 사람", "scene": "room_pair_bar", "taken": "11월 20일 21:26", "place": "성동구 성수동", "file": "IMG_0648.JPG", "caption": "호텔 바. 배정후와 문채원이 와인 잔을 들고 카메라를 본다."},
		{"id": "chaewon", "title": "채원", "scene": "room_chaewon", "taken": "11월 20일 20:58", "place": "성동구 성수동", "file": "IMG_0644.JPG", "caption": "베이지 가디건을 입은 문채원이 안락의자에 앉아 카메라를 본다. 앞 탁자에 머그잔이 있다."},
		{"id": "bedface", "title": "침대", "scene": "room_bed_face", "taken": "11월 20일 23:18", "place": "위치 없음", "file": "IMG_0662.JPG", "caption": "호텔 침대에 앉은 문채원. 베이지 가디건과 옅은 상의, 밝은 바지를 입고 카메라를 본다."},
		{"id": "bedside", "title": "창가", "scene": "room_bed_side", "taken": "11월 20일 23:22", "place": "위치 없음", "file": "IMG_0663.JPG", "caption": "침대 끝에 앉은 문채원이 창밖을 본다. 베이지 가디건을 입었고, 창밖은 밤이다."},
	]


func received_photos() -> Array:
	return [
		{"id": "lobby", "title": "로비", "scene": "room_lobby", "taken": "", "place": "위치 없음", "file": "IMG_2204.JPG", "camera": "모델 15", "caption": "저장되지 않은 번호가 보낸 사진. 아직 호텔 로비다."},
		{"id": "room_chat_15", "title": "채원의 화면 1", "scene": "room_chat_15", "compare_scene": "room_chat_15_compare", "taken": "", "place": "위치 없음", "file": "IMG_2301.JPG", "caption": "채원의 폰에 남은 12월 15일 대화."},
		{"id": "room_chat_17", "title": "채원의 화면 2", "scene": "room_chat_17", "compare_scene": "room_chat_17_compare", "taken": "", "place": "위치 없음", "file": "IMG_2302.JPG", "caption": "채원의 폰에 남은 12월 17일 대화."},
		{"id": "room_chat_18", "title": "채원의 화면 3", "scene": "room_chat_18", "compare_scene": "room_chat_18_compare", "taken": "", "place": "위치 없음", "file": "IMG_2303.JPG", "caption": "채원의 폰에 남은 12월 18일 대화."},
		{"id": "room_door_light", "title": "문 밑의 불빛", "scene": "room_door_light", "taken": "", "place": "위치 없음", "file": "IMG_2304.JPG", "caption": "채원이 불이 꺼지기 전에 찍은 614호."},
		{"id": "room_taxi_window", "title": "택시 창", "scene": "room_taxi_window", "taken": "", "place": "위치 없음", "file": "IMG_2305.JPG", "caption": "소영이 보낸 사진. 비가 그친 아침."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "door612", "title": "612호", "scene": "room_door612", "taken": "12월 18일 23:10", "place": "위치 없음", "file": "IMG_0769.JPG", "left": "29일", "caption": "문에 612가 붙어 있다. 문은 닫혀 있다."},
		{"id": "pairdel", "title": "거울", "scene": "room_pair_del", "taken": "12월 18일 23:09", "place": "위치 없음", "file": "IMG_0770.JPG", "left": "29일", "caption": "거울에 배정후와 문채원이 비친다. 정후는 남색 니트, 채원은 베이지 가디건이다. 뒤에는 침대와 여행 가방이 있다."},
		{"id": "bed", "title": "614호", "scene": "room_bed", "taken": "12월 18일 23:06", "place": "성동구 성수동", "file": "IMG_0768.JPG", "left": "29일", "caption": "이불이 흐트러진 침대. 왼쪽 베개 위에 검은 휴대전화가 놓여 있다. 창밖은 밤이고, 사람은 없다."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "오늘",
			"when": "12월 18일 22:58", "month": 12, "day": 18,
			"locked": true,
			"body": "소영에게 할 말은 메일에 적어 두었다.\n말로는 못 하겠다.",
		},
		{
			"id": "trip",
			"title": "회의",
			"when": "12월 18일 18:20", "month": 12, "day": 18,
			"locked": false,
			"body": "부산 3일, 울산 1일.\n금요일 오후에 올라오는 걸로.",
		},
		{
			"id": "new_home",
			"title": "새집",
			"when": "11월 2일 21:10", "month": 11, "day": 2,
			"locked": false,
			"body": "잔금 12월 21일 월요일.\n소영이는 부엌 창이 큰 게 좋다고 했다.\n커튼은 소영이가 고르기로.",
		},
	]


func places() -> Array:
	return [
		{
			"id": "hotel",
			"name": "성수 호텔",
			"when": "12월 18일 23:08",
			"detail": "퇴실 뒤에도 폰은 호텔에 다시 들어와 있었다. 방 번호는 남지 않는다.",
			"x": 0.56,
			"y": 0.38,
		},
		{
			"id": "bar",
			"name": "호텔 바",
			"when": "12월 18일 21:48",
			"detail": "26분 머물렀다. 계산은 22:14에 끝났다. 퇴실 시각보다 늦다.",
			"x": 0.50,
			"y": 0.44,
		},
		{
			"id": "home",
			"name": "자양동 집 앞",
			"when": "12월 18일 19:22",
			"detail": "19:22에 이 폰이 집 앞에 있었다. 19:16 문자는 집에 가는 중이라고 했다. 3분 뒤 위치는 다시 호텔이다.",
			"x": 0.30,
			"y": 0.58,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "sealed",
			"from": "배정후",
			"to": "한소영",
			"subject": "소영에게",
			"time": "12월 18일 23:04", "sort_minutes": 580264,
			"locked": true,
			"body": "소영아, 미안해.\n\n아까 일곱 시쯤 집 앞까지 갔었어. 차를 세워 두고 삼 분 동안 우리 집 창문만 봤어. 올라가서 네 얼굴을 볼 자신이 없더라.\n\n출장은 거짓말이었어. 문채원이라는 사람을 만났어. 그만하자고 했더니 사진을 너한테 보내겠다고 했어. 돈도 보냈는데 끝나지 않아.\n\n새집 잔금으로 모아 둔 돈이 거의 없어. 내가 지키지 못했어.\n\n오늘 밤에 그 사람을 만나서 끝낼 거야. 혹시 내가 연락이 안 되면 이 폰을 봐 줘. 전부 남겨 뒀어.\n\n밖에 비가 와. 문단속 잘하고 자.",
		},
		{
			"id": "folio",
			"from": "성수 호텔",
			"subject": "퇴실 안내",
			"time": "12월 18일 18:02", "sort_minutes": 579962,
			"locked": false,
			"body": "배정후 님, 614호 모바일 퇴실이 18:02에 완료되었습니다.\n카드키는 반납되지 않은 상태입니다.\n반납함은 프런트에 있습니다.",
		},
		{
			"id": "stay612",
			"from": "성수 호텔",
			"subject": "612호 예약",
			"time": "12월 18일 20:44", "sort_minutes": 580124,
			"locked": false,
			"body": "문채원 님, 612호 예약이 확인되었습니다.\n12월 18일 1박 · 1명\n예약할 때 등록한 확인 메일 주소로 보내 드립니다.",
		},
		{
			"id": "bar",
			"from": "호텔 바",
			"subject": "객실 합산 안내",
			"time": "12월 18일 22:14", "sort_minutes": 580214,
			"locked": false,
			"body": "이용 일시 2026년 12월 18일 22:14\n하우스 레드 와인 2잔\n결제 금액 38,000원\n612호 객실 합산 · 서명 문채원\n예약 시 등록한 확인 메일 주소로 안내드립니다.",
		},
		{
			"id": "office",
			"from": "회사",
			"subject": "연차 승인 안내",
			"time": "12월 11일 16:42", "sort_minutes": 569802,
			"locked": false,
			"body": "배정후 님의 연차 신청이 승인되었습니다.\n휴가 기간: 12월 14일 월요일~18일 금요일\n다음 근무일: 12월 21일 월요일",
		},
		{
			"id": "new_device",
			"from": "계정 보안",
			"subject": "새 기기 로그인",
			"time": "12월 16일 01:52", "sort_minutes": 576112,
			"locked": false,
			"body": "새 기기에서 회원님의 계정에 로그인했습니다.\n이제 두 기기에서 문자와 사진을 함께 볼 수 있습니다.\n한 기기에서 지운 문자는 다른 기기에서도 지워집니다.",
		},
		{
			"id": "stay614",
			"from": "성수 호텔",
			"subject": "예약 확인",
			"time": "12월 13일 20:15", "sort_minutes": 572895,
			"locked": false,
			"body": "배정후 님, 614호 예약을 확인했습니다.\n\n이용 기간: 12월 14일~19일 · 1명\n체크아웃: 12월 19일 오전 11시\n\n이 예약의 모바일 퇴실은 객실 정산만 마칩니다. 실물 카드키는 프런트에서 반납하면 비활성화됩니다. 미반납 시 예약 종료 시각에 만료됩니다.",
		},
		{
			"id": "move_visit",
			"from": "새집 부동산",
			"subject": "부엌 창 치수 보내 드립니다",
			"time": "11월 8일 16:10", "sort_minutes": 519370,
			"locked": false,
			"body": "배정후 님, 오늘 보고 가신 집의 부엌 창은 가로 2미터 18센티미터입니다. 사진 찍으실 때 놓고 가신 연한 아이보리 원단 견본은 중개 사무실에 보관해 뒀습니다.\n\n잔금과 열쇠 인계 일정은 12월 21일 월요일입니다. 커튼 설치는 열쇠 받으신 뒤로 잡으시면 됩니다.",
		},
	]


func cloud_files() -> Array:
	return [
		{"id": "share", "size": "텍스트 · 1KB", "title": "백업 안내", "locked": false,
			"body": "자동 백업: 매일 밤 11시\n2022년 3월 6일 한소영이 가족 백업을 켬\n보안 질문: 우리가 처음 만난 날."},
		{"id": "chat_backup", "size": "12월 17일 보관본", "title": "대화 백업", "locked": true,
			"body": "자동 백업 완료: 12월 17일 23:00 · 보관본 내용 변경 불가\n\n12월 15일\n22:18 채원: 너 이혼 안 했더라.\n22:19 정후: 정리하는 중이었어. 미안해.\n22:20 채원: 봄에 끝났다며. 나 여덟 달을 속은 거네.\n22:22 채원: 소영 씨한테 네 입으로 말해.\n22:23 채원: 안 하면 내가 할 거야.\n22:24 정후: 시간을 좀 줘.\n22:26 채원: 금요일까지야.\n\n12월 17일\n09:52 채원: 이 돈 뭐야?\n09:55 정후: 잠깐만 맡아 줘. 회사 일이라 내 통장에 두면 안 돼.\n09:58 채원: 싫어. 계좌 불러, 바로 돌려보낼게.\n10:02 채원: 돈으로 끝낼 생각 하지 마.\n10:03 정후: 알았어. 내일 얼굴 보고 얘기하자.\n10:05 채원: 이번엔 도망가지 마."},
		{"id": "letter_history", "size": "12월 17일 보관본", "title": "초안 기록", "locked": true,
			"body": "처음 저장: 12월 16일 02:10\n\n소영아, 미안해.\n\n아까 일곱 시쯤 집 앞까지 갔었어. 차를 세워 두고 삼 분 동안 우리 집 창문만 봤어. 올라가서 네 얼굴을 볼 자신이 없더라.\n\n출장은 거짓말이었어. 문채원이라는 사람을 만났어. 그만하자고 했더니 사진을 너한테 보내겠다고 했어. 돈도 보냈는데 끝나지 않아.\n\n새집 잔금으로 모아 둔 돈이 거의 없어. 내가 지키지 못했어.\n\n오늘 밤에 그 사람을 만나서 끝낼 거야. 혹시 내가 연락이 안 되면 이 폰을 봐 줘. 전부 남겨 뒀어.\n\n밖에 눈이 와. 문단속 잘하고 자."},
		{"id": "rehearsal", "size": "12월 17일 보관본", "title": "연습", "locked": true,
			"body": "12월 16일 23:40 · 녹음 기록\n(헛기침) 여보세요. …아니, 다시.\n여보세요. 저, 협박을 받고 있었습니다.\n(멈춤) 협박을, 받고 있었습니다.\n…이게 낫네."},
		{"id": "lease", "size": "12월 17일 보관본", "title": "계약서", "locked": true,
			"body": "12월 17일 13:20\n강릉시 교동, 원룸. 입주 12월 19일.\n계약금 100만 원 현금 수령. 잔금은 입주일.\n들어올 사람: 배정후, 1명."},
		{"id": "futures", "size": "12월 17일 보관본", "title": "은행 문자", "locked": true,
			"body": "8월 해외선물 15,000,000원\n9월 해외선물 12,000,000원\n10월 해외선물 13,000,000원\n11월 해외선물 10,000,000원"},
	]

func morning_photo() -> Dictionary:
	return {
		"id": "morning612",
		"title": "아침의 612호",
		"scene": "room_morning",
		"taken": "12월 19일 07:52",
		"place": "성동구 성수동",
		"file": "IMG_0772.JPG",
		"caption": "612호 문이 조금 열려 있다. 안은 비어 있다.",
	}


func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "성수 호텔",
		"subject": "야간 키 기록",
		"time": "12월 19일 07:40", "sort_minutes": 580780,
		"locked": false,
		"body": "614호는 12월 18일 18:02에 모바일 퇴실 처리되었고, 카드키는 반납되지 않았습니다.\n23:06에 그 카드키로 614호가 다시 열렸습니다. 배정후 님의 퇴실은 취소되지 않았습니다.\n\n612호는 문채원 님 예약이었고, 아침 점검 때 문이 조금 열려 있었습니다.\n같은 폰의 위치는 19:22에 집 앞에 찍혔다가 다시 호텔로 돌아왔습니다. 19:16 기록의 배터리는 68%였습니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if run.get("linked_phone_rung") and tid == "unknown":
		match item:
			"bed", "mail:new_device":
				return {"answer": "두 번째 폰은 계정에서 뺐습니다. 그래도 제가 숨은 이유는 편지에 있는 그대로예요."}
			"room_blocked_texts", "talk:seoha":
				return {"answer": "소영한테는 제가 직접 말하겠습니다."}
			_:
				return {"answer": "채원이 무서워서 피한 거예요. 경찰에도 그렇게 말씀드릴게요."}
	if run.morning and tid == "wife" and item in ["bed", "room_door_light"]:
		return {"answer": "벨이 난 곳은 614호였어요. 저는 그때 612호로 돌아가 문을 잠갔고요."}
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["bedface", "bedside", "chaewon", "pairbar", "pairdel", "mail:stay612", "mail:sealed"] and tid == "wife":
		reply["wife_saw_photo"] = true
	if item == "bar" and tid == "wife":
		reply["wife_saw_bar"] = true
	if item in ["bedface", "bedside", "door612", "pairdel", "note:leave", "mail:sealed"] and tid in ["seoha", "unknown"]:
		reply["asked_photo"] = true
	return reply


func _again(tid: String) -> String:
	match tid:
		"wife":
			return "아까 봤어요. 그 사진, 소영한테는 보내지 마세요."
		_:
			return "그건 아까 봤어요. 폰 이야기부터 해요."


func _brush(tid: String) -> String:
	match tid:
		"wife":
			return "그런 건 나중에 볼게요. 폰부터 내려보내 주세요."
		"seoha":
			return "그 사진은 그 여자한테 보여 주지 마세요."
		_:
			return "그런 걸 왜 보내요. 폰만 주세요."


func _said(tid: String, item: String) -> String:
	var lines := {
		"wife": {
			"life_first_meeting": "아내분이 찍어 준 사진이에요?",
			"life_kitchen": "이사할 집이었나 봐요. 저한테는 이혼하고 혼자 지낸다고 했어요.",
			"life_dinner": "집 밥상이네요. …저한테 보낼 건 아닌 것 같아요.",
			"life_parking": "주차장 번호네요. 14일이면 정후 씨가 여기 묵기 시작한 날이에요.",
			"bar": "잔이 두 개네요. 같이 마신 건 맞아요. 그게 무슨 문제예요.",
			"hall": "복도 사진이네요. 612호는 왜 같이 찍혀 있어요.",
			"bed": "침대가 왜 저래요. 방에 누가 있었어요?",
			"chaewon": "그 사진, 어디서 꺼냈어요. 숨긴 앨범이죠. 소영이 보기 전에 폰을 주세요.",
			"pairbar": "우리 사진이네요. 아내라고 한 건, 폰을 받으려고 한 말이에요.",
			"bedface": "그 사진은 안 돼요. 소영이 보면 끝나요. 폰을 지금 주세요.",
			"bedside": "창가 사진까지 봤어요? 그 앨범은 닫아 주세요.",
			"door612": "612호가 뭐예요. 제 방이 아니에요.",
			"pairdel": "그 거울 사진은 지운 줄 알았어요. 소영한테는 보내지 마세요.",
			"note:leave": "소영에게 말하려 했다고요. 그래서 그 메일을 찾으려는 거예요?",
			"note:trip": "저한테도 출장이라고 했어요.",
			"mail:sealed": "그 메일, 보냈어요? 소영한테 갔으면 말해 줘요.",
			"mail:stay612": "제 이름이 왜 거기 있어요. 그 메일은 닫아 주세요.",
			"mail:bar": "612호에 달아 뒀어요. 그 사람은 전화한다고 나가서 안 왔고요.",
			"cam:room_front_note": "저도 아까 문 밑에서 불빛을 봤어요.",
			"lobby": "이 사진, 누가 로비에서 찍은 거예요?",
		},
		"seoha": {
			"cloud:rehearsal": "저한테 말하는 것도 이렇게 연습했으면 좋았을 텐데요.",
			"cloud:lease": "강릉에 방을 미리 구해 뒀군요.",
			"cloud:futures": "…8월부터였네요. 물어볼 때마다 괜찮다고 했는데.",
			"life_kitchen": "창이 커서 줄자까지 가져갔어요. 커튼은 제가 고르기로 했고요.",
			"life_dinner": "일요일에 찌개 끓인 날이네요. 제 찌개가 제일 맛있다고 했었는데.",
			"life_parking": "14일이면 부산 간다던 월요일이에요. 그날 여기 주차했네요.",
			"life_first_meeting": "이건 제가 찍은 거예요. 안 지웠네요.",
			"bar": "퇴실하고 바에 다시 갔네요. 저한테는 집에 온다고 했어요.",
			"bed": "퇴실한 방이 왜 저렇게 되어 있어요. 정후 씨는 집에 있었어요.",
			"chaewon": "이 사람이 로비에 있는 사람이죠. 제 남편 폰에 왜 이 사진이 있어요.",
			"pairbar": "정후 씨랑 이 여자가 같이 있네요. 출장이라고 했는데요.",
			"bedface": "이 사진을 숨겨 뒀군요. 그 폰은 저한테 주세요.",
			"bedside": "창가에 이 여자가 있네요. 출장이라고 했는데요.",
			"door612": "그 문 사진은 정후 씨가 지운 거예요. 방에 누가 있었는지 알 것 같아요.",
			"pairdel": "거울에 정후 씨와 이 여자가 같이 있네요. 그 폰은 저한테 주세요.",
			"note:leave": "집에 가는 중이라더니, 집 앞에서 돌아섰군요.",
			"note:trip": "저한테 말했던 출장 일정이에요.",
			"mail:sealed": "보내려다 만 말이네요. 그 폰은 저한테 주세요.",
			"mail:stay612": "612호가 문채원 이름이에요. 그 여자는 아내가 아니에요.",
			"room_bank_transfer": "월요일에 새집 잔금 날이에요.",
			"folio": "퇴실 안내네요. 정후 씨는 저녁에 집에 온다고 했어요.",
		},
		"unknown": {
			"life_first_meeting": "저희 처음 만난 날이네요. 지금은 그 여자부터 확인해 주세요.",
			"life_kitchen": "제가 부엌 창이 커서 좋다고 했던 집이에요. 정후 씨 폰에 아직 있네요.",
			"life_dinner": "일요일 저녁이네요. 그 사람은 제가 끓인 찌개를 좋아해요.",
			"life_parking": "차 어디 댔는지 잊을까 봐 가끔 저렇게 찍어 둬요.",
			"bar": "퇴실 뒤에 찍힌 사진이에요. 정후 씨는 그때 집에 있었어요.",
			"bed": "23:06이면 퇴실 뒤예요. 그 방에 있던 사람은 정후 씨가 아니에요.",
			"chaewon": "그 여자가 로비에 있어요. 숨긴 앨범에 있었죠.",
			"pairbar": "정후 씨와 저 여자가 같이 있네요. 이제 아시겠죠.",
			"bedface": "침대 사진까지 숨겨 뒀어요. 읽었으면 저한테 주세요.",
			"bedside": "창가 사진의 여자도 로비에 있는 그 사람이에요.",
			"door612": "그 문 사진은 지워져 있었어요. 이제 봤으면 저한테 주세요.",
			"pairdel": "거울 사진까지 지워져 있었어요. 두 사람이 같이 있었어요.",
			"note:leave": "말로 못 하니까 써 두는 사람이에요. 메일을 확인해 주세요.",
			"mail:sealed": "읽었으면 알잖아요. 그 폰은 로비의 여자보다 제가 먼저 받아야 해요.",
			"mail:stay612": "612호 예약자가 문채원이에요. 로비의 그 여자예요.",
			"cam:room_front_note": "불을 안 끄고 나갔나 보네요.",
			"room_bank_transfer": "삼천만 원이요. 메모까지 남겼네요.",
			"note:trip": "금요일에 집에 온다고 했어요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"room_wife":
			return {"title": "마지막으로 가진 사람", "body": "인계증에는 마지막으로 이 폰을 가진 사람의 이름이 적혀 있습니다. 지운 사람의 이름도 같습니다. 배정후가 쓰지 못한 마지막 줄을, 당신이 채워 주었습니다."}
		"room_hold", "room_send":
			return {"title": "두 번째 퇴실", "body": "그는 이번에는 정말로 퇴실했습니다. 아침 7시 12분, 한소영은 남편의 편지를 읽습니다."}
		"room_keep":
			return {"title": "불 켜진 프런트", "body": "07:12. 어젯밤 프런트에서 보낸 문자가 읽혔습니다. 3분 뒤, 한소영의 답장이 도착합니다."}
		"room_morning_wife":
			return {"title": "식은 찌개", "body": "한소영은 경찰에 집안일이라고 말했습니다. 문채원의 이름은 신고서에 그대로 남았습니다. 저녁에 데울 찌개도 그대로 남았습니다."}
		"room_morning_first":
			return {"title": "고른 기록", "body": "당신이 낸 기록에는 거짓이 한 줄도 없었습니다. 열두 줄이 없었을 뿐입니다."}
		"room_morning_police":
			return {"title": "빠진 줄", "body": "기록은 거짓말을 하지 않습니다. 하지만 누가 골랐는지는 말해 주지 않습니다. 그날 밤 614호의 불빛을 이상하게 여긴 사람은, 당신까지 셋이었습니다."}
		_:
			return {}
