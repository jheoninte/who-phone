class_name TaxiCase
extends CaseFile
## Case 5, "야간 택시": the passenger got out at Hapjeong instead of going home,
## and the phone left on the seat holds a night she could not tell her sister.

const COMING := "합정으로 돌아갈게요. 언니한테 그 폰을 주지 마세요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 합정으로 갈게요."
const STREET_PHOTO := 0
const HERE := "택시 뒤편 골목이에요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"label": "숨긴 메모를 보고 연락드릴게요.", "answer": "그 메모까지 봤으면 언니한테는 주지 마세요.", "waits": 3},
	{"label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 합정에서 내린 이유는 제가 말할게요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 다음 신호에서 기다릴게요."
const SECOND_CALL := ["저 하린이에요.", "제 폰, 아직 뒷좌석에 있죠.", "언니는 그 폰을 보면 안 돼요."]
const SECOND_DECLINED := "안 받아도 돼요. 저는 아직 합정에 있어요."
const SECOND_TAKEN := "기사님이 아니네요. 그 폰은 언니한테 주지 마세요."
const SISTER_WAIT := "아직이에요? 망원에서 기다리고 있어요."
const SISTER_WAIT_READ := "읽고 계신 거 알아요. 하린이 폰만 가져다 주세요."
const MORNING_PUSH := "아침이에요. 그 폰, 아직 차에 있죠. 새벽 소식은 보셨나요."


func _init() -> void:
	id = "taxi"
	save_name = "case_taxi.save"
	title = "야간 택시"
	blurb = "당신은 야간 택시 기사입니다. 합정에서 내린 손님의 폰이 뒷좌석에 남아 있고, 언니가 그 폰을 가져다 달라고 합니다."
	notice = "사고와 은폐를 다룹니다."
	genre = "범죄 드라마"
	level = "어려움"
	tags = ["사고", "은폐"]
	price = "₩5,500"
	prologue = [
		{
			"scene": "taxi_wallpaper",
			"title": "합정에서 내린 손님",
			"body": "12월 23일, 새벽 2시 47분.\n당신은 야간 택시 기사입니다.\n\n손님 오하린 씨는 목적지가 망원인데\n합정에서 내려 달라고 했습니다.\n계기판에는 02:40이 남아 있습니다.",
		},
		{
			"scene": "taxi_seat",
			"title": "좌석에 남은 폰",
			"body": "뒷좌석에는 휴대폰과 접힌 쪽지만 남아 있습니다.\n쪽지에는 02:40만 적혀 있습니다.\n잠금 화면에는 호출 완료와\n언니의 부재중 전화가 남아 있습니다.",
		},
		{
			"scene": "taxi_street",
			"title": "망원의 언니",
			"body": "오세진 씨가 전화를 겁니다.\n동생이 망원 집에 도착했다고 하며,\n폰을 가져다 달라고 합니다.\n열어 보지는 말라고 합니다.",
		},
		{
			"scene": "taxi_mirror",
			"title": "비어 있는 뒷길",
			"body": "저장되지 않은 번호는\n자신이야말로 합정에서 내린 사람이고,\n언니는 오늘 밤의 일을 모른다고 합니다.\n백미러 사진은 지워져 있다고 합니다.",
		},
		{
			"scene": "taxi_dash",
			"title": "집에 가기 전의 하차",
			"body": "호출의 목적지는 망원입니다.\n당신이 문을 연 곳은 합정입니다.\n언니는 동생이 집에 도착했다고 합니다.\n\n누구에게 줄지는\n오늘 밤의 위치와 숨긴 메모를 본 뒤에 정하면 됩니다.",
		},
	]
	clock = [23, 2, 47, 41]
	morning_clock = [24, 7, 22, 29]
	wallpaper = "taxi_wallpaper"
	home_dim = 0.34

	owner = "오하린"
	owner_short = "하린"
	age = "만 27세"
	birthday = "1999년 11월 8일"
	passcode = "0440"
	passcode_hint = "의료 정보를 보세요. 생일과 망원 집은 암호가 아닙니다. 부재중 전화 횟수와 계기판 시계의 분을, 각각 두 자리로 이어 붙입니다."
	medical_memo = "언니는 내 생일과 집 주소를 압니다.\n그 숫자는 암호가 아닙니다.\n암호는 부재중 전화 횟수와 계기판의 분입니다.\n횟수를 앞에, 분을 뒤에 두고 각각 두 자리로 씁니다."
	emergency_name = "언니"
	emergency_detail = "오세진 · 휴대전화"
	strangers = ["저장되지 않은 번호"]
	contacts = [
		{"name": "세진", "thread": "sister"},
		{"name": "민재", "thread": "minjae"},
		{"name": "하린", "thread": "unknown"},
	]
	call_results = {"세진": "통화 중", "민재": "응답 없음", "망원 번호": "통화 중", "저장되지 않은 번호": "통화 중"}

	first_thread = "unknown"
	first_text = "저는 합정에서 내렸어요. 언니한테 그 폰을 주지 마세요. 숨긴 메모를 먼저 보지 말라고는 못 하겠어요."
	caller = "세진"
	call_lines = ["여보세요, 기사님이죠?", "저 하린이 언니 오세진이에요. 동생이 망원 집에 도착했대요.", "폰만 두고 내렸나 봐요. 열어 보지 말고 망원으로 가져다 주세요.", "저는 집 앞에서 기다릴게요."]
	followup = {
		"thread": "sister",
		"accepted": "통화 고마워요. 폰은 열지 말고 차에 둬 주세요. 제가 가지러 갈게요.",
		"declined": "전화를 안 받으시네요. 하린이 폰, 열지 말고 가져와 주세요.",
	}
	missed = 4
	read_mail = ["ride", "fare"]

	moments = {
		"night": {"thread": "sister", "question": "하린이 폰, 이제 받을 수 있을까요?", "replies": [
			{"label": "언니분께 드릴게요.", "answer": "고마워요. 나머지는 제가 볼게요.", "ending": "taxi_sister"},
			{"label": "경찰에 맡기겠습니다.", "answer": "동생 폰인데 왜 경찰이에요.", "ending": "taxi_police"},
			{"label": "아침까지 보관하겠습니다.", "answer": "그럼 저는 망원에서 기다릴게요.", "ending": "taxi_keep"},
		]},
		"morning": {"thread": "unknown", "question": "아침이 됐네요. 그 폰, 누구에게 줄 건가요?", "replies": [
			{"label": "언니분께 드릴게요.", "answer": "그럼 그 기록은 언니만 보겠네요.", "morning": "taxi_morning_sister"},
			{"label": "먼저 온 분께 드릴게요.", "answer": "고마워요. 그쪽으로 갈게요.", "morning": "taxi_morning_first"},
			{"label": "경찰에 직접 낼게요.", "answer": "그렇게 해 주세요. 저도 가서 말할게요.", "morning": "taxi_morning_police"},
		]},
	}
	continues = "taxi_keep"
	continue_label = "아침까지 보관하기"
	morning_photo_id = "morningseat"
	morning_messages = [
		{"thread": "sister", "text": "아침이에요. 하린이는 아직 방에 있어요. 폰은요?"},
		{"thread": "unknown", "text": "경찰이 오기 전에, 그 폰을 다시 생각해 주세요."},
	]

	mail_passcode = "0228"
	mail_home = "메일"
	mail_sealed = "암호로 보호된 메모"
	mail_prompt = "이 메일은 잠겨 있습니다.\n앞유리 사진의 촬영 시각, 네 자리를 입력하세요."
	cloud_passcode = "0158"
	cloud_question = "오늘 밤 이 폰의 주인이 택시를 탄 시각"
	cloud_status = "5GB 중 2.2GB 사용 · 마지막 백업 12월 23일 02:36"

	map = {
		"image": "taxi_map", "focus": "hapjeong", "route": ["river", "gangnam", "hapjeong"], "status": "위치 서비스 켜짐",
		"names": [["강남", Vector2(0.22, 0.28)], ["합정", Vector2(0.48, 0.42)], ["망원", Vector2(0.70, 0.34)], ["한강", Vector2(0.52, 0.78), Color("6b7f92")]],
	}
	weather = {
		"place": "마포구", "now": "1°", "sky": "비", "range": "최고 4°  최저 -1°", "note": "새벽까지 비가 이어집니다.",
		"hours": [1, 1, 0, 0, 0, -1, -1, 0, 1, 2, 3, 3, 4, 4], "lows": [-1, -2, 0, 1, -1, 0], "highs": [4, 3, 5, 6, 4, 3], "clear_days": [2, 4],
	}
	memory = {"scene": "taxi_street", "over": "오늘 밤", "title": "합정"}
	note_widget = {"title": "귀가", "body": "언니에게는 회식.\n위치는 켜 둔 채."}
	agenda = "출근 12월 23일 09:30"
	camera = {"scene": "taxi_dash", "title": "운전석", "caption": "방금 이 폰으로 찍은 택시 앞유리."}
	first_shot = 330
	wifi = {
		"name": "TAXI_1842",
		"rows": [{"title": "TAXI_1842", "sub": "마지막 연결 12월 23일 02:41"}, {"title": "자동 연결", "value": "켬"}, {"title": "HOME_MANGWON", "value": "저장됨"}],
		"footer": "완료 처리 뒤에도 이 폰은 택시 와이파이에 남아 있었습니다.",
	}
	charged = "12월 23일 02:12까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 찾기", "value": "켬"}], "footer": "새벽 1시 52분에 합정 강변에 있었고, 마지막 위치는 다시 합정입니다. 망원 집 도착은 남아 있지 않습니다."}
	account = "harin.oh@메일 · 클라우드"
	storage = "128GB 중 91GB 사용"
	extras = ["music", "health", "calendar", "news", "bank"]
	life = [
		{"id": "life_cafe", "title": "카페", "scene": "life_dk_cafe", "taken": "12월 21일 15:36", "place": "마포구", "file": "IMG_0211.JPG", "caption": "창가 자리의 아이스 커피."},
		{"id": "life_bag", "title": "현관", "scene": "life_dk_bag", "taken": "12월 20일 19:14", "place": "마포구", "file": "IMG_0196.JPG", "caption": "현관에 내려 둔 가방과 열쇠."},
		{"id": "life_sink", "title": "욕실", "scene": "life_dk_sink", "taken": "12월 18일 08:05", "place": "마포구", "file": "IMG_0162.JPG", "caption": "출근 전의 세면대."},
	]
	pockets = {
		"music": {"title": "음악", "now": "밤 운전", "detail": "일시 정지 · 01:46", "elapsed": "1:33", "length": "3:56", "rows": [["밤 운전", "재생 목록 · 15곡"], ["아침", "재생 목록 · 8곡"], ["버스", "재생 목록 · 12곡"]], "footer": "01:46에 멈춘 뒤로 다시 재생하지 않았습니다."},
		"health": {"title": "건강", "stats": [["심박", "01:52 · 128"], ["걸음", "01:46 이후 없음"], ["수면", "기록 없음"]], "rows": [["오늘 밤", "01:52 이후 심박이 높게 유지됨"]], "footer": "최근 기록은 이 휴대폰에 저장되어 있습니다."},
		"calendar": {"title": "캘린더", "rows": [["12월 22일", "19:00 언니"], ["12월 23일", "09:30 출근"], ["12월 23일", "저녁 일정 없음"]], "footer": "23일 저녁은 비워 두었습니다."},
		"news": {"title": "뉴스", "rows": [["날씨", "마포구, 새벽까지 비"], ["교통", "합정 강변, 빗길 서행"], ["지역", "망원시장 새벽 배송 지연"], ["지역", "성수동 호텔가, 연말 야간 손님이 늘었습니다"]], "footer": "관심 지역은 마포구입니다."},
		"bank": {"title": "은행", "balance": "642,180원", "account": "주거래 · 생활비", "rows": [["12월 23일", "02:06 · 이체 실패"], ["12월 21일", "카페 · 5,500원"], ["12월 20일", "교통 · 1,500원"], ["12월 19일", "편의점 · 3,200원"]], "footer": "02:06에 300,000원을 보내려 했고, 받는 사람 이름이 비어 있어 실패했습니다."},
	}


func new_run() -> CaseRuntime:
	return TaxiRun.new()


func new_story() -> StoryDirector:
	return TaxiStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "택시 호출", "body": "오하린 님, 호출이 02:40에 완료 처리되었습니다. 하차 장소 망원동.", "thread": "ride", "time": "2:40"},
		{"app": "phone", "title": "세진", "body": "부재중 전화 (4)", "time": "2:45"},
		{"app": "messages", "title": "세진", "body": "기사님, 하린이가 망원에 도착했대요. 폰을 가져다 주세요.", "thread": "sister", "time": "2:41"},
	]


func threads() -> Array:
	return [
		{
			"id": "sister",
			"name": "세진",
			"preview": "기사님, 하린이가 망원에 도착했대요. 폰을 가져다 주세요.",
			"time": "2:41",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "회식 아직이야? 너무 늦다. 위치 켜 둬.", "time": "1:10", "day": 23},
				{"from": "me", "text": "아직이야. 끝나면 바로 갈게.", "time": "1:16", "day": 23},
				{"from": "them", "text": "위치 왜 합정이야. 강남 아니었어?", "time": "1:48", "day": 23},
				{"from": "me", "text": "길 잘못 들었어. 금방 나갈게. 전화는 나중에.", "time": "1:51", "day": 23},
				{"from": "them", "text": "괜찮아? 민재가 오늘 회식 없다던데. 그럼 어디야.", "time": "1:57", "day": 23},
				{"from": "me", "text": "이제 택시 탔어. 강남에서. 금방 들어가.", "time": "2:04", "day": 23},
				{"from": "them", "text": "합정에서 멈췄네. 집이 아니잖아.", "time": "2:38", "day": 23},
				{"from": "me", "text": "금방 들어가. 나 도착한 거나 다름없어.", "time": "2:39", "day": 23},
				{"from": "them", "text": "기사님, 하린이가 망원에 도착했대요. 폰만 두고 내렸나 봐요. 가져다 주세요. 폰은 열지 말아 주세요.", "time": "2:41", "day": 23},
			],
			"replies": [
				{"label": "손님분 폰을 보관 중입니다.", "answer": "고마워요. 열어 보지는 말아 주세요. 동생이 그러지 말라고 했어요.", "stays": true},
				{"label": "손님은 합정에서 내리셨어요.", "answer": "합정이요? 하린이는 망원에 도착했다고 했는데요. 폰만 가져다 주세요.", "stays": true},
			],
		},
		{
			"id": "minjae",
			"name": "민재",
			"preview": "오늘 회식 없다고 했잖아. 어디야.",
			"time": "1:22",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "내일 회의 자료 보냈어. 확인하고 자.", "time": "23:18", "day": 22},
				{"from": "me", "text": "응. 오늘은 바로 집 갈게.", "time": "23:24", "day": 22},
				{"from": "them", "text": "오늘 회식 없다고 했잖아. 어디야.", "time": "1:22", "day": 23},
				{"from": "them", "text": "전화했는데 안 받네. 세진 씨한테 회식이라며.", "time": "1:41", "day": 23},
			],
			"replies": [],
		},
		{
			"id": "ride",
			"name": "택시 호출",
			"preview": "오하린 님, 호출이 02:40에 완료 처리되었습니다.",
			"time": "2:40",
			"day": 23,
			"unread": false,
			"messages": [
				{"from": "them", "text": "오하린 님, 호출이 02:40에 완료 처리되었습니다. 하차 장소 망원동.", "time": "2:40", "day": 23},
			],
			"replies": [],
		},
		{
			"id": "unknown",
			"name": "저장되지 않은 번호",
			"preview": "저는 합정에서 내렸어요. 언니한테 그 폰을 주지 마세요.",
			"time": "2:46",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "저는 합정에서 내렸어요. 언니한테 그 폰을 주지 마세요. 언니는 오늘 밤 일을 몰라요.", "time": "2:46", "day": 23},
			],
			"replies": [
				{"label": "누구세요?", "answer": "오하린이에요. 기사님이 합정에서 내려 준 사람이에요. 망원 도착은 제가 언니한테 한 말이에요.", "named": true, "stays": true},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "세진", "kind": "부재중", "time": "2:45", "day": 23, "count": 4},
		{"name": "민재", "kind": "부재중", "time": "1:41", "day": 23, "count": 1},
		{"name": "세진", "kind": "부재중", "time": "2:37", "day": 23, "count": 2},
		{"name": "세진", "kind": "수신", "time": "19:40", "day": 22, "count": 1},
	]


func photos() -> Array:
	return [
		{"id": "ticket", "title": "좌석의 쪽지", "scene": "taxi_ticket", "taken": "12월 23일 02:40", "place": "마포구 합정동", "file": "IMG_0244.JPG", "caption": "뒷좌석. 쪽지에 02:40만 적혀 있다. 계기판과 같은 시각이다."},
		{"id": "seat", "title": "뒷좌석", "scene": "taxi_seat", "taken": "12월 23일 02:41", "place": "마포구 합정동", "file": "IMG_0248.JPG", "caption": "좌석 위에 폰이 놓여 있다. 사람은 없다."},
		{"id": "dash", "title": "앞유리", "scene": "taxi_dash", "taken": "12월 23일 02:28", "place": "마포구", "file": "IMG_0251.JPG", "caption": "비 오는 밤길. 앞유리에 빗방울이 맺혀 있고, 시계는 보이지 않는다. 촬영 시각은 02:28이다."},
	]


func received_photos() -> Array:
	return [
		{"id": "street", "title": "골목", "scene": "taxi_street", "taken": "", "place": "위치 없음", "file": "IMG_2212.JPG", "camera": "모델 15", "caption": "저장되지 않은 번호가 보낸 사진. 택시 옆으로 한 사람이 걸어간다. 얼굴은 보이지 않는다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "mirror", "title": "백미러", "scene": "taxi_mirror", "taken": "12월 23일 02:34", "place": "위치 없음", "file": "IMG_0246.JPG", "left": "29일", "caption": "백미러 안의 뒷길은 비어 있다. 따라오는 차도, 사람도 보이지 않는다."},
		{"id": "alley", "title": "젖은 골목", "scene": "life_dk_street", "taken": "12월 23일 01:49", "place": "마포구", "file": "IMG_0241.JPG", "left": "29일", "caption": "젖은 골목. 셔터가 내려가 있고, 사람은 보이지 않는다. 촬영은 01:49다."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "오늘",
			"when": "12월 23일 02:35",
			"locked": true,
			"body": "01:49 골목 사진은 지운다.\n01:52. 사람이 있었다. 비 때문에 늦게 봤다. 나는 서지 않았다.\n언니한테는 회식이라고 했다. 민재는 회식이 없는 걸 안다.\n\n02:06. 돈을 보내려다 이름을 못 적었다.\n02:40 합정에서 내린다. 다시 가 보려는 것이다.\n폰은 좌석에 둔다. 들고 내리면 위치가 따라온다.",
		},
		{
			"id": "home",
			"title": "귀가",
			"when": "12월 23일 01:40",
			"locked": false,
			"body": "언니에게는 강남 회식.\n끝나면 망원 집에 바로 들어간다.\n위치는 켜 둔다.",
		},
		{
			"id": "cover",
			"title": "언니",
			"when": "12월 23일 01:12",
			"locked": false,
			"body": "회식이라고 해.\n위치 공유는 끄지 마. 끄면 더 물어본다.\n민재한테는 답하지 마.",
		},
		{
			"id": "tomorrow",
			"title": "내일",
			"when": "12월 22일 22:41",
			"locked": false,
			"body": "출근 09:30.\n회의 자료는 민재가 보냄.\n저녁은 비워 둠.",
		},
	]


func places() -> Array:
	return [
		{
			"id": "river",
			"name": "합정 강변",
			"when": "12월 23일 01:52",
			"detail": "회식이라고 한 시각에 이 폰은 여기 있었다. 음악은 01:46에 멈춰 있다.",
			"x": 0.46,
			"y": 0.62,
		},
		{
			"id": "gangnam",
			"name": "강남",
			"when": "12월 23일 01:58",
			"detail": "택시를 탄 곳. 언니에게 말한 회식 장소와 같다. 그 앞의 위치는 강남이 아니다.",
			"x": 0.24,
			"y": 0.30,
		},
		{
			"id": "hapjeong",
			"name": "합정",
			"when": "12월 23일 02:40",
			"detail": "마지막 위치. 호출의 목적지인 망원과 다르다. 이 뒤로 폰은 택시 안에 남아 있었다.",
			"x": 0.48,
			"y": 0.42,
		},
		{
			"id": "mangwon",
			"name": "망원동",
			"when": "12월 22일 18:10",
			"detail": "호출의 목적지이자 집. 오늘 밤 이 폰은 여기 도착하지 않았다. 완료 알림만 이곳을 가리킨다.",
			"x": 0.68,
			"y": 0.36,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "sealed",
			"from": "오하린",
			"subject": "내리기 전에",
			"time": "12월 23일 02:39",
			"locked": true,
			"body": "이 메일을 열었다면, 나는 아직 망원에 도착하지 않은 것이다.\n\n01:52, 합정 강변에서 사람을 쳤다. 나는 그 자리에 서지 않았다.\n언니에게는 강남 회식이 끝났고, 집에 도착했다고 했다.\n\n02:28에 앞유리를 찍었다. 02:34 백미러의 뒷길은 비어 있었다.\n나는 합정에서 내린다. 폰은 기사님 차에 둔다. 언니에게는 이 메일을 보여 주지 마라.",
		},
		{
			"id": "ride",
			"from": "택시 호출",
			"subject": "승차 안내",
			"time": "12월 23일 01:58",
			"locked": false,
			"body": "오하린 님, 강남에서 승차가 확인되었습니다.\n목적지는 망원동입니다.",
		},
		{
			"id": "fare",
			"from": "택시 호출",
			"subject": "하차 영수증",
			"time": "12월 23일 02:40",
			"locked": false,
			"body": "완료 시각 02:40\n완료 장소 망원동\n위치 기록의 마지막 지점은 합정입니다.",
		},
		{
			"id": "office",
			"from": "회사",
			"subject": "내일 출근",
			"time": "12월 22일 18:22",
			"locked": false,
			"body": "12월 23일 09:30 출근입니다.\n오전 회의 자료는 공유 폴더에 올려 두었습니다.",
		},
	]


func cloud_files() -> Array:
	return [
		{
			"id": "share",
			"size": "텍스트 · 1KB",
			"title": "백업 안내",
			"locked": false,
			"body": "보안 질문: 오늘 밤 이 폰의 주인이 택시를 탄 시각.\n위치는 합정까지만 남는다.",
		},
		{
			"id": "log",
			"size": "텍스트 · 2KB",
			"title": "오늘 밤",
			"locked": false,
			"body": "01:46 음악이 멈춤.\n01:49 골목 사진. 이후 삭제됨.\n01:52 합정 강변.\n01:58 강남에서 승차. 목적지는 망원.\n02:34 백미러. 뒷길은 비어 있음.\n02:40 합정에서 하차. 완료 장소는 망원으로 기록됨.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 1.6MB",
			"title": "보내지 않은 말",
			"locked": true,
			"photo": "taxi_mirror",
			"photo_name": "IMG_0246.JPG",
			"photo_facts": "12월 23일 02:34\n원본에서 삭제됨",
			"body": "01:52의 일은 언니에게 말하지 않았다.\n이체도 보내지 못했고, 신고 문구도 남겨 두지 않았다.\n\n망원 도착이라는 문자는 합정에서 내리기 직전에 보냈다.\n그 말을 믿은 사람은 언니뿐이다.",
		},
	]


func morning_photo() -> Dictionary:
	return {
		"id": "morningseat",
		"title": "아침의 뒷좌석",
		"scene": "taxi_morning",
		"taken": "12월 24일 07:10",
		"place": "마포구",
		"file": "IMG_0260.JPG",
		"caption": "아침의 뒷좌석이 비어 있다. 쪽지도, 폰도 없다.",
	}


func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "마포 소식",
		"subject": "새벽 사고",
		"time": "12월 24일 06:52",
		"locked": false,
		"body": "12월 23일 새벽 1시 50분께, 합정 강변에서 사람이 차에 치여 병원으로 옮겨졌습니다.\n현장에는 운전자가 남아 있지 않았습니다.\n\n같은 시각 오하린 님의 위치는 합정 강변이었고, 언니 오세진 님에게는 강남 회식이라고 적혀 있었습니다.\n호출은 02:40에 망원 완료로 처리되었지만, 위치 기록의 마지막 지점은 합정입니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["note:leave", "mail:sealed", "cloud:vault", "mirror"] and tid == "sister":
		reply["sister_saw_secret"] = true
	if item == "ticket" and tid == "sister":
		reply["sister_saw_ticket"] = true
	if item in ["note:leave", "mail:sealed", "cloud:vault"] and tid == "unknown":
		reply["asked_secret"] = true
	return reply


func _again(tid: String) -> String:
	match tid:
		"sister":
			return "아까 봤어요. 폰은 언제 받을 수 있어요?"
		_:
			return "그건 아까 봤어요. 폰 이야기부터 해요."


func _brush(tid: String) -> String:
	match tid:
		"sister":
			return "그런 건 나중에 볼게요. 폰부터 가져와 주세요."
		_:
			return "그런 걸 왜 보내요. 폰만 주세요."


func _said(tid: String, item: String) -> String:
	var lines := {
		"sister": {
			"ticket": "02:40이요? 그때 하린이는 망원에 도착했다고 했어요.",
			"seat": "좌석에 폰만 있다고요? 그래서 연락한 거예요.",
			"dash": "비 오는 길이네요. 망원 쪽으로 와 주세요.",
			"mirror": "뒷길이 비어 있다고요? 하린이는 그 시각에 집에 있었어요.",
			"alley": "이 골목이 어디예요. 하린이는 그 시각에 강남에 있었어요.",
			"note:leave": "사람을 쳤다뇨. 하린이는 회식이었다고 했어요. 그 메모는 보여 주지 마세요.",
			"note:home": "회식이라고 해 놓고 집에 바로 온다는 거예요? 저한테는 그런 말 없었어요.",
			"note:cover": "회식이라고 하라고 적어 둔 거예요? 하린이가 저한테 한 말이 그거예요?",
			"note:tomorrow": "저녁을 비워 뒀다뇨. 하린이는 회식이었다고 했어요.",
			"mail:sealed": "합정에서 내렸다뇨. 하린이는 집에 도착했어요.",
			"mail:ride": "강남에서 탔다면 회식이 끝난 거겠죠. 폰만 주세요.",
			"mail:office": "출근 메일뿐이네요. 하린이는 회식이라고 했어요.",
			"cloud:vault": "그 글은 누가 쓴 거예요. 동생이 나한테 숨긴 거예요?",
			"street": "이 사진, 누가 택시 옆에서 찍은 거예요?",
		},
		"unknown": {
			"ticket": "02:40에 내린 거예요. 망원 도착은 언니를 안심시키려고 한 말이에요.",
			"mirror": "뒷길은 비어 있었어요. 그래서 그 사진을 지웠어요.",
			"alley": "그 사진은 지웠어야 했어요. 언니한테는 보여 주지 마세요.",
			"note:leave": "읽으셨으면 아시겠죠. 언니한테는 보여 주지 마세요.",
			"note:home": "언니에게는 회식이라고 했어요. 실제로는 그 길이 아니었어요.",
			"note:cover": "언니한테 그렇게 말하려고 적어 둔 거예요.",
			"note:tomorrow": "그날 저녁 일정은 없었어요.",
			"mail:sealed": "그 메일은 보내지 않았어요. 언니보다 제가 먼저 받아야 해요.",
			"mail:office": "그날 밤 회사 일정은 없었어요.",
			"cloud:vault": "이체도, 신고도 못 했어요. 그 폰은 언니한테 주면 안 돼요.",
			"dash": "그 시각에는 이미 택시 안이었어요. 그 전 일은 사진에 없어요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"taxi_sister":
			return {
				"title": "망원의 언니",
				"body": "오세진은 폰을 받아 들고 그 자리에서 잠금을 풀었습니다. 암호는 묻지 않았습니다.\n\n그녀는 좌석의 쪽지보다 숨긴 메모를 먼저 열었습니다. 동생이 집에 도착했다는 말은, 메모를 닫은 뒤에야 다시 꺼냈습니다.\n\n오하린의 마지막 위치는 합정이었습니다. 새벽 1시 52분의 위치는 합정 강변이었습니다. 먼저 본 기록은, 이제 언니의 말이 됩니다.",
			}
		"taxi_police":
			return {
				"title": "맡긴 폰",
				"body": "경찰이 도착했을 때 골목에는 아무도 서 있지 않았습니다. 세진의 번호도, 저장되지 않은 번호도 꺼져 있었습니다.\n\n접수 기록에는 습득물, 휴대전화 1대라고 적혔습니다.\n\n당신이 합정에서 내려 준 손님은 아직 돌아오지 않았습니다. 숨긴 메모의 01:52는 그 폰 안에 남아 있었습니다.",
			}
		"taxi_keep":
			return {
				"title": "조수석의 보관함",
				"body": "폰을 보관함에 넣었습니다. 오세진은 집에서 아침을 기다린다고 했습니다.\n\n합정 쪽 골목에서는, 새벽까지 발소리가 한 번 멈췄다가 멀어졌습니다. 01:52의 메모는, 아직 아침까지 이 폰 안에 있습니다.",
			}
		"taxi_morning_sister":
			return {
				"title": "아침의 언니",
				"body": "오세진은 아침에도 동생이 집에 있다고 했습니다. 폰을 건네자 그녀는 숨긴 메모를 먼저 열었습니다. 하린의 이름은, 01:52를 본 뒤에야 불렀습니다.\n\n오하린의 위치 기록은 전날 밤 합정에서 끊겨 있었습니다. 새벽 사고의 운전자는 현장에 남아 있지 않았습니다.",
			}
		"taxi_morning_first":
			return {
				"title": "먼저 온 손님",
				"body": "저장되지 않은 번호의 사람은 신분증을 내밀었습니다. 이름은 오하린이었습니다. 전날 밤 당신이 합정에서 내려 준 손님과 같은 이름이었습니다.\n\n오세진은 그 신분증을 보고도 동생이 집에 도착했다는 말을 거두지 않았습니다. 오하린의 폰은, 망원에 있다고 먼저 들은 사람이 아니라 합정에서 내린 사람에게 갔습니다.",
			}
		_:
			return {
				"title": "아침의 기록",
				"body": "폰은 오세진도, 오하린도 아닌 경찰에게 넘어갔습니다. 숨긴 메모에는 01:52 합정 강변에서 사람을 치고 그대로 갔다고 적혀 있었습니다.\n\n호출은 02:40에 망원 완료로 처리되었지만, 위치 기록의 마지막 지점은 합정이었습니다. 아침 소식은 그 새벽 사고의 운전자가 현장에 없었다고 전했습니다.\n\n당신이 밤에 본 하차 지점과 지워진 백미러 사진이, 그 소식 옆에 남습니다.",
			}
