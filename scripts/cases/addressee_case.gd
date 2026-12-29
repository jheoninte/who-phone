class_name AddresseeCase
extends CaseFile
## Case 1, "수신인": a stranger's phone arrives, and its emergency contact is this address.

const FIRST_CONTACT := "그 주소, 불이 아직 켜져 있더라."
const CABLE_TEXT := "충전선은 같이 묶어 뒀어. 꺼지면 안 되니까."
const LIGHT_TEXT := "아직 켜져 있네. 그 집에 있는 사람은 그대로 두자."
const FINAL_TEXT := "불을 끄지 마. 그 집에 있는 사람이 너라는 걸, 이제 알겠어."
const READ_NO_ANSWER := "읽고도 답이 없네. 문 앞에 있는 거, 알아."
const SECOND_CALL := ["서윤이 아니지.", "폰은 아직 거기 있지.", "누구한테도 말하지 마."]
const SECOND_DECLINED := "안 받아도 돼. 나는 아직 이 앞이야."
const SECOND_TAKEN := "목소리만 들어도 서윤이가 아니야. 폰은 그대로 둬."
const STILL_ON := "아직 켜져 있네. 열어 본 사람, 너지."
const MOM_CALLED := "방금 윤재라는 사람이 전화했어. 서윤이 폰이 어디 있냐고 묻길래, 모른다고 했어."
const MOM_REPLIES := [{"label": "잘하셨어요. 문은 열지 마세요.", "answer": "그래. 서윤이한테 연락이 되면, 엄마가 걱정한다고 전해 줘."}]
const MORNING_WAIT := "아침인데, 창밖은 봤어?"


func _init() -> void:
	id = "addressee"
	save_name = "case.save"
	title = "수신인"
	blurb = "모르는 사람의 휴대폰이 도착했습니다. 긴급 연락처에는 당신의 주소가 적혀 있습니다."
	notice = "낯선 번호와 지켜보는 시선을 다룹니다."
	genre = "대조 추리"
	level = "입문"
	tags = ["주소", "낯선 연락"]
	price = "무료"
	clock = [27, 23, 17, 46]
	morning_clock = [28, 7, 12, 24]
	wallpaper = "wallpaper"

	owner = "한서윤"
	owner_short = "서윤"
	age = "만 25세"
	birthday = "2001년 3월 8일"
	passcode = "0308"
	passcode_hint = "의료 정보에 적힌 생일의 월과 일을 네 자리로 넣으면 됩니다."
	prologue = [
		{
			"scene": "hall",
			"title": "이 주소로 온 폰",
			"body": "12월 27일, 밤 11시.\n모르는 사람의 휴대폰이\n당신의 집 앞에 놓여 있습니다.\n\n의료 정보의 긴급 연락처에는\n이 주소가 적혀 있습니다.\n저장된 이름은 없습니다.",
		},
		{
			"scene": "wallpaper",
			"title": "기록부터 봐 달라는 메모",
			"body": "잠금은 생일의 월과 일로 열립니다.\n주인은 한서윤입니다.\n\n의료 정보에는 한 줄이 있습니다.\n이 폰을 열었다면, 기록부터 봐 주세요.\n\n열어 보지 말라는 부탁은\n아직 오지 않았습니다.",
		},
		{
			"scene": "door",
			"title": "문 앞에 남은 사진",
			"body": "알 수 없는 번호가\n문 앞 사진 두 장을 보내 두었습니다.\n사진 속 폰은 지금 당신 앞에 있는\n그 폰입니다.\n\n충전선은 같이 묶어 두었다고 합니다.\n꺼지면 안 된다고 합니다.",
		},
		{
			"scene": "window",
			"title": "누구한테도 말하지 마",
			"body": "윤재라는 사람이 곧 전화합니다.\n문 앞에 폰이 없다고 할 겁니다.\n누구한테도 말하지 말라고 할 겁니다.\n\n맞은편 302호 창에는\n아직 불이 켜져 있습니다.",
		},
		{
			"scene": "paper",
			"title": "전원을 끄지 말 것",
			"body": "남겨진 메모는 전원을 끄지 말라고 합니다.\n긴급 연락처를 이 주소로 바꿔 두었다고 합니다.\n\n누가 이 폰을 여기 두었는지,\n그리고 그 방에 누가 있었는지.\n기록은 당신이 맞춰 보면 됩니다.",
		},
	]
	medical_memo = "이 폰을 열었다면 기록부터 봐 주세요.\n생일은 잠금에 씁니다."
	emergency_name = "이 주소의 거주자"
	emergency_detail = "서울 마포구 성미산로 12, 302호"
	strangers = ["알 수 없음", emergency_name]
	contacts = [
		{"name": "엄마", "thread": "mom"},
		{"name": "윤재", "thread": "yunjae"},
		{"name": emergency_name, "rows": [{"title": "집", "sub": emergency_detail}, {"title": "추가한 날", "value": "12월 26일"}], "footer": "의료 정보의 긴급 연락처로 지정됨. 저장된 전화번호가 없습니다."},
	]

	first_thread = "unknown"
	first_text = FIRST_CONTACT
	caller = "윤재"
	call_lines = ["여보세요? 서윤이 맞지.", "…왜 말이 없어.", "문 앞에 있던 폰, 누가 가져갔어?", "누구한테도 말하지 마."]
	followup = {"thread": "yunjae", "accepted": "문 앞에 폰이 없어. 가져갔으면 답해. 누구한테도 말하지 마.", "declined": "왜 안 받아. 아직 집 앞이야."}
	missed = 4
	read_mail = ["studio", "keep"]

	moments = {
		"night": {"thread": "unknown", "question": "편지를 읽었구나. 문을 열 거야?", "replies": [
			{"label": "문을 열게요.", "answer": "현관 앞에 있을게. 문은 네가 열어.", "ending": "door"},
			{"label": "경찰에 알릴게요.", "answer": "그럼 그 폰은 네 손에서 떠난다. 기록도 같이.", "ending": "police"},
			{"label": "불은 켜 둘게요.", "answer": "문은 열지 마. 불만 남겨 둬.", "ending": "light", "last_word": LIGHT_TEXT},
		]},
		"morning": {"thread": "unknown", "question": "아침 사진을 봤지. 문을 열 거야?", "replies": [
			{"label": "문을 열게요.", "answer": "그럼 창밖은 보지 마.", "morning": "open"},
			{"label": "들어갔다는 기록을 봤어요.", "answer": "그럼 이제, 누가 그 방에 있었는지 알겠지.", "morning": "truth"},
			{"label": "불은 그대로 둘게요.", "answer": "그래. 꺼질 때까지 보고 있을게.", "morning": "stay"},
		]},
	}
	continues = "light"
	morning_photo_id = "p7"
	morning_messages = [
		{"thread": "yunjae", "text": "서윤이 아침에도 연락이 안 돼. 폰은 아직 거기 있어?"},
		{"thread": "unknown", "text": "아침이 됐네. 불은 아직 켜져 있지."},
	]

	mail_passcode = "0109"
	mail_home = "편지함"
	mail_sealed = "암호로 보호된 편지"
	mail_prompt = "이 편지는 잠겨 있습니다.\n네 자리 암호를 입력하세요."
	cloud_passcode = "1225"
	cloud_question = "이 주소에 처음 머문 날의 월과 일"
	cloud_status = "5GB 중 4.8GB 사용 · 마지막 백업 12월 27일 22:49"

	map = {
		"image": "city_map", "focus": "window", "route": ["hapjeong", "window", "last"], "status": "위치 서비스 꺼짐",
		"names": [["망원동", Vector2(0.10, 0.60)], ["합정동", Vector2(0.20, 0.13)], ["성산동", Vector2(0.80, 0.42)], ["성미산", Vector2(0.75, 0.2)], ["한강", Vector2(0.62, 0.93), Color("6b7f92")], ["성미산로", Vector2(0.655, 0.30), Color("9a7420"), 12]],
	}
	weather = {
		"place": "마포구", "now": "2°", "sky": "비 그친 뒤 흐림", "range": "최고 6°  최저 -1°", "note": "비는 22시 50분경 그쳤습니다.",
		"hours": [2, 2, 1, 1, 0, 0, -1, -1, 0, 1, 3, 4, 5, 6], "lows": [-1, -3, -5, -4, -2, 0], "highs": [6, 3, 2, 3, 5, 7], "clear_days": [2, 3],
	}
	memory = {"scene": "window", "over": "어젯밤까지", "title": "성미산로"}
	note_widget = {"title": "보내기 전에", "body": "전원을 끄지 말 것.\n긴급 연락처를 이 주소로 바꿔 두었다."}
	agenda = "오늘은 더 이상 일정 없음"
	camera = {"scene": "hall", "title": "현관", "caption": "방금 이 폰으로 찍은 현관."}
	first_shot = 1843
	wifi = {
		"name": "성미산로-302",
		"rows": [{"title": "성미산로-302", "sub": "마지막 연결 12월 27일 22:51"}, {"title": "자동 연결", "value": "켬"}, {"title": "처음 연결한 날", "value": "12월 25일"}],
		"footer": "이 네트워크의 암호가 이 휴대폰에 저장되어 있습니다.",
	}
	charged = "12월 27일 22:30까지"
	location = {"on": false, "rows": [{"title": "위치 서비스"}], "footer": "12월 27일 22:51 이후 꺼져 있습니다. 이전 기록은 지도에 남아 있습니다."}


	account = "seoyun.han@메일 · 클라우드"
	storage = "128GB 중 101GB 사용"
	extras = ["music", "health", "calendar", "news"]
	life = [
		{"id": "life_desk", "title": "책상", "scene": "life_sy_desk", "taken": "12월 24일 15:10", "place": "마포구", "file": "IMG_1788.JPG", "caption": "창가 책상. 커피와 스케치북."},
		{"id": "life_plant", "title": "창틀", "scene": "life_sy_plant", "taken": "12월 23일 16:42", "place": "마포구", "file": "IMG_1779.JPG", "caption": "비 오는 오후, 창틀의 화분."},
		{"id": "life_market", "title": "장보기", "scene": "life_sy_market", "taken": "12월 22일 19:05", "place": "마포구", "file": "IMG_1764.JPG", "caption": "귤과 우유. 영수증은 접어 두었다."},
		{"id": "life_shoes", "title": "현관", "scene": "life_sy_shoes", "taken": "12월 21일 08:18", "place": "마포구", "file": "IMG_1751.JPG", "caption": "출근 전에 벗어 둔 운동화."},
	]
	pockets = {
		"music": {"title": "음악", "now": "밤 버스", "detail": "일시 정지 · 어제 23:08", "elapsed": "1:12", "length": "3:48", "rows": [["작업실", "재생 목록 · 18곡"], ["비 오는 날", "재생 목록 · 11곡"], ["걸어갈 때", "재생 목록 · 7곡"]], "footer": "마지막 재생은 12월 26일 23:08입니다."},
		"health": {"title": "건강", "stats": [["걸음", "4,812"], ["수면", "5시간 12분"], ["평균 수면", "이번 주 6시간"]], "rows": [["이번 주", "걸음이 저녁에 몰려 있습니다"]], "footer": "건강 데이터는 이 휴대폰에만 있습니다."},
		"calendar": {"title": "캘린더", "rows": [["12월 24일", "작업실 마감"], ["12월 26일", "버스 · 마포"], ["12월 27일", "일정 없음"]], "footer": "오늘은 더 이상 일정이 없습니다."},
		"news": {"title": "뉴스", "rows": [["날씨", "마포구, 밤사이 흐리고 쌀쌀함"], ["지역", "성미산 일대 주말 시장 휴무"], ["지역", "망원시장 새벽 배송, 23일 지연 뒤 다시 정상"], ["문화", "연희동 소극장 연말 공연 매진"]], "footer": "관심 지역은 마포구입니다."},
	}


func new_run() -> CaseRuntime:
	return AddresseeRun.new()


func new_story() -> StoryDirector:
	return AddresseeStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "윤재", "body": "서윤아 전화 좀 받아. 집 앞이야?", "thread": "yunjae", "time": "23:16"},
		{"app": "phone", "title": "윤재", "body": "부재중 전화 (3)", "time": "23:16"},
		{"app": "messages", "title": "알 수 없음", "body": CABLE_TEXT, "thread": "unknown", "time": "22:54"},
	]


func threads() -> Array:
	return [
		{
			"id": "yunjae",
			"name": "윤재",
			"preview": "서윤아 전화 좀 받아. 집 앞이야?",
			"time": "23:16",
			"unread": true,
			"messages": [
				{"from": "them", "text": "오늘 말한 거, 아직 유효해?", "time": "21:04"},
				{"from": "me", "text": "응. 폰은 그 주소로 보낼게.", "time": "21:11"},
				{"from": "them", "text": "진짜 괜찮은 거야? 모르는 사람한테.", "time": "21:12"},
				{"from": "me", "text": "모르는 사람이면 긴급 연락처에 안 적었어.", "time": "21:18"},
				{"from": "them", "text": "서윤아 전화 좀 받아. 집 앞이야?", "time": "23:16"},
			],
			"replies": [
				{"label": "문 앞의 폰은 제가 가지고 있습니다.", "answer": "그럼 그대로 두고, 누구한테도 말하지 마. 내가 지금 갈게."},
				{"label": "누구세요?", "answer": "…서윤이 아니야? 이 번호 맞지?"},
			],
		},
		{
			"id": "mom",
			"name": "엄마",
			"preview": "밥은 먹었니. 전화해.",
			"time": "19:42",
			"unread": false,
			"messages": [
				{"from": "them", "text": "이번 주말에 올 거지?", "time": "18:10"},
				{"from": "me", "text": "이번엔 못 가. 미안.", "time": "18:22"},
				{"from": "them", "text": "밥은 먹었니. 전화해.", "time": "19:42"},
			],
			"replies": [
				{"label": "따님 폰이 이 주소에 있습니다.", "answer": "이 주소요? 서윤이가 그런 말은 안 했어요. 지금 어디예요?", "next": [
					{"label": "윤재 씨가 폰을 찾으러 온대요.", "answer": "윤재요? 서윤이는 그 사람한테 폰을 맡긴다고 하지 않았어요.", "mom_told": true},
				]},
			],
		},
		{
			"id": "unknown",
			"name": "알 수 없음",
			"preview": CABLE_TEXT,
			"time": "22:54",
			"unread": true,
			"messages": [
				{"from": "them", "text": "서윤아. 폰을 두고 가면, 주운 사람이 열어 볼 거야.", "time": "22:41"},
				{"from": "them", "text": "", "photo": 0, "time": "22:52"},
				{"from": "them", "text": "", "photo": 1, "time": "22:54"},
				{"from": "them", "text": CABLE_TEXT, "time": "22:54"},
			],
			"replies": [
				{"label": "누구세요?", "answer": "주인을 찾는 사람. 너는 주인이 아니지."},
				{"label": "잘못 보낸 것 같아요.", "answer": "주소는 맞는데. 302호."},
			],
		},
	]


func photos() -> Array:
	return [
		{"id": "p1", "title": "창밖", "scene": "window", "tone": Color(0.16, 0.22, 0.34), "taken": "12월 27일 22:48", "place": "마포구 성미산로", "file": "IMG_1842.JPG", "caption": "맞은편 건물, 302호 창에만 불이 켜져 있다."},
		{"id": "p4", "title": "메모 사진", "scene": "paper", "tone": Color(0.42, 0.36, 0.28), "taken": "12월 26일 18:05", "place": "위치 없음", "file": "IMG_1830.JPG", "caption": "전원을 끄지 말라는 손글씨. 긴급 연락처를 이 주소로 바꾸라는 문장."},
		{"id": "p5", "title": "버스 창", "scene": "bus", "tone": Color(0.18, 0.28, 0.32), "taken": "12월 26일 23:14", "place": "마포구", "file": "IMG_1831.JPG", "caption": "전날 밤, 마포 쪽 버스 창에 비친 얼굴."},
		{"id": "p6", "title": "빈 방", "scene": "room", "tone": Color(0.24, 0.22, 0.28), "taken": "12월 25일 01:09", "place": "위치 없음", "file": "IMG_1804.JPG", "caption": "불이 하나 남은 빈 방."},
	]


## Sent by the unknown number. The first was taken in the minute this phone reached the door,
## and the cable only appears in the second, so whoever took them also handled the phone.
func received_photos() -> Array:
	return [
		{"id": "p2", "title": "문 앞", "scene": "door", "taken": "12월 27일 22:51", "place": "성미산로 12", "file": "IMG_0417.JPG", "camera": "모델 12", "caption": "302호 문 앞에 놓인 이 폰. 찍은 건 다른 폰이다."},
		{"id": "p3", "title": "케이블", "scene": "cable", "taken": "12월 27일 22:53", "place": "성미산로 12", "file": "IMG_0418.JPG", "camera": "모델 12", "caption": "2분 뒤. 앞 사진에는 없던 케이블이 감겨 있다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "d1", "title": "안에서", "scene": "inside", "taken": "12월 25일 01:14", "place": "위치 없음", "file": "IMG_1805.JPG", "left": "27일", "caption": "302호 안에서 찍은 사진. 위치 정보는 지워져 있다."},
	]


func notes() -> Array:
	return [
		{
			"id": "n1",
			"title": "보내기 전에",
			"when": "12월 27일 21:40",
			"locked": false,
			"body": "전원을 끄지 말 것.\n긴급 연락처를 이 주소로 바꿔 두었다.\n내가 전화를 받지 않으면, 그 사람이 먼저 열어 볼 것이다.",
		},
		{
			"id": "n2",
			"title": "잠긴 메모",
			"when": "12월 27일 22:35",
			"locked": true,
			"body": "윤재에게는 말하지 말 것.\n302호의 불은 내가 켜 두고 나왔다.",
		},
		{
			"id": "n3",
			"title": "장보기",
			"when": "12월 26일 17:20",
			"locked": false,
			"body": "우유\n건전지\n충전 케이블 하나 더",
		},
	]


func calls() -> Array:
	return [
		{"name": "윤재", "kind": "부재중", "time": "23:16", "day": 27, "count": 3},
		{"name": "알 수 없음", "kind": "부재중", "time": "22:58", "day": 27, "count": 1},
		{"name": "엄마", "kind": "수신", "time": "19:40", "day": 27, "count": 1},
		{"name": "윤재", "kind": "발신", "time": "20:57", "day": 26, "count": 1},
	]


func places() -> Array:
	return [
		{
			"id": "studio",
			"name": "망원 작업실",
			"when": "12월 26일 18:02",
			"detail": "메모 사진과 가까운 시각. 작업실 앞.",
			"x": 0.22,
			"y": 0.72,
		},
		{
			"id": "hapjeong",
			"name": "합정",
			"when": "12월 27일 21:08",
			"detail": "윤재에게 문자를 보낸 뒤, 이동이 여기서 시작된다.",
			"x": 0.30,
			"y": 0.28,
		},
		{
			"id": "window",
			"name": "성미산로 맞은편",
			"when": "12월 27일 22:46",
			"detail": "약 4분 머물렀다. 창밖 사진과 같은 시각이다.",
			"x": 0.46,
			"y": 0.40,
		},
		{
			"id": "last",
			"name": "성미산로 12",
			"when": "12월 27일 22:51",
			"detail": "마지막 위치. 받은 문 앞 사진과 같은 시각이다. 이 뒤로 위치 서비스가 끊겼다.",
			"x": 0.62,
			"y": 0.56,
		},
		{
			"id": "night",
			"name": "성미산로 12",
			"when": "12월 25일 01:09",
			"detail": "46분 머물렀다. 3층 부근. 빈 방 사진과 같은 시각.",
			"x": 0.68,
			"y": 0.62,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "parcel",
			"from": "한빛택배",
			"subject": "배송 완료",
			"time": "12월 27일 16:20",
			"locked": false,
			"body": "망원 작업실 앞으로 상자가 도착했습니다.\n부재 시 문 앞에 두었습니다.",
		},
		{
			"id": "keep",
			"from": "서윤",
			"subject": "임시 보관",
			"time": "12월 26일 18:11",
			"locked": false,
			"body": "편지함은 그 방에 도착한 시각으로 잠가 두었다.\n사진은 위치를 남기지 않았다.",
		},
		{
			"id": "studio",
			"from": "망원 작업실",
			"subject": "이번 주 마감",
			"time": "12월 26일 11:04",
			"locked": false,
			"body": "금요일까지 수정본을 보내 주세요.\n연락이 없으면 다음 주로 넘깁니다.",
		},
		{
			"id": "draft",
			"to": "이 주소의 거주자",
			"from": "임시 보관",
			"subject": "이 주소의 거주자에게",
			"time": "12월 27일 22:30",
			"locked": true,
			"body": "이 주소의 거주자에게.\n\n폰을 끄지 말아 주세요.\n끄면, 위치를 잃은 사람이 마지막으로 켜져 있던 곳으로 옵니다.\n\n나는 그 집에 들어간 적이 없습니다. 창만 봤습니다.\n윤재에게는 말하지 마세요. 그는 폰을 찾으러 왔다고 할 겁니다.\n\n문을 열지 마세요.",
		},
	]


func cloud_files() -> Array:
	return [
		{
			"id": "note",
			"size": "텍스트 · 1KB",
			"title": "백업 메모",
			"locked": false,
			"body": "위치 기록은 지우지 말 것.\n보안 질문은 이 주소에 처음 머문 날이다.\n월과 일, 네 자리.",
		},
		{
			"id": "places",
			"size": "텍스트 · 4KB",
			"title": "위치 기록 사본",
			"locked": false,
			"body": "12월 25일 기록이 남아 있다.\n원본 사진은 최근 삭제된 항목으로 옮겨졌다.\n잠긴 백업을 열기 전에는 복구되지 않는다.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 3.1MB",
			"title": "삭제된 사진",
			"locked": true,
			"photo": "inside",
			"photo_name": "IMG_1805.JPG",
			"photo_facts": "12월 25일 01:14\n원본에서 삭제됨",
			"body": "복구된 기록\n\n12월 25일 01:09. 성미산로 12, 302호.\n불은 켜져 있었고, 안에는 사람이 없었다.\n나는 들어갔다.\n\n편지에는 창만 봤다고 적었다.\n그 사람이 문을 열게 하려면, 들어간 사실은 남겨 두면 안 된다.",
		},
	]


func morning_photo() -> Dictionary:
	return {
		"id": "p7",
		"title": "아침 창밖",
		"scene": "watch",
		"taken": "12월 28일 06:40",
		"place": "마포구 성미산로",
		"file": "IMG_1850.JPG",
		"caption": "맞은편에 사람이 서 있다. 302호 창의 불은 아직 켜져 있다.",
	}


func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "서윤",
		"subject": "아침에",
		"time": "12월 28일 06:52",
		"locked": false,
		"body": "윤재가 오면 문을 열지 마.\n그는 폰을 가지러 오는 게 아니야.\n창밖을 먼저 봐.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	## Sending one photo too early must not block the question once both have been seen.
	if tid == "unknown" and item in ["p2", "p3"] and run.get("saw_entrance") and run.get("saw_cable") and not run.get("sender_asked"):
		return {"answer": "폰이 놓이는 걸 본 사람. 25일에도 여기 있었어.", "asked_sender": true}
	if again:
		return {"answer": _again(tid)}
	if tid == "unknown" and item in ["p2", "p3"]:
		return {"answer": "한 장만 보고 뭘 안다는 거야."}
	var said := _said(tid, item)
	if said != "":
		return {"answer": said}
	return {"answer": _brush(tid)}


func _again(tid: String) -> String:
	match tid:
		"mom":
			return "아까 봤어. 서윤이는 괜찮은 거지?"
		"yunjae":
			return "아까 그거, 다시 보내지 마."
		_:
			return "그 기록은 아까 봤어."


func _brush(tid: String) -> String:
	match tid:
		"mom":
			return "서윤이 폰으로 왜 이런 걸 보내. 무슨 일이야?"
		"yunjae":
			return "서윤이 폰으로 왜 보내. 서윤이는 어디 있어."
		_:
			return "그건 네가 열어 본 거지. 서윤이는 아니야."


func _said(tid: String, item: String) -> String:
	var lines := {
		"yunjae": {
			"p1": "그 창은 서윤이 방이 아니야. 왜 그걸 찍어.",
			"p2": "그 사진, 나 그 시간에 거기 없었어. 누가 찍은 거야.",
			"p3": "그 사진, 나 그 시간에 거기 없었어. 누가 찍은 거야.",
			"p4": "전원을 끄지 말라고? 서윤이가 그렇게 썼어?",
			"p5": "그날 밤 서윤이 어디 있었어. 나는 연락이 안 됐어.",
			"p6": "그 방은 서윤이 작업실이 아니야. 어디를 찍은 거야.",
			"d1": "안에서 찍었다고? 서윤이는 그 집에 들어간 적 없다고 했어.",
			"note:n1": "긴급 연락처를 바꿨다고? 나한테는 그 주소로 보낸다고만 했어.",
			"note:n2": "불을 켜 두고 나갔다고? 서윤이는 어디 있어.",
			"mail:draft": "문을 열지 말라고? 그리고 나한테는 말하지 말라고?",
			"mail:keep": "편지함을 그 방에 도착한 시각으로 잠갔다고? 무슨 편지야.",
			"cloud:vault": "들어갔다고? 편지에는 창만 봤다고 했을 텐데.",
			"cloud:note": "처음 머문 날이요? 서윤이가 그 주소에 간 적이 있어?",
			"p7": "맞은편에 사람이 서 있었다고? 나는 문 앞에 있었어.",
		},
		"unknown": {
			"p1": "그 창, 아직 켜져 있지.",
			"p4": "전원을 끄지 마. 그 메모대로.",
			"p5": "버스 창에 비친 얼굴. 서윤이지.",
			"p6": "01:09. 그 방 불은 알고 있어.",
			"d1": "안에서 찍은 사진은 지웠을 텐데. 복구했구나.",
			"note:n1": "그 메모를 읽었구나. 끄지 마.",
			"note:n2": "그 메모는 윤재에게 보내지 마.",
			"mail:draft": "읽었으면 문을 열지 마.",
			"mail:keep": "편지함 암호는 그 방에 도착한 시각이야.",
			"cloud:note": "보안 질문은 네가 맞춰 봐. 서윤이는 답을 적어 두지 않았어.",
			"cloud:vault": "편지에는 창만 봤다고 적혀 있지. 기록은 다르고.",
			"p7": "아침 창밖. 이제 누가 서 있었는지 알겠지.",
		},
		"mom": {
			"p1": "서윤이 창밖이니? 그 애는 지금 어디 있어.",
			"p6": "이 방은 어디야. 서윤이 작업실이 아닌데.",
			"d1": "이 방이 어디야. 서윤이가 여기 들어갔어?",
			"note:n2": "윤재에게 말하지 말라고? 무슨 일이야.",
			"mail:draft": "서윤이가 이런 편지를 남겼어? 문을 열지 말라니.",
			"cloud:vault": "들어갔다고? 서윤이가 그런 말을 한 적이 없는데.",
			"p7": "창밖에 사람이 서 있어? 문을 열면 안 되겠구나.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"door":
			return {
				"title": "열린 문",
				"body": "윤재가 돌아왔습니다. 그는 폰을 가져가며, 아무에게도 말하지 말라고 다시 말합니다.\n\n문이 닫힌 뒤 복도의 불은 꺼져 있습니다. 그 집에 들어간 적이 없다는 편지는, 01:09의 위치 기록과 맞지 않습니다.",
			}
		"police":
			return {
				"title": "넘겨진 폰",
				"body": "다음 날 아침, 경찰이 폰을 가져갑니다.\n\n의료 정보를 다시 열자 긴급 연락처 칸은 비어 있습니다. 누가 그 칸을 지웠는지는 통화 기록에 남아 있지 않습니다.",
			}
		"light":
			return {
				"title": "켜 둔 불",
				"body": "문은 열리지 않았습니다. 새벽, 알 수 없는 번호가 한 줄을 남깁니다.\n\n아직 켜져 있네. 그 집에 있는 사람은 그대로 두자.\n\n01:09의 위치 기록은 지워지지 않은 채 남아 있습니다.",
			}
		"open":
			return {
				"title": "아침의 문",
				"body": "문을 열자 윤재가 서 있습니다. 그는 폰을 받아 들고, 창밖은 보지 않습니다.\n\n맞은편에 서 있던 사람은 그사이 자리를 비웠습니다.",
			}
		"truth":
			return {
				"title": "다음 날",
				"body": "한서윤은 12월 25일 새벽에 302호에 들어갔습니다. 창만 봤다는 편지는, 그 사실을 숨기려고 쓰였습니다.\n\n수신인을 이 주소의 거주자로 적은 이유는, 그 방에 남은 사람이 먼저 폰을 열게 하기 위해서였습니다.",
			}
		"stay":
			return {
				"title": "켜 둔 아침",
				"body": "문은 열리지 않았습니다. 302호의 불은 아침에도 켜져 있습니다.\n\n맞은편의 사람은, 불이 꺼질 때까지 자리를 뜨지 않았습니다.",
			}
		_:
			return {
				"title": "그날 밤",
				"body": "한서윤의 폰은 아직 켜져 있습니다.\n수신인은 이 주소의 거주자입니다.\n불을 끄지 말라는 말이\n이 집을 가리키고 있습니다.",
			}
