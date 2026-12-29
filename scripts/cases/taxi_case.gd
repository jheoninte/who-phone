class_name TaxiCase
extends CaseFile
## Case 5, "야간 택시": a passenger is gone, his phone is still on the back seat,
## and his sister is already calling the driver's phone from the curb.

const COMING := "그 택시로 갈게요. 폰은 저한테 주세요."
const COMING_IGNORED := "읽고도 답이 없네요. 제가 그쪽으로 갈게요."
const STREET_PHOTO := 0
const HERE := "다음 신호예요. 폰, 지금 받을게요."
const HERE_REPLIES := [
	{"label": "확인하고 연락드릴게요.", "answer": "얼마나 걸려요. 서연 씨한테는 주지 마세요.", "waits": 3},
	{"label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 그 폰에 뭐가 있는지 알면 후회해요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 다음 골목에서 기다릴게요."
const SECOND_CALL := ["저 준호예요.", "도경 씨 폰, 아직 차에 있죠.", "서연 씨한테 주지 마세요."]
const SECOND_DECLINED := "안 받아도 돼요. 저는 아직 이 근처에 있어요."
const SECOND_TAKEN := "목소리만 들어도 도경 씨가 아니네요. 폰은 그대로 두세요."
const SISTER_WAIT := "아직이에요? 집 앞에서 기다리고 있어요."
const SISTER_WAIT_READ := "읽고 계신 거 알아요. 폰만 가져다 주세요."
const MORNING_PUSH := "아침이에요. 그 폰, 아직 차에 있죠."


func _init() -> void:
	id = "taxi"
	save_name = "case_taxi.save"
	title = "야간 택시"
	blurb = "당신은 야간 택시 기사입니다. 내리지 않은 손님의 폰을 두고, 언니와 다른 사람이 폰을 달라고 합니다."
	notice = "실종과 스토킹을 다룹니다."
	price = "₩5,500"
	prologue = [
		{
			"scene": "taxi_wallpaper",
			"title": "내리지 않은 손님",
			"body": "12월 23일, 새벽 2시 47분.\n당신은 야간 택시 기사입니다.\n\n손님 이도경 씨는\n합정에서 내린다더니 연락이 끊겼습니다.",
		},
		{
			"scene": "taxi_seat",
			"title": "뒷좌석의 폰",
			"body": "뒷좌석에는 휴대폰만 남아 있습니다.\n화면은 켜져 있고,\n같은 문자가 잠금 화면에 떠 있습니다.\n\n아직 차 안이야?\n언니가 집 앞에 있어.",
		},
		{
			"scene": "taxi_street",
			"title": "집 앞의 언니",
			"body": "이서연 씨가 전화를 겁니다.\n동생 폰을 달라고 합니다.\n열어 보지는 말라고 합니다.\n\n동생은 망원동 집으로\n바로 온다고 알고 있었습니다.",
		},
		{
			"scene": "taxi_mirror",
			"title": "다른 사람이 먼저 안다",
			"body": "저장되지 않은 번호가 문자를 보냅니다.\n폰을 열면 오늘 밤 누가 따라왔는지\n나온다고 합니다.\n\n경찰보다 자기에게 먼저 달라고 합니다.",
		},
		{
			"scene": "taxi_dash",
			"title": "누구에게 줄지",
			"body": "언니는 가족이라고 합니다.\n다른 번호는 손님이 위험하다고 합니다.\n실종 신고는 아직입니다.\n\n누구에게 줄지는\n당신이 본 기록으로 정하면 됩니다.",
		},
	]
	clock = [23, 2, 47, 41]
	morning_clock = [24, 7, 22, 29]
	wallpaper = "taxi_wallpaper"
	home_dim = 0.34

	owner = "이도경"
	owner_short = "도경"
	age = "만 27세"
	birthday = "1999년 11월 8일"
	passcode = "0240"
	passcode_hint = "잠금 화면 사진을 보세요. 쪽지에 적힌 시각이 암호입니다."
	medical_memo = "이 폰을 열었다면, 오늘 밤 내가 어디서 내렸는지부터 봐 주세요.\n암호는 잠금 화면 쪽지의 시각입니다."
	emergency_name = "언니"
	emergency_detail = "이서연 · 휴대전화"
	strangers = ["저장되지 않은 번호"]
	contacts = [
		{"name": "언니", "thread": "sister"},
		{"name": "준호", "thread": "junho"},
	]
	call_results = {"언니": "통화 중", "준호": "응답 없음", "저장되지 않은 번호": "통화 중"}

	first_thread = "unknown"
	first_text = "그 폰 열면 오늘 밤 누가 따라왔는지 나와요. 경찰보다 저한테 먼저 주세요."
	caller = "언니"
	call_lines = ["여보세요, 기사님이죠?", "동생이 집에 안 왔대요. 폰이라도 가져다 주세요.", "열어 보지는 마시고요.", "저는 집 앞에 있을게요."]
	followup = {
		"thread": "sister",
		"accepted": "통화 고마워요. 폰은 열지 말고 차에 둬 주세요. 제가 다시 연락할게요.",
		"declined": "전화를 안 받으시네요. 동생 폰, 열지 말고 가져와 주세요.",
	}
	missed = 4
	read_mail = ["ride", "fare"]

	moments = {
		"night": {"thread": "sister", "question": "동생 폰, 이제 받을 수 있을까요?", "replies": [
			{"label": "언니분께 드릴게요.", "answer": "고마워요. 나머지는 제가 볼게요.", "ending": "taxi_sister"},
			{"label": "경찰에 맡기겠습니다.", "answer": "가족 일인데 왜 경찰이에요.", "ending": "taxi_police"},
			{"label": "아침까지 보관하겠습니다.", "answer": "그럼 저는 집 앞에서 기다릴게요.", "ending": "taxi_keep"},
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
		{"thread": "sister", "text": "아침이에요. 동생은 아직 연락이 없어요. 폰은요?"},
		{"thread": "unknown", "text": "경찰이 오기 전에, 그 폰을 다시 생각해 주세요."},
	]

	mail_passcode = "0241"
	mail_home = "메일"
	mail_sealed = "암호로 보호된 메모"
	mail_prompt = "이 메일은 잠겨 있습니다.\n폰을 좌석에 두고 내린 시각, 네 자리를 입력하세요."
	cloud_passcode = "0158"
	cloud_question = "오늘 밤 그가 택시를 탄 시각"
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
	note_widget = {"title": "오늘", "body": "합정에서 내린다.\n폰은 좌석에 둔다."}
	agenda = "출근 12월 23일 09:30"
	camera = {"scene": "taxi_dash", "title": "운전석", "caption": "방금 이 폰으로 찍은 택시 앞유리."}
	first_shot = 330
	wifi = {
		"name": "TAXI_1842",
		"rows": [{"title": "TAXI_1842", "sub": "마지막 연결 12월 23일 02:36"}, {"title": "자동 연결", "value": "켬"}, {"title": "HOME_MANGWON", "value": "저장됨"}],
		"footer": "이 폰은 택시 와이파이에 마지막으로 연결되었습니다.",
	}
	charged = "12월 23일 02:12까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 찾기", "value": "켬"}], "footer": "마지막 위치는 합정입니다. 내린 골목까지는 남지 않습니다."}


	account = "dokyeong.lee@메일 · 클라우드"
	storage = "128GB 중 91GB 사용"
	extras = ["music", "transit", "bank", "delivery"]
	life = [
		{"id": "life_cafe", "title": "카페", "scene": "life_dk_cafe", "taken": "12월 21일 15:36", "place": "마포구", "file": "IMG_0211.JPG", "caption": "창가 자리의 아이스 커피."},
		{"id": "life_bag", "title": "현관", "scene": "life_dk_bag", "taken": "12월 20일 19:14", "place": "마포구", "file": "IMG_0196.JPG", "caption": "현관에 내려 둔 가방과 열쇠."},
		{"id": "life_street", "title": "거리", "scene": "life_dk_street", "taken": "12월 19일 18:47", "place": "마포구", "file": "IMG_0180.JPG", "caption": "비 온 뒤의 저녁 거리."},
		{"id": "life_sink", "title": "욕실", "scene": "life_dk_sink", "taken": "12월 18일 08:05", "place": "마포구", "file": "IMG_0162.JPG", "caption": "출근 전의 세면대."},
	]
	pockets = {
		"music": {"title": "음악", "now": "퇴근길", "detail": "일시 정지 · 22:16", "elapsed": "1:33", "length": "3:56", "rows": [["혼자 걷는 밤", "재생 목록 · 15곡"], ["아침", "재생 목록 · 8곡"], ["버스", "재생 목록 · 12곡"]], "footer": "마지막 재생은 12월 22일 22:16입니다."},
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
		{"app": "messages", "title": "준호", "body": "아직 차 안이야? 언니가 집 앞에 있어.", "thread": "junho", "time": "2:43"},
		{"app": "phone", "title": "언니", "body": "부재중 전화 (4)", "time": "2:45"},
		{"app": "messages", "title": "언니", "body": "도경아 나 집 앞이야. 전화 받아.", "thread": "sister", "time": "2:41"},
	]


func threads() -> Array:
	return [
		{
			"id": "sister",
			"name": "언니",
			"preview": "도경아 나 집 앞이야. 전화 받아.",
			"time": "2:41",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "회식 길어져?", "time": "1:10", "day": 23},
				{"from": "me", "text": "강남에서 아직이야. 끝나면 바로 갈게.", "time": "1:16", "day": 23},
				{"from": "them", "text": "위치 보니까 합정인데. 집이 아니야?", "time": "2:38", "day": 23},
				{"from": "me", "text": "잠깐 들른 거야. 곧 들어가.", "time": "2:39", "day": 23},
				{"from": "them", "text": "도경아 나 집 앞이야. 전화 받아.", "time": "2:41", "day": 23},
			],
			"replies": [
				{"label": "동생분 폰을 보관 중입니다.", "answer": "고마워요. 열어 보지는 말아 주세요. 제가 집 앞에서 기다릴게요.", "stays": true},
				{"label": "동생분은 집으로 간다고 하셨어요.", "answer": "집이요? 망원이라고 했는데요. 위치가 합정으로 나와서 연락한 거예요.", "stays": true},
			],
		},
		{
			"id": "junho",
			"name": "준호",
			"preview": "아직 차 안이야? 언니가 집 앞에 있어.",
			"time": "2:43",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "합정에서 내려. 쪽지 시각은 네가 찍어 둬.", "time": "2:18", "day": 23},
				{"from": "me", "text": "2시 40분에 내릴게.", "time": "2:22", "day": 23},
				{"from": "them", "text": "오늘은 그만 따라오라는 말, 진심이야?", "time": "2:31", "day": 23},
				{"from": "me", "text": "진심이야. 골목에서 기다리지 마.", "time": "2:33", "day": 23},
				{"from": "them", "text": "어디 가. 아직 할 말 남았어.", "time": "2:36", "day": 23},
				{"from": "them", "text": "아직 차 안이야? 언니가 집 앞에 있어.", "time": "2:43", "day": 23},
			],
			"replies": [
				{"label": "도경 씨 폰을 보관 중입니다.", "answer": "그 폰, 서연 씨한테 주지 마세요. 제가 가지러 갈게요.", "stays": true},
			],
		},
		{
			"id": "unknown",
			"name": "저장되지 않은 번호",
			"preview": "그 폰 열면 오늘 밤 누가 따라왔는지 나와요.",
			"time": "2:46",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "그 폰 열면 오늘 밤 누가 따라왔는지 나와요. 경찰보다 저한테 먼저 주세요.", "time": "2:46", "day": 23},
			],
			"replies": [
				{"label": "누구세요?", "answer": "준호라고 하면 될까요. 그 사람 언니한테는 비밀로 해 주세요.", "named": true, "stays": true},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "언니", "kind": "부재중", "time": "2:45", "day": 23, "count": 4},
		{"name": "준호", "kind": "부재중", "time": "2:37", "day": 23, "count": 2},
		{"name": "언니", "kind": "수신", "time": "19:40", "day": 22, "count": 1},
	]


func photos() -> Array:
	return [
		{"id": "ticket", "title": "좌석의 쪽지", "scene": "taxi_ticket", "taken": "12월 23일 02:40", "place": "마포구 합정동", "file": "IMG_0244.JPG", "caption": "뒷좌석. 쪽지에 02:40만 적혀 있다."},
		{"id": "seat", "title": "뒷좌석", "scene": "taxi_seat", "taken": "12월 23일 02:41", "place": "마포구 합정동", "file": "IMG_0248.JPG", "caption": "폰을 좌석에 두고 찍은 마지막 차 안 사진."},
		{"id": "dash", "title": "앞유리", "scene": "taxi_dash", "taken": "12월 23일 02:28", "place": "마포구", "file": "IMG_0251.JPG", "caption": "비 오는 밤길. 앞차의 불빛만 보인다."},
	]


func received_photos() -> Array:
	return [
		{"id": "street", "title": "골목", "scene": "taxi_street", "taken": "", "place": "위치 없음", "file": "IMG_2212.JPG", "camera": "모델 15", "caption": "준호가 보낸 사진. 택시 옆으로 사람이 걸어간다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "mirror", "title": "백미러", "scene": "taxi_mirror", "taken": "12월 23일 02:34", "place": "위치 없음", "file": "IMG_0246.JPG", "left": "29일", "caption": "집 앞이 아니다. 뒤에 다른 차의 불빛이 남아 있다."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "오늘",
			"when": "12월 23일 02:35",
			"locked": true,
			"body": "합정에서 내려 그만 따라오라고 말한다.\n폰은 좌석에 둔다. 위치가 차에 있는 것처럼 보이게.\n언니가 위치를 보면 합정인 건 알 거다.\n그래도 오늘은 말해야 한다.",
		},
		{
			"id": "home",
			"title": "귀가",
			"when": "12월 23일 01:40",
			"locked": false,
			"body": "언니에게는 망원 집.\n합정은 준호가 내리라고 한 곳.\n뒤에 차가 붙어 있으면 폰을 두고 내린다.",
		},
	]


func places() -> Array:
	return [
		{
			"id": "hapjeong",
			"name": "합정",
			"when": "12월 23일 02:40",
			"detail": "마지막 위치. 이 뒤로 폰은 움직이지 않았다. 골목은 남지 않는다.",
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
			"detail": "어제 저녁의 위치. 오늘 밤 위치는 여기가 아니다.",
			"x": 0.68,
			"y": 0.36,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "sealed",
			"from": "이도경",
			"subject": "내리기 전에",
			"time": "12월 23일 02:39",
			"locked": true,
			"body": "이 메일을 열었다면, 나는 아직 집에 가지 않은 것이다.\n\n오늘 밤 준호에게 그만 따라오라고 말하러 합정에서 내린다.\n폰을 좌석에 둔 이유는, 위치가 차에 남아 있게 하려는 것이다.\n준호가 예전에 다른 사람 일이 그렇게 끝났다고 말한 적이 있다.\n그 말을 듣고도 오늘은 피하지 않기로 했다.\n\n언니에게는 아직 말하지 못했다.",
		},
		{
			"id": "ride",
			"from": "택시 호출",
			"subject": "승차 안내",
			"time": "12월 23일 01:58",
			"locked": false,
			"body": "이도경 님, 강남에서 승차가 확인되었습니다.\n목적지는 망원동으로 입력되어 있습니다.",
		},
		{
			"id": "fare",
			"from": "택시 호출",
			"subject": "하차 영수증",
			"time": "12월 23일 02:40",
			"locked": false,
			"body": "하차 시각 02:40\n하차 장소 합정\n목적지는 망원동이었습니다.",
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
			"body": "보안 질문: 오늘 밤 내가 택시를 탄 시각.\n위치는 합정까지만 남는다.",
		},
		{
			"id": "log",
			"size": "텍스트 · 2KB",
			"title": "오늘 밤",
			"locked": false,
			"body": "01:58 강남에서 승차.\n02:34 백미러.\n02:40 합정에서 하차.\n02:41 좌석에 폰을 둠.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 1.6MB",
			"title": "준호가 한 말",
			"locked": true,
			"photo": "taxi_mirror",
			"photo_name": "IMG_0246.JPG",
			"photo_facts": "12월 23일 02:34\n원본에서 삭제됨",
			"body": "준호가 지난주에 말했다.\n예전에 만나던 사람이 그만 따라오라고 했고, 그날 그 사람은 연락이 끊겼다고.\n나는 그 말을 흘려들었다.\n\n오늘은 합정에서 내려 같은 말을 할 생각이다.\n폰을 들고 가면, 무슨 일이 생겨도 위치가 그 골목에 남는다.\n그래서 폰은 좌석에 둔다.",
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
		"caption": "뒷좌석이 비어 있다. 쪽지도, 폰도 없다.",
	}


func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "택시 호출",
		"subject": "유실물 접수",
		"time": "12월 24일 06:52",
		"locked": false,
		"body": "12월 23일 02:52에 합정에서 빈 차로 다시 출발했습니다.\n손님 이도경 님은 돌아오지 않았고, 휴대전화 주인을 찾는 연락도 없었습니다.\n\n망원동 목적지로는 도착 기록이 없습니다.\n호출에 적힌 비상 연락처는 이서연 님입니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item in ["mirror", "cloud:vault", "mail:sealed"] and tid == "sister":
		reply["sister_saw_mirror"] = true
	if item == "ticket" and tid == "sister":
		reply["sister_saw_ticket"] = true
	if item in ["mirror", "note:leave"] and tid in ["junho", "unknown"]:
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
			return "그 기록은 서연 씨한테 보여 주지 마세요."
		_:
			return "그런 걸 왜 보내요. 폰만 주세요."


func _said(tid: String, item: String) -> String:
	var lines := {
		"sister": {
			"ticket": "02:40이요? 그때 위치가 합정이었어요. 도경이는 어디 있어요?",
			"seat": "좌석에 폰만 있다고요? 동생은요?",
			"dash": "비 오는 길이네요. 그래서 동생은 어디 있어요?",
			"mirror": "뒤에 차가 있다고요? 동생이 왜 그걸 찍어요.",
			"note:leave": "그만 따라오라니요. 누가 동생을 따라와요.",
			"note:home": "집이 아니었군요. 저한테는 바로 온다고 했어요.",
			"mail:sealed": "합정에서 내렸다고요. 저한테는 아무 말도 없었어요.",
			"mail:ride": "목적지가 망원이었네요. 그런데 합정에서 내렸어요?",
			"cloud:vault": "다른 사람이 연락이 끊겼다니. 도경이한테 무슨 일이 있는 거예요?",
			"street": "이 사진, 누가 택시 옆에서 찍은 거예요?",
		},
		"junho": {
			"ticket": "그 쪽지는 지우지 않았네요. 시각은 보면 알잖아요.",
			"mirror": "그 차는 모르는 차예요. 저는 따라간 적 없어요.",
			"note:leave": "그만 따라오라는 말을 메모까지 했네요. 그 메모는 없던 일로 해요.",
			"note:home": "집에 간다고 한 건 그 사람 일이에요. 저는 여기 없었어요.",
			"mail:sealed": "그 메일은 열지 말았어야 해요. 이제 와서 무슨 소용이에요.",
			"cloud:vault": "예전에 만나던 사람 이야기는 그냥 한 말이에요. 그 폰은 저한테 주세요.",
			"seat": "좌석 사진이네요. 그래서 뭐가 달라지는데요.",
		},
		"unknown": {
			"ticket": "02:40에 내린 거예요. 언니는 아직 모르죠?",
			"mirror": "그 차 사진은 지웠어야 했는데. 이제 봤으면 저한테 주세요.",
			"note:leave": "그만 따라오라는 말을 들으러 내린 거예요. 그 뒤로 연락이 없어요.",
			"mail:sealed": "읽었으면 알잖아요. 그 폰은 언니보다 제가 먼저 봐야 해요.",
			"cloud:vault": "그 글까지 봤으면, 오늘 밤이 그냥 늦은 귀가가 아니라는 것도 알 텐데요.",
			"note:home": "언니한테는 집에 간다고 했대요. 위치는 숨기지 못했고요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"taxi_sister":
			return {
				"title": "집 앞의 언니",
				"body": "이서연은 폰을 받아 들고 그 자리에서 잠금을 풀었습니다. 암호는 묻지 않았습니다. 좌석의 쪽지와 준호의 문자를, 가로등 아래에서 읽었습니다.\n\n이도경은 돌아오지 않았습니다. 언니가 먼저 본 기록은, 이제 언니의 말이 됩니다.",
			}
		"taxi_police":
			return {
				"title": "맡긴 폰",
				"body": "경찰이 도착했을 때 골목에는 언니만 남아 있었습니다. 저장되지 않은 번호는 꺼져 있었습니다.\n\n접수 기록에는 습득물, 휴대전화 1대라고 적혔습니다. 합정에서 내린 손님은 아직 돌아오지 않았습니다.",
			}
		"taxi_keep":
			return {
				"title": "조수석의 보관함",
				"body": "폰을 보관함에 넣었습니다. 언니는 집 앞에서 아침을 기다린다고 했습니다.\n\n합정 쪽 골목에서는, 새벽까지 발소리가 이어지지 않았습니다.",
			}
		"taxi_morning_sister":
			return {
				"title": "아침의 언니",
				"body": "이서연은 아침에도 집 앞에 있었습니다. 폰을 건네자 그녀는 합정이라는 지명을 먼저 찾았습니다.\n\n이도경의 지갑은 한강 근처 자전거 도로에서 발견됐다는 연락이, 그 뒤에 왔습니다.",
			}
		"taxi_morning_first":
			return {
				"title": "먼저 온 사람",
				"body": "저장되지 않은 번호의 사람은 신분증 대신 택시 영수증을 내밀었습니다. 이름은 한준호였습니다.\n\n언니는 그 모습을 보고도 자리를 뜨지 않았습니다. 이도경은 아직 돌아오지 않았습니다.",
			}
		_:
			return {
				"title": "아침의 기록",
				"body": "폰은 언니도, 한준호도 아닌 경찰에게 넘어갔습니다. 택시는 02:52에 합정을 비운 채 떠났고, 망원동에는 도착 기록이 없었습니다.\n\n당신이 밤에 본 문자와 지워진 백미러 사진이, 실종 신고서 옆에 남습니다.",
			}
