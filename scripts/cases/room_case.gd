class_name RoomCase
extends CaseFile
## Case 3, "객실 614": a hotel guest is gone, his phone is still on the bed,
## and his wife is already in the lobby asking for it.

const COMING := "프런트로 내려갈게요. 612호 이야기는 유림 씨한테 하지 마세요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 프런트로 내려갈게요."
const LOBBY_PHOTO := 0
const HERE := "로비예요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"label": "612호를 보고 연락드릴게요.", "answer": "그 방까지 봤으면 유림 씨한테는 주지 마세요.", "waits": 3},
	{"label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 612호 키는 제가 설명할게요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 6층에서 기다릴게요."
const SECOND_CALL := ["저 서하예요.", "도현 씨 폰, 아직 프런트에 있죠.", "612호 키는 아직 저한테 있어요."]
const SECOND_DECLINED := "안 받아도 돼요. 저는 아직 6층에 있어요."
const SECOND_TAKEN := "도현 씨가 아니네요. 그 폰은 유림 씨한테 주지 마세요."
const WIFE_WAIT := "아직이에요? 로비에서 기다리고 있어요."
const WIFE_WAIT_READ := "읽고 계신 거 알아요. 남편 폰만 내려보내 주세요."
const MORNING_PUSH := "아침이에요. 612호 키, 프런트에 돌아왔나요."


func _init() -> void:
	id = "room"
	save_name = "case_room.save"
	title = "객실 614"
	blurb = "당신은 호텔 야간 프런트입니다. 돌아오지 않은 손님의 폰을 두고, 아내와 다른 사람이 폰을 달라고 합니다."
	notice = "실종과 불륜을 다룹니다."
	price = "₩5,500"
	prologue = [
		{
			"scene": "room_desk",
			"title": "돌아오지 않은 손님",
			"body": "12월 18일, 밤 11시 41분.\n당신은 호텔의 야간 프런트입니다.\n\n614호 강도현 씨는\n저녁 식사 뒤로 돌아오지 않았습니다.",
		},
		{
			"scene": "room_bed",
			"title": "침대 위의 폰",
			"body": "객실에는 휴대폰만 남아 있습니다.\n화면은 켜져 있고,\n같은 문자가 잠금 화면에 떠 있습니다.\n\n아직 거기 있어?\n아내가 아래에 왔어.",
		},
		{
			"scene": "room_lobby",
			"title": "로비의 아내",
			"body": "한유림 씨가 로비에 와 있습니다.\n남편 폰을 달라고 합니다.\n열어 보지는 말라고 합니다.\n\n남편은 판교에서 회의 중이라고\n알고 있었다고 합니다.",
		},
		{
			"scene": "room_wallpaper",
			"title": "맞은편 612호",
			"body": "저장되지 않은 번호가 문자를 보냅니다.\n614호 폰을 열면\n오늘 밤 들어간 방이 나온다고 합니다.\n\n612호 키는 아직 돌아오지 않았다고 합니다.",
		},
		{
			"scene": "room_hall",
			"title": "두 개의 방",
			"body": "아내는 남편 방이 614호라고 합니다.\n다른 번호는 612호를 보라고 합니다.\n실종 신고는 아직입니다.\n\n누구에게 줄지는\n두 방의 키와 기록을 본 뒤에 정하면 됩니다.",
		},
	]
	clock = [18, 23, 41, 34]
	morning_clock = [19, 8, 6, 27]
	wallpaper = "room_wallpaper"
	home_dim = 0.28

	owner = "강도현"
	owner_short = "도현"
	age = "만 36세"
	birthday = "1990년 4월 17일"
	passcode = "2214"
	passcode_hint = "의료 정보를 보세요. 아내가 아는 생일과 614호는 암호가 아닙니다. 잠금 화면 사진의 벽시계가 가리키는 시각을 네 자리로 넣습니다."
	medical_memo = "유림은 내 생일과 614호를 압니다.\n그 숫자는 암호가 아닙니다.\n암호는 바에 있던 시각의 네 자리입니다.\n벽시계는 잠금 화면 사진에 있습니다."
	emergency_name = "아내"
	emergency_detail = "한유림 · 휴대전화"
	strangers = ["저장되지 않은 번호"]
	contacts = [
		{"name": "아내", "thread": "wife"},
		{"name": "서하", "thread": "seoha"},
	]
	call_results = {"아내": "통화 중", "서하": "응답 없음", "저장되지 않은 번호": "통화 중"}

	first_thread = "unknown"
	first_text = "614호 폰을 열면 오늘 밤 들어간 방이 나와요. 612호 키는 아직 프런트에 없어요."
	caller = "아내"
	call_lines = ["여보세요, 프런트죠?", "남편이 방에 없대요. 폰이라도 내려보내 주세요.", "열어 보지는 마시고요.", "저는 로비에 있을게요."]
	followup = {
		"thread": "wife",
		"accepted": "통화 고마워요. 폰은 열지 말고 프런트에 둬 주세요. 제가 다시 올라갈게요.",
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
			{"label": "아내분께 드릴게요.", "answer": "그럼 그 기록은 아내만 보겠네요.", "morning": "room_morning_wife"},
			{"label": "먼저 온 분께 드릴게요.", "answer": "고마워요. 로비로 갈게요.", "morning": "room_morning_first"},
			{"label": "경찰에 직접 낼게요.", "answer": "그렇게 해 주세요. 저도 가서 말할게요.", "morning": "room_morning_police"},
		]},
	}
	continues = "room_keep"
	continue_label = "아침까지 보관하기"
	morning_photo_id = "morning612"
	morning_messages = [
		{"thread": "wife", "text": "아침이에요. 남편은 아직 연락이 없어요. 폰은요?"},
		{"thread": "unknown", "text": "경찰이 오기 전에, 그 폰을 다시 생각해 주세요."},
	]

	mail_passcode = "2310"
	mail_home = "메일"
	mail_sealed = "암호로 보호된 메모"
	mail_prompt = "이 메일은 잠겨 있습니다.\n삭제된 문 사진의 촬영 시각, 네 자리를 입력하세요."
	cloud_passcode = "0612"
	cloud_question = "오늘 밤 그가 들어간 방 번호"
	cloud_status = "5GB 중 2.6GB 사용 · 마지막 백업 12월 18일 23:08"

	map = {
		"image": "room_map", "focus": "hotel", "route": ["pangyo", "bar", "hotel"], "status": "위치 서비스 켜짐",
		"names": [["성수", Vector2(0.28, 0.30)], ["서울숲", Vector2(0.70, 0.30)], ["한강", Vector2(0.52, 0.86), Color("6b7f92")], ["호텔", Vector2(0.58, 0.36), Color("8d4b3a"), 12]],
	}
	weather = {
		"place": "성동구", "now": "1°", "sky": "비", "range": "최고 4°  최저 -1°", "note": "새벽까지 비가 이어집니다.",
		"hours": [1, 1, 0, 0, 0, -1, -1, 0, 1, 2, 3, 3, 4, 4], "lows": [-1, -2, 0, 1, -1, 0], "highs": [4, 3, 5, 6, 4, 3], "clear_days": [2, 4],
	}
	memory = {"scene": "room_hall", "over": "오늘 밤", "title": "6층"}
	note_widget = {"title": "출장", "body": "유림에게는 판교 회의.\n호텔 예약은 내 이름."}
	agenda = "체크아웃 12월 19일 11:00"
	camera = {"scene": "room_desk", "title": "프런트", "caption": "방금 이 폰으로 찍은 야간 프런트."}
	first_shot = 772
	wifi = {
		"name": "HOTEL_614",
		"rows": [{"title": "HOTEL_614", "sub": "마지막 연결 12월 18일 23:08"}, {"title": "자동 연결", "value": "켬"}, {"title": "HOTEL_612", "value": "저장 안 됨"}],
		"footer": "이 폰은 614호 와이파이에만 연결되어 있습니다.",
	}
	charged = "12월 18일 23:06까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 찾기", "value": "켬"}], "footer": "마지막 위치는 호텔입니다. 방 번호까지는 남지 않습니다."}
	account = "dohyun.kang@메일 · 클라우드"
	storage = "256GB 중 147GB 사용"
	extras = ["bank", "news", "calendar", "transit"]
	life = [
		{"id": "life_coffee", "title": "커피", "scene": "life_dh_coffee", "taken": "12월 17일 09:12", "place": "성동구", "file": "IMG_0712.JPG", "caption": "테이블 위의 커피와 접어 둔 영수증."},
		{"id": "life_jacket", "title": "의자", "scene": "life_dh_jacket", "taken": "12월 16일 22:40", "place": "위치 없음", "file": "IMG_0698.JPG", "caption": "의자에 걸쳐 둔 재킷과 시계."},
		{"id": "life_desk", "title": "책상", "scene": "life_dh_desk", "taken": "12월 15일 17:28", "place": "강남구", "file": "IMG_0681.JPG", "caption": "퇴근 전의 책상."},
		{"id": "life_umbrella", "title": "우산", "scene": "life_dh_umbrella", "taken": "12월 14일 19:03", "place": "성동구", "file": "IMG_0664.JPG", "caption": "창가에 세워 둔 젖은 우산."},
	]
	pockets = {
		"bank": {"title": "은행", "balance": "1,284,500원", "account": "주거래 · 급여", "rows": [["12월 17일", "커피 · 4,800원"], ["12월 16일", "교통 · 1,550원"], ["12월 15일", "점심 · 9,000원"], ["12월 14일", "편의점 · 3,400원"]], "footer": "최근 이체는 없습니다."},
		"news": {"title": "뉴스", "rows": [["날씨", "성동구, 밤사이 약한 비"], ["교통", "성수 일대 저녁 도로 정체"], ["경제", "연말 성과급 지급 일정 앞당겨"]], "footer": "관심 지역은 성동구입니다."},
		"calendar": {"title": "캘린더", "rows": [["12월 16일", "저녁 약속"], ["12월 17일", "팀 회의"], ["12월 19일", "오전 회의"]], "footer": "내일 오전 회의가 있습니다."},
		"transit": {"title": "교통", "balance": "18,600원", "detail": "최근 사용 · 성수", "rows": [["12월 17일", "성수 · 지하철"], ["12월 16일", "강남 · 버스"], ["12월 15일", "성수 · 지하철"]], "footer": "교통카드는 이 휴대폰에 등록되어 있습니다."},
	}


func new_run() -> CaseRuntime:
	return RoomRun.new()


func new_story() -> StoryDirector:
	return RoomStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "서하", "body": "아직 거기 있어? 아내가 아래에 왔어.", "thread": "seoha", "time": "23:36"},
		{"app": "phone", "title": "아내", "body": "부재중 전화 (4)", "time": "23:38"},
		{"app": "messages", "title": "아내", "body": "도현아 나 로비야. 전화 받아.", "thread": "wife", "time": "23:34"},
	]


func threads() -> Array:
	return [
		{
			"id": "wife",
			"name": "아내",
			"preview": "도현아 나 로비야. 전화 받아.",
			"time": "23:34",
			"day": 18,
			"unread": true,
			"messages": [
				{"from": "them", "text": "회의 길어져?", "time": "20:12", "day": 18},
				{"from": "me", "text": "판교에서 아직이야. 끝나면 바로 올라갈게.", "time": "20:18", "day": 18},
				{"from": "them", "text": "위치 보니까 성수던데. 호텔이야?", "time": "23:21", "day": 18},
				{"from": "me", "text": "잠깐 들른 거야. 곧 올라가.", "time": "23:24", "day": 18},
				{"from": "them", "text": "도현아 나 로비야. 전화 받아.", "time": "23:34", "day": 18},
			],
			"replies": [
				{"label": "남편분 폰을 보관 중입니다.", "answer": "고마워요. 열어 보지는 말아 주세요. 제가 로비에서 기다릴게요.", "stays": true},
				{"label": "남편분은 출장이라고 하셨어요.", "answer": "출장이요? 판교라고 했는데요. 위치가 여기로 나와서 온 거예요.", "stays": true},
			],
		},
		{
			"id": "seoha",
			"name": "서하",
			"preview": "아직 거기 있어? 아내가 아래에 왔어.",
			"time": "23:36",
			"day": 18,
			"unread": true,
			"messages": [
				{"from": "them", "text": "바에서 볼까. 영수증은 네가 찍어 둬.", "time": "21:36", "day": 18},
				{"from": "me", "text": "22시 전에 갈게.", "time": "21:40", "day": 18},
				{"from": "them", "text": "오늘은 여기서 끝내자는 말, 진심이야?", "time": "23:12", "day": 18},
				{"from": "me", "text": "진심이야. 612에서 기다리지 마.", "time": "23:14", "day": 18},
				{"from": "them", "text": "어디 가. 아직 할 말 남았어.", "time": "23:19", "day": 18},
				{"from": "them", "text": "아직 거기 있어? 아내가 아래에 왔어.", "time": "23:36", "day": 18},
			],
			"replies": [
				{"label": "도현 씨 폰을 보관 중입니다.", "answer": "그 폰, 유림 씨한테 주지 마세요. 제가 가지러 갈게요.", "stays": true},
			],
		},
		{
			"id": "unknown",
			"name": "저장되지 않은 번호",
			"preview": "614호 폰을 열면 오늘 밤 들어간 방이 나와요.",
			"time": "23:40",
			"day": 18,
			"unread": true,
			"messages": [
				{"from": "them", "text": "614호 폰을 열면 오늘 밤 들어간 방이 나와요. 612호 키는 아직 프런트에 없어요.", "time": "23:40", "day": 18},
			],
			"replies": [
				{"label": "누구세요?", "answer": "서하라고 하면 될까요. 그 사람 아내한테는 비밀로 해 주세요.", "named": true, "stays": true},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "아내", "kind": "부재중", "time": "23:38", "day": 18, "count": 4},
		{"name": "서하", "kind": "부재중", "time": "23:27", "day": 18, "count": 2},
		{"name": "아내", "kind": "수신", "time": "19:02", "day": 18, "count": 1},
	]


func photos() -> Array:
	return [
		{"id": "bar", "title": "바 영수증", "scene": "room_bar", "taken": "12월 18일 22:14", "place": "성동구 성수동", "file": "IMG_0761.JPG", "caption": "호텔 바. 잔은 두 개. 계산은 22:14."},
		{"id": "hall", "title": "6층 복도", "scene": "room_hall", "taken": "12월 18일 22:51", "place": "성동구 성수동", "file": "IMG_0764.JPG", "caption": "612호와 614호가 마주 본다."},
		{"id": "bed", "title": "614호", "scene": "room_bed", "taken": "12월 18일 23:06", "place": "성동구 성수동", "file": "IMG_0768.JPG", "caption": "폰을 침대에 두고 찍은 마지막 방 사진."},
	]


func received_photos() -> Array:
	return [
		{"id": "lobby", "title": "로비", "scene": "room_lobby", "taken": "", "place": "위치 없음", "file": "IMG_2204.JPG", "camera": "모델 15", "caption": "서하가 보낸 사진. 아직 호텔 로비다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "door612", "title": "612호", "scene": "room_door612", "taken": "12월 18일 23:10", "place": "위치 없음", "file": "IMG_0769.JPG", "left": "29일", "caption": "614호가 아니다. 문은 612호다."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "오늘",
			"when": "12월 18일 22:58",
			"locked": true,
			"body": "612에 가서 끝낸다고 말한다.\n폰은 614 침대에 둔다. 위치는 호텔까지만 남는다.\n유림이 아래에 와 있다는 문자는 아직 답하지 않았다.",
		},
		{
			"id": "trip",
			"title": "출장",
			"when": "12월 18일 18:40",
			"locked": false,
			"body": "유림에게는 판교 회의.\n호텔 예약은 내 이름.\n612는 서하 이름.",
		},
	]


func places() -> Array:
	return [
		{
			"id": "hotel",
			"name": "성수 호텔",
			"when": "12월 18일 23:08",
			"detail": "마지막 위치. 이 뒤로 폰은 움직이지 않았다. 방 번호는 남지 않는다.",
			"x": 0.56,
			"y": 0.38,
		},
		{
			"id": "bar",
			"name": "호텔 바",
			"when": "12월 18일 21:48",
			"detail": "26분 머물렀다. 계산은 22:14에 끝났다.",
			"x": 0.50,
			"y": 0.44,
		},
		{
			"id": "pangyo",
			"name": "판교 사무실",
			"when": "12월 17일 19:10",
			"detail": "어제 저녁의 위치. 오늘 밤 위치는 여기가 아니다.",
			"x": 0.22,
			"y": 0.62,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "sealed",
			"from": "강도현",
			"subject": "나가기 전에",
			"time": "12월 18일 23:09",
			"locked": true,
			"body": "이 메일을 열었다면, 나는 아직 614호로 돌아오지 않은 것이다.\n\n22:40에 유림이 로비에 도착했다고 했다. 나는 판교라고 답한 채 612호로 갔다.\n614호 키는 내 주머니에 있다. 612호 키는 서하 이름으로 받았다.\n\n유림에게는 아직 말하지 못했다.",
		},
		{
			"id": "folio",
			"from": "성수 호텔",
			"subject": "체크인 안내",
			"time": "12월 18일 18:22",
			"locked": false,
			"body": "강도현 님, 614호 체크인이 완료되었습니다.\n체크아웃은 12월 19일 11:00입니다.\n조식은 포함되어 있지 않습니다.",
		},
		{
			"id": "bar",
			"from": "호텔 바",
			"subject": "이용 영수증",
			"time": "12월 18일 22:14",
			"locked": false,
			"body": "와인 2잔\n계산 시각 22:14\n객실 614로 청구되었습니다.",
		},
		{
			"id": "office",
			"from": "판교 사무실",
			"subject": "내일 회의",
			"time": "12월 18일 17:05",
			"locked": false,
			"body": "12월 19일 10시 회의 자료입니다.\n오늘 저녁 회의는 없습니다.",
		},
	]


func cloud_files() -> Array:
	return [
		{
			"id": "share",
			"size": "텍스트 · 1KB",
			"title": "백업 안내",
			"locked": false,
			"body": "보안 질문: 오늘 밤 내가 들어간 방.\n614가 아니다. 위치는 호텔까지만 남는다.",
		},
		{
			"id": "log",
			"size": "텍스트 · 2KB",
			"title": "오늘 밤",
			"locked": false,
			"body": "21:48 바.\n22:51 6층 복도.\n23:06 614호에 폰을 둠.\n23:10 612호 문 앞에서 사진을 지움.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 1.8MB",
			"title": "서하가 한 말",
			"locked": true,
			"photo": "room_door612",
			"photo_name": "IMG_0769.JPG",
			"photo_facts": "12월 18일 23:10\n원본에서 삭제됨",
			"body": "서하가 지난주에 말했다.\n예전에 만나던 사람이 끝내자고 했고, 그날 밤 그 사람은 연락이 끊겼다고.\n나는 그 말을 흘려들었다.\n\n오늘 612호 키는 프런트에 돌아가지 않았다.\n서하는 그 키를 아직 가지고 있다고 했다.",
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
		"subject": "612호 체크아웃",
		"time": "12월 19일 07:40",
		"locked": false,
		"body": "612호 윤서하 님이 12월 18일 23:41에 체크아웃했습니다.\n맡긴 짐은 없었고, 객실 키는 프런트에 반납되지 않았습니다.\n\n614호 강도현 님은 체크아웃하지 않았습니다.\n객실 키는 아직 손님에게 있습니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["door612", "cloud:vault", "mail:sealed"] and tid == "wife":
		reply["wife_saw_612"] = true
	if item == "bar" and tid == "wife":
		reply["wife_saw_bar"] = true
	if item in ["door612", "note:leave"] and tid in ["seoha", "unknown"]:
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
			return "그 기록은 유림 씨한테 보여 주지 마세요."
		_:
			return "그런 걸 왜 보내요. 폰만 주세요."


func _said(tid: String, item: String) -> String:
	var lines := {
		"wife": {
			"bar": "잔이 두 개네요. 혼자 마신 게 아니군요. 도현이는 어디 있어요?",
			"hall": "612호가 왜 사진에 있어요. 남편 방은 614호잖아요.",
			"bed": "그 방이 남편 방이에요? 침대에 폰만 있다고요?",
			"door612": "612호가 뭐예요. 남편이 왜 그 문을 찍어요.",
			"note:leave": "관계를 끝내다니요. 누구와의 관계예요.",
			"note:trip": "출장이 아니었군요. 저한테는 판교라고 했어요.",
			"mail:sealed": "제가 로비에 있다고 했는데도 갔다고요. 저한테는 아무 말도 없었어요.",
			"mail:office": "오늘 저녁 회의는 없었다니. 저한테는 회의라고 했어요.",
			"cloud:vault": "612호 키가 안 돌아왔다니. 도현이한테 무슨 일이 있는 거예요?",
			"lobby": "이 사진, 누가 로비에서 찍은 거예요?",
		},
		"seoha": {
			"bar": "그 영수증은 지우지 않았네요. 잔이 두 개인 건 보면 알잖아요.",
			"door612": "그 방은 모르는 방이에요. 저는 612호에 간 적 없어요.",
			"note:leave": "끝낸다는 말을 메모까지 했네요. 그 메모는 없던 일로 해요.",
			"note:trip": "출장이라고 한 건 그 사람 일이에요. 저는 여기 없었어요.",
			"mail:sealed": "그 메일은 열지 말았어야 해요. 이제 와서 무슨 소용이에요.",
			"cloud:vault": "그 키 이야기는 없던 일로 해요. 그 폰은 저한테 주세요.",
			"hall": "복도 사진이네요. 그래서 뭐가 달라지는데요.",
		},
		"unknown": {
			"bar": "두 사람이 마신 거예요. 아내는 아직 모르죠?",
			"door612": "그 문 사진은 지웠어야 했는데. 이제 봤으면 저한테 주세요.",
			"note:leave": "끝낸다는 말을 들으러 간 거예요. 그 뒤로 연락이 없어요.",
			"mail:sealed": "읽었으면 알잖아요. 그 폰은 아내보다 제가 먼저 봐야 해요.",
			"cloud:vault": "그 글까지 봤으면, 키가 아직 누구 손에 있는지도 알 텐데요.",
			"note:trip": "아내한테는 출장이라고 했대요. 위치는 숨기지 못했고요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"room_wife":
			return {
				"title": "로비의 아내",
				"body": "한유림은 폰을 받아 들고 그 자리에서 잠금을 풀었습니다. 암호는 묻지 않았습니다.\n\n그녀는 바의 영수증보다 612호 문 사진을 먼저 열었습니다. 남편 방이 614호라는 말은, 그 뒤에야 했습니다.\n\n강도현은 돌아오지 않았습니다. 아내가 먼저 본 기록은, 이제 아내의 말이 됩니다.",
			}
		"room_police":
			return {
				"title": "맡긴 폰",
				"body": "경찰이 도착했을 때 로비에는 아내만 남아 있었습니다. 저장되지 않은 번호는 꺼져 있었습니다.\n\n접수 기록에는 습득물, 휴대전화 1대라고 적혔습니다.\n\n614호 키도, 612호 키도 프런트에 돌아오지 않았습니다. 아내는 엘리베이터보다 6층 계단 쪽을 보고 있었습니다.",
			}
		"room_keep":
			return {
				"title": "프런트의 보관함",
				"body": "폰을 보관함에 넣었습니다. 아내는 로비 의자에 앉은 채로 아침을 기다린다고 했습니다.\n\n612호 쪽 복도에서는, 새벽까지 문 닫히는 소리가 나지 않았습니다. 그 방 키가 누구 손에 있는지는, 아직 아침 기록에만 있습니다.",
			}
		"room_morning_wife":
			return {
				"title": "아침의 아내",
				"body": "한유림은 아침에도 로비에 있었습니다. 폰을 건네자 그녀는 612호 키라는 말을 먼저 찾았습니다. 남편의 이름은, 그다음에야 불렀습니다.\n\n강도현의 차는 한강 근처 도로에서 발견됐습니다. 614호 키는 차 안에 있었고, 612호 키는 없었습니다.",
			}
		"room_morning_first":
			return {
				"title": "먼저 온 사람",
				"body": "저장되지 않은 번호의 사람은 신분증 대신 612호 키를 내밀었습니다. 이름은 윤서하였습니다. 그 키는 프런트에 반납되지 않은 것이었습니다.\n\n아내는 그 키를 보고도 자리를 뜨지 않았습니다. 강도현은 아직 돌아오지 않았습니다.",
			}
		_:
			return {
				"title": "아침의 기록",
				"body": "폰은 아내도, 윤서하도 아닌 경찰에게 넘어갔습니다. 612호는 23:41에 비었고, 그 키는 프런트에 돌아오지 않았습니다.\n\n아침의 612호 문은 조금 열린 채였고, 614호 키는 강도현에게 남아 있었습니다.\n\n당신이 밤에 본 두 방의 기록과 지워진 문 사진이, 실종 신고서 옆에 남습니다.",
			}
