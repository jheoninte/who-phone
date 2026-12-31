class_name RoomCase
extends CaseFile
## Case 3, "객실 614": a guest checked out at dusk, his phone is back on the front desk,
## and a woman in the lobby says she is his wife. The phone says otherwise.

const COMING := "호텔 앞으로 갈게요. 그 여자한테 폰을 주지 마세요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 호텔 앞으로 갈게요."
const LOBBY_PHOTO := 0
const HERE := "호텔 앞이에요. 로비로 들어갈게요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"label": "숨긴 사진을 보고 연락드릴게요.", "answer": "그 사진까지 봤으면 그 여자한테는 주지 마세요.", "waits": 3},
	{"label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 612호 이야기는 제가 할게요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 호텔 앞에서 기다릴게요."
const SECOND_CALL := ["저 소영이에요.", "정후 씨 폰, 아직 프런트에 있죠.", "로비의 여자는 정후 씨 아내가 아니에요."]
const SECOND_DECLINED := "안 받으셔도 돼요. 저 소영이에요. 로비의 여자는 정후 씨 아내가 아니에요. 저는 아직 호텔 앞에 있어요."
const SECOND_CUT := "끊으셨네요. 저 소영이에요. 로비의 여자는 정후 씨 아내가 아니에요. 폰은 그 여자한테 주지 마세요."
const SECOND_TAKEN := "정후 씨가 아니네요. 그 폰은 그 여자한테 주지 마세요."
const WIFE_WAIT := "아직이에요? 로비에서 기다리고 있어요."
const WIFE_WAIT_READ := "읽고 계신 거 알아요. 그 사진, 소영이 보기 전에 폰을 내려보내 주세요."
const HIDDEN_ASK := "폰 열었어요? 숨긴 앨범은 보지 마세요."
const MORNING_PUSH := "아침이에요. 612호는 비어 있었나요. 그 사진은요."


func _init() -> void:
	id = "room"
	save_name = "case_room.save"
	title = "객실 614"
	blurb = "당신은 호텔 야간 프런트입니다. 저녁에 퇴실한 손님의 폰이 다시 놓여 있고, 아내라는 사람이 열어 보지 말라고 합니다."
	notice = "불륜과 사칭을 다룹니다."
	genre = "심리 누아르"
	level = "보통"
	tags = ["불륜", "호텔"]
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
			"title": "잔이 두 개인 바",
			"body": "저장되지 않은 번호가 문자를 보냅니다.\n614호는 비어 있어야 하고,\n로비의 여자는 아내가 아니라고 합니다.\n\n정후 씨는 저녁에 집에 갔다가\n다시 호텔로 왔다고 합니다.",
		},
		{
			"scene": "room_hall",
			"title": "숨겨 둔 앨범",
			"body": "채원은 폰을 열지 말라고 합니다.\n다른 번호는 숨긴 사진과\n612호를 보라고 합니다.\n\n누구에게 줄지는\n사진과 두 사람의 문자를 본 뒤에 정하면 됩니다.",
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
	first_text = "614호는 비어 있어야 합니다. 로비의 여자는 정후 씨 아내가 아니에요. 숨긴 사진을 보세요."
	caller = "채원"
	call_lines = ["여보세요, 프런트죠?", "정후 폰이에요. 제가 가지러 갈게요.", "열어 보지는 마시고요. 숨긴 앨범도요.", "저는 로비에 있을게요."]
	followup = {
		"thread": "wife",
		"accepted": "통화 고마워요. 폰은 열지 말고 프런트에 둬 주세요. 제가 다시 내려갈게요.",
		"declined": "전화를 안 받으시네요. 정후 폰, 열지 말고 내려보내 주세요. 로비에 있을게요.",
		"cut": "전화가 끊겼네요. 정후 폰은 제가 가지러 갈게요. 열어 보지 말고 프런트에 둬 주세요. 로비에 있을게요.",
	}
	missed = 4
	read_mail = ["folio", "bar"]

	moments = {
		"night": {"thread": "unknown", "question": "그 메일까지 봤으면, 폰을 누구에게 줄 건가요?", "replies": [
			{"label": "채원 씨에게 드릴게요.", "answer": "그 여자는 아내가 아니에요. 그래도 주시겠다는 거죠.", "ending": "room_wife"},
			{"label": "소영 씨에게 드릴게요.", "answer": "고마워요. 로비에서 받을게요.", "ending": "room_hold"},
			{"label": "소영에게 초안을 보낼게요.", "answer": "그 메일이 지금 왔어요. 제가 직접 읽을게요.", "ending": "room_send"},
			{"label": "아침까지 보관하겠습니다.", "answer": "그럼 저는 호텔 앞에서 기다릴게요.", "ending": "room_keep"},
		]},
		"morning": {"thread": "unknown", "question": "아침이 됐네요. 그 폰, 누구에게 줄 건가요?", "replies": [
			{"label": "한소영 씨에게 드릴게요.", "answer": "고마워요. 사진은 제가 볼게요.", "morning": "room_morning_wife"},
			{"label": "먼저 온 분께 드릴게요.", "answer": "채원 씨요? 그 사진은 그 사람만 보겠네요.", "morning": "room_morning_first"},
			{"label": "경찰에 직접 낼게요.", "answer": "그렇게 해 주세요. 저도 가서 말할게요.", "morning": "room_morning_police"},
		]},
	}
	continues = "room_keep"
	continue_label = "아침까지 보관하기"
	morning_photo_id = "morning612"
	morning_messages = [
		{"thread": "wife", "text": "아침이에요. 그 사진, 아직 폰에 있죠. 폰은요?"},
		{"thread": "unknown", "text": "경찰이 오기 전에, 그 폰을 다시 생각해 주세요."},
	]

	mail_passcode = "0612"
	mail_home = "메일"
	mail_sealed = "암호로 보호된 메모"
	mail_prompt = "이 메일은 잠겨 있습니다.\n오늘 밤의 방 번호, 네 자리를 입력하세요."
	cloud_passcode = "2306"
	cloud_question = "614호 침대 사진의 촬영 시각"
	cloud_status = "5GB 중 2.6GB 사용 · 마지막 백업 12월 18일 23:08"

	map = {
		"image": "room_map", "focus": "hotel", "route": ["home", "hotel", "bar"], "status": "위치 서비스 켜짐",
		"names": [["성수", Vector2(0.28, 0.30)], ["서울숲", Vector2(0.70, 0.30)], ["한강", Vector2(0.52, 0.86), Color("6b7f92")], ["호텔", Vector2(0.58, 0.36), Color("8d4b3a"), 12]],
	}
	weather = {
		"place": "성동구", "now": "1°", "sky": "비", "range": "최고 4°  최저 -1°", "note": "새벽까지 비가 이어집니다.",
		"hours": [1, 1, 0, 0, 0, -1, -1, 0, 1, 2, 3, 3, 4, 4], "lows": [-1, -2, 0, 1, -1, 0], "highs": [4, 3, 5, 6, 4, 3], "clear_days": [2, 4],
	}
	memory = {"scene": "life_dh_coffee", "over": "12월 17일", "title": "아침 커피"}
	note_widget = {"title": "귀가", "body": "소영에게는 집에 가는 중이라고 했다.\n집 앞에서 차를 돌렸다."}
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
		{"id": "life_face", "title": "정후", "scene": "room_face", "taken": "12월 17일 19:40", "place": "성동구", "file": "IMG_0718.JPG", "caption": "카페 테이블에 앉은 배정후. 남색 니트를 입고 종이컵을 두 손으로 감싸고 있다."},
		{"id": "life_coffee", "title": "커피", "scene": "life_dh_coffee", "taken": "12월 17일 09:12", "place": "성동구", "file": "IMG_0712.JPG", "caption": "테이블 위의 커피와 접어 둔 영수증."},
		{"id": "life_jacket", "title": "의자", "scene": "life_dh_jacket", "taken": "12월 16일 22:40", "place": "위치 없음", "file": "IMG_0698.JPG", "caption": "의자에 걸쳐 둔 재킷과 시계."},
		{"id": "life_desk", "title": "책상", "scene": "life_dh_desk", "taken": "12월 15일 17:28", "place": "강남구", "file": "IMG_0681.JPG", "caption": "퇴근 전의 책상."},
	]
	pockets = {
		"bank": {"title": "은행", "balance": "1,284,500원", "account": "주거래 · 급여", "rows": [["12월 18일", "호텔 바 · 채원 카드"], ["12월 17일", "커피 · 4,800원"], ["12월 16일", "교통 · 1,550원"], ["12월 15일", "점심 · 9,000원"]], "footer": "오늘 밤 바 계산만 다른 사람 카드로 되어 있습니다."},
		"news": {"title": "뉴스", "rows": [["날씨", "성동구, 밤사이 약한 비"], ["교통", "성수 일대 저녁 도로 정체"], ["경제", "연말 성과급 지급 일정 앞당겨"]], "footer": "관심 지역은 성동구입니다."},
		"calendar": {"title": "캘린더", "rows": [["12월 18일", "614호 퇴실"], ["12월 18일", "저녁 귀가"], ["12월 19일", "오전 출근"]], "footer": "퇴실 뒤의 일정은 호텔이 아닙니다."},
		"transit": {"title": "교통", "balance": "18,600원", "detail": "최근 사용 · 성수", "rows": [["12월 18일", "성수 · 지하철 17:40"], ["12월 17일", "성수 · 지하철"], ["12월 16일", "강남 · 버스"]], "footer": "퇴실한 18:02 뒤에는 교통카드 기록이 없습니다."},
	}


func new_run() -> CaseRuntime:
	return RoomRun.new()


func new_story() -> StoryDirector:
	return RoomStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "성수 호텔", "body": "614호 모바일 퇴실이 18:02에 완료되었습니다.", "thread": "hotel", "time": "18:02"},
		{"app": "phone", "title": "채원", "body": "부재중 전화 (4)", "time": "23:38"},
		{"app": "messages", "title": "채원", "body": "정후야 나 로비야. 폰 가지러 왔어. 열지 마.", "thread": "wife", "time": "23:34"},
	]


func threads() -> Array:
	return [
		{
			"id": "wife",
			"name": "채원",
			"preview": "정후야 나 로비야. 폰 가지러 왔어. 열지 마.",
			"time": "23:34",
			"day": 18,
			"unread": true,
			"messages": [
				{"from": "them", "text": "다음엔 612호로 와. 614호보다 창이 넓고 조용하더라.", "time": "22:18", "day": 15},
				{"from": "me", "text": "알았어. 근데 저번에 침대에서 찍은 건 지우는 게 맞지 않아?", "time": "22:21", "day": 15},
				{"from": "them", "text": "내가 그거까지 지우면 너한테 남는 게 뭐야. 침대에서 찍은 건 숨겨. 소영이 앨범 보면 끝이야.", "time": "22:22", "day": 15},
				{"from": "them", "text": "설마 아직 기본 사진함에 둔 건 아니지?", "time": "22:24", "day": 15},
				{"from": "me", "text": "숨긴 항목에 옮겨 뒀어. 걱정 마.", "time": "22:26", "day": 15},
				{"from": "them", "text": "아내한테는 출장이라고 했지?", "time": "23:02", "day": 17},
				{"from": "me", "text": "어. 내일 밤에 다 정리할 거야. 너한테도, 소영이한테도 더는 거짓말하기 싫어.", "time": "23:05", "day": 17},
				{"from": "them", "text": "정리라니, 말할 수 있으면 해 봐. 나도 내일 호텔 갈 거니까.", "time": "23:07", "day": 17},
				{"from": "them", "text": "612호로 잡았어. 아까 614호 키 안 냈지? 거기 짐 두고 와.", "time": "21:50", "day": 18},
				{"from": "them", "text": "밑에 바에 먼저 내려가 있을게. 10분 뒤에 와.", "time": "21:52", "day": 18},
				{"from": "me", "text": "응. 곧 내려갈게. 오늘로 끝내자, 채원아.", "time": "21:54", "day": 18},
				{"from": "them", "text": "표정 풀고 내려와. 여기 사람 많아.", "time": "21:55", "day": 18},
				{"from": "them", "text": "아까 잠깐 나간 거 맞지? 문 열려 있어서 놀랐잖아.", "time": "22:56", "day": 18},
				{"from": "them", "text": "말 꺼내려면 확실하게 꺼내. 아까처럼 얼버무리지 말고.", "time": "22:58", "day": 18},
				{"from": "them", "text": "왜 방에서 나와서 안 들어가. 소영한테 뭘 보냈어?", "time": "23:12", "day": 18},
				{"from": "them", "text": "대답해 정후야. 그 사진 아직 폰에 있어?", "time": "23:14", "day": 18},
				{"from": "them", "text": "설마 진짜 다 보낸 거야? 612호 문 닫고 그냥 간 거야?", "time": "23:19", "day": 18},
				{"from": "them", "text": "정후야 나 로비야. 폰 가지러 왔어. 열지 마.", "time": "23:34", "day": 18},
			],
			"replies": [
				{"label": "폰을 보관 중입니다.", "answer": "고마워요. 열어 보지는 말아 주세요. 제가 로비에서 기다릴게요.", "stays": true},
				{"label": "정후 씨는 저녁에 퇴실하셨어요.", "answer": "퇴실이요? 그 사람은 아직 방에 있는데요. 폰만 가지러 온 거예요.", "stays": true},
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
				{"from": "them", "text": "배정후 님, 614호 모바일 퇴실이 18:02에 완료되었습니다. 카드키는 아직 반납되지 않았습니다.", "time": "18:02", "day": 18},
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
				{"from": "them", "text": "614호는 비어 있어야 합니다. 로비의 여자는 정후 씨 아내가 아니에요. 정후 씨는 저녁에 집에 갔다가 다시 나왔어요. 숨긴 사진을 보세요.", "time": "23:40", "day": 18},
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
		{"id": "bar", "title": "바", "scene": "room_bar", "taken": "12월 18일 22:14", "place": "성동구 성수동", "file": "IMG_0761.JPG", "caption": "바 테이블. 와인 잔이 두 개 있고, 영수증과 카드 전표가 놓여 있다. 사람은 없다."},
		{"id": "hall", "title": "6층 복도", "scene": "room_hall", "taken": "12월 18일 22:51", "place": "성동구 성수동", "file": "IMG_0764.JPG", "caption": "왼쪽 문에 612, 오른쪽 문에 614가 보인다. 두 문 모두 닫혀 있다."},
		{"id": "bed", "title": "614호", "scene": "room_bed", "taken": "12월 18일 23:06", "place": "성동구 성수동", "file": "IMG_0768.JPG", "caption": "이불이 흐트러진 침대. 왼쪽 베개 위에 검은 휴대전화가 놓여 있다. 창밖은 밤이고, 사람은 없다."},
	]


func hidden_photos() -> Array:
	return [
		{"id": "pairbar", "title": "바의 두 사람", "scene": "room_pair_bar", "taken": "12월 12일 21:26", "place": "성동구 성수동", "file": "IMG_0648.JPG", "caption": "호텔 바. 배정후와 문채원이 와인 잔을 들고 카메라를 본다."},
		{"id": "chaewon", "title": "채원", "scene": "room_chaewon", "taken": "12월 12일 21:08", "place": "성동구 성수동", "file": "IMG_0644.JPG", "caption": "베이지 가디건을 입은 문채원이 안락의자에 앉아 카메라를 본다. 앞 탁자에 머그잔이 있다."},
		{"id": "bedface", "title": "침대", "scene": "room_bed_face", "taken": "12월 16일 23:18", "place": "위치 없음", "file": "IMG_0662.JPG", "caption": "호텔 침대에 앉은 문채원. 베이지 가디건과 옅은 상의, 밝은 바지를 입고 카메라를 본다."},
		{"id": "bedside", "title": "창가", "scene": "room_bed_side", "taken": "12월 16일 23:22", "place": "위치 없음", "file": "IMG_0663.JPG", "caption": "침대 끝에 앉은 문채원이 창밖을 본다. 베이지 가디건을 입었고, 창밖은 밤이다."},
		{"id": "bedwide", "title": "객실", "scene": "room_bed_window", "taken": "12월 16일 23:26", "place": "위치 없음", "file": "IMG_0664.JPG", "caption": "호텔 침대 전체. 문채원이 베이지 가디건을 입고 침대 위에 앉아 있다. 오른쪽 창에는 빗물이 있고, 창밖은 밤 도시다."},
		{"id": "slipface", "title": "슬립", "scene": "room_slip_face", "taken": "12월 16일 23:31", "place": "위치 없음", "file": "IMG_0655.JPG", "caption": "호텔 침대에 앉은 여자. 검은 슬립을 입고 카메라를 본다. 창밖은 밤이다."},
		{"id": "slipside", "title": "슬립 옆모습", "scene": "room_slip_side", "taken": "12월 16일 23:34", "place": "위치 없음", "file": "IMG_0656.JPG", "caption": "침대 끝에 앉은 여자의 옆모습. 검은 슬립을 입고 창밖을 본다."},
		{"id": "slipwindow", "title": "창가의 슬립", "scene": "room_slip_window", "taken": "12월 16일 23:37", "place": "위치 없음", "file": "IMG_0657.JPG", "caption": "비 오는 창 앞 침대. 검은 슬립을 입은 여자가 창을 본다."},
		{"id": "slipsit", "title": "기대 앉은 여자", "scene": "room_slip_sit", "taken": "12월 16일 23:40", "place": "위치 없음", "file": "IMG_0658.JPG", "caption": "침대에 기대 앉은 여자. 검은 슬립을 입고 카메라를 본다. 창밖은 비 오는 밤이다."},
	]


func received_photos() -> Array:
	return [
		{"id": "lobby", "title": "로비", "scene": "room_lobby", "taken": "", "place": "위치 없음", "file": "IMG_2204.JPG", "camera": "모델 15", "caption": "저장되지 않은 번호가 보낸 사진. 아직 호텔 로비다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "door612", "title": "612호", "scene": "room_door612", "taken": "12월 18일 23:10", "place": "위치 없음", "file": "IMG_0769.JPG", "left": "29일", "caption": "문에 612가 붙어 있다. 문은 닫혀 있다."},
		{"id": "pairdel", "title": "거울", "scene": "room_pair_del", "taken": "12월 18일 23:09", "place": "위치 없음", "file": "IMG_0770.JPG", "left": "29일", "caption": "거울에 배정후와 문채원이 비친다. 정후는 남색 니트, 채원은 베이지 가디건이다. 뒤에는 침대와 여행 가방이 있다."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "오늘",
			"when": "12월 18일 22:58",
			"locked": true,
			"body": "18:02에 퇴실했다. 키는 내지 않았다.\n19:16에 소영에게 집에 가는 중이고 배터리가 없다고 했다.\n실제로는 집 앞에서 차를 돌렸고, 폰은 계속 켜져 있었다.\n채원과의 사진은 숨긴 앨범에 있다.\n소영에게 보낼 말은 메일에 적어 두고, 아직 보내지 않았다.",
		},
		{
			"id": "trip",
			"title": "귀가",
			"when": "12월 18일 18:20",
			"locked": false,
			"body": "소영에게는 집에 가는 중이라고 했다.\n19:16에도 이 폰으로 문자를 보냈다.\n위치는 19:22에 집 앞에 찍힌다.",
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
			"subject": "소영에게",
			"time": "12월 18일 23:04",
			"locked": true,
			"body": "소영아, 미안해.\n\n아까 일곱 시쯤 집 앞까지 갔었어. 차를 세워 두고 삼 분 동안 엘리베이터 쪽만 보다가, 그 문을 열고 들어가 너랑 저녁을 먹을 자신이 없어서 차를 돌렸어.\n\n출장은 거짓말이었어. 614호는 내 이름으로 잡았던 방이고, 오늘 밤 612호는 문채원이 잡은 방이야.\n\n오늘로 끝내고 너한테 전부 말하려 했어. 그런데 채원이가 침대에서 찍은 사진을 쥐고 있어서, 내 입으로 말할 용기가 안 나더라.\n\n614호에 폰을 두고 갈게. 숨긴 앨범도, 이 메일도 지우지 않았어.\n네가 먼저 찾든, 걔가 먼저 찾아서 지우든, 이제 다 끝났으면 좋겠어.\n\n정말 미안해, 소영아.",
		},
		{
			"id": "folio",
			"from": "성수 호텔",
			"subject": "퇴실 안내",
			"time": "12월 18일 18:02",
			"locked": false,
			"body": "배정후 님, 614호 모바일 퇴실이 18:02에 완료되었습니다.\n카드키는 반납되지 않은 상태입니다.\n반납함은 프런트에 있습니다.",
		},
		{
			"id": "stay612",
			"from": "성수 호텔",
			"subject": "612호 예약",
			"time": "12월 18일 21:41",
			"locked": false,
			"body": "문채원 님, 612호 예약이 확인되었습니다.\n체크인 12월 18일 21:50.\n보조 키 1매, 배정후 님 수령 예정.",
		},
		{
			"id": "bar",
			"from": "호텔 바",
			"subject": "이용 영수증",
			"time": "12월 18일 22:14",
			"locked": false,
			"body": "이용 일시 2026년 12월 18일 22:14\n하우스 레드 와인 2잔\n결제 금액 38,000원\n결제자 문채원\n카드 끝자리 4921",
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
			"body": "보안 질문: 614호 침대 사진의 촬영 시각.\n숨긴 앨범은 이 백업에 따로 남아 있다.",
		},
		{
			"id": "log",
			"size": "텍스트 · 2KB",
			"title": "오늘 밤",
			"locked": false,
			"body": "18:02 614호 퇴실. 카드키는 반납하지 않음.\n19:16 배터리 68%. 소영에게는 곧 꺼진다고 함.\n19:22 집 앞. 3분 뒤 호텔로 복귀.\n22:14 호텔 바.\n23:06 614호 침대.\n23:10 612호 문 사진을 지움.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 1.8MB",
			"title": "숨긴 앨범",
			"locked": true,
			"photo": "room_bed_face",
			"photo_name": "IMG_0662.JPG",
			"photo_facts": "12월 16일 23:18\n숨긴 항목에 있음",
			"body": "숨긴 앨범의 여자는 문채원이다.\n614호는 내 이름이고, 612호는 오늘 채원 이름으로 잡혀 있다.\n\n로비에서 아내라고 말한 사람은 소영이 아니다.\n소영에게 보낼 말은 아직 보내지 않았다.",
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
		"body": "614호는 12월 18일 18:02에 모바일 퇴실 처리되었고, 카드키는 반납되지 않았습니다.\n23:06에 그 카드키로 614호가 다시 열렸습니다. 배정후 님의 퇴실은 취소되지 않았습니다.\n\n612호는 문채원 님 예약이었고, 아침 점검 때 문이 조금 열려 있었습니다.\n같은 폰의 위치는 19:22에 집 앞에 찍혔다가 다시 호텔로 돌아왔습니다. 19:16 기록의 배터리는 68%였습니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["bedface", "bedside", "bedwide", "slipface", "slipside", "slipwindow", "slipsit", "chaewon", "pairbar", "pairdel", "mail:stay612", "mail:sealed"] and tid == "wife":
		reply["wife_saw_photo"] = true
	if item == "bar" and tid == "wife":
		reply["wife_saw_bar"] = true
	if item in ["bedface", "bedside", "bedwide", "slipface", "slipside", "slipwindow", "slipsit", "door612", "pairdel", "note:leave", "mail:sealed"] and tid in ["seoha", "unknown"]:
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
			"bar": "잔이 두 개네요. 같이 마신 건 맞아요. 그게 무슨 문제예요.",
			"hall": "복도 사진이네요. 612호는 왜 같이 찍혀 있어요.",
			"bed": "침대가 왜 저래요. 방에 누가 있었어요?",
			"chaewon": "그 사진, 어디서 꺼냈어요. 숨긴 앨범이죠. 소영이 보기 전에 폰을 주세요.",
			"pairbar": "우리 사진이네요. 아내라고 한 건, 폰을 받으려고 한 말이에요.",
			"bedface": "그 사진은 안 돼요. 소영이 보면 끝나요. 폰을 지금 주세요.",
			"bedside": "창가 사진까지 봤어요? 그 앨범은 닫아 주세요.",
			"bedwide": "그 방이 어디인지 말하지 마세요. 폰을 주세요.",
			"slipface": "그 사진도 앨범에 있어요. 닫아 주세요. 폰을 주세요.",
			"slipside": "옆모습까지 봤어요? 그 앨범은 닫아 주세요.",
			"slipwindow": "창이랑 침대까지 봤군요. 그 사진은 보내지 마세요.",
			"slipsit": "그 옷차림 사진은 소영이 보면 안 돼요. 폰을 지금 주세요.",
			"door612": "612호가 뭐예요. 제 방이 아니에요.",
			"pairdel": "그 거울 사진은 지운 줄 알았어요. 소영한테는 보내지 마세요.",
			"note:leave": "소영에게 말하려 했다고요. 그래서 그 메일을 찾으려는 거예요?",
			"note:trip": "집에 가는 중이었다고요? 위치는 다시 호텔이었는데요.",
			"mail:sealed": "그 메일, 보냈어요? 소영한테 갔으면 말해 줘요.",
			"mail:stay612": "제 이름이 왜 거기 있어요. 그 메일은 닫아 주세요.",
			"mail:bar": "제 카드로 계산됐네요. 같이 마신 건 맞아요.",
			"cloud:vault": "숨긴 앨범 백업까지 열었어요? 폰을 주세요.",
			"lobby": "이 사진, 누가 로비에서 찍은 거예요?",
			"life_face": "정후 사진이네요. 그 사람은 방에 있어요.",
		},
		"seoha": {
			"bar": "퇴실하고 바에 다시 갔네요. 저한테는 집에 온다고 했어요.",
			"bed": "퇴실한 방이 왜 저렇게 되어 있어요. 정후 씨는 집에 있었어요.",
			"chaewon": "이 사람이 로비에 있는 사람이죠. 제 남편 폰에 왜 이 사진이 있어요.",
			"pairbar": "정후 씨랑 이 여자가 같이 있네요. 출장이라고 했는데요.",
			"bedface": "이 사진을 숨겨 뒀군요. 그 폰은 저한테 주세요.",
			"bedside": "창가에 이 여자가 있네요. 출장이라고 했는데요.",
			"bedwide": "같은 호텔 방 같아요. 정후 씨는 집에 온다고 했어요.",
			"slipface": "검은 옷을 입은 여자가 있네요. 이 사람은 누구예요.",
			"slipside": "창가에 이 여자가 있네요. 출장이라고 했는데요.",
			"slipwindow": "같은 호텔 방의 다른 사진 같아요. 그 폰은 저한테 주세요.",
			"slipsit": "이 사진도 숨겨 뒀군요. 정후 씨 폰에 왜 있어요.",
			"door612": "그 문 사진은 정후 씨가 지운 거예요. 방에 누가 있었는지 알 것 같아요.",
			"pairdel": "거울에 정후 씨와 이 여자가 같이 있네요. 그 폰은 저한테 주세요.",
			"note:leave": "집에 가는 중이라더니, 집 앞에서 돌아섰군요.",
			"note:trip": "19:16에도 이 폰으로 문자를 보냈네요. 배터리가 없다는 말은 거짓말이에요.",
			"mail:sealed": "보내려다 만 말이네요. 그 폰은 저한테 주세요.",
			"mail:stay612": "612호가 문채원 이름이에요. 그 여자는 아내가 아니에요.",
			"cloud:vault": "숨긴 사진의 이름이 문채원이네요. 저는 그 이름을 오늘 처음 들었어요.",
			"folio": "퇴실 안내네요. 정후 씨는 저녁에 집에 온다고 했어요.",
		},
		"unknown": {
			"bar": "퇴실 뒤에 찍힌 사진이에요. 정후 씨는 그때 집에 있었어요.",
			"bed": "23:06이면 퇴실 뒤예요. 그 방에 있던 사람은 정후 씨가 아니에요.",
			"chaewon": "그 여자가 로비에 있어요. 숨긴 앨범에 있었죠.",
			"pairbar": "정후 씨와 저 여자가 같이 있네요. 이제 아시겠죠.",
			"bedface": "침대 사진까지 숨겨 뒀어요. 읽었으면 저한테 주세요.",
			"bedside": "창가 사진의 여자도 로비에 있는 그 사람이에요.",
			"bedwide": "침대와 창이 오늘 밤 사진과 같아요. 그 방에 있던 사람은 정후 씨가 아니에요.",
			"slipface": "이 사진도 숨긴 앨범에 있었어요. 읽었으면 저한테 주세요.",
			"slipside": "창가 사진이 또 있어요. 그 폰은 저한테 주세요.",
			"slipwindow": "비 오는 창과 침대가 같이 찍혀 있어요. 그 방에 있던 사람은 정후 씨가 아니에요.",
			"slipsit": "침대 사진이 더 있어요. 폰은 로비의 여자보다 제가 먼저 받아야 해요.",
			"door612": "그 문 사진은 지워져 있었어요. 이제 봤으면 저한테 주세요.",
			"pairdel": "거울 사진까지 지워져 있었어요. 두 사람이 같이 있었어요.",
			"note:leave": "배터리 이야기와 집 앞 위치가 맞지 않죠.",
			"mail:sealed": "읽었으면 알잖아요. 그 폰은 로비의 여자보다 제가 먼저 받아야 해요.",
			"mail:stay612": "612호 예약자가 문채원이에요. 로비의 그 여자예요.",
			"cloud:vault": "숨긴 앨범의 여자가 문채원이에요. 저는 그 이름을 오늘 처음 들었어요.",
			"note:trip": "집에 들른 기록 뒤에 폰이 다시 호텔에 있으면, 정후 씨는 밤에 돌아온 거예요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"room_wife":
			return {
				"title": "공범의 침묵",
				"body": "문채원은 폰을 받아 들고 그 자리에서 잠금을 풀었습니다. 암호는 묻지 않았습니다.\n\n그녀는 숨긴 앨범과 소영에게 보내려던 초안을 지웠습니다. 잠시 뒤 한소영이 로비에 들어와 남편 폰을 물었고, 프런트에는 들어온 분실물이 없다고 답했습니다.\n\n불륜은 덮였지만, 소영은 위치가 호텔에 남아 있다는 말을 남기고 빗속으로 돌아갔습니다.",
			}
		"room_hold":
			return {
				"title": "로비의 대면",
				"body": "한소영이 로비에 들어왔을 때 문채원은 아직 프런트 앞에 서 있었습니다. 소영은 채원의 이름을 불렀고, 두 사람은 소리를 높이지 않았습니다.\n\n소영은 폰을 받아 숨긴 앨범을 열었습니다. 정후의 이름은, 침대 사진을 본 뒤에야 나왔습니다.\n\n두 사람은 612호로 올라갔습니다. 당신은 그 밤의 기록을 건넨 사람입니다.",
			}
		"room_send":
			return {
				"title": "대신 누른 전송",
				"body": "정후가 보내지 못한 초안을 한소영에게 보냈습니다. 로비에 들어선 소영의 폰에서 메일 알림이 울렸습니다.\n\n소영은 화면을 읽은 뒤 채원을 보았습니다. 변명은 정후에게 하라고 했고, 폰은 자신이 가져가겠다고 했습니다.\n\n채원은 그 자리에 남아 있다가 엘리베이터 쪽으로 걸어갔습니다. 정후가 차마 누르지 못한 전송은, 이제 소영의 메일에 남아 있습니다.",
			}
		"room_keep":
			return {
				"title": "프런트의 보관함",
				"body": "폰을 보관함에 넣었습니다. 채원은 로비 의자에 앉은 채로 아침을 기다린다고 했습니다.\n\n6층 복도에서는, 새벽까지 문 닫히는 소리가 한 번 났습니다. 숨긴 사진과 보내지 않은 메일은, 아직 아침까지 이 폰 안에 있습니다.",
			}
		"room_morning_wife":
			return {
				"title": "아침의 아내",
				"body": "한소영은 아침에도 호텔 앞에 있었습니다. 폰을 건네자 그녀는 숨긴 앨범을 먼저 열었습니다. 정후의 이름은, 침대 사진을 본 뒤에야 불렀습니다.\n\n보내려다 만 메일은 아직 보내지 않은 상태였습니다. 배정후는 전날 밤 폰을 두고 호텔을 나온 뒤, 돌아오지 않았습니다.",
			}
		"room_morning_first":
			return {
				"title": "먼저 기다린 여자",
				"body": "문채원은 아침에도 로비에 있었습니다. 폰을 건네자 그녀는 숨긴 앨범부터 확인했습니다. 아내라는 말은 다시 하지 않았습니다.\n\n한소영은 신분증을 내밀고도 그 사진을 보지 못했습니다. 배정후의 폰은, 기록에 적힌 아내가 아니라 먼저 기다린 사람에게 갔습니다.",
			}
		_:
			return {
				"title": "아침의 기록",
				"body": "폰은 채원도, 한소영도 아닌 경찰에게 넘어갔습니다. 숨긴 앨범에는 배정후와 문채원의 사진이 남아 있었고, 소영에게 보내려던 메일은 아직 보내지 않은 상태였습니다.\n\n614호는 18:02에 퇴실 처리되었고 카드키는 반납되지 않았습니다. 23:06에 그 키로 다시 열렸고, 612호는 문채원 이름으로 잡혀 있었습니다. 아침의 612호 문은 조금 열린 채였습니다.\n\n당신이 밤에 본 숨긴 사진과 지워진 문 사진이, 키 기록 옆에 남습니다.",
			}
