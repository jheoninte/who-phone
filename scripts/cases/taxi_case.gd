class_name TaxiCase
extends CaseFile
## Case 5, "야간 택시": a passenger left the phone on the seat in Hapjeong,
## and two numbers ask for it back with different stories.

const JIAN_LINES := [
	"제 폰 도둑맞았어요. 합정역 4번 출구 앞 편의점입니다. 빌린 폰으로 보냅니다.",
	"망원 쪽에서 전화 왔으면 절대 주지 마세요. 그 여자가 훔친 겁니다.",
	"아저씨, 검은 후드 코트 입고 있었어요. 제발 여기로 돌려주세요.",
]
const SAFE_REPLY := {"label": "네, 금방 가겠습니다.", "answer": "그래요. 열어 보지는 마세요.", "stays": true}
const NAME_REPLY := {"label": "기록에는 임지안입니다. 머리는요?", "answer": "언니 명의로 쓴 폰이라 그래요. 저는 단발이고, 망원 오피스텔에 혼자 살아요. 확인만 하지 말고 빨리 오세요.", "caught_name": true, "stays": true}
const DROP_REPLY := {"label": "손님은 합정에서 내렸습니다.", "answer": "중간에 잠깐 내렸다가 걸어왔어요. 폰 화면만 끄고 계세요. 2분이면 나갈게요.", "caught_drop": true, "stays": true}
const EXPOSE_REPLY := {"label": "임도경 씨죠? 하린이 아니에요.", "answer": "보셨네요. 하린 아니에요. 지안이 언니예요. 그 안에 집안일이 다 들어 있어요. 지금 내려가고 있으니 거기 서 계세요.", "expose": true, "stays": true}
const SAW_HIDDEN := "그 사진은 보지 마세요. 폰은 잠근 채로 두세요."
const SAW_CHAT := "그 대화는 지운 줄 알았어요. 열지 말았어야 해요."
const SAW_NOTE := "그 메모는 집안일이에요. 폰을 가져오세요. 거기 서 계세요."
const FIRST_JIAN := "아저씨 이 문자 보시죠"
const HERE := "아저씨, 저쪽 골목 비상등 켜진 택시 맞죠? 그 여자 말 듣지 마세요. 3분이면 갑니다."
const HERE_REPLIES := [
	{"label": "메모를 보고 다시 연락드릴게요.", "answer": "그 메모까지 봤으면 망원 쪽에는 주지 마세요.", "waits": 3},
	{"label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 저는 폰만 받으러 가는 거예요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 아직 합정 쪽에 있어요."
const SECOND_CALL := ["아저씨, 제 폰이에요.", "망원에서 온 전화는 받지 마세요.", "저는 합정에 있어요."]
const SECOND_DECLINED := "안 받으셔도 돼요. 그거 제 폰이에요. 망원에서 온 전화는 받지 마세요. 저는 아직 합정에 있어요."
const SECOND_CUT := "끊으셨네요. 그거 제 폰이에요. 저는 합정에 있어요. 망원에는 주지 마세요."
const SECOND_TAKEN := "기사님이 아니네요. 그 폰, 망원에는 주지 마세요."
const SISTER_WAIT := "기사님, 지금 어디세요? 망원 골목으로 오고 계시죠? 안 보여서요."
const SISTER_WAIT_READ := "읽고 계신 거 알아요. 폰 화면만 끄고 와 주세요."
const SISTER_CLOSE := "움직이지 마세요. 300m 앞입니다. 폰 그대로 건네시면 돈은 말씀하신 대로 드립니다."
const MORNING_PUSH := "아침이에요. 그 폰, 아직 차에 있죠. 402호 소식은 보셨나요."


func _init() -> void:
	id = "taxi"
	save_name = "case_taxi.save"
	title = "야간 택시"
	blurb = "당신은 야간 택시 기사입니다. 합정에서 내린 손님의 폰이 뒷좌석에 남아 있고, 하린이라는 사람이 그 폰을 가져다 달라고 합니다."
	notice = "사고와 은폐를 다룹니다."
	genre = "범죄 드라마"
	level = "어려움"
	tags = ["사고", "은폐"]
	price = "₩5,500"
	prologue = [
		{
			"scene": "taxi_wallpaper",
			"title": "합정에서 내린 손님",
			"body": "12월 23일, 새벽 2시 47분.\n당신은 야간 택시 기사입니다.\n\n목적지는 망원이었는데\n손님은 합정 골목에서 내렸습니다.\n계기판에는 02:40이 남아 있습니다.",
		},
		{
			"scene": "taxi_dash",
			"title": "좌석에 남은 폰",
			"body": "뒷좌석에는 휴대폰만 남아 있습니다.\n메모지에는 02:40 합정 하차와\n검은 코트가 적혀 있습니다.\n호출 완료 알림은 망원을 가리킵니다.",
		},
		{
			"scene": "taxi_mirror",
			"title": "비어 있는 뒷길",
			"body": "백미러 안의 길은 비어 있습니다.\n따라오는 차도, 사람도 없습니다.\n잠시 뒤 저장되지 않은 번호가\n전화를 걸어 올 것입니다.",
		},
		{
			"scene": "taxi_face",
			"title": "연락처의 정하린",
			"body": "연락처에는 정하린이 있습니다.\n어젯밤의 대화는\n아직 읽지 않은 채로\n메시지에 남아 있습니다.",
		},
		{
			"scene": "taxi_door",
			"title": "누구에게 줄지",
			"body": "다른 번호는 폰을 도둑맞았다고 합니다.\n두 사람은 서로 주지 말라고 합니다.\n\n누구에게 줄지는\n이 폰의 기록을 본 뒤에 정하면 됩니다.",
		},
	]
	clock = [23, 2, 47, 41]
	morning_clock = [24, 9, 12, 36]
	wallpaper = "taxi_wallpaper"
	home_dim = 0.34

	owner = "임지안"
	owner_short = "지안"
	age = "만 31세"
	birthday = "1995년 4월 18일"
	passcode = "0240"
	passcode_hint = "의료 정보를 보세요. 생일과 402호는 암호가 아닙니다. 잠금 화면의 호출 완료 시각입니다."
	medical_memo = "생일과 402호는 암호가 아닙니다.\n암호는 오늘 호출이 완료된 시각입니다.\n잠금 화면의 완료 알림을 보세요."
	emergency_name = "언니"
	emergency_detail = "저장되지 않은 번호 · 휴대전화"
	strangers = ["010-****-7741", "010-****-9012"]
	contacts = [
		{"name": "정하린", "thread": "harin"},
		{"name": "010-****-7741", "thread": "sister"},
		{"name": "010-****-9012", "thread": "unknown"},
	]
	call_results = {"정하린": "응답 없음", "010-****-7741": "통화 중", "010-****-9012": "통화 중"}

	first_thread = "unknown"
	first_text = "아저씨 이 문자 보시죠"
	caller = "010-****-7741"
	call_lines = [
		"여보세요? 기사님, 방금 망원동에서 내린 손님인데요. 뒷좌석에 폰을 두고 내렸어요.",
		"저 하린이에요. 급한 연락 올 게 많아서요. 절대 열어 보지 마시고, 망원 골목 끝 편의점 앞으로 좀 가져다 주시겠어요? 사례는 넉넉히 드릴게요.",
	]
	followup = {
		"thread": "sister",
		"accepted": "통화 고마워요. 열어 보지 말고 망원 골목 끝 편의점 앞으로 와 주세요.",
		"declined": "전화를 안 받으시네요. 저 하린이에요. 방금 망원동에서 내리면서 뒷좌석에 폰을 두고 왔어요. 열어 보지 말고 망원 골목 끝 편의점 앞으로 가져다 주세요.",
		"cut": "전화가 끊겼네요. 저 하린이에요. 방금 망원동에서 내린 손님인데, 뒷좌석에 폰을 두고 왔어요. 열어 보지 말고 망원 골목 끝 편의점 앞으로 와 주세요.",
	}
	missed = 0
	read_mail = ["ride", "fare"]

	moments = {
		"night": {"thread": "sister", "question": "기사님, 지금 어디세요? 폰은 언제 받을 수 있을까요?", "replies": [
			{"label": "망원으로 가서 건네겠습니다.", "answer": "고마워요. 화면은 잠긴 채로 두세요.", "ending": "taxi_dokyeong"},
			{"label": "합정에서 돌려주겠습니다.", "answer": "합정이요? 거기는 가지 마세요.", "ending": "taxi_jian"},
			{"label": "지구대로 가겠습니다.", "answer": "경찰이요? 그 폰은 집 일이에요.", "ending": "taxi_police"},
			{"label": "아침까지 보관하겠습니다.", "answer": "그럼 저는 망원에서 기다릴게요.", "ending": "taxi_keep"},
		]},
		"morning": {"thread": "unknown", "question": "아침이 됐네요. 그 폰, 누구에게 줄 건가요?", "replies": [
			{"label": "망원으로 건네겠습니다.", "answer": "그럼 그 기록은 그 사람만 보겠네요.", "morning": "taxi_morning_dokyeong"},
			{"label": "합정으로 돌려주겠습니다.", "answer": "고마워요. 그쪽으로 갈게요.", "morning": "taxi_morning_jian"},
			{"label": "기록을 남기고 112에 알리겠습니다.", "answer": "그렇게까지 하실 필요는 없어요.", "morning": "taxi_morning_dark"},
		]},
	}
	continues = "taxi_keep"
	continue_label = "아침까지 보관하기"
	morning_photo_id = "morningseat"
	morning_messages = [
		{"thread": "sister", "text": "아침이에요. 그 폰, 아직 차에 있죠."},
		{"thread": "unknown", "text": "경찰이 오기 전에, 그 폰을 다시 생각해 주세요."},
	]

	mail_passcode = ""
	mail_home = "메일"
	mail_sealed = ""
	mail_prompt = ""
	album_passcode = "0402"
	album_prompt = "앨범을 열려면\n상수동 402호를 네 자리로 넣으십시오."
	note_passcode = "0922"
	note_prompt = "이 메모는 잠겨 있습니다.\n우리가 바꾼 날짜, 네 자리를 입력하세요."
	cloud_passcode = "0218"
	cloud_question = "오늘 밤 이 폰으로 택시에 오른 시각"
	cloud_status = "5GB 중 2.4GB 사용 · 마지막 백업 12월 23일 02:36"

	map = {
		"image": "taxi_map", "focus": "hapjeong", "route": ["seogyo", "sangsu", "hapjeong"], "status": "위치 서비스 켜짐",
		"names": [["서교", Vector2(0.28, 0.30)], ["상수", Vector2(0.46, 0.40)], ["합정", Vector2(0.58, 0.48)], ["망원", Vector2(0.74, 0.34)], ["한강", Vector2(0.52, 0.80), Color("6b7f92")]],
	}
	weather = {
		"place": "마포구", "now": "1°", "sky": "비", "range": "최고 4°  최저 -1°", "note": "새벽까지 비가 이어집니다.",
		"hours": [1, 1, 0, 0, 0, -1, -1, 0, 1, 2, 3, 3, 4, 4], "lows": [-1, -2, 0, 1, -1, 0], "highs": [4, 3, 5, 6, 4, 3], "clear_days": [2, 4],
	}
	memory = {"scene": "taxi_mirror", "over": "오늘 밤", "title": "합정"}
	note_widget = {"title": "귀가", "body": "원본 받기 전에는\n집에 가지 말 것."}
	agenda = "12월 24일 강제추심"
	camera = {"scene": "taxi_dash", "title": "운전석", "caption": "방금 이 폰으로 찍은 택시 앞유리."}
	first_shot = 410
	wifi = {
		"name": "TAXI_1842",
		"rows": [{"title": "TAXI_1842", "sub": "마지막 연결 12월 23일 02:41"}, {"title": "자동 연결", "value": "켬"}, {"title": "HOME_MANGWON", "value": "저장됨"}],
		"footer": "완료 처리 뒤에도 이 폰은 택시 와이파이에 남아 있었습니다.",
	}
	charged = "12월 23일 02:12까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 찾기", "value": "켬"}, {"title": "임도경", "value": "공유 중"}], "footer": "00:42에 상수동 오피스텔 인근에 있었고, 마지막 위치는 합정입니다. 망원 도착은 남아 있지 않습니다."}
	account = "jian.lim@메일 · 클라우드"
	storage = "128GB 중 88GB 사용"
	extras = ["music", "health", "calendar", "news", "bank"]
	life = []
	pockets = {
		"music": {"title": "음악", "now": "밤 운전", "detail": "일시 정지 · 01:46", "elapsed": "1:12", "length": "3:40", "rows": [["밤 운전", "재생 목록 · 11곡"], ["아침", "재생 목록 · 6곡"]], "footer": "01:46에 멈춘 뒤로 다시 재생하지 않았습니다."},
		"health": {"title": "건강", "stats": [["심박", "01:21 · 132"], ["걸음", "01:54 이후 적음"], ["수면", "기록 없음"]], "rows": [["오늘 밤", "01:21 이후 심박이 높게 유지됨"]], "footer": "최근 기록은 이 휴대폰에 저장되어 있습니다."},
		"calendar": {"title": "캘린더", "rows": [["12월 22일", "22:10 입금"], ["12월 23일", "상수 402"], ["12월 24일", "추심 예정"]], "footer": "24일 이후 일정은 비워 두었습니다."},
		"news": {"title": "뉴스", "rows": [["날씨", "마포구, 새벽까지 비"], ["교통", "합정 이면도로, 빗길 서행"], ["지역", "망원시장 새벽 배송 지연"]], "footer": "관심 지역은 마포구입니다."},
		"bank": {"title": "은행", "balance": "25,014,200원", "account": "주거래 · 생활비", "rows": [["12월 22일", "22:10 · 입금 25,000,000원 · 임도경"], ["12월 22일", "메모 · 합의 마무리"], ["12월 21일", "편의점 · 2,400원"]], "footer": "입금자명은 임도경이고, 메모는 합의 마무리입니다."},
	}


func new_run() -> CaseRuntime:
	return TaxiRun.new()


func new_story() -> StoryDirector:
	return TaxiStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "택시 호출", "body": "호출이 02:40에 완료 처리되었습니다. 하차 장소 망원동.", "thread": "ride", "time": "2:40"},
		{"app": "messages", "title": "010-****-7741", "body": "원본 지운 거 맞지? 답장해.", "thread": "sister", "time": "2:36"},
		{"app": "bank", "title": "은행", "body": "입금 25,000,000원 · 임도경 · 합의 마무리", "time": "22:10"},
	]


func threads() -> Array:
	return [
		{
			"id": "sister",
			"name": "010-****-7741",
			"preview": "원본 지운 거 맞지? 답장해.",
			"time": "2:36",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "들어갔어?", "time": "22:38", "day": 22},
				{"from": "them", "text": "보낸 2,500 챙겼지? 하린이한테 원본 받기 전엔 집 오지 마.", "time": "22:40", "day": 22},
				{"from": "them", "text": "위치 공유 켜 둬. 중간에 끄지 말고.", "time": "22:41", "day": 22},
				{"from": "them", "text": "왜 아직 합정이야?", "time": "2:35", "day": 23},
				{"from": "them", "text": "합정에 왜 멈췄어? 바로 안 들어와?", "time": "2:35", "day": 23},
				{"from": "them", "text": "원본 지운 거 맞지? 답장해.", "time": "2:36", "day": 23},
			],
			"replies": [
				SAFE_REPLY,
			],
		},
		{
			"id": "harin",
			"name": "정하린",
			"preview": "출발했어. 문 열어둬.",
			"time": "23:47",
			"day": 22,
			"unread": true,
			"messages": [
				{"from": "them", "text": "상수동 오피스텔 402호. 혼자 와.", "time": "23:45", "day": 22},
				{"from": "them", "text": "2,500으론 부족한 거 알지? 어제 말한 대로 나머지 약속 안 하면 내일 아침 경찰서 가.", "time": "23:46", "day": 22},
				{"from": "me", "text": "출발했어. 문 열어둬.", "time": "23:47", "day": 22},
			],
			"replies": [],
		},
		{
			"id": "ride",
			"name": "택시 호출",
			"preview": "호출이 02:40에 완료 처리되었습니다.",
			"time": "2:40",
			"day": 23,
			"unread": false,
			"messages": [
				{"from": "them", "text": "02:18 승차. 상수–합정 인근. 목적지 망원동. 선결제 완료.", "time": "2:18", "day": 23},
				{"from": "them", "text": "호출이 02:40에 완료 처리되었습니다. 하차 장소 망원동.", "time": "2:40", "day": 23},
			],
			"replies": [],
		},
		{
			"id": "unknown",
			"name": "010-****-9012",
			"preview": "",
			"time": "",
			"day": 23,
			"unread": false,
			"messages": [],
			"replies": [
				{"label": "누구세요?", "answer": "임지안이에요. 기사님이 합정에서 내려 준 사람이에요. 폰은 제가 두고 내린 거예요.", "named": true, "stays": true},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "정하린", "kind": "발신", "time": "23:40", "day": 22, "count": 1},
		{"name": "010-****-7741", "kind": "부재중", "time": "22:36", "day": 22, "count": 1},
	]


func photos() -> Array:
	return [
		{"id": "dash", "title": "계기판", "scene": "taxi_dash", "taken": "12월 23일 02:40", "place": "합정–망원 경계", "file": "IMG_4090.JPG", "caption": "계기판 시계는 02:40이다. 메모지에는 02:40, 합정 하차, 검은 코트, 우산 없음이 적혀 있다."},
		{"id": "mirror", "title": "백미러", "scene": "taxi_mirror", "taken": "12월 23일 02:40", "place": "마포구 합정동", "file": "IMG_4092.JPG", "caption": "백미러 안의 젖은 길은 비어 있다. 따라오는 차도, 사람도 보이지 않는다."},
		{"id": "face", "title": "임지안", "scene": "taxi_face", "taken": "12월 14일 15:22", "place": "마포구 망원동", "file": "IMG_3814.JPG", "caption": "긴 생머리의 임지안. 회색 니트를 입고 있고, 단발은 아니다."},
		{"id": "bath", "title": "욕실", "scene": "taxi_bath", "taken": "12월 19일 08:11", "place": "마포구 망원동", "file": "IMG_3889.JPG", "caption": "세면대 컵에 색이 다른 칫솔 두 개가 꽂혀 있다. 사람은 보이지 않는다."},
	]


func hidden_photos() -> Array:
	return [
		{"id": "room", "title": "빈 방", "scene": "taxi_room", "taken": "12월 23일 01:28", "place": "마포구 상수동", "file": "IMG_4079.JPG", "caption": "불이 거의 꺼진 방. 의자가 넘어져 있고, 탁자 위 종이컵과 바닥의 흰 봉투가 보인다. 사람은 없다."},
		{"id": "coat", "title": "젖은 코트", "scene": "taxi_coat", "taken": "12월 23일 01:48", "place": "마포구 상수동", "file": "IMG_4083.JPG", "caption": "욕실 바닥에 젖은 검은 후드 코트와 가방이 뭉쳐 있다. 얼룩은 보이지 않고, 물기만 있다."},
		{"id": "selfie", "title": "거울", "scene": "taxi_selfie", "taken": "12월 23일 01:49", "place": "마포구 상수동", "file": "IMG_4084.JPG", "caption": "젖은 검은 후드 코트를 입은 임지안이 거울을 보고 있다. 긴 머리가 젖어 있고, 창밖은 밤이다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "door", "title": "402호", "scene": "taxi_door", "taken": "12월 23일 01:36", "place": "마포구 상수동", "file": "IMG_4081.JPG", "left": "29일", "caption": "닫힌 문 위에 402가 붙어 있다. 복도에는 사람이 보이지 않는다."},
		{"id": "chat", "title": "01:22 캡처", "scene": "taxi_chat", "taken": "12월 23일 01:22", "place": "위치 없음", "file": "Screenshot_0122.JPG", "left": "29일", "caption": "정하린과의 대화 캡처. 01:21에 '지안아 잠깐만'이 있고, 그 아래는 비어 있다. 삭제 표시가 붙어 있다."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "절대 열지 말 것",
			"when": "12월 23일 01:54",
			"locked": true,
			"body": "09/22 새벽 01:40 서교동 골목 사고.\n운전대는 언니(임도경)가 잡았다. 술 마신 상태였다.\n내 빚 2,400만 원 갚아주는 조건으로 내가 대신 운전했다고 쓰기로 했다.\n형사한테 낼 자수 각서는 내가 직접 적었다.\n\n[12/23 01:54 추가]\n2,500 들어왔고 402호 올라갔다.\n원본 넘기면 끝날 줄 알았다.\n근데 하린이가 안 줬다. 아침에 다 넘긴다고 했다.\n\n402호 불 끄고 나옴.\n더는 안 움직임.\n\n망원 집 가면 도경이 내 폰부터 뺏을 것.\n차라리 여기서 끊어야 한다.",
		},
		{
			"id": "home",
			"title": "귀가",
			"when": "12월 22일 22:42",
			"locked": false,
			"body": "원본 받기 전에는 집에 가지 말 것.\n위치는 켜 둔다.",
		},
		{
			"id": "debt",
			"title": "추심",
			"when": "12월 21일 15:10",
			"locked": false,
			"body": "12월 24일 강제추심.\n미납 원리금 24,180,000원.",
		},
	]


func places() -> Array:
	return [
		{
			"id": "seogyo",
			"name": "서교동",
			"when": "09월 22일 01:40",
			"detail": "사고 메일에 적힌 곳. 오늘 밤 이 폰의 마지막 위치는 여기가 아니다.",
			"x": 0.28,
			"y": 0.30,
		},
		{
			"id": "sangsu",
			"name": "상수동",
			"when": "12월 23일 00:42",
			"detail": "위치 공유 기록. 상수동 오피스텔 인근에 도착했다고 남아 있다.",
			"x": 0.46,
			"y": 0.40,
		},
		{
			"id": "hapjeong",
			"name": "합정",
			"when": "12월 23일 02:40",
			"detail": "마지막 위치. 호출의 목적지인 망원과 다르다.",
			"x": 0.56,
			"y": 0.48,
		},
		{
			"id": "mangwon",
			"name": "망원동",
			"when": "12월 22일 18:10",
			"detail": "호출의 목적지. 오늘 밤 이 폰은 여기 도착하지 않았다. 완료 알림만 이곳을 가리킨다.",
			"x": 0.72,
			"y": 0.34,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "repair",
			"from": "서교정비공업사",
			"subject": "[접수 확인] 09/22 서교동 야간 접촉사고 건 차량 입고 안내",
			"time": "09월 24일 10:12",
			"locked": false,
			"body": "임도경 고객님, 09월 22일 01:40경 발생한 서교동 이면도로 사고 관련 견적서 및 수리 접수 내역입니다.\n운전자 변동 확인 필요 / 참조: 임지안",
		},
		{
			"id": "debt",
			"from": "캐피탈 채권관리팀",
			"subject": "[최종 독촉] 09/22 합의금 대납 대출금 미납 안내",
			"time": "12월 21일 14:30",
			"locked": false,
			"body": "임지안님, 상환 기한 경과로 오는 12월 24일 강제추심 절차가 예정되어 있습니다.\n미납 원리금: 24,180,000원",
		},
		{
			"id": "ride",
			"from": "택시 호출",
			"subject": "승차 안내",
			"time": "12월 23일 02:18",
			"locked": false,
			"body": "02:18 승차.\n상수–합정 인근에서 탔고, 목적지는 망원동입니다.\n선결제가 완료되었습니다.",
		},
		{
			"id": "fare",
			"from": "택시 호출",
			"subject": "하차 영수증",
			"time": "12월 23일 02:40",
			"locked": false,
			"body": "완료 시각 02:40\n완료 장소 망원동\n위치 기록의 마지막 지점은 합정입니다.",
		},
	]


func cloud_files() -> Array:
	return [
		{
			"id": "share",
			"size": "텍스트 · 1KB",
			"title": "백업 안내",
			"locked": false,
			"body": "보안 질문: 오늘 밤 이 폰으로 택시에 오른 시각.\n위치는 합정까지만 남는다.",
		},
		{
			"id": "log",
			"size": "텍스트 · 2KB",
			"title": "오늘 밤",
			"locked": false,
			"body": "00:42 상수동 오피스텔 인근.\n01:28 빈 방.\n01:36 402호 문. 이후 삭제됨.\n01:49 거울.\n02:18 승차. 목적지 망원.\n02:40 합정에서 하차. 완료 장소는 망원으로 기록됨.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 1.4MB",
			"title": "지우지 않은 기록",
			"locked": true,
			"photo": "taxi_chat",
			"photo_name": "Screenshot_0122.JPG",
			"photo_facts": "12월 23일 01:22\n01:55에 삭제됨",
			"body": "01:21 뒤로 하린의 답은 없다.\n그 대화는 지웠고, 캡처만 삭제된 항목에 남아 있다.\n망원으로 가면 이 폰부터 보게 될 것이다.",
		},
	]


func morning_photo() -> Dictionary:
	return {
		"id": "morningseat",
		"title": "아침의 뒷좌석",
		"scene": "taxi_key",
		"taken": "12월 24일 09:12",
		"place": "마포구 합정동",
		"file": "IMG_4102.JPG",
		"caption": "젖은 뒷좌석에 은색 열쇠가 있다. 태그에는 402가 적혀 있다. 합정에서 내릴 때 남은 것이다.",
	}


func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "마포 소식",
		"subject": "상수동 402호",
		"time": "12월 24일 09:12",
		"locked": false,
		"body": "12월 24일 아침, 마포구 상수동 오피스텔 402호에서 20대 여성이 숨진 채 발견되었습니다.\n경찰은 출입 기록을 확보했습니다.\n\n같은 밤 호출은 02:40에 망원 완료로 처리되었지만, 위치 기록의 마지막 지점은 합정입니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["note:leave", "chat", "selfie"] and tid == "sister":
		reply["sister_saw_secret"] = true
	if item in ["note:leave", "chat"] and tid == "unknown":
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
			return "그런 걸 왜 보내요. 폰만 돌려주세요."


func _said(tid: String, item: String) -> String:
	var lines := {
		"sister": {
			"dash": "02:40이요. 그때 합정에 멈췄더군요. 망원으로 와 주세요.",
			"mirror": "뒷길이 비어 있다고요. 폰만 가져다 주세요.",
			"face": "그 사진은 지안이 거예요. 폰만 주세요.",
			"bath": "칫솔이 두 개라고요. 그건 집안일이에요.",
			"room": "그 방은 보지 마세요. 폰을 가져오세요.",
			"coat": "비에 젖은 옷이네요. 망원으로 오세요.",
			"selfie": "그 사진은 보여 주지 마세요. 폰은 잠근 채로 두세요.",
			"door": "402호 사진이 왜 당신 손에 있어요.",
			"chat": "그 대화는 지운 줄 알았어요. 열지 말았어야 해요.",
			"note:leave": "그 메모까지 봤군요. 거기 서 계세요.",
			"mail:repair": "09/22 건은 이미 끝난 일이에요.",
			"mail:debt": "지안이 빚은 제가 막고 있어요.",
		},
		"unknown": {
			"dash": "02:40에 합정에서 내린 거예요. 망원 도착은 호출 기록일 뿐이에요.",
			"face": "그 사진의 사람이 저예요. 긴 머리예요.",
			"selfie": "그날 밤 그 코트를 입고 있었어요. 망원에는 주지 마세요.",
			"coat": "비에 젖어서 벗어 둔 거예요.",
			"room": "그 방은 하린이 방이에요. 저는 불을 끄고 나왔어요.",
			"door": "402호 문이에요. 그 사진은 지웠어야 했어요.",
			"chat": "하린이가 원본을 안 줬어요. 그 캡처는 망원에 보여 주지 마세요.",
			"note:leave": "읽으셨으면 아시겠죠. 망원에는 주지 마세요.",
			"bath": "망원 집 욕실이에요. 혼자 사는 집은 아니에요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"taxi_dokyeong":
			return {
				"title": "지워진 뒷좌석",
				"body": "임도경은 폰을 받아 들고 화면이 잠겨 있었는지 물었습니다. 뒷면의 미열을 엄지로 짚고, 따뜻하다고만 했습니다.\n\n숨긴 메모와 숨긴 앨범은 그 자리에서 지워졌습니다. 뒷좌석에는 두툼한 흰 봉투만 남았습니다.\n\n다음 날 아침, 상수동 오피스텔 402호에서 여성이 숨진 채 발견되었다는 소식이 왔습니다. 당신이 건넨 폰의 기록은, 이제 그녀의 손에 있습니다.",
			}
		"taxi_jian":
			return {
				"title": "잘못된 손",
				"body": "젖은 검은 후드 코트를 입은 임지안이 뒷문을 열고 폰을 받아 갔습니다. 고맙다는 말만 남기고 골목 안으로 뛰었습니다.\n\n멀리서 다른 차의 전조등이 코너를 돌기 직전이었습니다.\n\n잠시 뒤 뒷좌석 틈에서 작은 은색 열쇠가 나왔습니다. 태그에는 402가 적혀 있었습니다.",
			}
		"taxi_police":
			return {
				"title": "빗길의 우회전",
				"body": "두 번호에 5분 뒤 간다고 답한 뒤, 당신은 지구대로 방향을 꺾었습니다.\n\n위치 공유는 합정 쪽이 아니라 한강대로 쪽으로 방향을 바꿨습니다. 백미러 안의 길은 여전히 비어 있었습니다.\n\n경찰은 뒷좌석에서 주운 폰을 받았습니다. 01:21의 캡처와 잠긴 메모는 그 폰 안에 남아 있었습니다.",
			}
		"taxi_keep":
			return {
				"title": "조수석의 보관함",
				"body": "폰을 보관함에 넣었습니다. 망원 쪽 번호는 아침을 기다린다고 했습니다.\n\n합정 골목에서는 발소리가 한 번 멈췄다가 멀어졌습니다. 아침이 되기 전, 젖은 뒷좌석에는 태그 402가 달린 열쇠가 남아 있었습니다.\n\n402호의 기록은, 아직 아침까지 이 폰 안에 있습니다.",
			}
		"taxi_morning_dokyeong":
			return {
				"title": "아침의 망원",
				"body": "아침에도 망원 쪽 번호는 폰을 달라고 했습니다. 건네자 그녀는 숨긴 메모부터 열었습니다.\n\n402호 소식은 이미 나와 있었습니다. 먼저 본 기록은, 이제 그녀의 말이 됩니다.",
			}
		"taxi_morning_jian":
			return {
				"title": "아침의 합정",
				"body": "임지안은 아침에도 젖은 코트 차림으로 왔습니다. 폰을 받아 들고 긴 머리를 쓸어 넘겼습니다.\n\n망원 쪽 번호는 그 모습을 보고도, 어젯밤 자신을 하린이라고 한 말을 거두지 않았습니다.",
			}
		_:
			return {
				"title": "빈 백미러",
				"body": "01:21 캡처와 메모를 남긴 뒤 폰을 껐습니다. 위치 공유도, 두 번호의 알림도 한꺼번에 멎었습니다.\n\n112는 합정과 망원 사이의 이면도로를 확인했습니다.\n\n비가 그친 아침, 백미러에는 젖은 골목이 아니라 출근길이 비쳤습니다.",
			}
