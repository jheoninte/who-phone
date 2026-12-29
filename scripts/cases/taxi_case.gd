class_name TaxiCase
extends CaseFile
## Case 5, "야간 택시": the driver dropped the passenger at Hapjeong,
## but the ride app says the trip finished in Mangwon, and someone claiming
## to be the passenger is already asking for the phone.

const COMING := "합정으로 돌아갈게요. 망원에서 전화한 사람한테 그 폰을 주지 마세요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 합정으로 갈게요."
const STREET_PHOTO := 0
const HERE := "택시 뒤편 골목이에요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"label": "완료 기록을 보고 연락드릴게요.", "answer": "그 기록까지 봤으면 그 사람한테는 주지 마세요.", "waits": 3},
	{"label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 제가 합정에서 내린 이유는 제가 말할게요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 다음 신호에서 기다릴게요."
const SECOND_CALL := ["저 하린이에요.", "제 폰, 아직 뒷좌석에 있죠.", "망원에서 전화한 사람은 제가 아니에요."]
const SECOND_DECLINED := "안 받아도 돼요. 저는 아직 합정에 있어요."
const SECOND_TAKEN := "기사님이 아니네요. 그 폰은 망원 번호에 주지 마세요."
const SISTER_WAIT := "아직이에요? 망원에서 기다리고 있어요."
const SISTER_WAIT_READ := "읽고 계신 거 알아요. 제 폰만 가져다 주세요."
const MORNING_PUSH := "아침이에요. 그 폰, 아직 차에 있죠. 완료 장소는 보셨나요."


func _init() -> void:
	id = "taxi"
	save_name = "case_taxi.save"
	title = "야간 택시"
	blurb = "당신은 야간 택시 기사입니다. 합정에서 내린 손님의 폰을 두고, 망원에 도착했다는 사람과 다른 번호가 폰을 달라고 합니다."
	notice = "실종과 위치 조작을 다룹니다."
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
			"body": "뒷좌석에는 휴대폰과 접힌 쪽지만 남아 있습니다.\n쪽지에는 02:40만 적혀 있습니다.\n잠금 화면의 호출 알림은\n망원동에서 완료되었다고 합니다.",
		},
		{
			"scene": "taxi_street",
			"title": "망원의 전화",
			"body": "하린이라는 사람이 전화를 겁니다.\n자신은 망원 집에 도착했고,\n폰을 가져다 달라고 합니다.\n열어 보지는 말라고 합니다.",
		},
		{
			"scene": "taxi_mirror",
			"title": "비어 있는 뒷길",
			"body": "저장되지 않은 번호는\n자신이야말로 합정에서 내린 사람이고,\n망원에서 온 전화는 자기 목소리가 아니라고 합니다.\n백미러 사진은 지워져 있다고 합니다.",
		},
		{
			"scene": "taxi_dash",
			"title": "경로를 보고",
			"body": "호출 기록의 목적지는 망원입니다.\n당신이 문을 연 곳은 합정입니다.\n완료 알림의 장소와 실제 하차가 다릅니다.\n\n누구에게 줄지는\n경로와 지워진 사진을 본 뒤에 정하면 됩니다.",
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
	medical_memo = "망원에서 전화한 사람은 내 생일과 집 주소를 압니다.\n그 숫자는 암호가 아닙니다.\n암호는 부재중 전화 횟수와 계기판의 분입니다.\n횟수를 앞에, 분을 뒤에 두고 각각 두 자리로 씁니다."
	emergency_name = "언니"
	emergency_detail = "오세진 · 휴대전화"
	strangers = ["저장되지 않은 번호"]
	contacts = [
		{"name": "망원 번호", "thread": "sister"},
		{"name": "세진", "thread": "junho"},
	]
	call_results = {"망원 번호": "통화 중", "세진": "응답 없음", "저장되지 않은 번호": "통화 중"}

	first_thread = "unknown"
	first_text = "완료 알림은 망원인데, 저는 합정에서 내렸어요. 그 폰의 백미러를 먼저 보세요."
	caller = "망원 번호"
	call_lines = ["여보세요, 기사님이죠?", "저 하린이에요. 망원 집에 도착했어요. 폰만 두고 내렸나 봐요.", "열어 보지 말고 망원으로 가져다 주세요.", "저는 집 앞에서 기다릴게요."]
	followup = {
		"thread": "sister",
		"accepted": "통화 고마워요. 경로는 나중에 보고, 폰은 차에 둬 주세요. 제가 가지러 갈게요.",
		"declined": "전화를 안 받으시네요. 제 폰, 경로보다 먼저 가져와 주세요.",
	}
	missed = 4
	read_mail = ["ride", "fare"]

	moments = {
		"night": {"thread": "sister", "question": "제 폰, 이제 받을 수 있을까요?", "replies": [
			{"label": "전화한 분께 드릴게요.", "answer": "고마워요. 나머지는 제가 볼게요.", "ending": "taxi_sister"},
			{"label": "경찰에 맡기겠습니다.", "answer": "제 폰인데 왜 경찰이에요.", "ending": "taxi_police"},
			{"label": "아침까지 보관하겠습니다.", "answer": "그럼 저는 망원에서 기다릴게요.", "ending": "taxi_keep"},
		]},
		"morning": {"thread": "unknown", "question": "아침이 됐네요. 그 폰, 누구에게 줄 건가요?", "replies": [
			{"label": "전화한 분께 드릴게요.", "answer": "그럼 그 기록은 그 사람만 보겠네요.", "morning": "taxi_morning_sister"},
			{"label": "먼저 온 분께 드릴게요.", "answer": "고마워요. 그쪽으로 갈게요.", "morning": "taxi_morning_first"},
			{"label": "경찰에 직접 낼게요.", "answer": "그렇게 해 주세요. 저도 가서 말할게요.", "morning": "taxi_morning_police"},
		]},
	}
	continues = "taxi_keep"
	continue_label = "아침까지 보관하기"
	morning_photo_id = "morningseat"
	morning_messages = [
		{"thread": "sister", "text": "아침이에요. 저는 아직 망원에 있어요. 폰은요?"},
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
		"image": "taxi_map", "focus": "hapjeong", "route": ["gangnam", "hapjeong", "mangwon"], "status": "위치 서비스 켜짐",
		"names": [["강남", Vector2(0.22, 0.28)], ["합정", Vector2(0.48, 0.42)], ["망원", Vector2(0.70, 0.34)], ["한강", Vector2(0.52, 0.78), Color("6b7f92")]],
	}
	weather = {
		"place": "마포구", "now": "1°", "sky": "비", "range": "최고 4°  최저 -1°", "note": "새벽까지 비가 이어집니다.",
		"hours": [1, 1, 0, 0, 0, -1, -1, 0, 1, 2, 3, 3, 4, 4], "lows": [-1, -2, 0, 1, -1, 0], "highs": [4, 3, 5, 6, 4, 3], "clear_days": [2, 4],
	}
	memory = {"scene": "taxi_street", "over": "오늘 밤", "title": "합정"}
	note_widget = {"title": "귀가", "body": "언니에게는 망원 집.\n완료 버튼은 내가 누르지 않는다."}
	agenda = "출근 12월 23일 09:30"
	camera = {"scene": "taxi_dash", "title": "운전석", "caption": "방금 이 폰으로 찍은 택시 앞유리."}
	first_shot = 330
	wifi = {
		"name": "TAXI_1842",
		"rows": [{"title": "TAXI_1842", "sub": "마지막 연결 12월 23일 02:41"}, {"title": "자동 연결", "value": "켬"}, {"title": "HOME_MANGWON", "value": "저장됨"}],
		"footer": "완료 처리 뒤에도 이 폰은 택시 와이파이에 남아 있었습니다.",
	}
	charged = "12월 23일 02:12까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 찾기", "value": "켬"}], "footer": "마지막 위치는 합정입니다. 망원동 도착은 남아 있지 않습니다."}
	account = "harin.oh@메일 · 클라우드"
	storage = "128GB 중 91GB 사용"
	extras = ["music", "transit", "bank", "delivery"]
	life = [
		{"id": "life_cafe", "title": "카페", "scene": "life_dk_cafe", "taken": "12월 21일 15:36", "place": "마포구", "file": "IMG_0211.JPG", "caption": "창가 자리의 아이스 커피."},
		{"id": "life_bag", "title": "현관", "scene": "life_dk_bag", "taken": "12월 20일 19:14", "place": "마포구", "file": "IMG_0196.JPG", "caption": "현관에 내려 둔 가방과 열쇠."},
		{"id": "life_street", "title": "거리", "scene": "life_dk_street", "taken": "12월 19일 18:47", "place": "마포구", "file": "IMG_0180.JPG", "caption": "비 온 뒤의 저녁 거리."},
		{"id": "life_sink", "title": "욕실", "scene": "life_dk_sink", "taken": "12월 18일 08:05", "place": "마포구", "file": "IMG_0162.JPG", "caption": "출근 전의 세면대."},
	]
	pockets = {
		"music": {"title": "음악", "now": "퇴근길", "detail": "일시 정지 · 01:46", "elapsed": "1:33", "length": "3:56", "rows": [["혼자 걷는 밤", "재생 목록 · 15곡"], ["아침", "재생 목록 · 8곡"], ["버스", "재생 목록 · 12곡"]], "footer": "마지막 재생은 12월 23일 01:46입니다."},
		"transit": {"title": "교통", "balance": "12,400원", "detail": "최근 사용 · 망원", "rows": [["12월 22일", "망원 · 버스"], ["12월 21일", "홍대입구 · 지하철"], ["12월 20일", "합정 · 버스"]], "footer": "교통카드는 이 휴대폰에 등록되어 있습니다."},
		"bank": {"title": "은행", "balance": "642,180원", "account": "주거래 · 생활비", "rows": [["12월 21일", "카페 · 5,500원"], ["12월 20일", "교통 · 1,500원"], ["12월 19일", "편의점 · 3,200원"], ["12월 18일", "점심 · 8,000원"]], "footer": "최근 이체는 없습니다."},
		"delivery": {"title": "배달", "address": "기본 주소 · 망원동", "rows": [["12월 21일", "마라탕 · 배달 완료"], ["12월 18일", "김밥 · 배달 완료"], ["12월 15일", "생수 · 배달 완료"]], "footer": "최근 주문은 문 앞에 두기로 되어 있습니다."},
	}


func new_run() -> CaseRuntime:
	return TaxiRun.new()


func new_story() -> StoryDirector:
	return TaxiStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "택시 호출", "body": "오하린 님, 호출이 02:40에 완료 처리되었습니다. 하차 장소 망원동.", "thread": "ride", "time": "2:40"},
		{"app": "phone", "title": "망원 번호", "body": "부재중 전화 (4)", "time": "2:45"},
		{"app": "messages", "title": "망원 번호", "body": "기사님 저 하린이에요. 망원에 도착했어요.", "thread": "sister", "time": "2:41"},
	]


func threads() -> Array:
	return [
		{
			"id": "sister",
			"name": "망원 번호",
			"preview": "기사님 저 하린이에요. 망원에 도착했어요.",
			"time": "2:41",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "회식 길어져? 위치 공유 켜 둬.", "time": "1:10", "day": 23},
				{"from": "me", "text": "강남에서 아직이야. 끝나면 바로 갈게.", "time": "1:16", "day": 23},
				{"from": "them", "text": "위치 보니까 합정인데. 집이 아니야?", "time": "2:38", "day": 23},
				{"from": "me", "text": "잠깐 들른 거야. 곧 들어가.", "time": "2:39", "day": 23},
				{"from": "them", "text": "기사님 저 하린이에요. 망원에 도착했어요. 폰만 두고 내렸나 봐요.", "time": "2:41", "day": 23},
			],
			"replies": [
				{"label": "손님분 폰을 보관 중입니다.", "answer": "고마워요. 열어 보지는 말아 주세요. 제가 망원에서 기다릴게요.", "stays": true},
				{"label": "호출은 망원에서 완료로 되어 있어요.", "answer": "맞아요. 저는 집에 도착했어요. 폰만 두고 내린 거예요.", "stays": true},
			],
		},
		{
			"id": "junho",
			"name": "세진",
			"preview": "하린이가 망원 도착이라고 했어. 너는 어디야.",
			"time": "2:43",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "합정에서 내리지 마. 집이 아니야.", "time": "2:18", "day": 23},
				{"from": "me", "text": "2시 40분에 내릴게. 완료는 누르지 마.", "time": "2:22", "day": 23},
				{"from": "them", "text": "완료가 벌써 망원으로 찍혔어. 네가 누른 거야?", "time": "2:41", "day": 23},
				{"from": "me", "text": "나는 안 눌렀어. 폰은 차에 둔다.", "time": "2:42", "day": 23},
				{"from": "them", "text": "하린이가 망원 도착이라고 했어. 너는 어디야.", "time": "2:43", "day": 23},
			],
			"replies": [
				{"label": "하린 씨 폰을 보관 중입니다.", "answer": "그 폰, 망원에서 전화한 사람한테 주지 마세요. 하린이는 아직 합정에 있어요.", "stays": true},
			],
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
			"preview": "완료 알림은 망원인데, 저는 합정에서 내렸어요.",
			"time": "2:46",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "완료 알림은 망원인데, 저는 합정에서 내렸어요. 그 폰의 백미러를 먼저 보세요. 망원에서 전화한 사람한테 주지 마세요.", "time": "2:46", "day": 23},
			],
			"replies": [
				{"label": "누구세요?", "answer": "오하린이에요. 기사님이 합정에서 내려 준 사람이에요. 망원 번호는 제 폰을 보고 있는 사람이에요.", "named": true, "stays": true},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "망원 번호", "kind": "부재중", "time": "2:45", "day": 23, "count": 4},
		{"name": "세진", "kind": "부재중", "time": "2:37", "day": 23, "count": 2},
		{"name": "세진", "kind": "수신", "time": "19:40", "day": 22, "count": 1},
	]


func photos() -> Array:
	return [
		{"id": "ticket", "title": "좌석의 쪽지", "scene": "taxi_ticket", "taken": "12월 23일 02:40", "place": "마포구 합정동", "file": "IMG_0244.JPG", "caption": "뒷좌석. 쪽지에 02:40만 적혀 있다. 계기판과 같은 시각이다."},
		{"id": "seat", "title": "뒷좌석", "scene": "taxi_seat", "taken": "12월 23일 02:41", "place": "마포구 합정동", "file": "IMG_0248.JPG", "caption": "폰을 좌석에 두고 찍은 차 안 사진. 완료 처리보다 1분 늦다."},
		{"id": "dash", "title": "앞유리", "scene": "taxi_dash", "taken": "12월 23일 02:28", "place": "마포구", "file": "IMG_0251.JPG", "caption": "비 오는 밤길. 앞유리에 빗방울이 맺혀 있다. 촬영은 02:28."},
	]


func received_photos() -> Array:
	return [
		{"id": "street", "title": "골목", "scene": "taxi_street", "taken": "", "place": "위치 없음", "file": "IMG_2212.JPG", "camera": "모델 15", "caption": "저장되지 않은 번호가 보낸 사진. 택시 옆으로 사람이 걸어간다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "mirror", "title": "백미러", "scene": "taxi_mirror", "taken": "12월 23일 02:34", "place": "위치 없음", "file": "IMG_0246.JPG", "left": "29일", "caption": "합정으로 가는 길. 백미러 안의 뒷길은 비어 있다. 따라오는 차는 보이지 않는다."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "오늘",
			"when": "12월 23일 02:35",
			"locked": true,
			"body": "합정에서 내린다. 완료 버튼은 내가 누르지 않는다.\n폰은 좌석에 둔다. 들고 내리면 완료 위치가 나를 따라온다.\n백미러에는 차가 없었다. 그 사진은 지운다.",
		},
		{
			"id": "home",
			"title": "귀가",
			"when": "12월 23일 01:40",
			"locked": false,
			"body": "언니에게는 망원 집.\n호출 화면은 다른 기기에서도 열려 있다.\n목적지를 누가 고쳤는지, 내리기 전에 확인한다.",
		},
	]


func places() -> Array:
	return [
		{
			"id": "hapjeong",
			"name": "합정",
			"when": "12월 23일 02:40",
			"detail": "마지막 위치. 완료 알림의 망원동과 다르다. 이 뒤로 폰은 움직이지 않았다.",
			"x": 0.48,
			"y": 0.42,
		},
		{
			"id": "gangnam",
			"name": "강남",
			"when": "12월 23일 01:58",
			"detail": "택시를 탄 곳. 회식이 끝난 뒤였다.",
			"x": 0.24,
			"y": 0.30,
		},
		{
			"id": "mangwon",
			"name": "망원동",
			"when": "12월 22일 18:10",
			"detail": "호출의 목적지. 오늘 밤 이 폰은 여기 도착하지 않았다. 완료 알림만 이곳을 가리킨다.",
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
			"body": "이 메일을 열었다면, 나는 아직 망원에 도착하지 않은 것이다.\n\n02:28, 앞유리 너머로 길이 보였다. 02:34 백미러의 뒷길은 비어 있었다.\n호출 화면의 목적지는 승차 뒤에 망원동으로 바뀌어 있었다. 나는 그 수정을 하지 않았다.\n\n나는 합정에서 내린다. 완료는 누르지 않는다. 폰은 기사님 차에 둔다.",
		},
		{
			"id": "ride",
			"from": "택시 호출",
			"subject": "승차 안내",
			"time": "12월 23일 01:58",
			"locked": false,
			"body": "오하린 님, 강남에서 승차가 확인되었습니다.\n처음 입력된 목적지는 합정이었습니다.",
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
			"body": "12월 23일 09:30 출근입니다.\n오늘 밤 당직은 없습니다.",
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
			"body": "01:58 강남에서 승차. 처음 목적지는 합정.\n02:11 목적지가 망원동으로 바뀜.\n02:34 백미러. 뒷길은 비어 있음.\n02:40 완료 처리. 장소는 망원동으로 기록됨.\n02:41 좌석에 폰을 둠.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 1.6MB",
			"title": "다른 기기의 완료",
			"locked": true,
			"photo": "taxi_mirror",
			"photo_name": "IMG_0246.JPG",
			"photo_facts": "12월 23일 02:34\n원본에서 삭제됨",
			"body": "02:40 완료 버튼은 이 폰에서 눌리지 않았다.\n같은 호출이 다른 기기에서 열려 있었고, 완료 장소만 망원동으로 저장되었다.\n\n그 기기의 이름은 이 백업에 남아 있지 않다.\n다만 완료 직후 이 폰으로 온 첫 문자는, 망원에 도착했다는 문장이었다.",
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
		"from": "택시 호출",
		"subject": "유실물 접수",
		"time": "12월 24일 06:52",
		"locked": false,
		"body": "12월 23일 02:52에 합정에서 빈 차로 다시 출발했습니다.\n손님 오하린 님의 호출은 02:40에 망원동 완료로 처리되었지만, 위치 기록의 마지막 지점은 합정입니다.\n\n완료 버튼은 승객 휴대전화가 아니라 다른 기기에서 눌렸습니다.\n처음 입력된 목적지는 합정이었고, 02:11에 망원동으로 바뀌었습니다.\n호출에 적힌 비상 연락처는 오세진 님입니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["mirror", "cloud:vault", "mail:sealed", "note:home"] and tid == "sister":
		reply["sister_saw_mirror"] = true
	if item == "ticket" and tid == "sister":
		reply["sister_saw_ticket"] = true
	if item in ["mirror", "note:leave", "cloud:vault"] and tid in ["junho", "unknown"]:
		reply["asked_mirror"] = true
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
		"junho":
			return "그 기록은 망원 번호에 보여 주지 마세요."
		_:
			return "그런 걸 왜 보내요. 폰만 주세요."


func _said(tid: String, item: String) -> String:
	var lines := {
		"sister": {
			"ticket": "02:40이요? 그때 저는 망원에 도착했어요. 폰만 차에 남은 거예요.",
			"seat": "좌석에 폰만 있다고요? 그래서 연락한 거예요.",
			"dash": "비 오는 길이네요. 망원 쪽으로 와 주세요.",
			"mirror": "뒷길이 비어 있다고요? 저는 그 시각에 집에 있었어요.",
			"note:leave": "완료를 누르지 않았다뇨. 호출은 이미 끝나 있는데요.",
			"note:home": "목적지를 누가 고쳤다는 메모요? 목적지는 처음부터 망원이었어요.",
			"mail:sealed": "합정에서 내렸다뇨. 저는 망원에 있어요.",
			"mail:ride": "처음 목적지가 합정이었다니요. 저는 그런 적 없어요.",
			"cloud:vault": "다른 기기라니요. 그 이야기는 하지 마세요. 폰부터 주세요.",
			"street": "이 사진, 누가 택시 옆에서 찍은 거예요?",
		},
		"junho": {
			"ticket": "그 쪽지 시각에 완료가 망원으로 찍혔어요. 하린이는 합정에 있어요.",
			"mirror": "뒷길이 비어 있네요. 따라온 차가 있었다는 말은 듣지 못했어요.",
			"note:leave": "완료를 누르지 않고 폰을 두고 내린 거예요. 그 메모는 하린이 글씨예요.",
			"note:home": "호출 화면이 다른 기기에서도 열려 있었다니. 그 폰은 망원 번호에 주면 안 돼요.",
			"mail:sealed": "목적지가 승차 뒤에 바뀌었다면, 하린이가 고친 게 아니에요.",
			"cloud:vault": "완료가 다른 기기에서 눌렸으면, 망원에서 전화한 사람이 그 기록을 원하는 거예요.",
			"seat": "좌석 사진이네요. 하린이는 그 뒤에 내렸어요.",
		},
		"unknown": {
			"ticket": "02:40에 내린 거예요. 망원 도착이라는 문자는 제가 보낸 게 아니에요.",
			"mirror": "뒷길은 비어 있었어요. 그래서 그 사진을 지웠어요.",
			"note:leave": "완료 위치가 따라오지 않게 폰을 두고 내린 거예요.",
			"mail:sealed": "목적지가 바뀐 걸 읽었으면, 망원 번호에 폰을 주면 안 돼요.",
			"cloud:vault": "완료 버튼은 제 폰에서 눌리지 않았어요. 이제 아시겠죠.",
			"note:home": "호출 화면을 다른 기기가 보고 있었어요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"taxi_sister":
			return {
				"title": "망원의 전화",
				"body": "망원에서 전화한 사람은 폰을 받아 들고 그 자리에서 잠금을 풀었습니다. 암호는 묻지 않았습니다.\n\n그 사람은 좌석의 쪽지보다 호출 완료 화면을 먼저 열었습니다. 합정에서 내렸다는 말은, 화면을 닫은 뒤에야 부정했습니다.\n\n오하린의 마지막 위치는 합정이었습니다. 완료 알림만 망원동을 가리키고 있었습니다. 먼저 본 기록은, 이제 망원 번호의 말이 됩니다.",
			}
		"taxi_police":
			return {
				"title": "맡긴 폰",
				"body": "경찰이 도착했을 때 골목에는 아무도 서 있지 않았습니다. 망원 번호도, 저장되지 않은 번호도 꺼져 있었습니다.\n\n접수 기록에는 습득물, 휴대전화 1대라고 적혔습니다.\n\n당신이 합정에서 내려 준 손님은 아직 돌아오지 않았습니다. 호출 기록의 완료 장소는 여전히 망원동이었습니다.",
			}
		"taxi_keep":
			return {
				"title": "조수석의 보관함",
				"body": "폰을 보관함에 넣었습니다. 망원 번호는 집에서 아침을 기다린다고 했습니다.\n\n합정 쪽 골목에서는, 새벽까지 발소리가 한 번 멈췄다가 멀어졌습니다. 완료 버튼이 어느 기기에서 눌렸는지는, 아직 아침 기록에만 있습니다.",
			}
		"taxi_morning_sister":
			return {
				"title": "아침의 망원",
				"body": "망원에서 전화한 사람은 아침에도 도착했다고 했습니다. 폰을 건네자 그 사람은 완료 장소라는 말을 먼저 찾았습니다. 하린의 이름은, 그다음에야 불렀습니다.\n\n오하린의 위치 기록은 전날 밤 합정에서 끊겨 있었습니다. 호출의 완료 장소만 망원동으로 남아 있었습니다.",
			}
		"taxi_morning_first":
			return {
				"title": "먼저 온 손님",
				"body": "저장되지 않은 번호의 사람은 신분증을 내밀었습니다. 이름은 오하린이었습니다. 전날 밤 당신이 합정에서 내려 준 손님과 같은 이름이었습니다.\n\n망원 번호는 그 신분증을 보고도 도착했다는 말을 거두지 않았습니다. 오하린의 폰은, 망원에 있다고 먼저 말한 사람이 아니라 합정에서 내린 사람에게 갔습니다.",
			}
		_:
			return {
				"title": "아침의 기록",
				"body": "폰은 망원 번호도, 오하린도 아닌 경찰에게 넘어갔습니다. 호출은 02:40에 망원동 완료로 처리되었지만, 위치 기록의 마지막 지점은 합정이었습니다.\n\n완료 버튼은 승객 휴대전화가 아니라 다른 기기에서 눌렸고, 처음 목적지는 승차 뒤에 바뀌어 있었습니다.\n\n당신이 밤에 본 하차 지점과 지워진 백미러 사진이, 유실물 접수 옆에 남습니다.",
			}
