class_name RoomCase
extends CaseFile
## Case 3, "객실 614": a guest checked out at dusk, his phone is back on the front desk,
## and a woman in the lobby says she is his wife and that he is asleep upstairs.

const COMING := "프런트로 내려갈게요. 그 여자한테 폰을 주지 마세요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 프런트로 내려갈게요."
const LOBBY_PHOTO := 0
const HERE := "로비 기둥 뒤예요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"label": "퇴실 기록을 보고 연락드릴게요.", "answer": "그 기록까지 봤으면 그 여자한테는 주지 마세요.", "waits": 3},
	{"label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 중복 키 이야기는 제가 할게요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 6층에서 기다릴게요."
const SECOND_CALL := ["저 소영이에요.", "정후 씨 폰, 아직 프런트에 있죠.", "로비의 여자는 정후 씨 아내가 아니에요."]
const SECOND_DECLINED := "안 받아도 돼요. 저는 아직 호텔 앞에 있어요."
const SECOND_TAKEN := "정후 씨가 아니네요. 그 폰은 그 여자한테 주지 마세요."
const WIFE_WAIT := "아직이에요? 로비에서 기다리고 있어요."
const WIFE_WAIT_READ := "읽고 계신 거 알아요. 남편 폰만 내려보내 주세요."
const MORNING_PUSH := "아침이에요. 614호는 비어 있었나요. 그 폰은요."


func _init() -> void:
	id = "room"
	save_name = "case_room.save"
	title = "객실 614"
	blurb = "당신은 호텔 야간 프런트입니다. 저녁에 퇴실한 손님의 폰이 다시 프런트에 있고, 아내라는 사람이 그 폰을 달라고 합니다."
	notice = "실종과 사칭을 다룹니다."
	price = "₩5,500"
	prologue = [
		{
			"scene": "room_desk",
			"title": "퇴실한 614호",
			"body": "12월 18일, 밤 11시 41분.\n당신은 호텔의 야간 프런트입니다.\n\n614호 배정후 씨는\n저녁 6시 2분에 퇴실했습니다.\n방은 비어 있어야 합니다.",
		},
		{
			"scene": "room_bed",
			"title": "다시 놓인 폰",
			"body": "그런데 정후 씨의 폰이\n프런트에 다시 놓여 있습니다.\n화면은 켜져 있고,\n퇴실 안내가 잠금 화면에 남아 있습니다.\n\n배정후 님, 614호 퇴실이\n18:02에 처리되었습니다.",
		},
		{
			"scene": "room_lobby",
			"title": "아내라는 사람",
			"body": "문채원 씨가 로비에 와 있습니다.\n남편이 614호에서 자고 있고,\n폰만 가지러 왔다고 합니다.\n열어 보지는 말라고 합니다.",
		},
		{
			"scene": "room_wallpaper",
			"title": "계산이 끝난 바",
			"body": "저장되지 않은 번호가 문자를 보냅니다.\n614호는 비어 있어야 하고,\n로비의 여자는 아내가 아니라고 합니다.\n\n정후 씨는 저녁에 집에 갔다가\n다시 호텔로 왔다고 합니다.",
		},
		{
			"scene": "room_hall",
			"title": "비어 있어야 할 층",
			"body": "채원은 남편이 방에 있다고 합니다.\n다른 번호는 퇴실 기록을 보라고 합니다.\n실종 신고는 아직입니다.\n\n누구에게 줄지는\n방과 키의 기록을 본 뒤에 정하면 됩니다.",
		},
	]
	clock = [18, 23, 41, 34]
	morning_clock = [19, 8, 6, 27]
	wallpaper = "room_wallpaper"
	home_dim = 0.28

	owner = "배정후"
	owner_short = "정후"
	age = "만 34세"
	birthday = "1992년 7월 9일"
	passcode = "1802"
	passcode_hint = "의료 정보를 보세요. 생일과 614호는 암호가 아닙니다. 잠금 화면에 남은 퇴실 안내의 시각을 네 자리로 넣습니다."
	medical_memo = "채원은 내 생일과 614호를 압니다.\n그 숫자는 암호가 아닙니다.\n암호는 잠금 화면에 남은 퇴실 시각입니다.\n시와 분을 붙여 네 자리로 씁니다."
	emergency_name = "아내"
	emergency_detail = "한소영 · 휴대전화"
	strangers = ["저장되지 않은 번호", "채원"]
	contacts = [
		{"name": "채원", "thread": "wife"},
		{"name": "소영", "thread": "seoha"},
	]
	call_results = {"채원": "통화 중", "소영": "응답 없음", "저장되지 않은 번호": "통화 중", "아내": "응답 없음"}

	first_thread = "unknown"
	first_text = "614호는 비어 있어야 합니다. 로비의 여자는 정후 씨 아내가 아니에요."
	caller = "채원"
	call_lines = ["여보세요, 프런트죠?", "남편이 방에 두고 간 폰이에요. 제가 가지러 갈게요.", "열어 보지는 마시고요.", "저는 로비에 있을게요."]
	followup = {
		"thread": "wife",
		"accepted": "통화 고마워요. 폰은 열지 말고 프런트에 둬 주세요. 제가 다시 내려갈게요.",
		"declined": "전화를 안 받으시네요. 남편 폰, 열지 말고 내려보내 주세요.",
	}
	missed = 4
	read_mail = ["folio", "bar"]

	moments = {
		"night": {"thread": "wife", "question": "남편 폰, 이제 받을 수 있을까요?", "replies": [
			{"label": "아내분께 드릴게요.", "answer": "고마워요. 나머지는 제가 볼게요.", "ending": "room_wife"},
			{"label": "경찰에 맡기겠습니다.", "answer": "가족 일인데 왜 경찰이에요.", "ending": "room_police"},
			{"label": "아침까지 보관하겠습니다.", "answer": "그럼 저는 로비에서 기다릴게요.", "ending": "room_keep"},
		]},
		"morning": {"thread": "unknown", "question": "아침이 됐네요. 그 폰, 누구에게 줄 건가요?", "replies": [
			{"label": "아내분께 드릴게요.", "answer": "그럼 그 기록은 그 여자만 보겠네요.", "morning": "room_morning_wife"},
			{"label": "먼저 온 분께 드릴게요.", "answer": "고마워요. 로비로 갈게요.", "morning": "room_morning_first"},
			{"label": "경찰에 직접 낼게요.", "answer": "그렇게 해 주세요. 저도 가서 말할게요.", "morning": "room_morning_police"},
		]},
	}
	continues = "room_keep"
	continue_label = "아침까지 보관하기"
	morning_photo_id = "morning612"
	morning_messages = [
		{"thread": "wife", "text": "아침이에요. 남편은 아직 방에 있어요. 폰은요?"},
		{"thread": "unknown", "text": "경찰이 오기 전에, 그 폰을 다시 생각해 주세요."},
	]

	mail_passcode = "2306"
	mail_home = "메일"
	mail_sealed = "암호로 보호된 메모"
	mail_prompt = "이 메일은 잠겨 있습니다.\n침대 사진의 촬영 시각, 네 자리를 입력하세요."
	cloud_passcode = "0612"
	cloud_question = "오늘 밤 사진에 찍힌, 614호가 아닌 방 번호"
	cloud_status = "5GB 중 2.6GB 사용 · 마지막 백업 12월 18일 23:08"

	map = {
		"image": "room_map", "focus": "hotel", "route": ["home", "hotel", "bar"], "status": "위치 서비스 켜짐",
		"names": [["성수", Vector2(0.28, 0.30)], ["서울숲", Vector2(0.70, 0.30)], ["한강", Vector2(0.52, 0.86), Color("6b7f92")], ["호텔", Vector2(0.58, 0.36), Color("8d4b3a"), 12]],
	}
	weather = {
		"place": "성동구", "now": "1°", "sky": "비", "range": "최고 4°  최저 -1°", "note": "새벽까지 비가 이어집니다.",
		"hours": [1, 1, 0, 0, 0, -1, -1, 0, 1, 2, 3, 3, 4, 4], "lows": [-1, -2, 0, 1, -1, 0], "highs": [4, 3, 5, 6, 4, 3], "clear_days": [2, 4],
	}
	memory = {"scene": "room_hall", "over": "오늘 밤", "title": "6층"}
	note_widget = {"title": "귀가", "body": "소영에게는 폰을 두고 왔다고 했다.\n실제로는 집에 가져갔다."}
	agenda = "내일 오전 출근"
	camera = {"scene": "room_desk", "title": "프런트", "caption": "방금 이 폰으로 찍은 야간 프런트."}
	first_shot = 772
	wifi = {
		"name": "HOTEL_614",
		"rows": [{"title": "HOTEL_614", "sub": "마지막 연결 12월 18일 23:08"}, {"title": "자동 연결", "value": "켬"}, {"title": "HOTEL_612", "value": "저장 안 됨"}],
		"footer": "퇴실 뒤에도 이 폰은 614호 와이파이에 다시 연결되었습니다.",
	}
	charged = "12월 18일 23:06까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 찾기", "value": "켬"}], "footer": "저녁에 집에 들렀다가, 마지막 위치는 다시 호텔입니다. 방 번호까지는 남지 않습니다."}
	account = "jeonghu.bae@메일 · 클라우드"
	storage = "256GB 중 147GB 사용"
	extras = ["bank", "news", "calendar", "transit"]
	life = [
		{"id": "life_coffee", "title": "커피", "scene": "life_dh_coffee", "taken": "12월 17일 09:12", "place": "성동구", "file": "IMG_0712.JPG", "caption": "테이블 위의 커피와 접어 둔 영수증."},
		{"id": "life_jacket", "title": "의자", "scene": "life_dh_jacket", "taken": "12월 16일 22:40", "place": "위치 없음", "file": "IMG_0698.JPG", "caption": "의자에 걸쳐 둔 재킷과 시계."},
		{"id": "life_desk", "title": "책상", "scene": "life_dh_desk", "taken": "12월 15일 17:28", "place": "강남구", "file": "IMG_0681.JPG", "caption": "퇴근 전의 책상."},
		{"id": "life_umbrella", "title": "우산", "scene": "life_dh_umbrella", "taken": "12월 14일 19:03", "place": "성동구", "file": "IMG_0664.JPG", "caption": "창가에 세워 둔 젖은 우산."},
	]
	pockets = {
		"bank": {"title": "은행", "balance": "1,284,500원", "account": "주거래 · 급여", "rows": [["12월 18일", "호텔 바 · 채원 카드"], ["12월 17일", "커피 · 4,800원"], ["12월 16일", "교통 · 1,550원"], ["12월 15일", "점심 · 9,000원"]], "footer": "오늘 밤 바 계산만 다른 사람 카드로 되어 있습니다."},
		"news": {"title": "뉴스", "rows": [["날씨", "성동구, 밤사이 약한 비"], ["교통", "성수 일대 저녁 도로 정체"], ["경제", "연말 성과급 지급 일정 앞당겨"]], "footer": "관심 지역은 성동구입니다."},
		"calendar": {"title": "캘린더", "rows": [["12월 18일", "614호 퇴실"], ["12월 18일", "저녁 귀가"], ["12월 19일", "오전 출근"]], "footer": "퇴실 뒤의 일정은 호텔이 아닙니다."},
		"transit": {"title": "교통", "balance": "18,600원", "detail": "최근 사용 · 성수", "rows": [["12월 18일", "성수 · 지하철 19:04"], ["12월 17일", "성수 · 지하철"], ["12월 16일", "강남 · 버스"]], "footer": "퇴실 뒤 19:04에 성수에서 교통카드를 썼습니다."},
	}


func new_run() -> CaseRuntime:
	return RoomRun.new()


func new_story() -> StoryDirector:
	return RoomStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "성수 호텔", "body": "배정후 님, 614호 퇴실이 18:02에 처리되었습니다.", "thread": "hotel", "time": "18:02"},
		{"app": "phone", "title": "채원", "body": "부재중 전화 (4)", "time": "23:38"},
		{"app": "messages", "title": "채원", "body": "정후야 나 로비야. 폰 가지러 왔어.", "thread": "wife", "time": "23:34"},
	]


func threads() -> Array:
	return [
		{
			"id": "wife",
			"name": "채원",
			"preview": "정후야 나 로비야. 폰 가지러 왔어.",
			"time": "23:34",
			"day": 18,
			"unread": true,
			"messages": [
				{"from": "them", "text": "퇴실하고 바로 올라갈게. 바에서 한 잔만.", "time": "21:50", "day": 18},
				{"from": "me", "text": "방은 이미 비웠어. 올라가지 마.", "time": "21:54", "day": 18},
				{"from": "them", "text": "위치 보니까 아직 호텔인데. 방에 있는 거야?", "time": "23:21", "day": 18},
				{"from": "me", "text": "폰만 두고 나왔어. 너는 로비에 있어.", "time": "23:24", "day": 18},
				{"from": "them", "text": "정후야 나 로비야. 폰 가지러 왔어.", "time": "23:34", "day": 18},
			],
			"replies": [
				{"label": "남편분 폰을 보관 중입니다.", "answer": "고마워요. 열어 보지는 말아 주세요. 제가 로비에서 기다릴게요.", "stays": true},
				{"label": "정후 씨는 저녁에 퇴실하셨어요.", "answer": "퇴실이요? 남편은 아직 614호에서 자고 있는데요. 폰만 가지러 온 거예요.", "stays": true},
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
				{"from": "them", "text": "퇴실 끝났어? 저녁은 집에서 하자.", "time": "17:40", "day": 18},
				{"from": "me", "text": "6시 전에 끝낼게. 바로 갈게.", "time": "17:46", "day": 18},
				{"from": "them", "text": "도착하면 전화해. 오늘은 집에 온다고 했잖아.", "time": "19:12", "day": 18},
				{"from": "me", "text": "지하철이야. 폰은 호텔에 두고 왔어.", "time": "19:16", "day": 18},
			],
			"replies": [
				{"label": "정후 씨 폰을 보관 중입니다.", "answer": "그 폰, 로비에 있는 여자한테 주지 마세요. 정후 씨는 집에 없어요. 제가 호텔로 갈게요.", "stays": true},
			],
		},
		{
			"id": "hotel",
			"name": "성수 호텔",
			"preview": "배정후 님, 614호 퇴실이 18:02에 처리되었습니다.",
			"time": "18:02",
			"day": 18,
			"unread": false,
			"messages": [
				{"from": "them", "text": "배정후 님, 614호 퇴실이 18:02에 처리되었습니다. 이용해 주셔서 감사합니다.", "time": "18:02", "day": 18},
			],
			"replies": [],
		},
		{
			"id": "unknown",
			"name": "저장되지 않은 번호",
			"preview": "614호는 비어 있습니다. 로비의 여자는 정후 씨 아내가 아니에요.",
			"time": "23:40",
			"day": 18,
			"unread": true,
			"messages": [
				{"from": "them", "text": "614호는 비어 있어야 합니다. 로비의 여자는 정후 씨 아내가 아니에요. 정후 씨는 저녁에 집에 갔다가 다시 나왔어요.", "time": "23:40", "day": 18},
			],
			"replies": [
				{"label": "누구세요?", "answer": "한소영이에요. 정후 씨 아내예요. 그 사람 폰은 저한테 주세요.", "named": true, "stays": true},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "채원", "kind": "부재중", "time": "23:38", "day": 18, "count": 4},
		{"name": "소영", "kind": "부재중", "time": "19:20", "day": 18, "count": 2},
		{"name": "소영", "kind": "수신", "time": "17:40", "day": 18, "count": 1},
	]


func photos() -> Array:
	return [
		{"id": "bar", "title": "바 영수증", "scene": "room_bar", "taken": "12월 18일 22:14", "place": "성동구 성수동", "file": "IMG_0761.JPG", "caption": "호텔 바. 잔은 두 개. 계산은 22:14. 퇴실 뒤의 사진이다."},
		{"id": "hall", "title": "6층 복도", "scene": "room_hall", "taken": "12월 18일 22:51", "place": "성동구 성수동", "file": "IMG_0764.JPG", "caption": "612호와 614호가 마주 본다. 두 문 모두 닫혀 있다."},
		{"id": "bed", "title": "614호", "scene": "room_bed", "taken": "12월 18일 23:06", "place": "성동구 성수동", "file": "IMG_0768.JPG", "caption": "퇴실한 뒤의 침대. 이불이 흐트러져 있고 폰이 놓여 있다."},
	]


func received_photos() -> Array:
	return [
		{"id": "lobby", "title": "로비", "scene": "room_lobby", "taken": "", "place": "위치 없음", "file": "IMG_2204.JPG", "camera": "모델 15", "caption": "저장되지 않은 번호가 보낸 사진. 아직 호텔 로비다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "door612", "title": "612호", "scene": "room_door612", "taken": "12월 18일 23:10", "place": "위치 없음", "file": "IMG_0769.JPG", "left": "29일", "caption": "614호가 아니다. 비어 있어야 할 612호의 문이다."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "오늘",
			"when": "12월 18일 22:58",
			"locked": true,
			"body": "퇴실은 18:02에 끝났다. 소영에게는 폰을 호텔에 두고 왔다고 했다.\n실제로는 집에 가져갔고, 밤에 다시 호텔로 왔다.\n채원은 아직 614호 중복 키를 가지고 있다. 그 키를 돌려달라고 하면 주지 마라.",
		},
		{
			"id": "trip",
			"title": "귀가",
			"when": "12월 18일 18:20",
			"locked": false,
			"body": "소영에게는 폰을 두고 왔다고 했다.\n교통카드는 19:04, 성수.\n위치는 19:22에 집에 찍힌다.",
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
			"name": "성수 집",
			"when": "12월 18일 19:22",
			"detail": "퇴실 뒤 이 폰이 집에 있었다. 19:16 문자와 달리, 폰은 호텔에 남아 있지 않았다. 그다음 위치는 다시 호텔이다.",
			"x": 0.30,
			"y": 0.58,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "sealed",
			"from": "배정후",
			"subject": "나가기 전에",
			"time": "12월 18일 22:58",
			"locked": true,
			"body": "이 메일을 나중에 열었다면, 나는 폰을 프런트에 두고 호텔을 나온 것이다.\n\n18:02에 614호를 퇴실했다. 소영에게는 폰을 두고 왔다고 했지만, 실제로는 집에 가져갔다.\n밤에 다시 호텔로 왔다. 채원은 중복 키로 614호를 다시 열었다. 퇴실한 방은 비어 있어야 한다.\n\n중복 키는 내가 반납한 키가 아니다. 프런트 야간 근무가 내준 키도 아니다.",
		},
		{
			"id": "folio",
			"from": "성수 호텔",
			"subject": "퇴실 안내",
			"time": "12월 18일 18:02",
			"locked": false,
			"body": "배정후 님, 614호 퇴실이 완료되었습니다.\n객실 키는 18:02에 반납되었습니다.\n이후 614호는 빈 방으로 처리되어 있습니다.",
		},
		{
			"id": "bar",
			"from": "호텔 바",
			"subject": "이용 영수증",
			"time": "12월 18일 22:14",
			"locked": false,
			"body": "와인 2잔\n계산 시각 22:14\n결제 카드 명의 문채원\n객실 청구가 아니라 현장 결제입니다.",
		},
		{
			"id": "office",
			"from": "회사",
			"subject": "내일 출근",
			"time": "12월 18일 17:05",
			"locked": false,
			"body": "12월 19일 09:30 출근입니다.\n오늘 저녁 회의는 없습니다.",
		},
	]


func cloud_files() -> Array:
	return [
		{
			"id": "share",
			"size": "텍스트 · 1KB",
			"title": "백업 안내",
			"locked": false,
			"body": "보안 질문: 오늘 밤 사진에 찍힌, 614호가 아닌 방.\n위치는 호텔까지만 남는다.",
		},
		{
			"id": "log",
			"size": "텍스트 · 2KB",
			"title": "오늘 밤",
			"locked": false,
			"body": "18:02 614호 퇴실.\n19:22 집.\n22:14 호텔 바.\n23:06 614호 침대.\n23:10 612호 문 앞에서 사진을 지움.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 1.8MB",
			"title": "중복 키",
			"locked": true,
			"photo": "room_door612",
			"photo_name": "IMG_0769.JPG",
			"photo_facts": "12월 18일 23:10\n원본에서 삭제됨",
			"body": "614호 중복 키는 퇴실 뒤에도 문채원에게 있었다.\n나는 집에 갔다가 밤에 다시 왔고, 그녀는 그 키로 방을 다시 열었다.\n\n로비에서 아내라고 말한 사람은 소영이 아니다.\n소영은 오늘 밤 이 호텔에 온 적이 없다.",
		},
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
		"time": "12월 19일 07:40",
		"locked": false,
		"body": "614호는 12월 18일 18:02에 퇴실 처리된 뒤, 23:06에 중복 키로 다시 열렸습니다.\n중복 키 발급 기록의 이름은 문채원입니다. 배정후 님의 퇴실은 취소되지 않았습니다.\n\n612호는 빈 방으로 남아 있었고, 아침 점검 때 문이 조금 열려 있었습니다.\n배정후 님의 교통카드는 18일 19:04에 성수에서 사용되었고, 같은 폰의 위치는 19:22에 집에 찍혔다가 다시 호텔로 돌아왔습니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["door612", "cloud:vault", "mail:sealed", "bed"] and tid == "wife":
		reply["wife_saw_612"] = true
	if item == "bar" and tid == "wife":
		reply["wife_saw_bar"] = true
	if item in ["door612", "note:leave", "bed"] and tid in ["seoha", "unknown"]:
		reply["asked_612"] = true
	return reply


func _again(tid: String) -> String:
	match tid:
		"wife":
			return "아까 봤어요. 폰은 언제 받을 수 있어요?"
		_:
			return "그건 아까 봤어요. 폰 이야기부터 해요."


func _brush(tid: String) -> String:
	match tid:
		"wife":
			return "그런 건 나중에 볼게요. 폰부터 내려보내 주세요."
		"seoha":
			return "그 기록은 그 여자한테 보여 주지 마세요."
		_:
			return "그런 걸 왜 보내요. 폰만 주세요."


func _said(tid: String, item: String) -> String:
	var lines := {
		"wife": {
			"bar": "잔이 두 개네요. 퇴실하고도 바에 있었군요. 정후는 어디 있어요?",
			"hall": "복도 사진이네요. 남편 방은 614호예요.",
			"bed": "그 방이 남편 방이에요? 침대가 왜 저래요. 퇴실했다면서요.",
			"door612": "612호가 뭐예요. 남편이 왜 그 문을 찍어요.",
			"note:leave": "열쇠를 주지 말라뇨. 누구 열쇠예요.",
			"note:trip": "집에 들렀다고요? 남편은 방에 있는데요.",
			"mail:sealed": "중복 키라니요. 저는 그런 키를 받은 적 없어요.",
			"mail:bar": "제 카드로 계산됐네요. 같이 마신 건 맞아요. 그게 무슨 문제예요.",
			"cloud:vault": "그 글은 누가 쓴 거예요. 저는 아내예요.",
			"lobby": "이 사진, 누가 로비에서 찍은 거예요?",
		},
		"seoha": {
			"bar": "퇴실하고 바에 다시 갔네요. 저한테는 집에 온다고 했어요.",
			"bed": "퇴실한 방이 왜 저렇게 되어 있어요. 정후 씨는 집에 있었어요.",
			"door612": "그 문 사진은 정후 씨가 지운 거예요. 방에 누가 있었는지 알 것 같아요.",
			"note:leave": "소영에게 폰을 두고 왔다고 해 놓고, 실제로는 가져갔군요.",
			"note:trip": "19:04 성수, 맞아요. 그때 정후 씨는 집에 온다고 했어요. 폰을 두고 왔다는 문자는 거짓말이에요.",
			"mail:sealed": "채원이 방을 다시 열었다는 거죠. 그 폰은 저한테 주세요.",
			"cloud:vault": "중복 키 이름까지 나왔네요. 그 여자는 아내가 아니에요.",
			"folio": "퇴실 안내네요. 정후 씨는 저녁에 집에 왔어요.",
		},
		"unknown": {
			"bar": "퇴실 뒤에 찍힌 사진이에요. 정후 씨는 그때 집에 있었어요.",
			"bed": "23:06이면 퇴실 뒤예요. 그 방에 있던 사람은 정후 씨가 아니에요.",
			"door612": "그 문 사진은 지워져 있었어요. 이제 봤으면 저한테 주세요.",
			"note:leave": "폰을 두고 왔다는 말과 집 위치가 맞지 않죠.",
			"mail:sealed": "읽었으면 알잖아요. 그 폰은 로비의 여자보다 제가 먼저 받아야 해요.",
			"cloud:vault": "문채원이라는 이름이 키 기록에 있어요. 저는 그 이름을 오늘 처음 들었어요.",
			"note:trip": "집에 들른 기록 뒤에 폰이 다시 호텔에 있으면, 정후 씨는 밤에 돌아온 거예요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"room_wife":
			return {
				"title": "로비의 여자",
				"body": "문채원은 폰을 받아 들고 그 자리에서 잠금을 풀었습니다. 암호는 묻지 않았습니다.\n\n그녀는 퇴실 안내보다 614호 침대 사진을 먼저 열었습니다. 남편이 방에서 자고 있다는 말은, 그 뒤에야 했습니다.\n\n배정후의 위치는 저녁에 집에 찍혔다가 다시 호텔로 돌아와 있었습니다. 채원이 먼저 연 사진은, 이제 채원의 설명이 됩니다.",
			}
		"room_police":
			return {
				"title": "맡긴 폰",
				"body": "경찰이 도착했을 때 로비에는 채원만 남아 있었습니다. 저장되지 않은 번호는 꺼져 있었습니다.\n\n접수 기록에는 습득물, 휴대전화 1대라고 적혔습니다.\n\n614호는 저녁에 퇴실 처리된 방이었습니다. 채원은 엘리베이터보다 프런트 키 보관함 쪽을 보고 있었습니다.",
			}
		"room_keep":
			return {
				"title": "프런트의 보관함",
				"body": "폰을 보관함에 넣었습니다. 채원은 로비 의자에 앉은 채로 아침을 기다린다고 했습니다.\n\n6층 복도에서는, 새벽까지 문 닫히는 소리가 한 번 났습니다. 그 문을 연 키가 누구 것이었는지는, 아직 아침 기록에만 있습니다.",
			}
		"room_morning_wife":
			return {
				"title": "아침의 여자",
				"body": "문채원은 아침에도 로비에 있었습니다. 폰을 건네자 그녀는 중복 키라는 말을 먼저 찾았습니다. 정후의 이름은, 그다음에야 불렀습니다.\n\n배정후의 교통카드는 전날 19:04에 성수에서 쓰였고, 위치는 집에 찍혔다가 호텔로 돌아와 있었습니다. 614호를 다시 연 키의 이름은 그의 것이 아니었습니다.",
			}
		"room_morning_first":
			return {
				"title": "먼저 온 아내",
				"body": "저장되지 않은 번호의 사람은 신분증을 내밀었습니다. 이름은 한소영이었습니다. 긴급 연락처에 적힌 아내와 같은 이름이었습니다.\n\n채원은 그 신분증을 보고도 자리를 뜨지 않았습니다. 배정후의 폰은, 아내라고 먼저 말한 사람이 아니라 기록에 적힌 사람에게 갔습니다.",
			}
		_:
			return {
				"title": "아침의 기록",
				"body": "폰은 채원도, 한소영도 아닌 경찰에게 넘어갔습니다. 614호는 18:02에 퇴실 처리된 뒤 23:06에 중복 키로 다시 열렸고, 그 키의 이름은 문채원이었습니다.\n\n아침의 612호 문은 조금 열린 채였습니다. 배정후의 위치는 전날 저녁 집에 찍혔다가 호텔로 돌아와 있었고, 그는 폰을 프런트에 둔 뒤 돌아오지 않았습니다.\n\n당신이 밤에 본 퇴실 안내와 침대 사진과 지워진 문 사진이, 키 발급 기록 옆에 남습니다.",
			}
