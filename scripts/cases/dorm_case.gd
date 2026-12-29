class_name DormCase
extends CaseFile
## Case 4, "기숙사 518": a resident is gone, her phone is on the shared kitchen counter,
## and her roommate is already at the duty desk asking for it.

const COMING := "당직실로 갈게요. 그 폰, 윤하 씨 손에 들어가면 안 돼요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 당직실로 갈게요."
const LOBBY_PHOTO := 0
const HERE := "당직실 앞이에요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"label": "출입 기록을 보고 연락드릴게요.", "answer": "그 기록까지 봤으면 윤하 씨한테는 주지 마세요.", "waits": 3},
	{"label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 카드 기록은 제가 설명할게요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 계단 아래에서 기다릴게요."
const SECOND_CALL := ["저 민재예요.", "서린 씨 폰, 아직 당직실에 있죠.", "윤하 씨가 옥상 카드를 가지고 있어요."]
const SECOND_DECLINED := "안 받아도 돼요. 저는 아직 생활관 안에 있어요."
const SECOND_TAKEN := "서린 씨가 아니네요. 그 폰은 윤하 씨한테 주지 마세요."
const MATE_WAIT := "아직이에요? 로비에서 기다리고 있어요."
const MATE_WAIT_READ := "읽고 계신 거 알아요. 서린이 폰만 내려보내 주세요."
const MORNING_PUSH := "아침이에요. 출입 기록, 당직실에서 보셨나요."


func _init() -> void:
	id = "dorm"
	save_name = "case_dorm.save"
	title = "기숙사 518"
	blurb = "당신은 생활관 야간 당직입니다. 돌아오지 않은 학생의 폰을 두고, 룸메이트와 다른 사람이 폰을 달라고 합니다."
	notice = "실종과 스토킹을 다룹니다."
	price = "₩5,500"
	prologue = [
		{
			"scene": "dorm_office",
			"title": "빈 518호",
			"body": "12월 22일, 새벽 1시 28분.\n당신은 생활관의 야간 당직입니다.\n\n518호 침대는 비어 있고,\n한서린 씨는 편의점에 간다더니\n돌아오지 않았습니다.",
		},
		{
			"scene": "dorm_kitchen",
			"title": "조리대에 남은 폰",
			"body": "공용 주방 조리대에\n휴대폰만 남아 있습니다.\n잠금 화면에는 민재의 문자가 떠 있습니다.\n\n아직 옥상이야?\n윤하가 당직실에 갔어.",
		},
		{
			"scene": "dorm_door518",
			"title": "같은 방의 윤하",
			"body": "최윤하 씨가 당직실에 와 있습니다.\n서린 씨는 방에서 자는 줄 알았다고 합니다.\n폰을 달라고 하고,\n열어 보지는 말라고 합니다.",
		},
		{
			"scene": "dorm_wallpaper",
			"title": "여분 카드",
			"body": "저장되지 않은 번호가 문자를 보냅니다.\n옥상 문을 연 카드가\n서린 씨의 것이 아니라고 합니다.\n\n그 카드는 윤하 씨가 가지고 있다고 합니다.",
		},
		{
			"scene": "dorm_hall",
			"title": "출입 기록을 보고",
			"body": "윤하는 같은 방 사람이라고 합니다.\n다른 번호는 옥상 기록을 보라고 합니다.\n실종 신고는 아직입니다.\n\n누구에게 줄지는\n카드와 출입 기록을 본 뒤에 정하면 됩니다.",
		},
	]
	clock = [22, 1, 28, 36]
	morning_clock = [23, 7, 12, 28]
	wallpaper = "dorm_wallpaper"
	home_dim = 0.22

	owner = "한서린"
	owner_short = "서린"
	age = "만 20세"
	birthday = "2006년 3월 14일"
	passcode = "2022"
	passcode_hint = "의료 정보를 보세요. 생일과 518호는 암호가 아닙니다. 잠금 화면 문자 두 통의 분을, 먼저 온 것부터 이어 붙입니다. 부재중 전화는 넣지 않습니다."
	medical_memo = "윤하는 내 생일과 518호를 압니다.\n그 숫자는 암호가 아닙니다.\n암호는 잠금 화면 문자 두 통의 분입니다.\n먼저 온 문자의 분이 앞입니다."
	emergency_name = "룸메이트"
	emergency_detail = "최윤하 · 휴대전화"
	strangers = ["저장되지 않은 번호"]
	contacts = [
		{"name": "윤하", "thread": "mate"},
		{"name": "민재", "thread": "minjae"},
	]
	call_results = {"윤하": "통화 중", "민재": "응답 없음", "저장되지 않은 번호": "통화 중"}

	first_thread = "unknown"
	first_text = "옥상 문을 연 카드는 서린 씨 것이 아니에요. 그 폰을 윤하 씨한테 주지 마세요."
	caller = "윤하"
	call_lines = ["여보세요, 당직실이죠?", "서린이 침대가 비어 있어요. 폰은 주방에 있다던데요.", "카드 기록은 제가 확인할게요. 폰만 주세요.", "저는 로비에 있을게요."]
	followup = {
		"thread": "mate",
		"accepted": "통화 고마워요. 출입 기록은 나중에 보고, 폰은 당직실에 둬 주세요.",
		"declined": "전화를 안 받으시네요. 서린이 폰, 기록보다 먼저 내려보내 주세요.",
	}
	missed = 3
	read_mail = ["curfew", "store"]

	moments = {
		"night": {"thread": "mate", "question": "서린이 폰, 이제 받을 수 있을까요?", "replies": [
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
		{"thread": "mate", "text": "아침이에요. 서린이는 아직 연락이 없어요. 폰은요?"},
		{"thread": "unknown", "text": "경찰이 오기 전에, 그 폰을 다시 생각해 주세요."},
	]

	mail_passcode = "0054"
	mail_home = "메일"
	mail_sealed = "암호로 보호된 메모"
	mail_prompt = "이 메일은 잠겨 있습니다.\n5층 복도 사진의 촬영 시각, 네 자리를 입력하세요."
	cloud_passcode = "0518"
	cloud_question = "오늘 밤 그녀가 돌아가지 않은 방 번호"
	cloud_status = "5GB 중 1.9GB 사용 · 마지막 백업 12월 22일 01:16"

	map = {
		"image": "dorm_map", "focus": "dorm", "route": ["store", "kitchen", "dorm"], "status": "위치 서비스 켜짐",
		"names": [["생활관", Vector2(0.34, 0.28)], ["편의점", Vector2(0.72, 0.46)], ["캠퍼스", Vector2(0.52, 0.78), Color("6b7f92")], ["당직실", Vector2(0.40, 0.34), Color("8d4b3a"), 12]],
	}
	weather = {
		"place": "관악구", "now": "2°", "sky": "비", "range": "최고 5°  최저 0°", "note": "새벽까지 비가 이어집니다.",
		"hours": [2, 2, 1, 1, 1, 0, 0, 1, 2, 3, 4, 4, 5, 5], "lows": [0, -1, 1, 2, 0, 1], "highs": [5, 4, 6, 7, 5, 4], "clear_days": [3, 5],
	}
	memory = {"scene": "dorm_hall", "over": "오늘 밤", "title": "5층"}
	note_widget = {"title": "공부", "body": "윤하에게는 도서관.\n편의점은 물을 사러 가는 핑계."}
	agenda = "오전 수업 10:00"
	camera = {"scene": "dorm_office", "title": "당직실", "caption": "방금 이 폰으로 찍은 생활관 당직실."}
	first_shot = 540
	wifi = {
		"name": "DORM_5F",
		"rows": [{"title": "DORM_5F", "sub": "마지막 연결 12월 22일 01:16"}, {"title": "자동 연결", "value": "켬"}, {"title": "DORM_ROOF", "value": "저장 안 됨"}],
		"footer": "이 폰은 5층 와이파이에만 연결되어 있습니다.",
	}
	charged = "12월 22일 01:10까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 찾기", "value": "켬"}], "footer": "마지막 위치는 생활관입니다. 층까지는 남지 않습니다."}
	account = "seorin.han@메일 · 클라우드"
	storage = "128GB 중 72GB 사용"
	extras = ["music", "calendar", "delivery", "health"]
	life = [
		{"id": "life_notes", "title": "노트", "scene": "life_sr_notes", "taken": "12월 20일 16:22", "place": "관악구", "file": "IMG_0477.JPG", "caption": "덮어 둔 노트와 형광펜."},
		{"id": "life_snack", "title": "책상", "scene": "life_sr_snack", "taken": "12월 19일 23:48", "place": "관악구", "file": "IMG_0460.JPG", "caption": "기숙사 책상의 과자와 생수."},
		{"id": "life_campus", "title": "캠퍼스", "scene": "life_sr_campus", "taken": "12월 18일 16:55", "place": "관악구", "file": "IMG_0442.JPG", "caption": "수업이 끝난 뒤의 캠퍼스 길."},
		{"id": "life_card", "title": "식당", "scene": "life_sr_card", "taken": "12월 17일 12:08", "place": "관악구", "file": "IMG_0429.JPG", "caption": "다 먹은 그릇과 구겨 둔 냅킨."},
	]
	pockets = {
		"music": {"title": "음악", "now": "통학", "detail": "일시 정지 · 23:41", "elapsed": "2:06", "length": "3:21", "rows": [["과제할 때", "재생 목록 · 24곡"], ["잠들기 전", "재생 목록 · 9곡"], ["도서관", "재생 목록 · 16곡"]], "footer": "마지막 재생은 12월 21일 23:41입니다."},
		"calendar": {"title": "캘린더", "rows": [["12월 18일", "과제 제출"], ["12월 21일", "스터디"], ["12월 23일", "오전 수업"]], "footer": "내일 오전 수업이 있습니다."},
		"delivery": {"title": "배달", "address": "기본 주소 · 생활관 정문", "rows": [["12월 20일", "떡볶이 · 배달 완료"], ["12월 17일", "치킨 · 배달 완료"], ["12월 14일", "편의점 · 배달 완료"]], "footer": "기숙사 앞에서는 정문 수령으로 되어 있습니다."},
		"health": {"title": "건강", "stats": [["걸음", "7,418"], ["수면", "4시간 36분"], ["평균 수면", "이번 주 5시간"]], "rows": [["오늘 밤", "01:12 이후에도 걸음이 이어집니다"], ["이번 주", "걸음은 캠퍼스와 생활관 사이에 몰려 있습니다"]], "footer": "수면 기록은 오늘 밤 방에서 잔 시간과 맞지 않습니다."},
	}


func new_run() -> CaseRuntime:
	return DormRun.new()


func new_story() -> StoryDirector:
	return DormStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "민재", "body": "아직 옥상이야? 윤하가 당직실에 갔어.", "thread": "minjae", "time": "1:22"},
		{"app": "phone", "title": "윤하", "body": "부재중 전화 (3)", "time": "1:25"},
		{"app": "messages", "title": "윤하", "body": "서린아 너 어디야. 전화 받아.", "thread": "mate", "time": "1:20"},
	]


func threads() -> Array:
	return [
		{
			"id": "mate",
			"name": "윤하",
			"preview": "서린아 너 어디야. 전화 받아.",
			"time": "1:20",
			"day": 22,
			"unread": true,
			"messages": [
				{"from": "them", "text": "아직 도서관이야?", "time": "23:40", "day": 21},
				{"from": "me", "text": "곧 들어가. 여분 카드는 네가 가지고 있지?", "time": "23:46", "day": 21},
				{"from": "them", "text": "카드는 내일 줄게. 지금 어디야.", "time": "23:51", "day": 21},
				{"from": "them", "text": "위치 보니까 생활관인데. 방에 없어.", "time": "1:08", "day": 22},
				{"from": "me", "text": "편의점 잠깐. 곧 올라가.", "time": "1:11", "day": 22},
				{"from": "them", "text": "서린아 너 어디야. 전화 받아.", "time": "1:20", "day": 22},
			],
			"replies": [
				{"label": "서린 씨 폰을 보관 중입니다.", "answer": "고마워요. 열어 보지는 말아 주세요. 제가 로비에서 기다릴게요.", "stays": true},
				{"label": "방에서 자고 있다고 들었어요.", "answer": "방이요? 침대는 비어 있어요. 위치가 여기로 나와서 당직실에 온 거예요.", "stays": true},
			],
		},
		{
			"id": "minjae",
			"name": "민재",
			"preview": "아직 옥상이야? 윤하가 당직실에 갔어.",
			"time": "1:22",
			"day": 22,
			"unread": true,
			"messages": [
				{"from": "them", "text": "옥상 문 열어 뒀어. 올라와.", "time": "0:48", "day": 22},
				{"from": "me", "text": "여분 카드가 없어. 문은 누가 연 거야.", "time": "0:52", "day": 22},
				{"from": "them", "text": "윤하가 가지고 있다며. 그 카드로 열면 돼.", "time": "1:02", "day": 22},
				{"from": "me", "text": "윤하 카드로 열린 문이면, 나는 안 올라가.", "time": "1:08", "day": 22},
				{"from": "them", "text": "어디 가. 아직 할 말 남았어.", "time": "1:18", "day": 22},
				{"from": "them", "text": "아직 옥상이야? 윤하가 당직실에 갔어.", "time": "1:22", "day": 22},
			],
			"replies": [
				{"label": "서린 씨 폰을 보관 중입니다.", "answer": "그 폰, 윤하 씨한테 주지 마세요. 제가 가지러 갈게요.", "stays": true},
			],
		},
		{
			"id": "unknown",
			"name": "저장되지 않은 번호",
			"preview": "옥상 문을 연 카드는 서린 씨 것이 아니에요.",
			"time": "1:26",
			"day": 22,
			"unread": true,
			"messages": [
				{"from": "them", "text": "옥상 문을 연 카드는 서린 씨 것이 아니에요. 그 폰을 윤하 씨한테 주지 마세요.", "time": "1:26", "day": 22},
			],
			"replies": [
				{"label": "누구세요?", "answer": "민재라고 하면 될까요. 그 사람 룸메이트한테는 비밀로 해 주세요.", "named": true, "stays": true},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "윤하", "kind": "부재중", "time": "1:25", "day": 22, "count": 3},
		{"name": "민재", "kind": "부재중", "time": "1:19", "day": 22, "count": 2},
		{"name": "윤하", "kind": "수신", "time": "22:10", "day": 21, "count": 1},
	]


func photos() -> Array:
	return [
		{"id": "receipt", "title": "편의점 영수증", "scene": "dorm_receipt", "taken": "12월 22일 01:12", "place": "관악구", "file": "IMG_0504.JPG", "caption": "생활관 앞 편의점. 생수 한 병. 계산은 01:12."},
		{"id": "hall", "title": "5층 복도", "scene": "dorm_hall", "taken": "12월 22일 00:54", "place": "관악구", "file": "IMG_0508.JPG", "caption": "518호 앞 복도. 이어폰이 바닥에 떨어져 있다. 촬영은 00:54."},
		{"id": "kitchen", "title": "공동 주방", "scene": "dorm_kitchen", "taken": "12월 22일 01:24", "place": "관악구", "file": "IMG_0515.JPG", "caption": "폰을 조리대에 두고 찍은 마지막 주방 사진."},
	]


func received_photos() -> Array:
	return [
		{"id": "lobby", "title": "로비", "scene": "dorm_office", "taken": "", "place": "위치 없음", "file": "IMG_2208.JPG", "camera": "모델 15", "caption": "민재가 보낸 사진. 아직 당직실 앞이다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "roof", "title": "옥상 문", "scene": "dorm_roof", "taken": "12월 22일 01:19", "place": "위치 없음", "file": "IMG_0517.JPG", "left": "29일", "caption": "518호가 아니다. 비에 젖은 옥상 문이다."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "오늘",
			"when": "12월 22일 01:17",
			"locked": true,
			"body": "옥상 문이 01:05에 열렸다. 기록된 카드는 내가 윤하에게 빌려 준 여분 카드다.\n민재는 그 카드로 열면 된다고 했다.\n폰은 주방에 둔다. 들고 올라가면 위치가 그 층에 남는다.",
		},
		{
			"id": "study",
			"title": "공부",
			"when": "12월 21일 22:10",
			"locked": false,
			"body": "윤하에게는 도서관.\n편의점은 물을 사러 가는 핑계.\n어제 윤하가 내 여분 출입 카드를 빌려 갔다. 아직 돌려받지 못했다.",
		},
	]


func places() -> Array:
	return [
		{
			"id": "dorm",
			"name": "생활관",
			"when": "12월 22일 01:16",
			"detail": "마지막 위치. 이 뒤로 폰은 움직이지 않았다. 층은 남지 않는다.",
			"x": 0.36,
			"y": 0.32,
		},
		{
			"id": "kitchen",
			"name": "공동 주방",
			"when": "12월 22일 01:24",
			"detail": "폰이 남은 곳. 위치 기록은 생활관까지만 남는다.",
			"x": 0.42,
			"y": 0.38,
		},
		{
			"id": "store",
			"name": "편의점",
			"when": "12월 22일 01:09",
			"detail": "4분 머물렀다. 계산은 01:12에 끝났다.",
			"x": 0.70,
			"y": 0.48,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "sealed",
			"from": "한서린",
			"subject": "나가기 전에",
			"time": "12월 22일 01:23",
			"locked": true,
			"body": "이 메일을 열었다면, 나는 아직 518호로 돌아오지 않은 것이다.\n\n01:05에 생활관 메일이 왔다. 옥상 문이 열렸고, 기록된 카드는 내 여분 카드였다. 그 카드는 어제 윤하가 빌려 갔다.\n\n민재는 그 카드로 문을 열면 된다고 했다. 윤하는 01:22에 당직실로 갔다고, 민재의 문자에 적혀 있다.\n나는 어느 쪽 말인지 확인하러 올라간다.",
		},
		{
			"id": "curfew",
			"from": "생활관",
			"subject": "출입 안내",
			"time": "12월 21일 18:02",
			"locked": false,
			"body": "한서린 님, 518호 입실이 확인되었습니다.\n새벽 1시 이후 외출은 당직실에 알려 주세요.",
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
			"body": "보안 질문: 오늘 밤 내가 돌아가지 않은 방.\n위치는 생활관까지만 남는다.",
		},
		{
			"id": "log",
			"size": "텍스트 · 2KB",
			"title": "오늘 밤",
			"locked": false,
			"body": "01:09 편의점.\n01:19 옥상 문.\n01:21 옥상 문 사진을 지움.\n01:24 주방에 폰을 둠.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 1.4MB",
			"title": "여분 카드",
			"locked": true,
			"photo": "dorm_roof",
			"photo_name": "IMG_0517.JPG",
			"photo_facts": "12월 22일 01:19\n원본에서 삭제됨",
			"body": "여분 카드 번호는 518-2이다.\n윤하가 빌린 날, 카드 뒷면에 그 번호가 적혀 있었다.\n\n01:05 옥상 기록의 카드도 518-2였다.\n내 카드 518-1은 지갑에 그대로 있다.",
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
		"caption": "옥상 문이 조금 열려 있다. 안은 비어 있다.",
	}


func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "생활관",
		"subject": "옥상 출입 기록",
		"time": "12월 23일 06:48",
		"locked": false,
		"body": "12월 22일 01:05에 옥상 문이 열렸고, 01:41에도 열린 채로 확인되었습니다.\n문을 연 카드는 518-2, 한서린 님의 여분 카드입니다. 그 뒤로 518-1은 옥상에서 쓰이지 않았습니다.\n\n518호 최윤하 님은 01:22에 당직실로 내려왔다고 기록되어 있습니다.\n서린 님의 출입증은 아직 반납되지 않았습니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["roof", "cloud:vault", "mail:sealed", "note:study"] and tid == "mate":
		reply["mate_saw_roof"] = true
	if item == "receipt" and tid == "mate":
		reply["mate_saw_receipt"] = true
	if item in ["roof", "note:leave"] and tid in ["minjae", "unknown"]:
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
			return "그 기록은 윤하 씨한테 보여 주지 마세요."
		_:
			return "그런 걸 왜 보내요. 폰만 주세요."


func _said(tid: String, item: String) -> String:
	var lines := {
		"mate": {
			"receipt": "물이요? 편의점에 갔다는 말은 들었어요. 서린이는 어디 있어요?",
			"hall": "이어폰이 왜 바닥에 있어요. 서린이 거예요?",
			"kitchen": "주방에 폰만 있다고요? 서린이는요?",
			"roof": "옥상이요? 서린이가 왜 그 문을 찍어요.",
			"note:leave": "옥상에 올라갔다고요. 민재가 기다렸다는 거예요?",
			"note:study": "여분 카드요? 그건 제가 잠깐 빌린 거예요. 옥상에는 안 썼어요.",
			"mail:sealed": "빌린 건 맞아요. 옥상 문은 제가 연 게 아니에요.",
			"mail:class": "오늘 밤 보충은 없었다니. 저한테는 도서관이라고 했어요.",
			"cloud:vault": "518-2요? 그 번호는 서린이 카드예요. 저한테 묻지 마세요.",
			"lobby": "이 사진, 누가 당직실 앞에서 찍은 거예요?",
		},
		"minjae": {
			"receipt": "그 영수증은 지우지 않았네요. 물을 산 건 보면 알잖아요.",
			"roof": "옥상에 있으라고 한 건 맞아요. 그 카드는 제가 쓴 게 아니에요.",
			"note:leave": "01:05 기록까지 봤으면, 문을 연 카드가 누구 건지 알잖아요.",
			"note:study": "여분 카드는 윤하 씨가 가지고 있었어요. 저는 그 카드를 본 적 없어요.",
			"mail:sealed": "01:05 기록까지 봤으면, 그 폰은 윤하 씨한테 주면 안 돼요.",
			"cloud:vault": "518-2가 윤하 씨 손에 있었다는 거죠. 그 폰은 저한테 주세요.",
			"hall": "복도 사진이네요. 그래서 뭐가 달라지는데요.",
		},
		"unknown": {
			"receipt": "물을 산 거예요. 룸메이트는 아직 모르죠?",
			"roof": "그 문은 이미 열려 있었어요. 이제 봤으면 저한테 주세요.",
			"note:leave": "여분 카드로 문이 열린 걸 보고 올라간 거예요. 그 뒤로 연락이 없어요.",
			"mail:sealed": "여분 카드 기록까지 읽었으면, 윤하 씨한테 폰을 주면 안 된다는 것도 알잖아요.",
			"cloud:vault": "518-2가 어느 카드인지 이제 아시겠죠. 서린 씨 카드는 아니에요.",
			"note:study": "윤하 씨가 여분 카드를 빌려 갔대요. 서린 씨는 그걸 적어 뒀고요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"dorm_mate":
			return {
				"title": "로비의 룸메이트",
				"body": "최윤하는 폰을 받아 들고 그 자리에서 잠금을 풀었습니다. 암호는 묻지 않았습니다.\n\n그녀는 출입 기록보다 민재의 문자를 먼저 열었습니다. 여분 카드 이야기는 소리 내어 읽지 않았습니다.\n\n한서린은 돌아오지 않았습니다. 룸메이트가 먼저 본 기록은, 이제 룸메이트의 말이 됩니다.",
			}
		"dorm_police":
			return {
				"title": "맡긴 폰",
				"body": "경찰이 도착했을 때 로비에는 윤하만 남아 있었습니다. 저장되지 않은 번호는 꺼져 있었습니다.\n\n접수 기록에는 습득물, 휴대전화 1대라고 적혔습니다.\n\n518호의 학생은 아직 돌아오지 않았습니다. 윤하는 엘리베이터보다 옥상으로 가는 계단 쪽을 보고 있었습니다.",
			}
		"dorm_keep":
			return {
				"title": "당직실의 보관함",
				"body": "폰을 보관함에 넣었습니다. 윤하는 로비 의자에 앉은 채로 아침을 기다린다고 했습니다.\n\n옥상 쪽 계단에서는, 새벽까지 문 닫히는 소리가 나지 않았습니다. 마지막으로 문을 연 카드 번호는, 아직 아침 기록에만 있습니다.",
			}
		"dorm_morning_mate":
			return {
				"title": "아침의 룸메이트",
				"body": "최윤하는 아침에도 로비에 있었습니다. 폰을 건네자 그녀는 여분 카드라는 말을 먼저 찾았습니다. 서린의 이름은, 그다음에야 불렀습니다.\n\n한서린의 출입증은 생활관 뒤편 화단에서 발견됐습니다. 518-1은 그 출입증과 함께 있었고, 518-2는 없었습니다.",
			}
		"dorm_morning_first":
			return {
				"title": "먼저 온 사람",
				"body": "저장되지 않은 번호의 사람은 학생증 대신 여분 카드 518-2를 내밀었습니다. 이름은 오민재였습니다. 그는 그 카드를 옥상 문 옆에서 주웠다고만 했습니다.\n\n윤하는 그 카드를 보고도 자리를 뜨지 않았습니다. 한서린은 아직 돌아오지 않았습니다.",
			}
		_:
			return {
				"title": "아침의 기록",
				"body": "폰은 윤하도, 오민재도 아닌 경찰에게 넘어갔습니다. 옥상 문은 01:41에 열린 채였고, 마지막으로 문을 연 카드는 518-2였습니다.\n\n아침의 옥상은 비어 있었고, 서린의 출입증은 아직 반납되지 않았습니다.\n\n당신이 밤에 본 여분 카드 기록과 민재의 문자가, 실종 신고서 옆에 남습니다.",
			}
