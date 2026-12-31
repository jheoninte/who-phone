class_name LostCase
extends CaseFile
## Case 2, "콩이 나이를 물어보세요" (registered as 유실물): a phone from the last train, and three numbers that want it.
## The truth: the husband, the sister and the counsellor are all 서재현, a former colleague under a restraining order.
## 가영 left the phone on purpose, so that somebody besides her would see what he says. He watched her kitchen through
## an adapter she thought was a gift, the fifth one of case 1. He slips into 갈께 and 되요, and thinks the dog is three.

const NEW := "저장되지 않은 번호 1"
const CENTER := "저장되지 않은 번호 2"
const SISTER := "나영 언니"
const HIDDEN := "발신번호 표시 제한"

const MEMO_REACT := "그 메모를 왜 봐요. 열어 보지 말라고 했잖아요. 식탁 위의 속초 표도 다 봤어요. 어디 간 건지만 알려 주세요."
const ORDER_REACT := "그런 서류는 부부 일이에요. 괜히 끼어들지 마세요. 폰만 가지고 나오세요."
const CENTER_FIRST := ["안녕하세요. 이음 상담소 야간 당직입니다. 12월 3일 접근금지 건으로 연락드립니다.", "서재현 씨가 역 방면으로 이동 중이라는 알림이 접수되었습니다. 문가영 씨 안전 확인을 위해 마지막 하차 역을 알려 주실 수 있습니까?"]
## The same man, once one of his other numbers has been told where she got off.
const CENTER_EXIT := "서재현 씨가 역 방면으로 이동 중이라는 알림이 접수되었습니다. 문가영 씨 안전 확인을 위해, 약수역 몇 번 출구로 나가셨는지 알려 주실 수 있습니까?"

## What he sends on his way, in order. The journey itself is in LostStory.
const SISTER_PUSH := "제부랑 얘기하셨죠? 저 말고 제부한테 주셔도 돼요."
const TERMINAL := "터미널에서 방금 나왔어요. 금방 가요."
const TERMINAL_REPLIES := [
	{"choice_id": "c2_reply_opt_ask_terminal", "label": "터미널은 왜요?", "answer": "가영이가 속초 가는 표를 끊어 놨길래요. 식탁에 있던데요. 버스 떠날 때까지 봤는데 안 탔어요.", "inside": true, "stays": true},
	{"choice_id": "c2_reply_opt_station_closed", "label": "역은 문을 닫았습니다.", "answer": "그래도 안에 계시잖아요. 금방 가요.", "stays": true},
]
const ON_THE_ROAD := "거의 다 왔어요. 폰은 그대로 두세요."
const LEFT_ON_READ := "읽으셨네요. 대답은 안 하시고."
const SECOND_CALL := ["왜 답이 없으세요.", "…옆에 누구 있어요?", "가영이, 거기 있죠."]
const SECOND_CALL_TAKEN := "가영이 있으면 바꿔 주세요. 목소리만 들을게요."
const SECOND_CALL_DECLINED := "안 받으셔도 돼요. 위치는 보이니까요."
const HER_REPLIES := [
	{"choice_id": "c2_reply_opt_03", "label": "여기 없습니다.", "answer": "그럼 어디서 내렸어요? 그것만 알려 주세요.", "stays": true, "until": "trapped"},
	{"choice_id": "c2_reply_opt_03", "label": "여기 없습니다.", "answer": "그럼 약수에서 몇 번 출구로 나갔어요? 그것만 알려 주세요.", "stays": true, "needs": "trapped"},
]
const SLIPPED := "1번 출구 앞에 차 댔어요."
const UNSENT_REPLIES := [{"choice_id": "c2_reply_opt_04", "label": "방금 뭘 지우셨어요?", "answer": "잘못 눌렀어요. 별거 아니에요.", "stays": true}]
const HERE := "1번 출구 앞에 차 댔어요. 나와 주세요."
const HERE_REPLIES := [
	{"choice_id": "c2_reply_opt_station_closed", "label": "역은 문을 닫았습니다.", "answer": "불 켜져 있는데요. 사람 있는 거 알아요.", "stays": true},
	{"choice_id": "c2_reply_opt_05", "label": "신분증을 보여 주세요.", "answer": "차에 있어요. 나오시면 보여 드릴게요.", "stays": true},
]
const WRONG_CALL := ["(아무 말이 없습니다)", "(차 안의 라디오 소리)", "(남자 목소리) …여보세요."]
const WRONG_CALL_TAKEN := "잘못 눌렀어요. 신경 쓰지 마세요."
const WRONG_CALL_DECLINED := "왜 안 받으세요. 저 가영이 언니예요."
const INSIDE := "출구 셔터는 내려갔는데, 엘리베이터는 열려 있네요."
const TABLE := "식탁에 속초 표까지 꺼내 놓고, 도대체 어디 간 거예요."
const OUTSIDE_NOTICE := "창구 밖에 누가 서 있습니다. 카메라로 볼 수 있습니다."
## In front of the window: seconds the player has watched, who writes, and what arrives.
const OUTSIDE_LINES := [
	[4.5, "new", "역무실 불 켜져 있네요. 저 언니예요. 저한테 먼저 주세요."],
	[10.5, "center", "근무자님, 확인이 늦어지고 있습니다. 하차 역을 회신해 주십시오."],
	[16.5, "jaehyun", "…안에서 뭐 찍으세요? 문 열어 주세요."],
]
const CENTER_AGAIN := "근무자님, 약수역 출구 번호도 회신해 주십시오."
const WINDOW_SHOT := "저도 찍었어요. 안에 계신 거 보여요."
const WINDOW_SEEN := "안에 계신 거 보여요."
const NUDGE := "읽고 계신 거 알아요. 기다리고 있어요."
const MORNING_PUSH := "저 말고 누가 와도 주지 마세요. 부탁이에요."
const EXIT_PHOTO := 1
const WINDOW_PHOTO := 2

const HEARD := {
	"stop": "[셔터 밖에서 멈추는 발소리]", "tap": "[유리창을 가볍게 두드리는 소리]", "away": "[멀어졌다가 돌아오는 발소리]",
	"buzz": "[폰이 연달아 울리는 진동]", "train": "[첫차가 들어오는 먼 소리]",
}


var _jp := {}


func _init(edition := "kr") -> void:
	id = "lost"
	save_name = "case_lost2.save"
	title = "콩이 나이를 물어보세요"
	subtitle = "유실물"
	blurb = "막차 좌석에 켜진 폰 하나가 남았습니다. 남편과 언니와 상담소가 번갈아 이 폰을 달라고 합니다."
	notice = "스토킹 피해를 다룹니다."
	genre = "사칭 추리"
	level = "보통"
	tags = ["스토킹", "가면"]
	price = "₩5,500"
	prologue = [
		{"scene": "lost_platform", "title": "막차가 떠난 뒤", "body": "봉화산역, 자정이 지난 승강장.\n막차의 끝 칸 좌석에\n휴대폰 하나가 남아 있었습니다.\n\n주인은 없고,\n화면만 켜져 있었습니다."},
		{"scene": "lost_wallpaper", "title": "먼저 열어 봐 달라는 메모", "body": "긴급의 의료 정보에\n주인이 적어 둔 말이 있었습니다.\n\n이 폰을 주우셨다면, 먼저 열어 보고\n누구에게 줄지 정해 주세요.\n\n이름은 문가영입니다."},
		{"scene": "lost_counter", "title": "꺼지지 않은 위치", "body": "화면 위의 위치 표시가\n꺼지지 않습니다.\n\n누군가 지금 이 폰이\n봉화산역에 있다는 것을\n보고 있습니다."},
		{"scene": "lost_exit", "title": "가족이라는 연락", "body": "새벽 0시 48분.\n부재중 전화가 여섯 통,\n처음 보는 번호의 문자가 하나.\n\n이 시간에 폰을 찾는 사람이\n벌써 둘입니다."},
		{"scene": "lost_kongi", "title": "보관 31번", "body": "유실물 대장에 31번을 적고\n폰을 책상에 내려놓았습니다.\n\n화면이 다시 켜집니다.\n강아지 한 마리가\n이쪽을 보고 있습니다."},
	]
	clock = [12, 0, 48, 34]
	morning_clock = [12, 7, 48, 9]
	night_until = [12, 1, 55]
	air = ["station_air", "air_morning"]
	wallpaper = "lost_wallpaper"
	home_dim = 0.38
	wall_notes = [["콩이", "12월 6일에 바꿈"], ["콩이", "12월 6일에 바꿈"]]
	home_wallpaper = "lost_wallpaper"
	hide_previews = true

	owner = "문가영"
	owner_short = "가영"
	device_name = "가영의 폰"
	age = "만 29세"
	birthday = "1997년 5월 14일"
	passcode = "0926"
	passcode_hint = "잠금 화면 사진을 보세요. 콩이의 목걸이에 네 자리가 새겨져 있습니다."
	medical_memo = "이 폰을 주우셨다면, 먼저 열어 보고 누구에게 줄지 정해 주세요.\n암호는 콩이 목걸이에 있습니다."
	emergency_name = "문나영"
	emergency_detail = "언니 · 휴대전화"
	seal_label = "봉화산역 보관 31번"
	strangers = [NEW, CENTER, HIDDEN]
	contacts = [
		{"name": "엄마", "thread": "mom", "number": "010-••••-1806"},
		{"name": SISTER, "thread": "sister", "number": "010-••••-6027", "memo": "문나영. 밤에는 전화 꺼 둠"},
		{"name": "서재현", "thread": "jaehyun", "number": "010-••••-2275"},
		{"name": "면목 바른치과", "closed": true, "org": "병원", "memo": "진료 평일 저녁 7시까지"},
	]
	contacts_footer = "연락처 4개 · 차단한 번호 4개"
	blocked = [
		{"title": "010-••••-8419", "blocked_at": {"date_parts": {"month": 12, "day": 10}, "minutes": 880}},
		{"title": "010-••••-5291", "blocked_at": {"date_parts": {"month": 12, "day": 9}, "minutes": 1348}},
		{"title": "010-••••-7742", "blocked_at": {"date_parts": {"month": 12, "day": 6}, "minutes": 1385}},
		{"title": "010-••••-3108", "blocked_at": {"date_parts": {"month": 12, "day": 4}, "minutes": 1274}},
	]
	my_card = {
		"rows": [{"title": "생일", "value": "5월 14일"}, {"title": "휴대전화", "value": "이 휴대폰"}],
		"footer": "의료 메모는 12월 11일 22:58에 바꿨습니다.",
	}
	portraits = {"콩이": "gy_blanket"}
	call_results = {"jaehyun": "busy", "new": "busy", "center": "busy", "sister": "powered_off"}
	people = [
		{"name": "문가영", "role": "만 29세 · 폰을 두고 내린 사람", "needs": "any", "scene": "lost_bag", "text": "\"그 사람이 뭐라고 하는지, 나 말고 한 명은 더 보게.\""},
		{"name": "서재현", "role": "전 직장 동료", "needs": "any", "scene": "lost_outside_typing", "text": "접근금지 결정을 받은 사람. 남편이었고, 언니였고, 상담소였습니다.", "later": [
			{"needs": "morning", "role": "전 직장 동료 · 세 번호의 주인", "text": "남편이었고, 언니였고, 상담소였습니다. 12월 4일에는 어댑터 하나를 산 사람이었습니다."},
		]},
		{"name": "문나영", "role": "진짜 언니", "needs": "morning", "scene": "gy_walk", "text": "콩이의 목걸이를 가지고 있던 사람. 나이를 한 번도 틀리지 않았습니다."},
		{"name": "봉화산역 근무자", "role": "두 번째 목격자", "needs": "lost_witness", "scene": "lost_counter", "text": "밤새 폰을 켜 둔 사람, 당신.", "tally": true},
		{"name": "다음 폰", "role": "12월 18일", "needs": "morning", "text": "퇴실한 방 하나, 614호.", "next": "room"},
	]

	first_thread = "new"
	first_text = "폰 주우신 분이면 답 좀 주세요. 제가 찾으러 갈게요."
	caller = "서재현"
	caller_id = "jaehyun"
	call_lines = ["여보세요. 아, 봉화산역이죠?", "그 폰, 제 아내 거예요. 결혼한 지 3년 됐어요.", "열어 보지 마시고, 출구로 가지고 나와 주세요.", "제가 바로 갈께요."]
	followup = {
		"thread": "jaehyun",
		"accepted": "방금 통화한 가영이 남편이에요. 폰은 열지 말고 그대로 갖고 계세요.",
		"declined": "왜 안 받으세요. 가영이 남편이에요. 열어 보지 말고 그대로 갖고 계세요. 제가 갈께요.",
		"cut": "왜 끊으세요. 가영이 남편이에요. 열어 보지 말고 그대로 갖고 계세요. 제가 갈께요.",
	}
	missed = 6
	read_mail = ["ieum", "dentist"]

	moments = {
		"night": {"thread": "jaehyun", "question": "창구 앞이에요. 셔터 조금만 올려 주세요.", "replies": [
			{"choice_id": "c2_night_opt_lost_hand", "label": "네, 열어 드릴게요.", "answer": "", "ending": "lost_hand"},
			{"choice_id": "c2_night_opt_lost_police", "label": "경찰을 부르겠습니다.", "answer": "", "ending": "lost_police"},
			{"choice_id": "c2_night_opt_lost_keep", "label": "본인에게만 드립니다.", "answer": "", "ending": "lost_keep"},
		]},
		"morning": {"thread": "sister", "question": "저 지금 역 앞이에요. 그 사람이 아직 입구에 서 있어요. 폰, 누구에게 주실 건가요?", "replies": [
			{"choice_id": "c2_morning_opt_lost_first", "label": "먼저 온 분께 드릴게요.", "answer": "", "morning": "lost_first"},
			{"choice_id": "c2_morning_opt_lost_sister", "label": "언니분께 드릴게요.", "answer": "고맙습니다. 바로 갈게요.", "morning": "lost_sister"},
			{"choice_id": "c2_morning_opt_lost_witness", "label": "경찰에 직접 낼게요.", "answer": "…네. 가영이도 그걸 바랐을 거예요. 저도 같이 갈게요.", "morning": "lost_witness"},
		]},
	}
	inquiry = _questions()
	continues = "lost_keep"
	continue_label = "아침 문자 열기"
	epilogue = {
		"title": "성수 호텔 6층",
		"ending": "lost_witness",
		"only": true,
		"next": "다음 사건 보기",
		"case": "room",
		"body": "12월 4일, 중화동 문 앞에 놓였던 어댑터 하나. 송장에 남은 이름은 '망원 작업실'뿐이었고, 경찰은 아직 누가 보냈는지 찾지 못했습니다.\n\n문가영은 그 뒤 며칠을 성수의 한 호텔에서 지냈습니다. 체크아웃한 날, 복도 끝의 방에는 불이 켜져 있었습니다. 614호.\n\n12월 18일 밤, 그 방의 손님은 이미 퇴실했습니다. 그런데 그의 폰이 프런트로 돌아옵니다.\n\n전화가 걸려 옵니다.\n아내입니다. 지금 로비에 있는 여자에게 절대 주지 마세요.\n\n다음 사건, 「아직 방에 계세요」.",
	}
	morning_photo_id = "collar"
	morning_messages = [
		{"thread": "jaehyun", "text": "아침이에요. 저 아직 역 앞이에요. 이제 주셔야죠."},
		{"thread": "sister", "text": "가영이 언니예요. 밤에는 전화를 꺼 뒀어요. 밤새 역에 계셨다고 엄마한테 들었어요."},
		{"thread": "sister", "text": "신분증이랑 콩이 목걸이 챙겨서 가고 있어요."},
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
	cloud_status = "5GB 중 3.1GB 사용 · 마지막 백업 12월 11일 22:56"
	cloud_wait = "이 백업은 12월 12일 오전 7시부터 열 수 있습니다.\n아침까지 이 폰을 가지고 있는 분만 보도록 정해 두었습니다."
	decoys = {
		"lock": {"0514": "제 생일이 아닙니다"},
		"cloud": {"0926": "콩이가 온 날입니다.\n떠난 날을 넣으세요.", "1119": "콩이가 떠난 날이 아닙니다.\n사진에 날짜가 남아 있습니다."},
	}

	map = {
		"image": "lost_map", "focus": "home", "route": ["home", "yaksu", "station"], "status": "위치 공유 중: 서재현",
		"names": [["신당동", Vector2(0.11, 0.70)], ["약수동", Vector2(0.24, 0.86)], ["면목동", Vector2(0.72, 0.66)], ["중화동", Vector2(0.50, 0.30)], ["봉화산", Vector2(0.875, 0.10)], ["중랑천", Vector2(0.60, 0.86), Color("6b7f92")], ["6호선", Vector2(0.30, 0.645), Color("9a5a1c"), 12]],
	}
	weather = {
		"place": "중랑구", "now": "-4°", "sky": "맑음", "clear": true, "range": "최고 2°  최저 -7°", "note": "아침까지 영하권이 이어집니다. 체감 영하 8도.",
		"hours": [-4, -5, -5, -6, -6, -7, -7, -6, -4, -2, 0, 1, 2, 2], "lows": [-7, -6, -3, -2, -4, -5], "highs": [2, 3, 5, 4, 2, 1], "clear_days": [0, 1, 4],
	}
	memory = {"scene": "gy_walk", "over": "2년 전 가을", "title": "산책길"}
	note_widget = {"title": "들어가기 전", "body": "복도 센서등이 이미 켜져 있는지 먼저 보기."}
	agenda = "언니 만나는 날"
	camera = {
		"scene": "lost_counter", "title": "유실물 창구", "caption": "방금 이 폰으로 찍은 역무실 유실물 창구.",
		"records": ["lost_outside_typing", "lost_outside_look"],
		"record_ids": {"lost_outside_typing": "c2_ev_window_bowed", "lost_outside_look": "c2_ev_window_eye"},
		"typing": {"scene": "lost_outside_typing", "title": "유리창 밖", "caption": "역무실에서 본 개찰구. 기둥 옆에 누가 있다."},
		"look": {"scene": "lost_outside_look", "title": "유리창 밖", "caption": "역무실에서 본 개찰구. 이쪽을 보고 있다."},
	}
	first_shot = 2253
	wifi = {
		"name": "중화_301", "value": "연결 안 됨",
		"rows": [{"title": "중화_301", "sub": "마지막 연결 12월 11일 23:08"}, {"title": "자동 연결", "value": "켬"}, {"title": "암호를 바꾼 때", "value": "12월 9일 22:45"}],
		"footer": "집을 나선 뒤로는 Wi-Fi에 연결된 적이 없습니다.",
	}
	charged = "12월 11일 22:40까지"
	cable = "역무실 충전선 꽂기"
	drafts = {"mom": "엄마, 혹시 모르는 사람이 전화해서 내 얘기 물어보면"}
	location = {"on": true, "rows": [{"title": "위치 서비스"}, {"id": "location_sharing", "title": "나의 위치 공유", "value": "켜짐"}, {"requires_sharing": true, "title": "공유 대상 1명", "value": "서재현"}, {"requires_sharing": true, "title": "공유를 시작한 날", "value": "11월 2일"}], "footer": "공유를 끄면 상대에게 알림이 갑니다."}
	account = "gayoung.moon@메일 · 클라우드"
	storage = "128GB 중 41GB 사용"
	auto_lock = "안 함"
	previews = "잠금 시 가리기"
	other_devices = "연결된 다른 기기를 확인하려면 암호가 필요합니다. (1대 연동 중)"
	extras = ["browser", "clock", "voice", "feed", "health", "contacts"]
	everyday = ["music", "calendar", "news", "bank", "delivery", "transit", "home"]
	secrets = [
		{"by": "read:post:blanket", "title": "답하지 않은 댓글", "tease": "피드의 옛 사진에 늦게 달린 댓글이 하나 있습니다."},
		{"by": "is:socks", "title": "속초는 아닙니다", "tease": "상담소라는 번호에 속초로 갔다고 답해 보세요."},
		{"by": "is:saw_unsent", "title": "지운 문자", "tease": "언니라는 번호가 보냈다가 지운 말이 있습니다."},
		{"by": "is:heard_man", "title": "언니 번호의 남자 목소리", "tease": "언니라는 번호로 전화가 오면 받아 보세요."},
		{"by": "is:walk_asked", "title": "자기 뒷모습을 모르는 언니", "tease": "언니라는 번호에 산책 사진을 보내 보세요."},
		{"by": "is:met_eyes", "title": "마주친 눈", "tease": "유리창 밖을 끝까지 비춰 보세요."},
		{"by": "is:deleted_seen", "title": "지운 사진 한 장", "tease": "삭제된 사진에 12월 9일 밤이 남아 있습니다."},
		{"by": "read:voice:porridge", "title": "불 켜져 있잖아", "tease": "음성 메모에 문밖에서 부르는 목소리가 있습니다."},
	]
	life = [
		{"id": "me_cafe", "title": "커피 두 잔", "scene": "gy_cafe", "taken": "2024년 10월 13일 15:12", "place": "중랑구", "file": "IMG_0391.JPG", "caption": "언니는 창밖만 보고, 콩이는 언니만 본다."},
		{"id": "me_walk", "title": "앞서 걷는 언니", "scene": "gy_walk", "taken": "2024년 10월 27일 16:08", "place": "중랑천", "file": "IMG_0405.JPG", "caption": "언니랑 콩이. 둘 다 뒤를 안 본다."},
		{"id": "life_coat", "title": "외투", "scene": "life_gy_coat", "taken": "12월 8일 07:40", "place": "중랑구", "file": "IMG_2190.JPG", "caption": "현관 의자에 벗어 둔 외투와 열쇠."},
		{"id": "life_lunch", "title": "점심", "scene": "life_gy_lunch", "taken": "12월 4일 12:16", "place": "중구", "file": "IMG_2162.JPG", "caption": "회사 책상의 도시락."},
		{"id": "life_receipt", "title": "장보기", "scene": "life_gy_receipt", "taken": "12월 2일 18:33", "place": "중랑구", "file": "IMG_2148.JPG", "caption": "우유와 대파. 영수증은 뒤집어 두었다."},
		{"id": "life_window", "title": "빨래", "scene": "life_gy_window", "taken": "11월 28일 18:02", "place": "중랑구", "file": "IMG_2110.JPG", "caption": "창가 줄에 널어 둔 양말."},
	]
	pockets = LostApps.pockets()
	if edition == "jp":
		_load_japanese_pilot()


func _localize_saved_news() -> void:
	var mark := "何人からも連絡が来たように思えても、送信元は一人の場合があります。"
	var news: Dictionary = pockets["news"]
	for item: Dictionary in news["articles"]:
		match item["id"]:
			"news:order":
				item.merge({"paper": "街の通信", "section": "社会", "by": "社会部", "when": "12月9日 18:00",
					"title": "接近禁止後に番号を変えて連絡しても違反に", "short": "番号を変えた連絡も対象に",
					"saved": "12月10日 01:20 に保存", "mark": mark, "marked": "12月10日 01:21 に下線",
					"body": "接近禁止命令が出た後に番号を変えたり、別人を装ったりして連絡することも違反になります。\n\n%s\n\n警察は、メッセージや通話履歴を消さずに保存するよう呼びかけています。" % mark,
					"poll": {"ask": "知らない番号で家族を名乗られたら？", "options": [["一度切ってかけ直す", 41], ["家族だけが知ることを聞く", 38], ["ひとまず信じる", 21]],
						"after": ["かけ直す人は2,310人です。", "家族にしか分からない質問をする人は2,142人です。", "ひとまず信じる人は1,184人です。"]},
					"comments": [["dawn****", "別の人だと思っていました。話し方が同じで気づきました。", 733, "12月9日 18:40"],
						["戸締まり**", "うちでは家族だけに分かる質問を一つ決めています。", 401, "12月9日 19:12"]]}, true)
				news["records"]["news:order"] = {"title": "番号を変えた連絡も対象に", "record": "街の通信 12月9日\n" + mark}
			"news:river":
				item.merge({"paper": "川沿いの通信", "section": "地域", "by": "地域編集部", "when": "12月10日 11:00",
					"title": "隅田川テラスで街灯点検", "short": "隅田川テラスで街灯点検", "caption": "川沿いの遊歩道・資料写真",
					"body": "冬の散歩時間に合わせ、隅田川テラスの街灯を点検します。点検の間も遊歩道は通行できます。\n\n夕方に犬と歩く住民からは、暗かった区間が明るくなるのを待っていたという声が聞かれました。",
					"comments": [["散歩の人", "暗い所は犬が立ち止まるので助かります。", 84, "12月10日 11:52"]]}, true)


func _load_japanese_pilot() -> void:
	_jp = JSON.parse_string(FileAccess.get_file_as_string("res://data/story/jp/lost.json"))
	edition_id = "jp"
	locale_id = "ja"
	photo_assets = _jp["assets"]
	title = "マメの年齢を聞いてください"
	owner = _jp["medical_id"]["name"]
	medical_memo = _jp["medical_id"]["note"]
	emergency_name = _jp["medical_id"]["emergency_contact_label"]
	for i in prologue.size():
		prologue[i].merge(_jp["prologue"][i], true)
	pockets.merge(LostApps.lifestyle_pockets(edition_id, locale_id), true)
	pockets["browser"]["draft_query"] = "終電 忘れ物 問い合わせ"
	var alarm_titles := ["姉に電話", "出勤", "マメの散歩", "マメの夜の薬", "出かける"]
	var alarm_days := ["12月12日", "月〜金", "毎日", "毎日", "12月11日"]
	for i in alarm_titles.size():
		var alarm: Dictionary = pockets["clock"]["alarms"][i]
		alarm["half"] = "午前" if int(alarm["time_minutes"]) < 720 else "午後"
		alarm["name"] = alarm_titles[i]
		alarm["when"] = alarm_days[i]
	pockets["clock"]["footer"] = "オン：12月12日 午前7:50、姉に電話。\n最後にオフ：12月11日 午後11:05、出かける。"
	pockets["news"]["draft"].merge({"text": "番号を三回変えて連絡が来ました。全部同じ人なのに、それを知っているのは私だけで…",
		"when": "12月10日 01:24 に入力を中断"}, true)
	_localize_saved_news()
	var health: Dictionary = pockets["health"]
	health["stats"] = [["昨日の歩数", "6,204"], ["昨夜の睡眠", "2時間50分"], ["平均睡眠時間", "3時間20分"]]
	health["rows"] = [["12月11日", "23:08〜00:04に1,840歩。その後は0歩。"],
		["12月9日", "22:15から4分間、心拍数121 bpm。同じ時間帯の歩数は0。"],
		["12月5〜11日", "平均睡眠は3時間20分。毎日、午前4時より前に目が覚めています。"]]
	health["footer"] = "12月11日23:08から翌00:04まで1,840歩。その後は0歩。"
	health["charts"][0].merge({"title": "日付をまたいだ歩数・12月11〜12日", "labels": ["23:08–00:00", "00:00–00:04", "00:04以降"], "unit": "歩"}, true)
	health["charts"][1].merge({"title": "12月9日・心拍数と活動", "labels": ["22:15以前", "22:15–22:19", "22:19以降"],
		"sample_notes": ["", "同じ時間の歩数 0歩"]}, true)
	health["charts"][2].merge({"title": "過去7日間の睡眠", "unit": "分"}, true)
	var index := 0
	for day in pockets["browser"]["days"]:
		day["day"] = LifeApp.display_date(day["date_parts"], false, locale_id)
		for entry: Dictionary in day["entries"]:
			var copy: Dictionary = _jp["browser"][index]
			entry["time"] = LifeApp.display_time(copy["minutes"])
			entry["title"] = copy["query"]
			entry["hits"] = [[copy["query"], copy["snippet"]]]
			index += 1
	var voice_captions := [
		["（暗証番号を押す電子音。）", "（沈黙。）", "（再び押す音。）"],
		["（ドアを二度ノックする音。）", "佳奈。", "明かり点いてるだろ。"],
		["（小さな足音。）", "（息遣い。）", "マメ、おいで。"],
	]
	for i in pockets["voice"]["memos"].size():
		var memo: Dictionary = pockets["voice"]["memos"][i]
		var copy: Dictionary = _jp["voice_memos"][i]
		memo["title"] = copy["title"]
		memo["when"] = LifeApp.display_date_time(copy, false, locale_id)
		for j in memo["lines"].size():
			memo["lines"][j][1] = voice_captions[i][j]
	for phase in inquiry:
		for step: Dictionary in inquiry[phase]["steps"]:
			var copy: Dictionary = _jp["questions"][step["step_id"]]
			step["ask"] = copy["ask"]
			for option: Dictionary in step["choices"]:
				if option.get("right", false):
					var key := "known" if option.get("needs", "") in ["knows_adapter", "knows_yaksu"] else "right"
					option["label"] = copy[key]
	for phase in moments:
		moments[phase]["question"] = _jp["moments"][phase]
		for reply: Dictionary in moments[phase]["replies"]:
			reply["label"] = _jp["endings"][CaseFile.ending_of(reply)][0]
	var order: Dictionary = _jp["mails"]["mail:order"]
	mail_prompt = order["wrong_hints"]["default"]
	mail_decoy_hint = order["wrong_hints"]["1202"]
	decoys["cloud"]["0926"] = _jp["cloud"]["cloud:vault"]["wrong_hints"]["0926"]
	cloud_question = "マメが旅立った日の月と日"


func pilot_text(key: String, fallback: String) -> String:
	return _jp.get("variants", {}).get(key, fallback)


func _pilot_records(section: String, prefix: String, items: Array) -> Array:
	if _jp.is_empty():
		return items
	var fields: Dictionary = _jp.get(section, {})
	for item: Dictionary in items:
		var patch: Dictionary = fields.get(prefix + item["id"], {})
		for key in ["title", "subject", "body", "caption", "place"]:
			if patch.has(key):
				item[key] = patch[key]
		if patch.has("sender"):
			item["from"] = patch["sender"]
		if patch.has("date_parts"):
			var date := LifeApp.display_date_time(patch, false, locale_id)
			match section:
				"mails":
					item["time"] = date
				"photos":
					item["taken"] = date
				_:
					item["when"] = date
	return items


func _questions() -> Dictionary:
	return {
		"night": {"thread": "mom", "steps": [
			{
				"lead": ["그 서재현이라는 사람, 대체 어떤 사람이에요?"],
				"ask": "정말 우리 가족이라고 할 만한 사이예요?",
				"step_id": "c2_night_s1",
				"choices": [
					{"choice_id": "c2_night_s1_opt_husband", "retry_group": "c2_night_s1_opt_husband", "label": "남편이에요.", "until": "heard_married", "answer": "가영이는 결혼한 적이 없어요. 다른 기록은 없어요?"},
					{"choice_id": "c2_night_s1_opt_married_three_years", "retry_group": "c2_night_s1_opt_husband", "label": "결혼 3년 된 남편이에요.", "needs": "heard_married", "answer": "가영이는 결혼한 적이 없어요. 다른 기록은 없어요?"},
					{"choice_id": "c2_night_s1_opt_not_family", "label": "가족이 아닌 것 같아요.", "until": "mail_opened", "answer": "그럼 대체 누구예요. 그 사람이 누군지 적힌 게 있으면 저도 볼 수 있게 보내 주세요.", "right": true},
					{"choice_id": "c2_night_s1_opt_restrained_stalker", "label": "접근금지된 스토커예요.", "needs": "mail_opened", "answer": "접근금지요? 그게 무슨 말이에요. 저도 볼 수 있게 보내 주세요.", "right": true},
					{"choice_id": "c2_night_s1_opt_ex_boyfriend", "label": "전 남자친구 같아요.", "answer": "만나는 사람이 있다는 말은 없었어요. 혹시 서류 같은 게 남아 있어요?"},
				],
				"proof": ["mail:order"],
				"near": {
					"porridge": "몇 호인지는 어떻게 알았을까요. 그 사람이 누군지 적힌 서류는 없어요?",
					"talk:jaehyun": "몇 호인지는 어떻게 알았을까요. 그 사람이 누군지 적힌 서류는 없어요?",
				},
				"weak": "그걸로는 어떤 사람인지 모르겠어요. 잠긴 메일이 있으면 열어 봐 주세요.",
				"done": "혼인 관계 아님… 서재현. 전에 같은 회사 다니던 그 사람이네요. 우리 애가 혼자 이걸 다 견디고 있었네요.",
				"nudge": "결정문의 암호는 상담소에 처음 간 날입니다. 재현에게는 치과라고 답한 날입니다.",
				"hint": "지도의 신당동 상가 4층 날짜를 보세요. 메일함의 '결정문 사본'에 1119를 넣으면 열립니다.",
			},
			{
				"ask": "그럼 연락했다는 언니는요. 나영이 번호가 맞아요?",
				"step_id": "c2_night_s2",
				"choices": [
					{"choice_id": "c2_night_s2_opt_real_sister", "label": "진짜 문나영 씨예요.", "answer": "나영이는 밤에 전화를 꺼 둬요. 자매끼리 정해 둔 말이 있을 거예요."},
					{"choice_id": "c2_night_s2_opt_impostor", "label": "서재현이 사칭했어요.", "answer": "언니인 척까지요? 가짜라는 걸 어떻게 아셨어요?", "right": true},
					{"choice_id": "c2_night_s2_opt_friend", "label": "가영 씨 친구 같아요.", "answer": "친구가 왜 언니라고 해요. 확인할 방법이 없을까요?"},
				],
				"proof": ["talk:new"],
				"near": {
					"talk:sister": "콩이 나이를 물어보라고 했네요. 그 번호에 콩이 사진을 보내 보세요.",
					"post:blanket": "이 사람이 콩이 나이를 모른다는 건 알겠어요. 언니라는 번호도 모르는지, 콩이 사진을 보내서 확인해 보세요.",
					"kongi": "우리 콩이네요. 저한테 말고, 언니라는 번호에 보내 보세요.",
					"me_walk": "우리 나영이 뒷모습이네요. 언니라는 번호가 진짜라면, 콩이 나이쯤은 바로 말할 거예요.",
				},
				"weak": "그걸로는 나영이가 아닌지 모르겠어요. 둘이 정해 둔 확인 방법을 써 보세요.",
				"done": "세 살이라니요. 콩이는 이 년 전에 열네 살로 떠났어요. 아직 살아 있는 줄 아나 봐요. 그 번호, 우리 나영이 아니에요.",
				"nudge": "읽지 않은 언니의 문자에 가족을 확인하는 방법이 있습니다.",
				"hint": "'저장되지 않은 번호 1'과의 대화에서 ＋를 눌러 사진 '콩이'를 보내세요. 돌아온 답이 근거가 됩니다. 그 대화를 엄마에게 보내면 됩니다.",
			},
			{
				"tell": [
					{"choice_id": "c2_reply_opt_12", "label": "상담소라는 번호가 가영 씨가 내린 역을 물어요.", "needs": "saw_center", "until": "center_exit"},
					{"choice_id": "c2_reply_opt_13", "label": "상담소라는 번호가 가영 씨가 나간 출구를 물어요.", "needs": "center_exit"},
				],
				"ask": "상담소에서 이 시간에요? 알려 줘도 될까요?",
				"step_id": "c2_night_s3",
				"choices": [
					{"choice_id": "c2_night_s3_opt_real_counselor", "label": "네, 상담소가 맞아요.", "answer": "상담소에서 이 새벽에 문자로 그런 걸 물어요? 전에 온 안내가 있으면 봐 주세요."},
					{"choice_id": "c2_night_s3_opt_sent_by_owner", "label": "가영 씨가 보낸 사람이에요.", "answer": "가영이가 보냈으면 어디서 내렸는지 왜 물어요."},
					{"choice_id": "c2_night_s3_opt_same_man", "label": "그 번호도 서재현이에요.", "answer": "상담소까지요? 그것도 같은 사람이라는 걸 보여 주세요.", "right": true},
				],
				"proof": ["talk:center", "mail:ieum", "c2_ev_window_bowed", "c2_ev_window_eye"],
				"near": {
					"mail:share": "그래서 서류를 연 걸 바로 알았군요. 그래도 상담소 번호가 가짜라는 건 아직 모르겠어요.",
					"news:order": "한 사람이 여러 번호로 연락한다는 말이네요. 그 번호가 정말 그런지는 상담소가 보낸 안내를 봐야 알 것 같아요.",
				},
				"weak": "그걸로는 상담소가 아닌지 모르겠어요. 진짜 상담소가 보낸 메일이랑 비교해 봐 주세요.",
				"done": "하마터면 큰일 날 뻔했어요. 그 번호에는 역 이름을 절대 알려 주지 마세요.",
				"nudge": "상담소 메일의 마지막 줄과 번호 2의 말을 비교하거나, 카메라로 유리창 밖을 비춰 보세요.",
				"hint": "메일 '문서 여는 방법'이나 번호 2와의 대화를 보내세요. 카메라의 '유리창 밖 비추기'로 찍은 사진도 됩니다.",
			},
			{
				"ask": "속초 표를 끊어 뒀다면서요. 가영이, 정말 속초로 간 걸까요?",
				"step_id": "c2_night_s4",
				"choices": [
					{"choice_id": "c2_night_s4_opt_at_home", "label": "집에 있을 것 같아요.", "until": "knows_sokcho", "answer": "집에 있으면 벌써 연락이 됐을 거예요. 다른 기록을 봐 주세요."},
					{"choice_id": "c2_night_s4_opt_went_to_sokcho", "label": "속초로 떠났어요.", "needs": "knows_sokcho", "answer": "저한테는 언니랑 있을 거라고 했어요. 다른 기록을 봐 주세요."},
					{"choice_id": "c2_night_s4_opt_other_station", "label": "그 전에 다른 역에서 내렸어요.", "until": "knows_yaksu", "answer": "다른 역이요? 폰은 봉화산역에 있는데 어떻게 아셨어요?", "right": true},
					{"choice_id": "c2_night_s4_opt_yaksu_station", "label": "약수역에서 내렸어요.", "needs": "knows_yaksu", "answer": "약수역이요? 폰은 봉화산역에 있는데 어떻게 아셨어요?", "right": true},
					{"choice_id": "c2_night_s4_opt_near_bonghwasan", "label": "봉화산역 근처에 있어요.", "answer": "거기 있으면 폰부터 찾으러 왔겠죠. 폰이 움직인 길을 봐 주세요."},
				],
				"proof": ["note:leave", "place:yaksu", "platform"],
				"near": {
					"mail:bus": "표만 끊고 안 간 것 같아요. 진짜로 내린 데가 어디인지 보여 주세요.",
					"app:health": "0시 4분부터 걸음이 없네요. 그때 폰이 어디 있었는지 알 수 있을까요?",
					"place:station": "거기는 폰이 멈춘 데잖아요. 그 전에 잠깐 멈춘 곳이 있을 거예요.",
				},
				"weak": "그걸로는 어디서 내렸는지 모르겠어요. 잠긴 메모나 지도를 봐 주세요.",
				"done": "약수역에서 내려 반대편 봉화산행 막차에 폰만 두고 갔구나… 그 사람 눈을 속이려고. 역무실 문 절대 열어 주지 마세요.",
				"nudge": "잠긴 메모와, 자정 무렵 폰이 잠깐 멈춘 곳을 보세요.",
				"hint": "메모 '두고 가는 것'의 암호는 휴대폰과 같습니다. 그 메모나 지도의 약수역 기록을 보내세요.",
			},
		]},
		"morning": {"thread": "sister", "steps": [
			{
				"lead": ["엄마한테 다 들었어요. 그런데 하나가 계속 걸려요.", "그 사람이 간밤에 저한테도 문자를 보냈어요. 식탁 위의 속초 표를 봤대요."],
				"ask": "가영이 집 현관 알림은 저도 받는데, 간밤에 문은 한 번도 안 열렸어요. 식탁 위에 있던 표를 어떻게 봤을까요?",
				"step_id": "c2_morning_s1",
				"choices": [
					{"choice_id": "c2_morning_s1_opt_door_code", "label": "번호를 풀고 들어왔어요.", "answer": "현관 알림을 보세요. 가영이가 나간 뒤로 문이 열린 기록이 없어요."},
					{"choice_id": "c2_morning_s1_opt_object_inside", "label": "집 안에 뭔가 있었던 것 같아요.", "until": "knows_adapter", "answer": "집 안에요? 가영이가 찍어 둔 게 있을까요. 뭐가 있었는지 보여 주세요.", "right": true},
					{"choice_id": "c2_morning_s1_opt_adapter", "label": "4일에 온 어댑터 때문이에요.", "needs": "knows_adapter", "answer": "사은품이라던 그 충전기요? 그게 어디 있었는지 보여 주세요.", "right": true},
					{"choice_id": "c2_morning_s1_opt_window", "label": "창밖에서 훔쳐봤어요.", "answer": "3층이고 커튼을 쳐 둬요. 집 안을 찍은 사진을 다시 봐 주세요."},
				],
				"proof": ["gift", "ticket", "cloud:vault"],
				"near": {
					"mail:door": "네, 문은 안 열렸어요. 그럼 먼저 집 안에 들어가 있던 게 있다는 말이에요.",
					"doorlock": "그날도 못 열었어요. 문이 아니라면, 다른 게 있었을 거예요.",
					"voice:door": "그날도 못 열었어요. 문이 아니라면, 다른 게 있었을 거예요.",
				},
				"weak": "그걸로는 모르겠어요. 표 사진에서 표 말고 다른 걸 봐 주세요.",
				"done": "직접 올 수 없으니까 물건을 보냈네요. 그 표는 그 충전기 바로 앞에 있었고요. 가영이가 알고 둔 거예요.",
				"nudge": "사람이 들어오지 않았다면, 먼저 들어온 물건이 있습니다.",
				"hint": "식탁 위의 표 사진에서 벽을 보세요. 12월 4일에 찍은 사진과 같은 물건이 있습니다. 아침에 열린 클라우드 백업(콩이가 떠난 날)에도 적혀 있습니다.",
			},
			{
				"ask": "가영이는 폰을 끌 수도, 버릴 수도 있었어요. 왜 켜 둔 채로 막차에 두고 갔을까요?",
				"step_id": "c2_morning_s2",
				"choices": [
					{"choice_id": "c2_morning_s2_opt_lost_phone", "label": "급하게 내리다 잃어버렸어요.", "answer": "잃어버린 사람이 의료 메모까지 바꿔 두지는 않아요."},
					{"choice_id": "c2_morning_s2_opt_leave_witness", "label": "함께 본 사람을 남기려고요.", "answer": "…네. 저도 그렇게 생각해요. 가영이가 그렇게 적은 데가 있을까요?", "right": true},
					{"choice_id": "c2_morning_s2_opt_lure_to_sokcho", "label": "속초로 유인하려고요.", "answer": "그건 표가 한 일이에요. 폰은 반대쪽으로 보냈잖아요."},
				],
				"proof": ["mail:order", "note:leave", "cloud:vault"],
				"near": {
					"cloud:log": "이렇게 적어도 가영이 혼자 쓴 기록이에요. 뭐가 모자랐을까요?",
					"mail:morning": "직접 보신 것으로 정하라고 했네요. 가영이도 같은 말을 어딘가에 적었을 거예요.",
					"web:order": "그날 찾아본 말이네요. 다른 사람이 함께 본 것. 가영이가 직접 쓴 글에도 있을 거예요.",
				},
				"weak": "가영이가 남긴 글을 봐 주세요. 폰을 주운 분께 부탁한 말이 있을 거예요.",
				"done": "지금까지는 가영이 말뿐이었어요. 어젯밤 일은, 이제 두 사람이 본 거예요.",
				"nudge": "가영이 폰을 주운 사람에게 무엇을 부탁했는지 떠올려 보세요.",
				"hint": "결정문의 마지막 줄이나 메모 '두고 가는 것'을 보내세요.",
			},
		]},
	}


func new_run() -> CaseRuntime:
	return LostRun.new()


func new_story() -> StoryDirector:
	return LostStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": NEW, "body": "봉화산역 쪽으로 바로 갈게요. 남편분 말고 저한테 주세요.", "thread": "new", "time": "0:45"},
		{"app": "phone", "title": "서재현", "body": "부재중 전화 (6)", "time": "0:41"},
		{"app": "messages", "title": "서재현", "body": "거기 있어. 내가 갈께.", "thread": "jaehyun", "time": "0:37"},
		{"app": "messages", "title": SISTER, "body": "누가 내 이름을 대면 콩이 나이부터 물어보라고 해. 나는 알고, 그 사람은 몰라.", "thread": "sister", "time": "어제"},
		{"app": "transit", "title": "교통", "body": "최근 승차: 중화역 (12월 11일 23:21)", "time": "어제"},
	]


func threads() -> Array:
	return [
		{
			"id": "jaehyun", "name": "서재현", "preview": "거기 있어. 내가 갈께.", "time": "0:37", "day": 12, "unread": true,
			"messages": [
				{"from": "them", "text": "어디야?", "time": "14:20", "day": -11},
				{"from": "me", "text": "오늘 치과 왔어.", "time": "14:31", "day": -11},
				{"from": "them", "text": "치과가 왜 신당동이야.", "time": "14:33", "day": -11},
				{"from": "them", "text": "문 앞에 죽 두고 왔어. 먹어.", "time": "19:40", "day": 5},
				{"from": "me", "text": "문 앞까지 어떻게 왔어? 호수도 알려 준 적 없잖아. 다시 오지 마.", "time": "19:58", "day": 5},
				{"from": "them", "text": "걱정돼서 간 건데 왜 그래. 내가 잘못했으면 고칠께.", "time": "20:01", "day": 5},
				{"from": "them", "text": "번호 또 바꿨더라. 문 앞에서 한참 서 있었어.", "time": "22:31", "day": 9},
				{"from": "them", "text": "어디 가?", "time": "23:20", "day": 11},
				{"from": "them", "text": "6호선이네.", "time": "0:09", "day": 12},
				{"from": "them", "text": "봉화산이면 종점이잖아.", "time": "0:36", "day": 12},
				{"from": "them", "text": "거기 있어. 내가 갈께.", "time": "0:37", "day": 12},
			],
			"replies": [
				{"choice_id": "c2_reply_opt_14", "label": "위치를 어떻게 아세요?", "answer": "부부끼리 위치 공유 켜 두잖아요. 곧 도착해요.", "stays": true},
				{"choice_id": "c2_reply_opt_15", "label": "봉화산역에 보관 중입니다.", "answer": "알아요. 지금 그쪽으로 가고 있어요. 그냥 나오세요.", "stays": true},
				{"choice_id": "c2_reply_opt_16", "label": "본인 확인이 필요합니다.", "answer": "아내가 급해서 그래요. 확인도 나와서 하세요.", "stays": true},
			],
		},
		{
			"id": "sister", "name": SISTER, "preview": "누가 내 이름을 대면 콩이 나이부터 물어보라고 해. 나는 알고, 그 사람은 몰라.", "time": "23:13", "day": 11, "unread": true,
			"messages": [
				{"from": "them", "text": "콩이 산소는 내가 다녀왔어. 목걸이는 아직 내가 가지고 있어.", "time": "20:10", "day": 6},
				{"from": "them", "text": "네 위치 보고 있는 사람, 아직 안 끊었지.", "time": "21:28", "day": 8},
				{"from": "me", "text": "끊으면 바로 찾아와.", "time": "21:30", "day": 8},
				{"from": "them", "text": "이제 전화 끌게. 아침에 켜면 바로 볼게.", "time": "23:12", "day": 11},
				{"from": "them", "text": "누가 내 이름을 대면 콩이 나이부터 물어보라고 해. 나는 알고, 그 사람은 몰라.", "time": "23:13", "day": 11},
			],
			"replies": [{"choice_id": "c2_reply_opt_17", "label": "동생분 폰을 보관 중입니다.", "answer": ""}],
		},
		{
			"id": "new", "name": NEW, "preview": "봉화산역 쪽으로 바로 갈게요. 남편분 말고 저한테 주세요.", "time": "0:45", "day": 12, "unread": true,
			"messages": [
				{"from": "them", "text": "늦은 밤에 죄송해요. 가영이 언니예요. 번호를 새로 바꿨어요.", "time": "0:44", "day": 12},
				{"from": "them", "text": "봉화산역 쪽으로 바로 갈게요. 남편분 말고 저한테 주세요.", "time": "0:45", "day": 12},
			],
			"replies": [
				{"choice_id": "c2_reply_opt_18", "label": "진짜 언니분 맞으세요?", "answer": "네, 당연하죠. 급해서 먼저 연락드렸어요. 역 앞으로 나와 주세요.", "stays": true},
				{"choice_id": "c2_reply_opt_19", "label": "연락처 번호와 다르네요.", "needs": "contact:sister", "answer": "어제 바꿨어요. 가영이한테도 아직 못 알려 줬거든요.", "stays": true},
			],
		},
		{"id": "center", "name": CENTER, "preview": "", "time": "0:00", "day": 1, "unread": false, "waiting": true, "messages": [], "replies": []},
		{
			"id": "mom", "name": "엄마", "preview": "그래. 콩이한테도 인사하고 와.", "time": "18:26", "day": 10, "unread": false,
			"messages": [
				{"from": "them", "text": "주말에 김치 보낼까. 집에 있니?", "time": "18:20", "day": 10},
				{"from": "me", "text": "이번 주말은 언니랑 있을 거야.", "time": "18:24", "day": 10},
				{"from": "them", "text": "그래. 콩이한테도 인사하고 와.", "time": "18:26", "day": 10},
			],
			"replies": [
				{"choice_id": "c2_reply_opt_20", "label": "봉화산역에 따님 폰이 있어요.", "answer": "어머, 이 시간에 누구세요? 우리 가영이가 폰을 두고 내렸어요?", "next": [
					{"choice_id": "c2_reply_opt_21", "label": "남편이라는 서재현 씨가 역으로 온대요. 언니라는 분도 연락했고요.", "needs": "both_wrote", "answer": "남편이라뇨. 가영이 아직 결혼 안 했어요. 나영이는 밤에 전화를 꺼 두는데요.", "unmarried": true},
				]},
			],
		},
		{
			"id": "bank", "name": LostApps.BANK, "service": true, "preview": "[Web발신]", "time": "18:20", "day": 11, "unread": false,
			"messages": LostApps.bank_texts(), "replies": [],
		},
	]


func calls() -> Array:
	var rows := []
	for time in ["0:41", "0:38", "0:32", "0:25", "0:18", "0:11"]:
		rows.append({"name": "서재현", "person_id": "jaehyun", "kind": "missed", "time": time, "day": 12, "count": 1})
	return rows + [
		{"name": "엄마", "person_id": "mom", "kind": "incoming", "time": "19:05", "day": 10, "count": 1, "long": "4분 18초"},
		{"name": "면목 바른치과", "kind": "incoming", "time": "09:42", "day": 2, "count": 1, "long": "0분 38초"},
	]


func photos() -> Array:
	return _pilot_records("photos", "", [
		{"id": "kongi", "title": "콩이", "scene": "lost_kongi", "taken": "2024년 5월 14일 19:40", "place": "중랑구 중화동", "file": "IMG_0288.JPG", "caption": "내 생일. 콩이는 열네 살이었다."},
		{"id": "memorial", "title": "콩이의 사진", "scene": "lost_memorial", "taken": "2024년 11월 3일 16:20", "place": "중랑구 중화동", "file": "IMG_0412.JPG", "caption": "콩이가 떠난 날. 액자 속 콩이."},
		{"id": "sindang", "title": "신당동 상가", "scene": "lost_sindang", "taken": "11월 19일 14:02", "place": "중구 신당동", "file": "IMG_2098.JPG", "caption": "4층 복도. 치과 간판은 없다."},
		{"id": "waiting", "title": "치과", "scene": "lost_dentist", "taken": "12월 2일 09:58", "place": "중랑구 면목동", "file": "IMG_2146.JPG", "caption": "대기실. 이날은 정말 치과였다."},
		{"id": "gift", "title": "문 앞 사은품", "scene": "lost_gift", "taken": "12월 4일 15:18", "place": "중랑구 중화동", "file": "IMG_2164.JPG", "caption": "퀵으로 온 충전기. 시킨 적은 없다. 송장에는 '망원 작업실, 벨 누르지 말 것'. 안내지에는 '연결 설정은 끝나 있습니다. 꽂기만 하세요.'"},
		{"id": "porridge", "title": "문 앞의 죽", "scene": "lost_porridge", "taken": "12월 5일 19:52", "place": "중랑구 중화동", "file": "IMG_2171.JPG", "caption": "몇 호인지 알려 준 적이 없다."},
		{"id": "alley", "title": "골목의 차", "scene": "lost_alley", "taken": "12월 7일 02:12", "place": "중랑구 중화동", "file": "IMG_2184.JPG", "caption": "사흘째 같은 차. 시동이 켜져 있다."},
		{"id": "bag", "title": "가방", "scene": "lost_bag", "taken": "12월 11일 23:02", "place": "중랑구 중화동", "file": "IMG_2249.JPG", "caption": "가방은 하나만."},
		{"id": "ticket", "title": "식탁 위의 표", "scene": "lost_ticket", "taken": "12월 11일 23:07", "place": "중랑구 중화동", "file": "IMG_2250.JPG", "caption": "나가면서. 속초 표는 잘 보이는 자리에 두었다."},
		{"id": "platform", "title": "막차", "scene": "lost_yaksu", "taken": "12월 12일 00:03", "place": "중구 약수역", "file": "IMG_2252.JPG", "caption": "반대편 승강장. 막차를 기다린다."},
	])


func received_photos() -> Array:
	return _pilot_records("photos", "", [
		{"id": "collar", "title": "목걸이", "scene": "lost_collar", "taken": "12월 12일 07:48", "place": "위치 없음", "file": "IMG_1190.JPG", "camera": "모델 14", "caption": "언니가 가지고 있다던 그 목걸이. 09.26."},
		{"id": "exit", "title": "1번 출구", "scene": "lost_exit", "taken": "", "place": "위치 없음", "file": "IMG_5518.JPG", "camera": "모델 14 프로", "caption": "재현이 보낸 사진. 셔터가 내려가 있다."},
		{"id": "window", "title": "역무실 창문", "scene": "lost_window", "taken": "", "place": "위치 없음", "file": "IMG_5521.JPG", "camera": "모델 14 프로", "caption": "안에 서 있는 사람은 당신이다."},
	])


func deleted_photos() -> Array:
	return _pilot_records("photos", "", [
		{"id": "doorlock", "title": "도어락", "scene": "lost_doorlock", "taken": "12월 9일 22:19", "place": "중랑구 중화동", "file": "IMG_2198.JPG", "left": "27일", "caption": "번호를 여러 번 잘못 누른 뒤의 문."},
	])


func notes() -> Array:
	return _pilot_records("notes", "note:", [
		{"id": "leave", "title": "두고 가는 것", "when": "12월 11일 22:50", "month": 12, "day": 11, "locked": true, "body": "폰은 막차에 두고 내린다.\n전원이나 위치 공유를 끄면 바로 알림이 간다. 그러면 집과 역을 다 뒤질 것이다.\n이 폰이 종점까지 움직여 줘야 내가 숨을 시간을 번다.\n\n나는 약수에서 내려, 반대편 봉화산행 막차에 이 폰만 두고 온다.\n식탁 위에는 속초 표를 꺼내 두었다. 그 사람이 볼 자리다.\n\n주운 사람이 열어 봐 주면 좋겠다.\n그 사람이 뭐라고 하는지, 나 말고 한 명은 더 보게."},
		{"id": "saturday", "title": "토요일", "when": "12월 10일 21:15", "month": 12, "day": 10, "locked": false, "body": "약, 신분증, 현금.\n폰은 빼고.\n내 얼굴 나온 사진은 다 옮겨 두고 지웠다.\n언니 전화는 아침까지 꺼져 있다."},
		{"id": "before", "title": "들어가기 전", "when": "12월 6일 21:10", "month": 12, "day": 6, "locked": false, "body": "복도 센서등이 이미 켜져 있는지 먼저 보기.\n엘리베이터 문 열리기 전에 계단 쪽 소리 듣기.\n문 닫히면 이중 잠금 걸렸는지 손으로 확인하기."},
		{"id": "kong", "title": "콩이 목걸이", "when": "12월 6일 20:30", "month": 12, "day": 6, "locked": false, "body": "우리 집에 온 날, 9월 26일. 목걸이에 새겼다.\n떠난 날, 목걸이는 언니가 챙겨 갔다.\n떠난 날은 사진으로 남겼다."},
	])


func places() -> Array:
	var entries := [
		{"id": "station", "name": "봉화산역", "when": "12월 12일 00:36", "detail": "막차가 멈춘 뒤 움직이지 않았다.", "x": 0.93, "y": 0.235},
		{"id": "yaksu", "name": "약수역", "when": "12월 12일 00:04", "detail": "1분 머물렀다. 반대편 봉화산행 막차에 폰만 두고 내린 곳이다.", "x": 0.16, "y": 0.775},
		{"id": "home", "name": "중화동 집", "when": "12월 11일 23:08까지", "detail": "집을 나선 시각. 12분 뒤 재현이 어디 가느냐고 물었다.", "x": 0.53, "y": 0.37},
		{"id": "dentist", "name": "면목 바른치과", "when": "12월 2일 09:58", "detail": "47분 머물렀다. 예약 시각보다 12분 일찍 도착했다.", "x": 0.76, "y": 0.55},
		{"id": "ieum", "name": "신당동 상가 4층", "when": "11월 19일 14:02", "detail": "1시간 20분 머물렀다. 재현에게는 치과라고 답한 날이다.", "x": 0.10, "y": 0.61},
	]
	if not _jp.is_empty():
		for entry: Dictionary in entries:
			var copy: Array = _jp["places"][entry["id"]]
			entry["name"] = copy[0]
			entry["detail"] = copy[1]
	return entries


func mails() -> Array:
	return _pilot_records("mails", "mail:", [
		{"id": "ieum", "from": "이음 상담소", "subject": "문서 여는 방법", "time": "12월 1일 10:12", "sort_minutes": 555012, "locked": false, "body": "신당동까지 와 주셔서 고맙습니다.\n\n앞으로 보내는 문서는 잠가서 보냅니다. 암호는 가영 님이 저희를 처음 찾아오신 날, 월과 일 네 자리입니다. 다른 사람이 메일을 볼 수 있으니 날짜는 적지 않겠습니다.\n\n저희는 밤에 문자로 어디에 계신지 묻지 않습니다."},
		{"id": "dentist", "from": "면목 바른치과", "subject": "예약 확인", "time": "12월 1일 11:00", "sort_minutes": 555060, "locked": false, "body": "문가영 님, 12월 2일 오전 10시 10분 예약입니다. 처음 오시는 분은 10분 일찍 와 주세요."},
		{"id": "order", "from": "이음 상담소", "subject": "결정문 사본", "time": "12월 4일 17:30", "sort_minutes": 559770, "locked": true, "body": "가영 님, 법원에서 온 결정문을 옮겨 적습니다.\n\n스토킹행위자 서재현\n(피해자와의 관계: 전 직장 동료, 혼인 관계 아님)\n피해자 문가영\n\n1. 피해자의 주거에서 100미터 이내에 접근하지 말 것.\n2. 피해자에게 전화하거나 문자를 보내지 말 것.\n\n기간은 12월 3일부터 3개월입니다.\n\n어길 때마다 기록해 두세요. 가영 님이 적은 것보다, 다른 사람이 함께 본 것이 더 힘이 됩니다."},
		{"id": "share", "from": "계정 보안", "subject": "공유된 기기 알림", "time": "12월 10일 09:05", "sort_minutes": 567905, "locked": false, "body": "메모와 잠긴 문서가 다른 기기와 연동되어 있습니다. 잠긴 항목을 열면 그 기기로 알림이 갈 수 있습니다."},
		{"id": "bus", "from": "고속버스 예매", "subject": "예매가 완료되었습니다", "time": "12월 10일 23:02", "sort_minutes": 568742, "locked": false, "body": "서울 → 속초\n12월 12일 00:40\n17번 좌석, 1명"},
		{"id": "door", "from": "스마트홈", "subject": "현관 알림", "time": "12월 11일 23:08", "sort_minutes": 570188, "locked": false, "body": "23:08 문 닫힘. 외출 모드로 바뀌었습니다.\n외출 중에 문이 열리면 바로 알려 드립니다."},
	])


func cloud_files() -> Array:
	return _pilot_records("cloud", "cloud:", [
		{"id": "log", "size": "텍스트 · 2KB", "title": "문 앞 기록", "locked": false, "body": "12월 5일 19:38. 죽을 두고 감. 21:12까지 복도에 있었다.\n12월 7일 02:10. 골목에 차.\n12월 9일 22:15. 도어락을 누르는 소리. 4분. 열리지 않았다.\n\n언니에게도 같은 것을 보냈다."},
		{"id": "share", "size": "텍스트 · 1KB", "title": "백업 안내", "locked": false, "body": "보안 질문: 콩이가 떠난 날.\n그 사람은 콩이가 있다는 것만 안다. 떠난 줄도 모른다."},
		{"id": "vault", "size": "잠긴 백업 · 2.4MB", "title": "표를 둔 이유", "locked": true, "photo": "lost_ticket", "photo_name": "IMG_2250.JPG", "photo_facts": "12월 11일 23:07\n식탁 위",
			"body": "나는 속초에 가지 않는다.\n\n12월 4일에 온 검은 충전기는 통신사 사은품이 아니었다. 상자에는 꽂기만 하면 된다고 적혀 있었고, 와이파이를 묻지 않았다. 오늘 밤 USB 구멍 옆에서 작은 점을 봤다. 옆면에는 얇은 유심 틈도 있었다. 보는 사람은 따로 있다.\n\n뽑으면 그 사람이 안다. 지금 신고해도 송장에는 그 사람 이름이 없다. 경찰이 왔을 때는 늘 사라진 뒤였다. 그래서 그대로 두고, 표를 바로 앞에 놓았다.\n\n그 사람은 폰을 가진 사람에게 남편이라고 할 것이다. 안 통하면 언니라고 할 것이다. 그 말을 들은 사람이 생기면, 그때부터는 내 말만 있는 게 아니다."},
	])


func morning_mail() -> Dictionary:
	return _pilot_records("mails", "mail:", [{"id": "morning", "from": "이음 상담소", "subject": "이 폰을 가지고 계신 분께", "time": "12월 12일 07:31", "sort_minutes": 570691, "locked": false,
		"body": "가영 님은 안전한 곳에 있습니다. 어디인지는 이 메일에 적지 않겠습니다.\n\n보호자로 등록된 가족은 언니 문나영 님 한 분입니다.\n\n간밤에 온 문자와 전화는 지우지 말아 주세요. 누구에게 줄지는, 직접 보신 것으로 정하시면 됩니다."}])[0]


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	return LostLines.answer(tid, item, run, again)


func ending(ending_id: String) -> Dictionary:
	var card := _ending_card(ending_id)
	if _jp.get("endings", {}).has(ending_id):
		card["title"] = _jp["endings"][ending_id][1]
	return card


func _ending_card(ending_id: String) -> Dictionary:
	match ending_id:
		"lost_hand":
			return {"title": "건넨 폰", "body": "그가 맨 먼저 한 일은, 위치를 보던 사람의 이름을 지우는 것이었습니다.\n자기 이름이었습니다.\n\n문 앞의 죽도, 골목의 차도, 이제 그 사람만 볼 수 있습니다."}
		"lost_police":
			return {"title": "먼저 온 경찰", "body": "그 사람은 폰이 경찰에 있다는 것을 압니다.\n\n가영이 어디에 있는지는, 아직 모릅니다."}
		"lost_keep":
			return {"title": "보관 31번", "body": "그는 떠나지 않았습니다.\n폰도 꺼지지 않았습니다.\n\n밤새 읽지 않던 언니의 대화에, 처음으로 읽음 표시가 뜹니다.\n\n사진 한 장이 도착했습니다."}
		"lost_first":
			return {"title": "먼저 온 사람", "body": "잠시 뒤 문나영이 창구 앞에 섰습니다.\n\n빈 보관함을 보고, 아무것도 묻지 않았습니다."}
		"lost_sister":
			return {"title": "돌려준 폰", "body": "폰은 주인에게 돌아갔습니다. 경찰에는 넘기지 못했습니다.\n식탁 옆의 검은 어댑터는 아직 그대로입니다.\n\n간밤의 일을 말해 줄 사람은, 이번에도 가영 한 명입니다."}
	return {"title": "두 번째 목격자", "body": "가영의 말 옆에,\n처음으로 다른 사람의 말이 놓였습니다."}


## Without a run there are only the bones of it. LostRun.scene_beats() fills in what this player did.
func scene(ending_id: String) -> Array:
	return beats_for(ending_id, null)


func beats_for(ending_id: String, run: LostRun) -> Array:
	var beats := LostScenes.beats(ending_id, run)
	if edition_id == "jp" and ending_id == "lost_witness":
		for beat: Array in beats:
			if beat[1] == "paper" and beat[2].has("field"):
				beat[2] = _jp["police_statement"].duplicate(true)
	return beats
