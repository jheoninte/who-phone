class_name DormCase
extends CaseFile
## Case 4, "기숙사 518": a resident is gone, her phone is on the shared kitchen counter,
## and her roommate is already at the duty desk asking for it.

const COMING := "생활관으로 내려갈게요. 폰은 저한테 주세요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 내려갈게요."
const LOBBY_PHOTO := 0
const HERE := "로비예요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"label": "확인하고 연락드릴게요.", "answer": "얼마나 걸려요. 윤하 씨한테는 주지 마세요.", "waits": 3},
	{"label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 그 폰에 뭐가 있는지 알면 후회해요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 로비에서 기다릴게요."
const SECOND_CALL := ["저 민재예요.", "서린 씨 폰, 아직 당직실에 있죠.", "윤하 씨한테 주지 마세요."]
const SECOND_DECLINED := "안 받아도 돼요. 저는 아직 생활관에 있어요."
const SECOND_TAKEN := "목소리만 들어도 서린 씨가 아니네요. 폰은 그대로 두세요."
const MATE_WAIT := "아직이에요? 로비에서 기다리고 있어요."
const MATE_WAIT_READ := "읽고 계신 거 알아요. 폰만 내려보내 주세요."
const MORNING_PUSH := "아침이에요. 그 폰, 아직 당직실에 있죠."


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
			"title": "돌아오지 않은 학생",
			"body": "12월 22일, 새벽 1시 28분.\n당신은 생활관의 야간 당직입니다.\n\n518호 한서린 씨는\n편의점에 간다더니 돌아오지 않았습니다.",
		},
		{
			"scene": "dorm_kitchen",
			"title": "공동 주방의 폰",
			"body": "공용 주방 조리대에\n휴대폰만 남아 있습니다.\n화면은 켜져 있고,\n같은 문자가 잠금 화면에 떠 있습니다.\n\n아직 옥상이야?\n윤하가 당직실에 갔어.",
		},
		{
			"scene": "dorm_door518",
			"title": "빈 518호",
			"body": "최윤하 씨가 당직실에 와 있습니다.\n룸메이트 폰을 달라고 합니다.\n열어 보지는 말라고 합니다.\n\n서린 씨는 방에서\n자고 있을 거라고 알고 있었습니다.",
		},
		{
			"scene": "dorm_wallpaper",
			"title": "다른 사람이 먼저 안다",
			"body": "저장되지 않은 번호가 문자를 보냅니다.\n폰을 열면 오늘 밤 누구를 만났는지\n나온다고 합니다.\n\n경찰보다 자기에게 먼저 달라고 합니다.",
		},
		{
			"scene": "dorm_hall",
			"title": "누구에게 줄지",
			"body": "룸메이트는 같은 방 사람이라고 합니다.\n다른 번호는 서린 씨가 위험하다고 합니다.\n실종 신고는 아직입니다.\n\n누구에게 줄지는\n당신이 본 기록으로 정하면 됩니다.",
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
	passcode = "0112"
	passcode_hint = "잠금 화면 사진을 보세요. 편의점 영수증의 계산 시각이 암호입니다."
	medical_memo = "이 폰을 열었다면, 오늘 밤 내가 어디 있었는지부터 봐 주세요.\n암호는 잠금 화면 영수증의 계산 시각입니다."
	emergency_name = "룸메이트"
	emergency_detail = "최윤하 · 휴대전화"
	strangers = ["저장되지 않은 번호"]
	contacts = [
		{"name": "윤하", "thread": "mate"},
		{"name": "민재", "thread": "minjae"},
	]
	call_results = {"윤하": "통화 중", "민재": "응답 없음", "저장되지 않은 번호": "통화 중"}

	first_thread = "unknown"
	first_text = "그 폰 열면 오늘 밤 누구랑 있었는지 나와요. 경찰보다 저한테 먼저 주세요."
	caller = "윤하"
	call_lines = ["여보세요, 당직실이죠?", "서린이가 방에 없대요. 폰이라도 내려보내 주세요.", "열어 보지는 마시고요.", "저는 로비에 있을게요."]
	followup = {
		"thread": "mate",
		"accepted": "통화 고마워요. 폰은 열지 말고 당직실에 둬 주세요. 제가 다시 내려갈게요.",
		"declined": "전화를 안 받으시네요. 서린이 폰, 열지 말고 내려보내 주세요.",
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

	mail_passcode = "0124"
	mail_home = "메일"
	mail_sealed = "암호로 보호된 메모"
	mail_prompt = "이 메일은 잠겨 있습니다.\n폰을 주방에 두고 나간 시각, 네 자리를 입력하세요."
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
	note_widget = {"title": "오늘", "body": "옥상에 가서 그만하라고 말하기.\n폰은 주방에 둔다."}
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
		"health": {"title": "건강", "stats": [["걸음", "7,418"], ["수면", "4시간 36분"], ["평균 수면", "이번 주 5시간"]], "rows": [["이번 주", "걸음은 캠퍼스와 생활관 사이에 몰려 있습니다"]], "footer": "건강 데이터는 이 휴대폰에만 있습니다."},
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
				{"from": "me", "text": "곧 들어가. 먼저 자.", "time": "23:46", "day": 21},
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
				{"from": "them", "text": "편의점 앞에서 볼까. 영수증은 네가 찍어 둬.", "time": "0:48", "day": 22},
				{"from": "me", "text": "1시 전에 내려갈게.", "time": "0:52", "day": 22},
				{"from": "them", "text": "오늘은 그만하라는 말, 진심이야?", "time": "1:14", "day": 22},
				{"from": "me", "text": "진심이야. 옥상에서 기다리지 마.", "time": "1:16", "day": 22},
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
			"preview": "그 폰 열면 오늘 밤 누구랑 있었는지 나와요.",
			"time": "1:26",
			"day": 22,
			"unread": true,
			"messages": [
				{"from": "them", "text": "그 폰 열면 오늘 밤 누구랑 있었는지 나와요. 경찰보다 저한테 먼저 주세요.", "time": "1:26", "day": 22},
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
		{"id": "hall", "title": "5층 복도", "scene": "dorm_hall", "taken": "12월 22일 00:54", "place": "관악구", "file": "IMG_0508.JPG", "caption": "518호 앞 복도. 이어폰이 바닥에 떨어져 있다."},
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
			"body": "옥상에 가서 그만하라고 말한다.\n폰은 주방에 둔다. 위치가 방에 있는 것처럼 보이게.\n윤하가 위치를 보면 생활관인 건 알 거다.\n그래도 오늘은 말해야 한다.",
		},
		{
			"id": "study",
			"title": "공부",
			"when": "12월 21일 22:10",
			"locked": false,
			"body": "윤하에게는 도서관.\n편의점은 물을 사러 가는 핑계.\n옥상은 민재가 부르면 가는 곳.",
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
			"body": "이 메일을 열었다면, 나는 아직 돌아오지 않은 것이다.\n\n오늘 밤 민재에게 그만 따라오라고 말하러 옥상에 간다.\n폰을 주방에 둔 이유는, 위치가 방에 남아 있게 하려는 것이다.\n민재가 예전에 다른 사람 일이 그렇게 끝났다고 말한 적이 있다.\n그 말을 듣고도 오늘은 피하지 않기로 했다.\n\n윤하에게는 아직 말하지 못했다.",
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
			"title": "민재가 한 말",
			"locked": true,
			"photo": "dorm_roof",
			"photo_name": "IMG_0517.JPG",
			"photo_facts": "12월 22일 01:19\n원본에서 삭제됨",
			"body": "민재가 지난주에 말했다.\n예전에 만나던 사람이 그만하라고 했고, 그날 그 사람은 연락이 끊겼다고.\n나는 그 말을 흘려들었다.\n\n오늘은 옥상에 가서 같은 말을 들을 생각이다.\n폰을 들고 가면, 무슨 일이 생겨도 위치가 그 층에 남는다.\n그래서 폰은 주방에 둔다.",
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
		"body": "12월 22일 01:41에 옥상 문이 열린 채로 확인되었습니다.\n카드 기록은 한서린 님입니다. 이후 퇴실 기록은 없습니다.\n\n518호 최윤하 님은 당직실에 남아 있었습니다.\n서린 님의 출입증은 아직 반납되지 않았습니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["roof", "cloud:vault", "mail:sealed"] and tid == "mate":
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
			"note:leave": "그만하라니요. 누구한테 그만하라는 거예요.",
			"note:study": "도서관이 아니었군요. 저한테는 공부한다고 했어요.",
			"mail:sealed": "옥상에 갔다고요. 저한테는 아무 말도 없었어요.",
			"mail:class": "오늘 밤 보충은 없었다니. 저한테는 도서관이라고 했어요.",
			"cloud:vault": "다른 사람이 연락이 끊겼다니. 서린이한테 무슨 일이 있는 거예요?",
			"lobby": "이 사진, 누가 당직실 앞에서 찍은 거예요?",
		},
		"minjae": {
			"receipt": "그 영수증은 지우지 않았네요. 물을 산 건 보면 알잖아요.",
			"roof": "그 문은 모르는 문이에요. 저는 옥상에 간 적 없어요.",
			"note:leave": "그만하라는 말을 메모까지 했네요. 그 메모는 없던 일로 해요.",
			"note:study": "도서관이라고 한 건 그 사람 일이에요. 저는 여기 없었어요.",
			"mail:sealed": "그 메일은 열지 말았어야 해요. 이제 와서 무슨 소용이에요.",
			"cloud:vault": "예전에 만나던 사람 이야기는 그냥 한 말이에요. 그 폰은 저한테 주세요.",
			"hall": "복도 사진이네요. 그래서 뭐가 달라지는데요.",
		},
		"unknown": {
			"receipt": "물을 산 거예요. 룸메이트는 아직 모르죠?",
			"roof": "그 문 사진은 지웠어야 했는데. 이제 봤으면 저한테 주세요.",
			"note:leave": "그만하라는 말을 들으러 간 거예요. 그 뒤로 연락이 없어요.",
			"mail:sealed": "읽었으면 알잖아요. 그 폰은 룸메이트보다 제가 먼저 봐야 해요.",
			"cloud:vault": "그 글까지 봤으면, 오늘 밤이 그냥 늦은 외출이 아니라는 것도 알 텐데요.",
			"note:study": "룸메이트한테는 도서관이라고 했대요. 위치는 숨기지 못했고요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"dorm_mate":
			return {
				"title": "로비의 룸메이트",
				"body": "최윤하는 폰을 받아 들고 그 자리에서 잠금을 풀었습니다. 암호는 묻지 않았습니다. 편의점 영수증과 민재의 문자를, 로비 조명 아래에서 읽었습니다.\n\n한서린은 돌아오지 않았습니다. 룸메이트가 먼저 본 기록은, 이제 룸메이트의 말이 됩니다.",
			}
		"dorm_police":
			return {
				"title": "맡긴 폰",
				"body": "경찰이 도착했을 때 로비에는 윤하만 남아 있었습니다. 저장되지 않은 번호는 꺼져 있었습니다.\n\n접수 기록에는 습득물, 휴대전화 1대라고 적혔습니다. 518호의 학생은 아직 돌아오지 않았습니다.",
			}
		"dorm_keep":
			return {
				"title": "당직실의 보관함",
				"body": "폰을 보관함에 넣었습니다. 윤하는 로비 의자에 앉은 채로 아침을 기다린다고 했습니다.\n\n옥상 쪽 계단에서는, 새벽까지 문 닫히는 소리가 나지 않았습니다.",
			}
		"dorm_morning_mate":
			return {
				"title": "아침의 룸메이트",
				"body": "최윤하는 아침에도 로비에 있었습니다. 폰을 건네자 그녀는 옥상이라는 말을 먼저 찾았습니다.\n\n한서린의 출입증은 생활관 뒤편 화단에서 발견됐다는 연락이, 그 뒤에 왔습니다.",
			}
		"dorm_morning_first":
			return {
				"title": "먼저 온 사람",
				"body": "저장되지 않은 번호의 사람은 학생증 대신 옥상 열쇠를 내밀었습니다. 이름은 오민재였습니다.\n\n윤하는 그 모습을 보고도 자리를 뜨지 않았습니다. 한서린은 아직 돌아오지 않았습니다.",
			}
		_:
			return {
				"title": "아침의 기록",
				"body": "폰은 윤하도, 오민재도 아닌 경찰에게 넘어갔습니다. 옥상 문은 01:41에 열린 채였고, 518호의 학생은 퇴실하지 않았습니다.\n\n당신이 밤에 본 문자와 지워진 옥상 사진이, 실종 신고서 옆에 남습니다.",
			}
