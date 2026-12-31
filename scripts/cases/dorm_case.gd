class_name DormCase
extends CaseFile
## Case 4, "기숙사 518": a student's phone is on the shared kitchen counter,
## a curfew check-in is already filed, and a store receipt is eighteen minutes later.

const COMING := "당직실로 갈게요. 그 폰으로 점호를 다시 올리면 안 돼요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 당직실로 갈게요."
const LOBBY_PHOTO := 0
const HERE := "당직실 앞이에요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"label": "영수증 시각을 보고 연락드릴게요.", "answer": "그 시각까지 봤으면 수아 씨한테는 주지 마세요.", "waits": 3},
	{"label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 점호 사진은 제가 설명할게요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 계단 아래에서 기다릴게요."
const SECOND_CALL := ["저 새봄 엄마예요.", "새봄이 폰, 아직 당직실에 있죠.", "1시 10분 문자는 우리 애가 보낸 게 아니에요."]
const SECOND_DECLINED := "안 받으셔도 돼요. 저 새봄 엄마예요. 1시 10분 문자는 우리 애가 보낸 게 아니에요. 저는 아직 생활관 앞에 있어요."
const SECOND_CUT := "끊으셨네요. 저 새봄 엄마예요. 1시 10분 문자는 우리 애가 보낸 게 아니에요. 폰은 수아 씨한테 주지 마세요."
const SECOND_TAKEN := "새봄이가 아니네요. 그 폰은 수아 씨한테 주지 마세요."
const MATE_WAIT := "아직이에요? 로비에서 기다리고 있어요."
const MATE_WAIT_READ := "읽고 계신 거 알아요. 새봄이 폰만 내려보내 주세요."
const MORNING_PUSH := "아침이에요. 옥상 문은 보셨나요. 그 폰은요."


func _init() -> void:
	id = "dorm"
	save_name = "case_dorm.save"
	title = "기숙사 518"
	blurb = "당신은 생활관 야간 당직입니다. 점호가 끝난 뒤 주방에 남은 폰을 두고, 룸메이트와 보호자가 서로 다른 말을 합니다."
	notice = "실종과 대리 점호를 다룹니다."
	genre = "폐쇄 공간"
	level = "보통"
	tags = ["실종", "대리 점호"]
	price = "₩5,500"
	prologue = [
		{
			"scene": "dorm_office",
			"title": "이미 올라온 점호",
			"body": "12월 22일, 새벽 1시 28분.\n당신은 생활관의 야간 당직입니다.\n\n518호 윤새봄 씨의 입실 확인은\n00:54에 올라와 있습니다.\n본인은 당직실에 오지 않았습니다.",
		},
		{
			"scene": "dorm_kitchen",
			"title": "조리대에 남은 폰",
			"body": "공용 주방 조리대에\n휴대폰과 식은 컵이 남아 있습니다.\n잠금 화면에는 알림이 두 개 있습니다.\n\n입실 확인은 00:54.\n편의점 영수증은 01:12.",
		},
		{
			"scene": "dorm_door518",
			"title": "같은 방의 수아",
			"body": "배수아 씨가 당직실에 와 있습니다.\n새봄 씨는 샤워 중이고,\n폰만 가지러 왔다고 합니다.\n열어 보지는 말라고 합니다.",
		},
		{
			"scene": "dorm_wallpaper",
			"title": "점호 뒤의 영수증",
			"body": "저장되지 않은 번호가 문자를 보냅니다.\n점호 뒤에 편의점 영수증이 찍혔다면,\n새봄 씨는 방에서 잔 것이 아니라고 합니다.\n\n1시 10분에 온 잘게라는 문자도\n딸의 말투가 아니라고 합니다.",
		},
		{
			"scene": "dorm_hall",
			"title": "복도에 남은 이어폰",
			"body": "수아는 같은 방 사람이라고 합니다.\n다른 번호는 점호와 영수증의 사이를 보라고 합니다.\n실종 신고는 아직입니다.\n\n누구에게 줄지는\n그 열여덟 분을 본 뒤에 정하면 됩니다.",
		},
	]
	clock = [22, 1, 28, 36]
	morning_clock = [23, 7, 12, 28]
	wallpaper = "dorm_wallpaper"
	home_dim = 0.22

	owner = "윤새봄"
	owner_short = "새봄"
	age = "만 20세"
	birthday = "2006년 5월 2일"
	passcode = "0018"
	passcode_hint = "의료 정보를 보세요. 생일, 518호, 책상 시계는 암호가 아닙니다. 잠금 화면의 입실 확인과 영수증 사이가 몇 분인지 세고, 네 자리로 넣습니다."
	medical_memo = "수아는 내 생일과 518호를 압니다.\n책상 시계도 암호가 아닙니다.\n암호는 잠금 화면의 입실 확인과 영수증 사이의 분입니다.\n몇 분인지를 네 자리로 씁니다."
	emergency_name = "어머니"
	emergency_detail = "윤미경 · 휴대전화"
	strangers = ["저장되지 않은 번호"]
	contacts = [
		{"name": "수아", "thread": "mate"},
		{"name": "엄마", "thread": "minjae"},
	]
	call_results = {"수아": "통화 중", "엄마": "응답 없음", "저장되지 않은 번호": "통화 중"}

	first_thread = "unknown"
	first_text = "점호는 00:54인데 영수증은 01:12예요. 그 사이 열여덟 분을 보세요."
	caller = "수아"
	call_lines = ["여보세요, 당직실이죠?", "새봄이가 샤워 중이라서요. 폰은 제가 가져갈게요.", "열어 보지는 말아 주세요.", "저는 로비에 있을게요."]
	followup = {
		"thread": "mate",
		"accepted": "통화 고마워요. 점호는 제가 확인할게요. 폰은 당직실에 둬 주세요.",
		"declined": "전화를 안 받으시네요. 새봄이는 샤워 중이에요. 폰은 기록보다 먼저 내려보내 주세요. 로비에 있을게요.",
		"cut": "전화가 끊겼네요. 새봄이는 샤워 중이라 폰은 제가 가져갈게요. 열어 보지 말고 당직실에 둬 주세요. 로비에 있을게요.",
	}
	missed = 3
	read_mail = ["curfew", "store"]

	moments = {
		"night": {"thread": "mate", "question": "새봄이 폰, 이제 받을 수 있을까요?", "replies": [
			{"label": "룸메이트분께 드릴게요.", "answer": "고마워요. 나머지는 제가 볼게요.", "ending": "dorm_mate"},
			{"label": "경찰에 맡기겠습니다.", "answer": "같은 방인데 왜 경찰이에요.", "ending": "dorm_police"},
			{"label": "아침까지 보관하겠습니다.", "answer": "그럼 저는 로비에서 기다릴게요.", "ending": "dorm_keep"},
		]},
		"morning": {"thread": "unknown", "question": "아침이 됐네요. 그 폰, 누구에게 줄 건가요?", "replies": [
			{"label": "룸메이트분께 드릴게요.", "answer": "그럼 그 기록은 룸메이트만 보겠네요.", "morning": "dorm_morning_mate"},
			{"label": "먼저 온 분께 드릴게요.", "answer": "고마워요. 로비로 갈게요.", "morning": "dorm_morning_first"},
			{"label": "경찰에 직접 낼게요.", "answer": "그렇게 해 주세요. 저도 가서 말할게요.", "morning": "dorm_morning_police"},
		]},
	}
	continues = "dorm_keep"
	continue_label = "아침까지 보관하기"
	morning_photo_id = "morningroof"
	morning_messages = [
		{"thread": "mate", "text": "아침이에요. 새봄이는 아직 샤워했다고만 하면 돼요. 폰은요?"},
		{"thread": "unknown", "text": "경찰이 오기 전에, 그 폰을 다시 생각해 주세요."},
	]

	mail_passcode = "0124"
	mail_home = "메일"
	mail_sealed = "암호로 보호된 메모"
	mail_prompt = "이 메일은 잠겨 있습니다.\n공동 주방 사진의 촬영 시각, 네 자리를 입력하세요."
	cloud_passcode = "0119"
	cloud_question = "삭제된 옥상 사진의 촬영 시각"
	cloud_status = "5GB 중 1.9GB 사용 · 마지막 백업 12월 22일 01:16"

	map = {
		"image": "dorm_map", "focus": "dorm", "route": ["store", "dorm", "station"], "status": "위치 서비스 켜짐",
		"names": [["생활관", Vector2(0.34, 0.28)], ["편의점", Vector2(0.72, 0.46)], ["캠퍼스", Vector2(0.52, 0.78), Color("6b7f92")], ["당직실", Vector2(0.40, 0.34), Color("8d4b3a"), 12]],
	}
	weather = {
		"place": "관악구", "now": "2°", "sky": "비", "range": "최고 5°  최저 0°", "note": "새벽까지 비가 이어집니다.",
		"hours": [2, 2, 1, 1, 1, 0, 0, 1, 2, 3, 4, 4, 5, 5], "lows": [0, -1, 1, 2, 0, 1], "highs": [5, 4, 6, 7, 5, 4], "clear_days": [3, 5],
	}
	memory = {"scene": "dorm_hall", "over": "오늘 밤", "title": "5층"}
	note_widget = {"title": "점호", "body": "수아에게는 먼저 들어가 있으라고 했다.\n점호 사진은 복도에서 찍는다."}
	agenda = "오전 수업 10:00"
	camera = {"scene": "dorm_office", "title": "당직실", "caption": "방금 이 폰으로 찍은 생활관 당직실."}
	first_shot = 540
	wifi = {
		"name": "DORM_5F",
		"rows": [{"title": "DORM_5F", "sub": "마지막 연결 12월 22일 01:16"}, {"title": "자동 연결", "value": "켬"}, {"title": "STORE_FRONT", "value": "저장 안 됨"}],
		"footer": "입실 확인 뒤에도 이 폰은 생활관 와이파이에서 한동안 끊어졌습니다.",
	}
	charged = "12월 22일 01:10까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 찾기", "value": "켬"}], "footer": "입실 확인 뒤 위치는 편의점 쪽으로 한 번 벗어났다가 생활관으로 돌아왔습니다."}
	account = "saebom.yoon@메일 · 클라우드"
	storage = "128GB 중 72GB 사용"
	extras = ["music", "calendar", "delivery", "health"]
	life = [
		{"id": "life_notes", "title": "노트", "scene": "life_sr_notes", "taken": "12월 20일 16:22", "place": "관악구", "file": "IMG_0477.JPG", "caption": "덮어 둔 노트와 형광펜."},
		{"id": "life_snack", "title": "책상", "scene": "life_sr_snack", "taken": "12월 19일 23:48", "place": "관악구", "file": "IMG_0460.JPG", "caption": "기숙사 책상의 과자와 생수."},
		{"id": "life_campus", "title": "캠퍼스", "scene": "life_sr_campus", "taken": "12월 18일 16:55", "place": "관악구", "file": "IMG_0442.JPG", "caption": "수업이 끝난 뒤의 캠퍼스 길."},
		{"id": "life_card", "title": "식당", "scene": "life_sr_card", "taken": "12월 17일 12:08", "place": "관악구", "file": "IMG_0429.JPG", "caption": "다 먹은 그릇과 구겨 둔 냅킨."},
	]
	pockets = {
		"music": {"title": "음악", "now": "통학", "detail": "일시 정지 · 00:41", "elapsed": "2:06", "length": "3:21", "rows": [["과제할 때", "재생 목록 · 24곡"], ["잠들기 전", "재생 목록 · 9곡"], ["도서관", "재생 목록 · 16곡"]], "footer": "마지막 재생은 12월 22일 00:41입니다."},
		"calendar": {"title": "캘린더", "rows": [["12월 18일", "과제 제출"], ["12월 22일", "입실 확인"], ["12월 23일", "오전 수업"]], "footer": "오늘 밤 일정은 외출이 아니라 점호입니다."},
		"delivery": {"title": "배달", "address": "기본 주소 · 생활관 정문", "rows": [["12월 20일", "떡볶이 · 배달 완료"], ["12월 17일", "치킨 · 배달 완료"], ["12월 14일", "편의점 · 배달 완료"]], "footer": "기숙사 앞에서는 정문 수령으로 되어 있습니다."},
		"health": {"title": "건강", "stats": [["걸음", "3,408"], ["수면", "기록 없음"], ["평균 수면", "이번 주 5시간"]], "rows": [["오늘 밤", "00:58 뒤로 걸음이 늘지 않습니다"], ["이번 주", "걸음은 캠퍼스와 생활관 사이에 몰려 있습니다"]], "footer": "01:12 영수증과 00:58에 멈춘 걸음이 맞지 않습니다."},
	}


func new_run() -> CaseRuntime:
	return DormRun.new()


func new_story() -> StoryDirector:
	return DormStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "생활관", "body": "윤새봄 님, 입실 확인이 00:54에 접수되었습니다.", "thread": "dorm", "time": "00:54"},
		{"app": "messages", "title": "편의점", "body": "생활관 앞 편의점 영수증. 계산 시각 01:12.", "thread": "store", "time": "01:12"},
		{"app": "phone", "title": "수아", "body": "부재중 전화 (3)", "time": "1:25"},
		{"app": "messages", "title": "수아", "body": "새봄아 폰 어디 있어. 점호는 내가 볼게.", "thread": "mate", "time": "1:20"},
	]


func threads() -> Array:
	return [
		{
			"id": "mate",
			"name": "수아",
			"preview": "새봄아 폰 어디 있어. 점호는 내가 볼게.",
			"time": "1:20",
			"day": 22,
			"unread": true,
			"messages": [
				{"from": "them", "text": "점호 사진, 복도에서 같이 찍을까.", "time": "00:41", "day": 22},
				{"from": "me", "text": "내가 찍을게. 너는 방에 있어.", "time": "00:46", "day": 22},
				{"from": "them", "text": "걸음이 안 늘어. 폰은 어디 둔 거야.", "time": "1:08", "day": 22},
				{"from": "me", "text": "주방에 두고 나왔어. 점호는 다시 올리지 마.", "time": "1:14", "day": 22},
				{"from": "them", "text": "새봄아 폰 어디 있어. 점호는 내가 볼게.", "time": "1:20", "day": 22},
			],
			"replies": [
				{"label": "새봄 씨 폰을 보관 중입니다.", "answer": "고마워요. 열어 보지는 말아 주세요. 제가 로비에서 기다릴게요.", "stays": true},
				{"label": "입실 확인 뒤에 영수증이 있어요.", "answer": "영수증이요? 새봄이는 샤워 중이고, 폰만 있으면 돼요.", "stays": true},
			],
		},
		{
			"id": "minjae",
			"name": "엄마",
			"preview": "들어갔으면 잔다고만 해. 내일 아침에 전화할게.",
			"time": "22:44",
			"day": 21,
			"unread": true,
			"messages": [
				{"from": "them", "text": "기숙사 들어갔어?", "time": "22:30", "day": 21},
				{"from": "me", "text": "아직. 편의점 들렀다가 들어갈게.", "time": "22:36", "day": 21},
				{"from": "them", "text": "들어갔으면 잔다고만 해. 내일 아침에 전화할게.", "time": "22:44", "day": 21},
				{"from": "me", "text": "들어왔어. 잘게.", "time": "1:10", "day": 22},
			],
			"replies": [
				{"label": "새봄 씨 폰을 보관 중입니다.", "answer": "1시 10분 문자는 새봄이 말투가 아니에요. 그 폰, 수아 씨한테 주지 마세요. 제가 생활관으로 갈게요.", "stays": true},
			],
		},
		{
			"id": "dorm",
			"name": "생활관",
			"preview": "윤새봄 님, 입실 확인이 00:54에 접수되었습니다.",
			"time": "00:54",
			"day": 22,
			"unread": false,
			"messages": [
				{"from": "them", "text": "윤새봄 님, 입실 확인이 00:54에 접수되었습니다. 확인 사진은 5층 복도입니다.", "time": "00:54", "day": 22},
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
				{"from": "them", "text": "생활관 앞 편의점 영수증이 도착했습니다. 생수 1, 계산 시각 01:12.", "time": "01:12", "day": 22},
			],
			"replies": [],
		},
		{
			"id": "unknown",
			"name": "저장되지 않은 번호",
			"preview": "점호는 00:54인데 영수증은 01:12예요.",
			"time": "1:26",
			"day": 22,
			"unread": true,
			"messages": [
				{"from": "them", "text": "점호는 00:54인데 영수증은 01:12예요. 그 사이 열여덟 분을 보세요. 그 폰을 수아 씨한테 주지 마세요.", "time": "1:26", "day": 22},
			],
			"replies": [
				{"label": "누구세요?", "answer": "새봄이 엄마예요. 1시 10분에 온 잘게라는 문자는 우리 애가 보낸 게 아니에요.", "named": true, "stays": true},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "수아", "kind": "부재중", "time": "1:25", "day": 22, "count": 3},
		{"name": "엄마", "kind": "부재중", "time": "1:14", "day": 22, "count": 2},
		{"name": "수아", "kind": "수신", "time": "00:41", "day": 22, "count": 1},
	]


func photos() -> Array:
	return [
		{"id": "hall", "title": "5층 복도", "scene": "dorm_hall", "taken": "12월 22일 00:54", "place": "관악구", "file": "IMG_0508.JPG", "caption": "입실 확인에 올라간 사진. 복도 바닥에 흰 이어폰이 떨어져 있다. 촬영은 00:54."},
		{"id": "receipt", "title": "편의점 영수증", "scene": "dorm_receipt", "taken": "12월 22일 01:12", "place": "관악구", "file": "IMG_0511.JPG", "caption": "생활관 앞 편의점. 생수 한 병. 영수증에 적힌 시각은 01:12. 입실 확인보다 늦다."},
		{"id": "kitchen", "title": "공동 주방", "scene": "dorm_kitchen", "taken": "12월 22일 01:24", "place": "관악구", "file": "IMG_0515.JPG", "caption": "이 폰이 조리대에 놓여 있다. 같은 폰으로 찍힌 사진이다. 옆의 컵은 식어 있다."},
	]


func received_photos() -> Array:
	return [
		{"id": "lobby", "title": "로비", "scene": "dorm_office", "taken": "", "place": "위치 없음", "file": "IMG_2208.JPG", "camera": "모델 15", "caption": "저장되지 않은 번호가 보낸 사진. 아직 당직실 앞이다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "roof", "title": "옥상 문", "scene": "dorm_roof", "taken": "12월 22일 01:19", "place": "위치 없음", "file": "IMG_0517.JPG", "left": "29일", "caption": "점호 사진이 아니다. 01:19에 찍힌 옥상 문이다. 문은 닫혀 있고, 바닥은 젖어 있다."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "오늘",
			"when": "12월 22일 01:08",
			"locked": true,
			"body": "점호는 00:54에 올렸다. 그 뒤에 편의점에 간다.\n폰을 주방에 두면 수아가 가져갈 것이다.\n걸음이 멈춘 뒤에 찍힌 영수증은, 내가 방에서 잔 증거가 아니다.",
		},
		{
			"id": "study",
			"title": "점호",
			"when": "12월 21일 21:05",
			"locked": false,
			"body": "수아에게는 먼저 들어가 있으라고 했다.\n흰 이어폰은 수아 것이다. 나는 쓰지 않는다.\n엄마에게는 들어가면 잔다고만 하면 된다.",
		},
	]


func places() -> Array:
	return [
		{
			"id": "dorm",
			"name": "생활관",
			"when": "12월 22일 01:16",
			"detail": "마지막 위치. 입실 확인 뒤 한 번 벗어났다가 돌아왔다. 층은 남지 않는다.",
			"x": 0.36,
			"y": 0.32,
		},
		{
			"id": "store",
			"name": "편의점",
			"when": "12월 22일 01:12",
			"detail": "입실 확인 00:54보다 늦은 위치. 영수증 시각과 같다. 3분 머물렀다.",
			"x": 0.70,
			"y": 0.48,
		},
		{
			"id": "station",
			"name": "서울대입구역",
			"when": "12월 21일 22:48",
			"detail": "전날 밤 위치. 오늘 새벽의 영수증과는 다른 방문이다.",
			"x": 0.58,
			"y": 0.70,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "sealed",
			"from": "윤새봄",
			"subject": "나가기 전에",
			"time": "12월 22일 01:08",
			"locked": true,
			"body": "이 메일을 열었다면, 나는 방에 없고 폰만 주방에 남아 있는 것이다.\n\n00:54에 복도 사진을 점호로 올렸다. 그 사진의 이어폰은 내 것이 아니다.\n01:12에 편의점에서 물을 살 것이다. 그 시각에 걸음이 멈춰 있으면, 폰을 들고 나간 사람은 따로 있다.\n\n수아가 점호를 대신 올리겠다고 한 적은 있어도, 나는 부탁하지 않았다.",
		},
		{
			"id": "curfew",
			"from": "생활관",
			"subject": "점호 안내",
			"time": "12월 21일 18:02",
			"locked": false,
			"body": "윤새봄 님, 오늘 밤 입실 확인은 01:00 전까지입니다.\n확인 사진은 본인 휴대전화로 올려 주세요.\n다른 사람이 대신 올리면 결석으로 처리될 수 있습니다.",
		},
		{
			"id": "store",
			"from": "생활관 앞 편의점",
			"subject": "구매 영수증",
			"time": "12월 22일 01:12",
			"locked": false,
			"body": "생수 1\n계산 시각 01:12\n카드 끝자리 518.",
		},
		{
			"id": "class",
			"from": "학과 사무실",
			"subject": "내일 수업",
			"time": "12월 21일 17:40",
			"locked": false,
			"body": "12월 22일 10시 수업 자료입니다.\n오늘 밤 보충 수업은 없습니다.",
		},
	]


func cloud_files() -> Array:
	return [
		{
			"id": "share",
			"size": "텍스트 · 1KB",
			"title": "백업 안내",
			"locked": false,
			"body": "보안 질문: 삭제된 옥상 사진의 촬영 시각.\n시와 분, 네 자리.",
		},
		{
			"id": "log",
			"size": "텍스트 · 2KB",
			"title": "오늘 밤",
			"locked": false,
			"body": "00:54 5층 복도 사진이 점호로 올라감.\n00:58 걸음이 멈춤.\n01:10 엄마에게 잘게.\n01:12 편의점 영수증.\n01:19 옥상 문.\n01:24 주방에 폰이 찍힘.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 1.4MB",
			"title": "대신 올린 점호",
			"locked": true,
			"photo": "dorm_roof",
			"photo_name": "IMG_0517.JPG",
			"photo_facts": "12월 22일 01:19\n원본에서 삭제됨",
			"body": "00:54 복도 사진은 수아의 다른 휴대전화로 먼저 찍혀 있었다.\n그 사진이 이 폰으로 옮겨진 시각은 00:53이다.\n\n01:10에 엄마에게 간 잘게라는 문자와 01:12 영수증은, 걸음이 멈춘 뒤에 이 폰에서 나갔다.\n01:19 옥상 문 사진은 그 기록을 남긴 사람이 지운 것이다.",
		},
	]


func morning_photo() -> Dictionary:
	return {
		"id": "morningroof",
		"title": "아침의 옥상",
		"scene": "dorm_morning",
		"taken": "12월 23일 07:04",
		"place": "관악구",
		"file": "IMG_0530.JPG",
		"caption": "옥상 문이 열려 있다. 바닥은 젖어 있고, 사람은 없다.",
	}


func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "생활관",
		"subject": "점호 재확인",
		"time": "12월 23일 06:48",
		"locked": false,
		"body": "윤새봄 님의 12월 22일 입실 확인은 00:54에 접수되었으나, 건강 앱의 걸음은 00:58 뒤로 늘지 않았습니다.\n같은 폰의 위치는 01:12에 생활관 앞 편의점에 있었습니다.\n확인 사진의 원본은 같은 방 배수아 님의 휴대전화 앨범에도 있습니다.\n\n새봄 님은 아침까지 518호에서 확인되지 않았습니다.\n아침 점검 때 옥상 문이 열려 있었고, 옥상은 비어 있었습니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["roof", "cloud:vault", "mail:sealed", "hall", "note:study"] and tid == "mate":
		reply["mate_saw_roof"] = true
	if item == "receipt" and tid == "mate":
		reply["mate_saw_receipt"] = true
	if item in ["roof", "note:leave", "hall", "receipt"] and tid in ["minjae", "unknown"]:
		reply["asked_roof"] = true
	return reply


func _again(tid: String) -> String:
	match tid:
		"mate":
			return "아까 봤어요. 폰은 언제 받을 수 있어요?"
		_:
			return "그건 아까 봤어요. 폰 이야기부터 해요."


func _brush(tid: String) -> String:
	match tid:
		"mate":
			return "그런 건 나중에 볼게요. 폰부터 내려보내 주세요."
		"minjae":
			return "그 기록은 수아 씨한테 보여 주지 마세요."
		_:
			return "그런 걸 왜 보내요. 폰만 주세요."


func _said(tid: String, item: String) -> String:
	var lines := {
		"mate": {
			"receipt": "01:12요? 그때 새봄이는 방에 있었어요. 영수증은 누가 찍은 거예요?",
			"hall": "그 복도 사진은 점호용이에요. 이어폰은 제가 떨어뜨린 거예요.",
			"kitchen": "주방에 폰만 있다고요? 샤워 끝나고 가지러 간다고 했어요.",
			"roof": "옥상이요? 새봄이가 왜 그 문을 찍어요.",
			"note:leave": "편의점에 간다고요? 저한테는 그런 말 없었어요.",
			"note:study": "이어폰이 제 거라뇨. 점호 사진은 새봄이가 올린 거예요.",
			"mail:sealed": "걸음이 멈췄다니요. 새봄이는 방에 있어요.",
			"cloud:vault": "제 폰 앨범에 같은 사진이 있다니, 그건 제가 찍어 준 거예요.",
			"lobby": "이 사진, 누가 당직실 앞에서 찍은 거예요?",
		},
		"minjae": {
			"receipt": "01:12 편의점이요? 그 2분 전에 잘게라는 문자가 왔어요. 우리 애는 그때 자고 있어야 해요.",
			"hall": "00:54 복도 사진이요? 바닥에 있는 이어폰은 새봄이 것이 아니에요.",
			"kitchen": "주방에 폰이 있었다니. 우리 애는 어디 있어요.",
			"roof": "옥상 문이요? 새봄이는 옥상에 갈 아이가 아니에요.",
			"note:leave": "점호 뒤에 편의점에 간다고 적어 뒀군요. 저한테는 잔다고 했어요.",
			"mail:sealed": "걸음이 멈춘 뒤의 영수증이라면, 그 폰은 수아 씨한테 주면 안 돼요.",
			"cloud:vault": "1시 10분 문자는 새봄이 말투가 아니에요. 이제 아시겠죠.",
			"store": "영수증 시각이 점호보다 늦네요.",
		},
		"unknown": {
			"receipt": "그 영수증은 점호보다 열여덟 분 늦어요. 방에서 잔 기록이 아니에요.",
			"hall": "그 점호 사진의 이어폰은 새봄이 것이 아니에요.",
			"kitchen": "01:24에 폰이 스스로를 찍었으면, 그 전에 나간 문자는 다른 사람이 보낸 거예요.",
			"roof": "옥상 문 사진은 지워져 있었어요. 이제 봤으면 저한테 주세요.",
			"note:leave": "점호 뒤에 나가려 한 이유를 이제 아시겠죠.",
			"mail:sealed": "읽었으면 알잖아요. 그 폰은 수아보다 제가 먼저 봐야 해요.",
			"cloud:vault": "수아 앨범에 같은 사진이 있다면, 대신 올린 점호예요.",
			"note:study": "흰 이어폰은 수아 것이라고 적혀 있네요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"dorm_mate":
			return {
				"title": "로비의 룸메이트",
				"body": "배수아는 폰을 받아 들고 그 자리에서 잠금을 풀었습니다. 암호는 묻지 않았습니다.\n\n그녀는 복도 사진보다 01:12 영수증을 먼저 열었습니다. 새봄이 샤워 중이라는 말은, 영수증을 닫은 뒤에야 했습니다.\n\n윤새봄의 걸음은 00:58에 멈춰 있었고, 영수증은 그 뒤에 찍혀 있었습니다. 룸메이트가 먼저 본 열여덟 분은, 이제 룸메이트의 설명이 됩니다.",
			}
		"dorm_police":
			return {
				"title": "맡긴 폰",
				"body": "경찰이 도착했을 때 로비에는 수아만 남아 있었습니다. 저장되지 않은 번호는 꺼져 있었습니다.\n\n접수 기록에는 습득물, 휴대전화 1대라고 적혔습니다.\n\n518호의 입실 확인은 00:54에 남아 있었지만, 편의점 영수증은 01:12였습니다. 수아는 엘리베이터보다 당직실 기록 화면 쪽을 보고 있었습니다.",
			}
		"dorm_keep":
			return {
				"title": "당직실의 보관함",
				"body": "폰을 보관함에 넣었습니다. 수아는 로비 의자에 앉은 채로 아침을 기다린다고 했습니다.\n\n5층에서는, 새벽까지 샤워실 물소리가 나지 않았습니다. 00:54와 01:12 사이에 누가 그 폰을 들고 나갔는지는, 아직 아침 기록에만 있습니다.",
			}
		"dorm_morning_mate":
			return {
				"title": "아침의 룸메이트",
				"body": "배수아는 아침에도 로비에 있었습니다. 폰을 건네자 그녀는 점호 사진이라는 말을 먼저 찾았습니다. 새봄의 이름은, 그다음에야 불렀습니다.\n\n윤새봄은 518호에 없었습니다. 같은 복도 사진은 수아의 휴대전화에도 남아 있었고, 옥상 문은 열린 채였습니다.",
			}
		"dorm_morning_first":
			return {
				"title": "먼저 온 어머니",
				"body": "저장되지 않은 번호의 사람은 신분증을 내밀었습니다. 이름은 윤미경이었습니다. 긴급 연락처에 적힌 어머니와 같은 이름이었습니다.\n\n수아는 그 신분증을 보고도 자리를 뜨지 않았습니다. 윤새봄은 아직 생활관으로 돌아오지 않았고, 아침 옥상은 비어 있었습니다.",
			}
		_:
			return {
				"title": "아침의 기록",
				"body": "폰은 수아도, 윤미경도 아닌 경찰에게 넘어갔습니다. 입실 확인은 00:54에 올라와 있었지만, 걸음은 00:58에 멈췄고, 영수증은 01:12에 찍혀 있었습니다.\n\n같은 복도 사진은 배수아의 휴대전화에도 있었습니다. 아침의 옥상 문은 열린 채였고, 윤새봄은 방에 없었습니다.\n\n당신이 밤에 본 점호 사진과 멈춘 걸음과 늦은 영수증이, 결석 기록 옆에 남습니다.",
			}
