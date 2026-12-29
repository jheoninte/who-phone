class_name LostCase
extends CaseFile
## Case 2, "유실물": a phone from the last train, and two people who say they are family.
## Both are the same man. He writes 갈께 and 되요 under either name, and does not know the dog's age.

const AGE_QUESTION := {"label": "콩이는 몇 살이에요?", "answer": "콩이요? 세 살이죠. 그건 왜요?", "asks_age": true, "stays": true}
const SLIP := "그냥 저한테 주시면 되요. 자꾸 이것저것 묻지 마시고요."
const MEMO_REACT := "그 메모를 왜 봐요. 열어 보지 말라고 했잖아요."
const ORDER_REACT := "그런 서류는 부부 일이에요. 괜히 끼어들지 마세요. 폰만 주시면 되요."

## What he sends on his way, in order. The journey itself is in LostStory.
const SISTER_PUSH := "제부랑 얘기하셨죠? 저 말고 제부한테 주시면 되요."
const SISTER_PUSH_IGNORED := "제부가 답이 없대요. 문자만 봐 주시면 되요."
const TERMINAL := "터미널에서 출발했어요. 20분이면 가요."
const TERMINAL_REPLIES := [
	{"label": "터미널은 왜요?", "answer": "가영이가 속초 가는 표를 끊어 놨길래요. 식탁에 있었어요.", "ticket": true, "stays": true},
	{"label": "아침에 다시 오세요.", "answer": "가고 있다니까요. 문만 열어 주시면 되요.", "waits": -4},
]
const ON_THE_ROAD := "거의 다 왔어요. 폰은 그대로 두세요."
const LEFT_ON_READ := "읽으셨네요. 대답은 안 하시고."
const SECOND_CALL := ["왜 답이 없으세요.", "…옆에 누구 있어요?", "가영이, 거기 있죠."]
const SECOND_CALL_TAKEN := "가영이 있으면 바꿔 주세요. 목소리만 들을께요."
const SECOND_CALL_DECLINED := "안 받으셔도 되요. 위치는 보이니까요."
const HER_REPLIES := [{"label": "여기 없습니다.", "answer": "그럼 폰만 주시면 되요."}]
const HERE := "1번 출구 앞에 차 댔어요. 나오시면 되요."
const HERE_REPLIES := [
	{"label": "확인하고 연락드릴게요.", "answer": "몇 분이면 되요? 차에서 기다릴께요.", "waits": 4},
	{"label": "역은 문을 닫았습니다.", "answer": "불 켜져 있는데요. 사람 있는 거 알아요.", "waits": -4},
]
const UNSENT_REPLIES := [{"label": "방금 뭘 지우셨어요?", "answer": "잘못 눌렀어요. 별거 아니에요.", "stays": true}]
const EXIT_PHOTO := 1
const WINDOW_PHOTO := 2
const SEEN := "아직이에요? 안에 계신 거 보여요."
const SEEN_IGNORED := "안에 계신 거 보여요. 왜 답을 안 하세요."
const WRONG_CALL := ["(아무 말이 없습니다)", "(차 안의 라디오 소리)", "(남자 목소리) …여보세요."]
const WRONG_CALL_TAKEN := "잘못 눌렀어요. 신경 쓰지 마세요."
const WRONG_CALL_DECLINED := "가영이 언니예요. 제부 밖에서 떨고 있대요."
const QUESTION_IGNORED := "안에 있는 거 알아요. 폰 가지고 나오세요."
const NUDGE := "얼마나 더 기다려야 되요?"
const NUDGE_READ := "읽고 계신 거 알아요. 대답만 해 주시면 되요."
const MORNING_PUSH := "저 말고 누가 와도 주지 마세요. 부탁 좀 할께요."
const MOM_CALLED := "방금 모르는 번호로 사위라는 사람이 전화했어요. 가영이 어디 있냐고 묻길래 모른다고 했어요."
const MOM_REPLIES := [{"label": "잘하셨어요. 계속 모른다고 해 주세요.", "answer": "네. 가영이한테 연락 오면 엄마는 괜찮다고 전해 주세요."}]


func _init() -> void:
	id = "lost"
	save_name = "case_lost.save"
	title = "유실물"
	blurb = "당신은 봉화산역의 야간 근무자입니다. 막차에서 나온 폰을 두고, 가족이라는 사람이 둘 연락해 옵니다."
	notice = "스토킹 피해를 다룹니다."
	genre = "추적"
	level = "보통"
	tags = ["스토킹", "사칭"]
	price = "₩5,500"
	prologue = [
		{
			"scene": "lost_platform",
			"title": "막차가 떠난 뒤",
			"body": "12월 12일, 0시 48분.\n당신은 봉화산역의 야간 근무자입니다.\n\n막차가 떠난 승강장, 끝 칸 좌석에\n휴대폰이 남아 있습니다.\n주인은 보이지 않고, 화면만 켜져 있습니다.",
		},
		{
			"scene": "lost_wallpaper",
			"title": "먼저 열어 봐 달라는 메모",
			"body": "잠금 화면은 강아지 사진입니다.\n이름은 콩이입니다.\n\n긴급의 의료 정보에는 주인의 메모가 있습니다.\n이 폰을 주우셨다면, 먼저 열어 보고\n누구에게 줄지 정해 주세요.\n\n주인은 문가영입니다.",
		},
		{
			"scene": "lost_counter",
			"title": "쌓인 부재중",
			"body": "부재중 전화가 쌓여 있습니다.\n이름은 재현입니다.\n\n곧 가족이라는 사람에게서\n연락이 올 것 같습니다.\n위치 공유는 켜져 있습니다.",
		},
		{
			"scene": "lost_memorial",
			"title": "읽지 않은 언니의 대화",
			"body": "메시지에는 언니 문나영과의\n읽지 않은 대화가 남아 있습니다.\n\n그녀는 오늘 밤\n전화를 꺼 둔다고 했습니다.\n그 대화는 폰을 연 뒤에 읽으면 됩니다.",
		},
		{
			"scene": "lost_exit",
			"title": "누구에게 줄지",
			"body": "가족이라는 사람이 폰을 가지러 옵니다.\n\n열어 보지 말라는 말과,\n열어 보고 정해 달라는 메모가 함께 있습니다.\n누구에게 줄지는\n당신이 본 것으로 정하면 됩니다.",
		},
	]
	clock = [12, 0, 48, 38]
	morning_clock = [12, 8, 20, 21]
	wallpaper = "lost_wallpaper"
	home_dim = 0.38

	owner = "문가영"
	owner_short = "가영"
	age = "만 29세"
	birthday = "1997년 5월 14일"
	passcode = "0926"
	passcode_hint = "잠금 화면 사진을 보세요. 콩이의 목걸이에 네 자리가 새겨져 있습니다."
	medical_memo = "이 폰을 주우셨다면, 먼저 열어 보고 누구에게 줄지 정해 주세요.\n암호는 콩이 목걸이에 있습니다."
	emergency_name = "언니"
	emergency_detail = "문나영 · 휴대전화"
	strangers = ["저장되지 않은 번호"]
	contacts = [
		{"name": "엄마", "thread": "mom"},
		{"name": "언니", "thread": "sister"},
		{"name": "재현", "thread": "jaehyun"},
	]
	call_results = {"재현": "통화 중", "저장되지 않은 번호": "통화 중", "언니": "전원이 꺼져 있습니다"}

	first_thread = "new"
	first_text = "폰 주우신 분이면 답 좀 주세요. 제가 찾으러 갈께요."
	caller = "재현"
	call_lines = ["여보세요. 그 폰, 제 아내 겁니다. 결혼한 지 3년 됐습니다.", "봉화산역이죠? 위치가 거기로 나와서요.", "지금 그쪽으로 가고 있습니다.", "…열어 보지는 마세요."]
	followup = {
		"thread": "jaehyun",
		"accepted": "방금 통화한 남편입니다. 폰은 열지 말고 그대로 갖고 계세요. 지금 갈께요.",
		"declined": "전화 왜 안 받으세요. 가영이 남편입니다. 봉화산역이죠? 지금 갈께요.",
	}
	missed = 6
	read_mail = ["ieum", "library", "dentist"]

	moments = {
		"night": {"thread": "jaehyun", "question": "역 앞이에요. 폰 가지고 나와 주세요.", "replies": [
			{"label": "네, 나갈게요.", "answer": "고맙습니다. 1번 출구로 갈께요.", "ending": "lost_hand"},
			{"label": "경찰을 부르겠습니다.", "answer": "부부 일에 경찰을 왜 불러요.", "ending": "lost_police"},
			{"label": "본인에게만 드립니다.", "answer": "그럼 아침까지 여기 있을께요.", "ending": "lost_keep"},
		]},
		"morning": {"thread": "sister", "question": "그 사람도 역에 와 있죠. 폰, 누구에게 주실 건가요?", "replies": [
			{"label": "먼저 온 분께 드릴게요.", "answer": "…그 사람이 먼저 와 있잖아요.", "morning": "lost_first"},
			{"label": "언니분께 드릴게요.", "answer": "고맙습니다. 신분증 가지고 갈게요.", "morning": "lost_sister"},
			{"label": "경찰에 직접 낼게요.", "answer": "가영이가 옆에서 듣고 있어요. 그렇게 해 주세요.", "morning": "lost_witness"},
		]},
	}
	continues = "lost_keep"
	continue_label = "아침까지 기다리기"
	morning_photo_id = "collar"
	morning_messages = [
		{"thread": "jaehyun", "text": "아침이에요. 저 아직 역 앞이에요. 이제 주셔야 되요."},
		{"thread": "sister", "text": "가영이 언니예요. 밤에는 전화를 꺼 뒀어요. 신분증이랑 콩이 목걸이 챙겼어요. 사진 먼저 보낼게요."},
		{"thread": "sister", "photo": 0},
	]

	mail_passcode = "1119"
	mail_home = "편지함"
	mail_sealed = "암호로 보호된 문서"
	mail_prompt = "이 문서는 잠겨 있습니다.\n처음 상담 받은 날, 네 자리를 입력하세요."
	mail_decoy = "1202"
	mail_decoy_hint = "일치하지 않습니다.\n12월 2일은 치과 예약 기록입니다."
	cloud_passcode = "1103"
	cloud_question = "콩이가 떠난 날의 월과 일"
	cloud_status = "5GB 중 3.1GB 사용 · 마지막 백업 12월 11일 23:26"

	map = {
		"image": "lost_map", "focus": "home", "route": ["home", "yaksu", "station"], "status": "위치 공유 중: 재현",
		"names": [["신당동", Vector2(0.11, 0.70)], ["약수동", Vector2(0.24, 0.86)], ["면목동", Vector2(0.72, 0.66)], ["중화동", Vector2(0.50, 0.30)], ["봉화산", Vector2(0.875, 0.10)], ["중랑천", Vector2(0.60, 0.86), Color("6b7f92")], ["6호선", Vector2(0.30, 0.645), Color("9a5a1c"), 12]],
	}
	weather = {
		"place": "중랑구", "now": "-4°", "sky": "맑음", "clear": true, "range": "최고 2°  최저 -7°", "note": "아침까지 영하권이 이어집니다.",
		"hours": [-4, -5, -5, -6, -6, -7, -7, -6, -4, -2, 0, 1, 2, 2], "lows": [-7, -6, -3, -2, -4, -5], "highs": [2, 3, 5, 4, 2, 1], "clear_days": [0, 1, 4],
	}
	memory = {"scene": "lost_memorial", "over": "2년 전", "title": "콩이"}
	note_widget = {"title": "토요일", "body": "약, 신분증, 현금.\n폰은 빼고."}
	agenda = "언니 만나는 날"
	camera = {"scene": "lost_counter", "title": "유실물 창구", "caption": "방금 이 폰으로 찍은 역무실 유실물 창구."}
	first_shot = 2253
	wifi = {
		"name": "중화_1407",
		"rows": [{"title": "중화_1407", "sub": "마지막 연결 12월 11일 23:28"}, {"title": "자동 연결", "value": "켬"}, {"title": "암호를 바꾼 날", "value": "12월 9일"}],
		"footer": "집을 나선 뒤로는 Wi-Fi에 연결된 적이 없습니다.",
	}
	charged = "12월 11일 23:10까지"
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"title": "나의 위치 공유", "value": "재현"}, {"title": "공유를 시작한 날", "value": "11월 2일"}], "footer": "공유를 끄면 상대에게 알림이 갑니다."}
	account = "gayoung.moon@메일 · 클라우드"
	storage = "128GB 중 84GB 사용"
	extras = ["health", "delivery", "calendar", "music"]
	life = [
		{"id": "life_coat", "title": "외투", "scene": "life_gy_coat", "taken": "12월 8일 07:40", "place": "중랑구", "file": "IMG_2190.JPG", "caption": "현관 의자에 벗어 둔 외투와 열쇠."},
		{"id": "life_lunch", "title": "점심", "scene": "life_gy_lunch", "taken": "12월 4일 12:16", "place": "중구", "file": "IMG_2162.JPG", "caption": "회사 책상의 도시락."},
		{"id": "life_receipt", "title": "장보기", "scene": "life_gy_receipt", "taken": "12월 2일 18:33", "place": "중랑구", "file": "IMG_2148.JPG", "caption": "우유와 대파. 영수증은 뒤집어 두었다."},
		{"id": "life_window", "title": "빨래", "scene": "life_gy_window", "taken": "11월 28일 18:02", "place": "중랑구", "file": "IMG_2110.JPG", "caption": "창가 줄에 널어 둔 양말."},
	]
	pockets = {
		"health": {"title": "건강", "stats": [["걸음", "6,204"], ["수면", "6시간 4분"], ["평균 수면", "이번 주 6시간"]], "rows": [["최근", "저녁에 걸은 시간 18분"]], "footer": "걸음은 저녁에 몰려 있습니다."},
		"delivery": {"title": "배달", "address": "기본 주소 · 중화동", "rows": [["12월 10일", "김치찌개 · 배달 완료"], ["12월 6일", "샐러드 · 배달 완료"], ["12월 1일", "생수 2L · 배달 완료"]], "footer": "최근 주문은 모두 문 앞에 두기로 되어 있습니다."},
		"calendar": {"title": "캘린더", "rows": [["12월 6일", "병원"], ["12월 11일", "야근"], ["12월 12일", "언니"]], "footer": "오늘 일정은 언니 만나는 날입니다."},
		"music": {"title": "음악", "now": "퇴근길", "detail": "일시 정지 · 19:40", "elapsed": "0:54", "length": "4:02", "rows": [["퇴근길", "재생 목록 · 14곡"], ["집안일", "재생 목록 · 9곡"], ["비 오는 저녁", "재생 목록 · 6곡"]], "footer": "마지막 재생은 12월 11일 19:40입니다."},
	}


func new_run() -> CaseRuntime:
	return LostRun.new()


func new_story() -> StoryDirector:
	return LostStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "저장되지 않은 번호", "body": "가영이 언니예요. 번호 바꿨어요.", "thread": "new", "time": "0:44"},
		{"app": "phone", "title": "재현", "body": "부재중 전화 (6)", "time": "0:41"},
		{"app": "messages", "title": "재현", "body": "거기 있어. 내가 갈께.", "thread": "jaehyun", "time": "0:37"},
		{"app": "messages", "title": "언니", "body": "토요일에 봐.", "thread": "sister", "time": "21:35"},
	]


func threads() -> Array:
	return [
		{
			"id": "jaehyun",
			"name": "재현",
			"preview": "거기 있어. 내가 갈께.",
			"time": "0:37",
			"day": 12,
			"unread": true,
			"messages": [
				{"from": "them", "text": "어디야?", "time": "14:20", "day": -11},
				{"from": "me", "text": "오늘 치과 갔다 올게.", "time": "14:31", "day": -11},
				{"from": "them", "text": "치과가 왜 신당동이야. 끝나면 말해. 데리러 갈께.", "time": "14:33", "day": -11},
				{"from": "them", "text": "문 앞에 죽 두고 왔어. 먹어.", "time": "19:40", "day": 5},
				{"from": "me", "text": "여기 주소 어떻게 알았어? 다시 오지 마.", "time": "19:58", "day": 5},
				{"from": "them", "text": "불 켜져 있는데 왜 답이 없어.", "time": "21:12", "day": 5},
				{"from": "them", "text": "번호 또 바꿨더라. 문 앞에서 한참 서 있었어.", "time": "22:15", "day": 9},
				{"from": "them", "text": "내가 잘못한 거 있으면 말해. 고칠께.", "time": "22:17", "day": 9},
				{"from": "them", "text": "어디 가?", "time": "23:40", "day": 11},
				{"from": "them", "text": "6호선이네.", "time": "0:09", "day": 12},
				{"from": "them", "text": "봉화산이면 종점이잖아.", "time": "0:36", "day": 12},
				{"from": "them", "text": "거기 있어. 내가 갈께.", "time": "0:37", "day": 12},
			],
			"replies": [
				{"label": "어떤 사이세요?", "answer": "남편이요. 결혼한 지 3년 됐습니다. 아내가 요즘 좀 아파서요.", "stays": true},
				{"label": "본인만 찾아갈 수 있어요.", "answer": "제가 남편인데 본인이나 마찬가지죠. 지금 갈께요."},
			],
		},
		{
			"id": "new",
			"name": "저장되지 않은 번호",
			"preview": "가영이 언니예요. 번호 바꿨어요.",
			"time": "0:44",
			"day": 12,
			"unread": true,
			"messages": [
				{"from": "them", "text": "가영이 언니예요. 번호 바꿨어요. 봉화산역 쪽으로 바로 갈께요. 연락만 되요.", "time": "0:44", "day": 12},
			],
			"replies": [
				{"label": "누구세요?", "answer": "언니라니까요. 제가 못 가면 제부한테 줘도 되요. 금방 도착한대요.", "stays": true},
			],
		},
		{
			"id": "mom",
			"name": "엄마",
			"preview": "그래. 콩이한테도 인사하고 와.",
			"time": "18:26",
			"day": 10,
			"unread": false,
			"messages": [
				{"from": "them", "text": "주말에 김치 보낼까. 집에 있니?", "time": "18:20", "day": 10},
				{"from": "me", "text": "이번 주말은 언니랑 있을 거야.", "time": "18:24", "day": 10},
				{"from": "them", "text": "그래. 콩이한테도 인사하고 와.", "time": "18:26", "day": 10},
			],
			"replies": [
				{"label": "따님 폰을 보관 중입니다.", "answer": "이 시간에 누구세요? 우리 애한테 무슨 일 있어요?", "next": [
					{"label": "남편분이 찾으러 온대요.", "answer": "남편이요? 우리 애 아직 결혼도 안 했어요. 속초 간다는 말도 들은 적 없고요.", "unmarried": true},
				]},
			],
		},
		{
			"id": "sister",
			"name": "언니",
			"preview": "토요일에 봐.",
			"time": "21:35",
			"day": 8,
			"unread": true,
			"messages": [
				{"from": "them", "text": "콩이 산소는 내가 다녀왔어. 목걸이는 내가 가지고 있을게.", "time": "20:10", "day": 6},
				{"from": "me", "text": "고마워.", "time": "20:14", "day": 6},
				{"from": "them", "text": "네 위치 보고 있는 사람, 아직 안 끊었지.", "time": "21:28", "day": 8},
				{"from": "me", "text": "끊으면 바로 찾아와.", "time": "21:30", "day": 8},
				{"from": "them", "text": "누가 내 이름을 대면 콩이 나이부터 물어보라고 해. 나는 알고 그 사람은 몰라.", "time": "21:33", "day": 8},
				{"from": "them", "text": "토요일에 봐.", "time": "21:35", "day": 8},
			],
			"replies": [
				{"label": "동생분 폰을 보관 중입니다.", "answer": ""},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "재현", "kind": "부재중", "time": "0:41", "day": 12, "count": 6},
		{"name": "재현", "kind": "부재중", "time": "23:44", "day": 11, "count": 9},
		{"name": "엄마", "kind": "수신", "time": "18:12", "day": 10, "count": 1},
		{"name": "언니", "kind": "발신", "time": "21:40", "day": 8, "count": 1},
	]


func photos() -> Array:
	return [
		{"id": "memorial", "title": "콩이의 사진", "scene": "lost_memorial", "taken": "2024년 11월 3일 16:20", "place": "중랑구 중화동", "file": "IMG_0412.JPG", "caption": "콩이. 열네 살이었다."},
		{"id": "porridge", "title": "문 앞의 죽", "scene": "lost_porridge", "taken": "12월 5일 19:52", "place": "중랑구 중화동", "file": "IMG_2231.JPG", "caption": "문 앞에 놓인 죽. 주소를 알려 준 적이 없다."},
		{"id": "alley", "title": "골목의 차", "scene": "lost_alley", "taken": "12월 7일 02:12", "place": "중랑구 중화동", "file": "IMG_2236.JPG", "caption": "사흘째 같은 차. 시동이 켜져 있다."},
		{"id": "bag", "title": "가방", "scene": "lost_bag", "taken": "12월 11일 23:20", "place": "중랑구 중화동", "file": "IMG_2249.JPG", "caption": "가방은 하나만."},
		{"id": "ticket", "title": "식탁 위의 표", "scene": "lost_ticket", "taken": "12월 11일 23:24", "place": "중랑구 중화동", "file": "IMG_2250.JPG", "caption": "식탁 위, 문에서 바로 보이는 자리."},
		{"id": "platform", "title": "막차", "scene": "lost_platform", "taken": "12월 12일 00:03", "place": "중구 약수역", "file": "IMG_2252.JPG", "caption": "막차. 폰은 자리에 두고 내린다."},
	]


func received_photos() -> Array:
	return [
		{"id": "collar", "title": "목걸이", "scene": "lost_collar", "taken": "12월 12일 07:48", "place": "위치 없음", "file": "IMG_1190.JPG", "camera": "모델 14", "caption": "콩이의 목걸이. 언니가 가지고 있다던 그것이다."},
		{"id": "exit", "title": "1번 출구", "scene": "lost_exit", "taken": "", "place": "위치 없음", "file": "IMG_5518.JPG", "camera": "모델 14 프로", "caption": "재현이 보낸 사진. 1번 출구의 셔터가 내려가 있다."},
		{"id": "window", "title": "역무실 창문", "scene": "lost_window", "taken": "", "place": "위치 없음", "file": "IMG_5521.JPG", "camera": "모델 14 프로", "caption": "역무실 창문. 안에 서 있는 사람은 당신이다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "doorlock", "title": "도어락", "scene": "lost_doorlock", "taken": "12월 9일 22:19", "place": "중랑구 중화동", "file": "IMG_2240.JPG", "left": "27일", "caption": "번호를 여러 번 잘못 누른 뒤의 문."},
	]


func notes() -> Array:
	return [
		{
			"id": "leave",
			"title": "두고 가는 것",
			"when": "12월 11일 22:50",
			"locked": true,
			"body": "폰은 막차에 두고 내린다.\n전원도, 위치 공유도 끄지 않는다. 끄면 그 사람은 나를 찾는다. 켜 두면 폰을 찾는다.\n\n식탁 위에 속초 표를 꺼내 두었다. 문에서 바로 보이는 자리다.\n0시 4분, 약수역. 문이 닫히기 전에 내린다.\n\n주운 사람이 열어 봐 주면 좋겠다.\n그 사람이 뭐라고 하는지, 나 말고 한 명은 더 보게.\n\n콩이 목걸이 번호는 아직 안 바꿨다. 그게 편해서.",
		},
		{
			"id": "saturday",
			"title": "토요일",
			"when": "12월 10일 21:15",
			"locked": false,
			"body": "약, 신분증, 현금.\n폰은 빼고.\n언니 전화는 아침까지 꺼져 있다.",
		},
		{
			"id": "kong",
			"title": "콩이",
			"when": "12월 6일 20:30",
			"locked": false,
			"body": "우리 집에 온 날, 9월 26일.\n목걸이에 새겼다.\n떠난 날, 목걸이는 언니가 챙겨 갔다.\n떠난 날은 사진으로 남겼다.",
		},
	]


func places() -> Array:
	return [
		{
			"id": "station",
			"name": "봉화산역",
			"when": "12월 12일 00:36",
			"detail": "마지막 위치. 막차가 멈춘 뒤 움직이지 않았다.",
			"x": 0.93,
			"y": 0.235,
		},
		{
			"id": "yaksu",
			"name": "약수역",
			"when": "12월 12일 00:04",
			"detail": "1분 머물렀다. 여기서부터 폰만 6호선을 타고 움직인다.",
			"x": 0.16,
			"y": 0.775,
		},
		{
			"id": "home",
			"name": "중화동 집",
			"when": "12월 11일 23:28까지",
			"detail": "집을 나선 시각. 12분 뒤 재현이 어디 가느냐고 물었다.",
			"x": 0.53,
			"y": 0.37,
		},
		{
			"id": "dentist",
			"name": "면목 바른치과",
			"when": "12월 2일 10:10",
			"detail": "35분 머물렀다. 예약 메일과 시각이 맞는다.",
			"x": 0.76,
			"y": 0.55,
		},
		{
			"id": "ieum",
			"name": "신당동 상가 4층",
			"when": "11월 19일 14:02",
			"detail": "1시간 20분 머물렀다. 이날 재현에게는 치과라고 답했다. 이 건물에 치과는 없다.",
			"x": 0.10,
			"y": 0.61,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "order",
			"from": "이음 상담소",
			"subject": "결정문 사본",
			"time": "12월 4일 17:30",
			"locked": true,
			"body": "가영 님, 법원에서 온 결정문을 옮겨 적습니다.\n\n스토킹행위자 서재현\n피해자 문가영\n\n1. 피해자의 주거에서 100미터 이내에 접근하지 말 것.\n2. 피해자에게 전화하거나 문자를 보내지 말 것.\n\n기간은 12월 3일부터 3개월입니다.\n\n두 분은 혼인한 사이가 아닙니다. 그 사람이 가족이라고 말하더라도 이 내용은 바뀌지 않습니다.\n\n어길 때마다 기록해 두세요. 가영 님이 적은 것보다, 다른 사람이 함께 본 것이 더 힘이 됩니다.",
		},
		{
			"id": "bus",
			"from": "고속버스 예매",
			"subject": "예매가 완료되었습니다",
			"time": "12월 10일 23:02",
			"locked": false,
			"body": "서울 → 속초\n12월 12일 00:40\n17번 좌석, 1명\n\n출발 후에는 환불되지 않습니다.",
		},
		{
			"id": "library",
			"from": "중랑도서관",
			"subject": "반납일 안내",
			"time": "12월 9일 09:00",
			"locked": false,
			"body": "대출하신 책 1권의 반납일이 12월 13일입니다.\n\n『개와 함께 걷는 법』",
		},
		{
			"id": "dentist",
			"from": "면목 바른치과",
			"subject": "예약 확인",
			"time": "12월 1일 11:00",
			"locked": false,
			"body": "문가영 님, 12월 2일 10시 첫 진료 예약입니다.\n처음 오시는 분은 10분 일찍 와 주세요.",
		},
		{
			"id": "share",
			"from": "계정 보안",
			"subject": "공유된 기기 알림이 켜져 있습니다",
			"time": "12월 10일 09:05",
			"locked": false,
			"body": "메모와 잠긴 문서는 다른 등록 기기와 연동되어 있습니다.\n잠긴 항목을 열면 그 기기로 알림이 갈 수 있습니다.\n위치 공유는 설정에서 따로 끄게 되어 있습니다.",
		},
		{
			"id": "ieum",
			"from": "이음 상담소",
			"subject": "문서 여는 방법",
			"time": "12월 1일 10:12",
			"locked": false,
			"body": "신당동까지 와 주셔서 고맙습니다.\n\n앞으로 보내는 문서는 잠가서 보냅니다. 암호는 가영 님이 저희를 처음 찾아오신 날, 월과 일 네 자리입니다.\n\n다른 사람이 메일을 볼 수 있으니 날짜는 적지 않겠습니다.",
		},
	]


func cloud_files() -> Array:
	return [
		{
			"id": "log",
			"size": "텍스트 · 2KB",
			"title": "문 앞 기록",
			"locked": false,
			"body": "12월 5일 19:38. 죽을 두고 감. 21:12까지 복도에 있었다.\n12월 7일 02:10. 골목에 차.\n12월 9일 22:15. 도어락을 누르는 소리. 4분.\n\n언니에게도 같은 것을 보냈다.",
		},
		{
			"id": "share",
			"size": "텍스트 · 1KB",
			"title": "백업 안내",
			"locked": false,
			"body": "보안 질문: 콩이가 떠난 날.\n그 사람은 콩이가 있었던 것만 안다. 언제 떠났는지는 묻지 않았다.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 2.4MB",
			"title": "표를 둔 이유",
			"locked": true,
			"photo": "lost_ticket",
			"photo_name": "IMG_2250.JPG",
			"photo_facts": "12월 11일 23:24\n식탁 위",
			"body": "나는 속초에 가지 않는다.\n\n표는 그 사람이 문을 열고 들어왔을 때 처음 볼 자리에 두었다. 폰은 반대쪽으로 가는 막차에 둔다. 표와 폰 중에 어느 쪽을 따라오든, 나와는 멀어진다.\n\n그 사람은 폰을 가진 사람에게 남편이라고 할 것이다. 안 통하면 언니라고 할 것이다.\n\n콩이 액자 사진은 2024년 11월 3일이다. 목걸이는 그날 언니가 챙겨 갔다. 문 앞의 죽과, 접근금지를 신청하던 날의 메모도 여기에 백업해 두었다.\n\n그 말을 들은 사람이 생기면, 그때부터는 내 말만 있는 게 아니다.",
		},
	]


func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "이음 상담소",
		"subject": "이 폰을 가지고 계신 분께",
		"time": "12월 12일 08:02",
		"locked": false,
		"body": "가영 님은 안전한 곳에 있습니다.\n\n보호자로 등록된 가족은 언니 문나영 님입니다. 폰을 맡아 주신 분께 이 말을 전해 달라고 하셨습니다. 간밤에 그 사람이 보낸 문자와 전화는 모두 이 폰에 남아 있습니다. 지우지 말아 주세요.\n\n누구에게 줄지는 직접 보신 것으로 정하시면 됩니다.",
	}


## Sending a record is how the player puts what they found in front of someone.
func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if tid == "sister" and not run.morning:
		return {"answer": ""}
	if again:
		return {"answer": _again(tid)}
	var said := _said(tid, item)
	if said == "":
		return {"answer": _brush(tid)}
	var reply := {"answer": said}
	if item == "memorial" and tid in ["jaehyun", "new"]:
		reply["asks_age"] = true
		reply["age_thread"] = tid
	if item == "mail:order" and tid == "mom":
		reply["unmarried"] = true
	if item in ["ticket", "mail:bus"] and tid == "jaehyun" and said.contains("식탁"):
		reply["ticket"] = true
	return reply


func _again(tid: String) -> String:
	match tid:
		"mom":
			return "아까 봤어요. 가영이는 괜찮은 거죠?"
		"sister":
			return "그 기록은 아침에 같이 봐요."
		_:
			return "그건 아까 봤어요. 폰 이야기나 해요."


func _brush(tid: String) -> String:
	match tid:
		"mom":
			return "이 시간에 그런 걸 왜 보내요. 가영이한테 무슨 일 있어요?"
		"sister":
			return "아침에 직접 보고 말할게요."
		"new":
			return "그런 건 저한테 왜 보내세요. 제부한테 주시면 되요."
		_:
			return "그런 건 필요 없어요. 폰만 주시면 되요."


func _said(tid: String, item: String) -> String:
	var lines := {
		"jaehyun": {
			"memorial": "콩이요? 세 살이죠. 그건 왜요?",
			"porridge": "가영이가 밥을 잘 안 먹길래 두고 온 거예요.",
			"alley": "그 차는 가영이가 예민해서 찍은 거예요. 그냥 지나가는 차예요.",
			"bag": "가방 하나만 들고 나갔네요. 어디로 간 거예요.",
			"ticket": "문 앞에만 다녀왔어요. 근데 식탁 위에 속초 표가 있던데, 어디 가려던 거예요?",
			"platform": "막차 사진이네요. 가영이는 어디 내렸어요?",
			"doorlock": "번호가 바뀐 줄은 몰랐어요. 걱정돼서 눌러 본 거예요.",
			"mail:order": "그건 가영이가 오해해서 받은 거예요. 우리 사이 일이에요.",
			"mail:bus": "그 표, 식탁에 있었어요. 속초로 간 줄 알았어요.",
			"note:leave": "그 메모를 왜 봐요. 열어 보지 말라고 했잖아요.",
			"note:kong": "목걸이 날짜요? 그건 가영이가 알아서 한 거예요.",
			"note:saturday": "언니는 아침까지 전화를 꺼 둔다고 했군요. 그래서 나한테 오라고 한 거예요.",
			"cloud:log": "문 앞 기록은 가영이가 예민해서 적은 거예요. 나는 밥만 두고 왔어요.",
			"cloud:share": "떠난 날이요? 그건 왜 물어요. 콩이는 그냥 없어진 거예요.",
			"cloud:vault": "그런 글은 가영이가 겁에 질려서 쓴 거예요.",
			"window": "안에 계신 거 보여서 찍은 거예요. 숨지 마세요.",
			"collar": "그건 가영이 거예요. 언니가 가지고 있을 리 없잖아요.",
		},
		"new": {
			"memorial": "콩이요? 세 살이죠. 그건 왜요?",
			"mail:order": "그런 서류는 제부가 알아서 할 거예요. 신경 쓰지 마세요.",
			"mail:bus": "가영이가 속초 간다고 했나 봐요. 표는 집에 두고 갔겠죠.",
			"ticket": "가영이가 속초 간다고 했나 봐요. 표는 집에 두고 갔겠죠.",
			"platform": "막차에 두고 내렸다고요? 그럼 가영이는 어디 있어요.",
			"note:leave": "가영이가 그런 메모를 남겼다고요? 그냥 폰만 주세요.",
			"note:kong": "콩이 나이는 제부가 알아요. 그런 건 묻지 마세요.",
			"collar": "목걸이는 제가 가지고 있어요. 사진이랑은 상관없어요.",
		},
		"mom": {
			"memorial": "콩이는 열네 살에 떠났어요. 그걸 모르는 사람이 가족이라고 하면 안 되지.",
			"mail:order": "이게 무슨 소리예요. 우리 애는 아직 결혼도 안 했는데요.",
			"mail:bus": "속초요? 가영이가 속초 간다는 말은 없었어요. 언니한테 간다고 했어요.",
			"note:leave": "가영이가 이런 걸 남겼어요? 무슨 일이에요. 엄마한테 말해 줘요.",
			"note:kong": "목걸이 날짜는 콩이가 우리 집에 온 날이에요. 9월 26일.",
			"porridge": "누가 우리 집 앞에 죽을 두고 가요. 가영이가 주소를 알려 준 적 없는데.",
			"alley": "그 차가 우리 골목에 있었다고요? 가영이가 그래서 집을 나섰구나.",
			"ticket": "속초요? 가영이가 속초 간다는 말은 없었어요.",
			"platform": "막차에서 내렸다고요? 가영이는 지금 어디 있어요?",
			"doorlock": "우리 집 문이에요? 누가 번호를 누르고 있었던 거예요?",
			"bag": "가방 하나만 들고 나갔구나. 가영이가 무슨 일이 있었던 거예요?",
		},
		"sister": {
			"memorial": "그 사진 날짜를 보세요. 콩이는 열네 살이었어요.",
			"collar": "목걸이는 내가 가지고 있어요. 사진 속 글씨를 다시 보세요.",
			"mail:order": "그 결정은 내가 같이 갔어요. 그 사람은 가족이 아니에요.",
			"mail:bus": "그 표는 미끼야. 가영이는 속초에 없어.",
			"ticket": "그 표는 미끼야. 가영이는 속초에 없어.",
			"platform": "가영이는 약수에서 내렸어. 폰만 막차에 둔 거야.",
			"note:leave": "그 메모가 맞아. 폰을 켜 둔 건, 그 사람이 폰을 찾게 하려는 거야.",
			"note:kong": "목걸이 날짜는 0926이야. 그 사람은 그 숫자도 몰라.",
			"cloud:log": "그 기록은 나도 받았어. 문 앞, 골목, 도어락. 전부 그 사람이야.",
			"cloud:vault": "가영이가 그 글을 남긴 이유를, 이제 아셨으면 해요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"lost_hand":
			return {
				"title": "건넨 폰",
				"body": "1번 출구의 남자는 고맙다는 말만 두 번 했습니다. 신분증은 차에 있다고 했습니다.\n\n폰을 받아 든 그는 화면보다 위치 공유가 아직 켜져 있는지부터 확인합니다.\n\n새벽 두 시, 가영의 위치 공유가 꺼집니다. 문 앞의 죽도, 골목의 차도, 잠긴 메모도 이제 그 사람만 볼 수 있습니다.",
			}
		"lost_police":
			return {
				"title": "먼저 온 경찰",
				"body": "순찰차가 도착했을 때 역 앞에는 아무도 없었습니다. 접수증에는 습득물, 휴대전화 1대라고만 적혔습니다.\n\n접수하는 동안, 꺼지지 않은 폰에 같은 번호의 부재중이 하나 더 쌓입니다.\n\n그 사람은 폰이 경찰에 있다는 것을 압니다. 가영이 어디에 있는지는, 아직 모릅니다.",
			}
		"lost_keep":
			return {
				"title": "보관 31번",
				"body": "폰에 31번 표를 달아 보관함에 넣었습니다. 남자는 셔터가 내려간 뒤에도 역 앞을 떠나지 않습니다.\n\n위치 공유는 꺼지지 않았습니다. 그가 보고 있는 점은, 아직 이 역입니다.\n\n폰도 꺼지지 않았습니다. 그가 보내는 말은 계속 이 안에 쌓입니다.",
			}
		"lost_first":
			return {
				"title": "먼저 온 사람",
				"body": "첫 손님은 밤새 기다린 남자였습니다. 그는 폰을 받자마자 전원을 껐습니다. 가영이 어디 있는지는 묻지 않았습니다.\n\n언니라는 사람은 9시에 도착했습니다. 빈 보관함을 보고, 아무것도 묻지 않았습니다.",
			}
		"lost_sister":
			return {
				"title": "돌려준 폰",
				"body": "문나영은 신분증과 목걸이를 창구에 올려놓았습니다. 역 앞에 있던 남자는 그 목걸이를 보고 길을 건넜습니다.\n\n콩이 나이는 몰랐던 사람이, 목걸이는 알아본 겁니다.\n\n폰은 주인에게 돌아갑니다. 간밤에 무슨 일이 있었는지 말해 줄 사람은, 이번에도 가영 한 명입니다.",
			}
		_:
			return {
				"title": "두 번째 목격자",
				"body": "폰은 서재현이 아직 역 앞에 있을 때 경찰에 넘어갔습니다. 접근하지 말라는 결정은 12월 3일부터였고, 간밤의 문자는 모두 그 뒤에 온 것입니다.\n\n진술서의 이름 칸에 당신의 이름을 적습니다. 가영의 말 옆에, 처음으로 다른 사람의 말이 놓입니다.\n\n적는 동안에도 그는 역 앞을 떠나지 않습니다. 창 너머로, 당신이 무엇을 남기는지 보고 있습니다.",
			}
