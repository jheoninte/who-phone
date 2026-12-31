class_name AddresseeCase
extends CaseFile
## Case 1, "불을 끄지 마세요": a stranger's phone arrives, and its emergency contact is this address.
## The truth: 윤재 hid cameras in homes he repaired. 서윤, who made their nameplates, found the footage, walked
## into 302 to check, and left her phone there. She is also the unknown number, watching from across the street.

const BANK := "온담은행"
const NIGHT_TEXT := "[Web발신]\n[" + BANK + "] 야간 이용 내역 모아 보기\n%s"
const FIRST_CONTACT := "폰 주웠지. 그 방 불, 끄지 마."
const CABLE_TEXT := "충전선은 같이 묶어 뒀어. 꺼지면 안 되니까."
const LIGHT_TEXT := "아직 켜져 있네."
const FINAL_TEXT := "불을 끄지 마. 여기까지 읽었으면, 이제 보여 줘도 되겠다. 편지함에 네 앞으로 쓴 편지가 있어."
const FINAL_READ := "불을 끄지 마. 여기까지 읽었으면, 이제 말해도 되겠다. 편지까지 봤으면 네 방을 봐."
const READ_NO_ANSWER := "읽으셨네요. 늦은 시간에 죄송해요. 답 한 번만 주시면 안 될까요."
const SECOND_CALL := ["늦게 또 죄송해요. 문자는 보셨을까 해서요.", "서윤이가 정말 걱정돼서 그래요. 저 지금 그쪽으로 가고 있어요.", "피곤하시면 불 끄고 먼저 주무세요. 폰은 그대로 두시고, 문만 열어 두세요."]
## After the light went out and came back he has already been to the door.
const SECOND_NEAR := "서윤이가 정말 걱정돼서 그래요. 아직 근처예요. 폰만 받으면 갈게요."
const SECOND_DECLINED := "안 받으셔도 돼요. 화면 보고 계신 거 아니까."
const SECOND_TAKEN := "폰은 그대로 두시고, 불만 꺼 주세요. 늦었잖아요."
const STILL_OFF := "아직 꺼져 있네. 불부터 켜."
const STILL_ON := "아직 켜져 있네. 열어 본 사람, 너지."
## Until here 윤재 is a worried colleague and the other number is the strange one. Now he says what nobody told him:
## he sees the room through the adapter. 서윤 only sees the window.
const WATCHED := [
	["yunjae", "아까부터 폰만 들여다보시네요. 뭘 그렇게 열심히 보세요?"],
	["yunjae", "별로 기분 좋은 내용 아닐 텐데. 그만 덮어 두세요."],
	["unknown", "창가에서 폰 들고 있는 거, 밖에서도 보여. 편지부터 찾아."],
]
const WATCHED_REPLIES := [
	{"choice_id": "c1_reply_opt_are_you_watching", "label": "지금 저를 보고 있어요?", "until": "dark_seen", "answer": "…아니요. 답이 늦으시니까 그러신가 했죠. 저는 아직 멀리 있어요.", "slip": "여기서 다 보"},
	{"choice_id": "c1_reply_opt_are_you_watching", "label": "지금 저를 보고 있어요?", "needs": "dark_seen", "answer": "…아니요. 답이 늦으시니까 그러신가 했죠.", "slip": "여기서 다 보"},
]
## What the hallway sounds like, for players who have the sound off.
const HEARD := {
	"gate": "[아래층에서 공동현관문이 닫히는 소리]", "steps_up": "[계단을 올라오는 발소리]",
	"lid": "[문밖에서 도어락 덮개가 올라가는 소리]", "keypad": "[삐. 삐. 삐. 번호를 누르는 소리]",
	"steps_down": "[계단을 내려가는 발소리]",
}
## He also knows the moment its light goes out. The third entry is what the player hears from outside the door.
const DARK_BEATS := [
	["yunjae", "불 끄셨네요.", "gate"],
	["unknown", "불 켜. 그 사람 지금 건물 안으로 들어갔어.", ""],
	["yunjae", "3층이에요.", "steps_up"],
	["yunjae", "번호는 아직 안 바꾸셨네요. 제가 넣어 둔 그대로.", "lid"],
	["unknown", "3층 복도 불이 켜졌어. 네 문 앞이야. 불부터 켜.", "keypad"],
]
const LIT_AGAIN := "…다시 켜셨네요. 안 주무시는구나."
const ACCUSED := "서윤이가 뭐라고 적어 뒀는지는 몰라도, 하나만 아세요. 25일 새벽에 그 집 번호 누르고 들어간 거, 저 아니에요. 서윤이에요."
const MOM_CALLED := "방금 윤재 그 사람이 저한테 전화했어요. 서윤이 폰이 어디 있냐고 묻길래, 모른다고 했어요."
const MOM_REPLIES := [{"choice_id": "c1_reply_opt_02", "label": "잘하셨어요. 문은 열지 마세요.", "answer": "네. 서윤이한테 연락이 되면, 엄마가 걱정한다고 전해 주세요."}]
const EARLY_SHOT := "응. 아까 불 껐을 때 찍은 사진 있지. 그걸 보내 봐. 그런 건 사람 눈에는 안 보여도 폰 카메라에는 보여."
const EARLY_DARK := "응. 아까 불 껐을 때, 카메라로 벽도 봤어? 다시 끄고 찍어서 보내. 오래 끄지는 말고."
const MAIL_CLUE := "암호 힌트\n그 방에 도착한 시각, 시와 분"
const CLOUD_CLUE := "시각이나 생일이 아닙니다.\n이 주소에 처음 머문 날의 월과 일"
## After the last question of the night she nearly says it, takes it back, and falls into 서윤's habit of speech.
const SLIP := "사실 그날 나도"
const SLIP_OVER := "아니야. 문부터 봐. 그것부터 하고."
## The adapter sees the charger go in.
const PLUGGED := "충전기 꽂으셨네요. 오래 보실 생각인가 봐요."
## What the finder can ask back depends on what he has said so far. Both answers sound reasonable at first.
## The table was never mentioned to him, and the map says nobody was ever given this phone's place.
const ASK_TABLE := {"choice_id": "c1_reply_opt_ask_table", "label": "탁자에 둔 걸 어떻게 아세요?", "answer": "아, 보통 탁자에 두시잖아요. 이상하게 들렸으면 죄송해요.", "stays": true}
const ASK_PLACE := {"choice_id": "c1_reply_opt_04", "label": "폰이 여기 있는 걸 어떻게 아세요?", "answer": "서윤이가 저한테 위치를 공유해 뒀거든요. 그 건물로 떠서 저도 놀랐어요.", "stays": true}
## Sent as the record of who put it there, before he has said anything only a watcher could.
const TALK_TOO_SOON := "그 대화만 보면 아직 걱정하는 사람 같기도 해. 말 말고 물건 쪽 기록을 찾아."
const MORNING_LIT := "좋은 아침이에요. 불은 밤새 켜 두셨네요. 저 지금 건물 앞이에요."
const MORNING_RELIT := "좋은 아침이에요. 그 뒤로는 불을 안 끄셨네요. 저 지금 건물 앞이에요."
## For a player who already showed her the photo, or the mail about the fifth adapter, before she asks.
const MORNING_SHOWN := "건물 앞에 서 있는 사람은 윤재야."
const FIFTH_SHOWN := {
	"ask": "아까 네가 보여 준 메일, 다시 얘기하자. 어댑터는 다섯 개였는데, 주소 폴더는 네 개야. 남은 하나는 어떻게 됐을까?",
	"answer": "…그래. 어디로, 누구한테 갔는지. 그 기록을 다시 보여 줘.",
}
const MORNING_WAIT := "아침인데, 창밖은 봤어?"


var _jp := {}
var japanese_flow := {}


func _init(edition := "kr") -> void:
	id = "addressee"
	save_name = "case.save"
	title = "불을 끄지 마세요"
	blurb = "이사 온 지 열흘째 밤, 문 앞에 남의 폰이 놓여 있습니다. 긴급 연락처에는 당신의 집 주소가 적혀 있습니다."
	notice = "주거 침입과 몰래 설치된 카메라를 다룹니다."
	genre = "모순 추리"
	level = "입문"
	tags = ["침입", "정체"]
	price = "무료"
	clock = [27, 23, 17, 46]
	morning_clock = [28, 7, 12, 34]
	night_until = [28, 2, 49]
	air = ["air_night", "air_morning"]
	wallpaper = "wallpaper"
	home_wallpaper = "wall_bench"
	home_dim = 0.26
	wall_notes = [["성미산로 골목", "12월 27일에 바꿈"], ["작업대", "10월 11일에 바꿈"]]

	owner = "한서윤"
	owner_short = "서윤"
	age = "만 25세"
	birthday = "2001년 3월 8일"
	passcode = "0308"
	passcode_hint = "잠금 화면의 긴급, 의료 정보에 생일이 있습니다. 월과 일을 네 자리로 넣으면 됩니다."
	prologue = [
		{
			"scene": "cable",
			"title": "불을 끄지 마세요",
			"body": "문 앞에 놓인 모르는 폰에\n그렇게 적혀 있었습니다.\n\n당신은 열흘 전에 이사 왔습니다.\n이 집 주소를 아는 사람은\n아직 아무도 없습니다.",
		},
		{
			"scene": "wallpaper",
			"title": "긴급 연락처",
			"body": "주인을 찾아 주려고\n긴급 연락처를 눌렀습니다.\n\n이름도, 전화번호도 없었습니다.\n주소 한 줄뿐이었습니다.\n\n성미산로 12, 302호.\n\n당신의 집입니다.",
		},
		{
			"scene": "hall",
			"title": "이틀 전에도",
			"body": "크리스마스에 하루 집을 비웠습니다.\n불은 전부 끄고 나갔습니다.\n\n돌아왔을 때,\n침대 옆 스탠드가 켜져 있었습니다.\n\n없어진 물건은 없었습니다.\n그래서 아무에게도 말하지 않았습니다.",
		},
		{
			"scene": "window",
			"title": "켜진 창은 하나",
			"body": "창밖을 내다봅니다.\n맞은편은 카페 한 곳만 빼고\n전부 꺼져 있습니다.\n이 건물에서 불이 켜진 집도\n여기 하나뿐입니다.\n\n밖에서는 지금,\n당신만 보입니다.",
		},
		{
			"scene": "door",
			"title": "밤 11시 17분",
			"body": "문을 잠그고,\n폰을 탁자 위에 올려놓았습니다.\n\n그걸 본 사람은 아무도 없습니다.\n\n그때 폰이 울렸습니다.",
		},
	]
	medical_memo = "이 폰을 주우셨다면, 불을 끄지 마세요.\n기록부터 봐 주세요. 잠금은 제 생일입니다."
	emergency_name = "이 주소의 거주자"
	emergency_detail = "서울 마포구 성미산로 12, 302호"
	strangers = ["알 수 없음", emergency_name]
	contacts = [
		{"name": "엄마", "thread": "mom"},
		{"name": "윤재", "thread": "yunjae", "record_id": "c1_ev_contact_yunjae", "org": "망원 작업실", "memo": "도배·전기 담당. 현장 마감 같이 진행."},
		{"name": "해인", "closed": true, "org": "친구", "memo": "중학교 때부터. 전화보다 만나는 걸 좋아함."},
		{"name": "을지로 황동", "closed": true, "org": "거래처", "memo": "황동판·사포 주문. 목요일 오후 마감."},
		{"name": "작업실 실장님", "closed": true, "org": "망원 작업실", "memo": "공용 메일·PC 관리. 자재 정산 공유."},
	]
	contacts_footer = "연락처 5개 · 차단된 번호 없음"
	my_card = {
		"rows": [{"title": "소속", "value": "망원 문패 작업실"}, {"title": "생일", "value": "3월 8일"}, {"title": "휴대전화", "value": "이 휴대폰"}],
		"footer": "긴급 연락처입니다. 저장된 이름과 전화번호가 없습니다. 12월 26일에 바꿨습니다.",
	}
	portraits = {"서윤": "portrait_brass", "엄마": "portrait_geranium"}
	people = [
		{"name": "한서윤", "role": "만 25세 · 문패 작업자", "needs": "any", "scene": "life_sy_desk", "text": "\"이름을 몰라서 주소만 적었습니다.\"", "later": [
			{"needs": "morning", "scene": "portrait_bus", "role": "만 25세 · 문패 작업자 · 알 수 없는 번호", "text": "쓰던 폰을 다시 켜고, 길 건너에서 밤새 302호의 불을 지켜봤습니다."},
			{"needs": "truth", "text": "들어간 것까지 다 말했습니다. 302호 문패 아래에 이름 하나를 더 새겼습니다."},
		]},
		{"name": "강윤재", "role": "망원 작업실 · 도배와 전기", "needs": "any", "text": "\"제가 손댄 집은 새 사람이 들어오고 나서도 잘 쓰는지 한동안 봐야 마음이 놓여서요.\""},
		{"name": "302호 거주자", "role": "수신인", "needs": "truth", "scene": "nameplate_name", "text": "이 폰을 받은 사람, 당신.", "tally": true},
		{"name": "문가영", "role": "다섯 번째 주소 · 12월 4일", "needs": "morning", "text": "중화동으로 간 어댑터 하나.", "next": "lost"},
	]

	first_thread = "unknown"
	first_text = FIRST_CONTACT
	caller = "윤재"
	caller_id = "yunjae"
	call_lines = [
		"여보세요, 서윤아? …아, 서윤이가 아니시구나.",
		"놀라셨죠. 서윤이랑 작업실을 같이 쓰는 사람이에요. 저녁부터 연락이 안 돼서요.",
		"서윤이가 저한테 위치를 공유해 놨는데, 폰이 그 건물에 있는 걸로 나오더라고요.",
		"폰은 탁자에 그대로 두세요. 제가 지금 가지러 갈게요.",
		"신고는 조금만 기다려 주세요. 걔가 요즘 많이 불안해해서, 놀라면 더 숨을 거예요.",
	]
	followup = {"thread": "yunjae", "accepted": "놀라게 해 드려서 죄송해요. 폰은 탁자에 그대로 두시면 돼요. 근처에 가면 연락드릴게요.", "declined": "전화를 안 받으시네요. 서윤이랑 작업실 같이 쓰는 사람이에요. 서윤이가 위치를 공유해 놔서, 폰이 그 건물에 있는 걸 봤어요. 걱정돼서요.", "cut": "통화가 끊겼네요. 서윤이랑 작업실을 같이 쓰는 사람이에요. 서윤이가 위치를 공유해 놔서, 폰이 그 건물에 있는 걸 봤어요. 폰은 탁자에 그대로 두시면 돼요. 제가 가지러 갈게요."}
	missed = 4
	read_mail = ["studio", "keep"]

	moments = {
		"night": {"thread": "unknown", "question": "이제 문 앞에 누가 오는지 알겠지. 문을 열 거야?", "replies": [
			{"choice_id": "c1_night_opt_door", "label": "문을 열게요.", "answer": "…그럼 어댑터부터 뽑아. 그 사람이 먼저 뽑기 전에.", "ending": "door"},
			{"choice_id": "c1_night_opt_police", "label": "경찰에 알릴게요.", "answer": "그럼 그 폰은 네 손에서 떠난다. 기록도 같이.", "ending": "police"},
			{"choice_id": "c1_night_opt_light", "label": "불은 켜 둘게요.", "answer": "문은 열지 마. 아침까지만 불을 남겨 둬.", "ending": "light"},
		]},
		"morning": {"thread": "unknown", "question": "이제 다 알았네. 어떻게 할 거야? 네가 고른 대로 할게.", "replies": [
			{"choice_id": "c1_morning_opt_open", "label": "문을 열게요.", "answer": "그럼 창밖은 보지 마.", "morning": "open"},
			{"choice_id": "c1_morning_opt_truth", "label": "같이 경찰서로 가요.", "answer": "…그래. 내가 들어간 것까지, 다 말할게.", "morning": "truth"},
			{"choice_id": "c1_morning_opt_stay", "label": "불은 그대로 둘게요.", "answer": "그래. 꺼질 때까지 보고 있을게.", "morning": "stay"},
		]},
	}
	inquiry = {
		"night": {"thread": "unknown", "steps": [
			{
				"lead": ["지금쯤 편지는 읽었겠지.", "윤재는 곧 다시 와. 문을 열기 전에, 네가 뭘 본 건지 같이 맞춰야 해."],
				"ask": "25일 새벽 1시 9분에 찍힌 빈 방 사진. 거기가 어디야?",
				"step_id": "c1_night_s1",
				"choices": [
					{"choice_id": "c1_night_s1_opt_workshop", "label": "서윤 씨 작업실이요.", "answer": "작업실에는 침대가 없어. 그 시각에 폰이 어디 있었는지 봐."},
					{"choice_id": "c1_night_s1_opt_room_302", "label": "제 방이요. 302호.", "answer": "…그래. 내가 말해 주면 안 믿을 거잖아. 네 눈으로 본 걸 보내 봐.", "right": true},
					{"choice_id": "c1_night_s1_opt_opposite", "label": "맞은편 건물이요.", "answer": "맞은편에서는 창만 보여. 그 사진은 안에서 찍혔어."},
				],
				"proof": ["place:night", "d1", "cam:room"],
				"near": {
					"p6": "그 사진에는 위치가 없어. 지금 네가 있는 방을 찍어서, 나란히 놓고 봐.",
					"voice:room": "그 숨소리, 1시 13분이지. 어디서 녹음했는지는 소리만으로 안 나와. 그 방을 눈으로 봐.",
					"cam:room_dark": "그 사진은 곧 필요해. 잘 갖고 있어. 지금은 불을 켜고, 방이 보이게 찍어.",
				},
				"weak": "그걸로는 그 방이 어디인지 알 수 없잖아. 1시 9분을 찾거나, 네 방을 직접 봐.",
				"done": "맞아. 네가 집을 비운 날, 네 방이야. 돌아왔을 때 스탠드가 켜져 있었지.",
				"nudge": "빈 방 사진 속 가구 배치가 낯익지 않나요? 지금 있는 곳이나, 1시 9분의 다른 기록과 비교해 보세요.",
				"hint": "이 폰의 카메라를 켜서 지금 있는 방을 비춰 보세요. 빈 방 사진과 겹쳐 보입니다. 지도에도 12월 25일 01:09의 기록이 있습니다.",
			},
			{
				"ask": "그 방 사진을 다시 봐. 네가 산 적 없는 물건이 하나 있어. 뭐야?",
				"step_id": "c1_night_s2",
				"choices": [
					{"choice_id": "c1_night_s2_opt_lamp", "label": "켜져 있던 스탠드요.", "answer": "스탠드는 네 거잖아. 불만 켜져 있었던 거지."},
					{"choice_id": "c1_night_s2_opt_adapter", "label": "벽의 검은 어댑터요.", "answer": "응. 지금도 켜져 있는지는 나도 몰라. 그런 건 어두워지면 눈을 떠. 사람 눈에는 안 보여도 폰 카메라에는 보여. 찍어서 보내. 불은 오래 끄지 말고.", "right": true},
					{"choice_id": "c1_night_s2_opt_curtain", "label": "창가의 커튼이요.", "answer": "커튼은 네가 이사 오기 전부터 있었어."},
				],
				"proof": ["cam:room_dark"],
				"near": {
					"p6": "그건 이틀 전 사진이야. 지금 네 방에서도 돌아가고 있는지 봐야 해. 불을 끄고 찍어.",
					"cam:room": "불이 켜져 있으면 안 보여. 끄고 다시 찍어.",
					"web:socket": "서윤이도 그걸 찾아봤구나. 그럼 그다음 검색도 봤겠네. 어두운 방에서 폰 카메라로.",
					"web:infrared": "그 방법 그대로 하면 돼. 읽지만 말고 해 봐. 불을 끄고, 찍어서 보내.",
					"note:folder": "그건 서윤이가 본 거고. 네 눈으로 봐. 불을 끄고, 카메라로.",
					"mail:parcel": "그게 뭔지는 알았네. 이제 살아 있는지 봐. 불을 끄고, 카메라로.",
				},
				"weak": "그거 말고. 네 방의 불을 끄고, 이 폰 카메라로 벽을 찍어.",
				"done": "보라색 점. 그게 눈이야. 충전하는 물건이 아니라, 너를 보는 물건이야. 불, 다시 켜.",
				"done_light_on": "보라색 점. 그게 눈이야. 충전하는 물건이 아니라, 너를 보는 물건이야. 잘했어. 이제 불 끄지 마.",
				"nudge": "눈에는 안 보이지만 폰 카메라에는 찍히는 빛이 있습니다. 방의 상태를 바꿔 보세요.",
				"hint": "카메라 앱의 '방 불 끄기'를 누르고 셔터를 누르세요. 찍은 사진은 ＋ 목록 맨 위쪽에 있습니다. 불은 오래 끄지 않는 편이 좋습니다.",
			},
			{
				"ask": "그럼 그걸 네 방에 꽂은 사람은?",
				"step_id": "c1_night_s3",
				"choices": [
					{"choice_id": "c1_night_s3_opt_seoyun", "label": "한서윤 씨요.", "answer": "서윤이가 그걸 안 건 24일이야. 그때는 벌써 일주일째 찍고 있었어."},
					{"choice_id": "c1_night_s3_opt_yunjae", "label": "윤재 씨요.", "answer": "말만으로는 경찰이 안 움직여. 그 사람이라는 걸 보여 주는 기록을 네가 갖고 있어야 해.", "right": true},
					{"choice_id": "c1_night_s3_opt_sender", "label": "지금 문자하는 당신이요.", "answer": "나라면 너한테 벽을 다시 보라고 하지 않았겠지."},
				],
				"proof": ["mail:parcel", "mail:refund", "talk:yunjae"],
				"near": {
					"note:folder": "그 폴더는 작업실 공용 컴퓨터에 있었어. 누가 만들었는지는 그 메모에 없어.",
					"place:last": "위치를 공유받는 사람은 아무도 없지. 그 사람이 거짓말을 한 건 맞아. 그럼 네 방은 뭘로 알았을까. 물건 쪽 기록을 찾아.",
					"post:plate302": "문패를 달러 네 방에 간 사람이 누군지는 알겠네. 이제 그 사람이 뭘 꽂았는지. 물건 쪽 기록을 찾아.",
					"news:plates": "제일 마지막으로 나오는 사람이 누군지는 알겠네. 이제 뭘 두고 나왔는지. 물건 쪽 기록을 찾아.",
					"voice:plate": "내일 성미산로에 들어간다고 했네. 들어간 건 그 사람이 맞아. 뭘 들고 갔는지가 남았어.",
				},
				"weak": "그 기록에는 그 사람이 없어. 이름이 적혔거나, 보고 있지 않으면 모를 말을 한 기록이어야 해.",
				"done": "맞아. 그 사람이야.",
				"done_for": {
					"mail:parcel": "받는 분, 강윤재. 녹화되는 어댑터 다섯 개. …맞아. 그 사람이야.",
					"mail:refund": "네 집 콘센트를 바꾸고 돈은 안 받았네. 한동안 봐야 마음이 놓인다고. …정말로 보고 있었던 거야. 맞아. 그 사람이야.",
					"talk:yunjae": "네 방 안을 보고 있지 않으면 못 할 말이 섞여 있네. 맞아. 그 사람이야.",
				},
				"nudge": "그 물건이 작업실에 어떻게 들어왔는지, 누가 방 안 사정을 먼저 알았는지 떠올려 보세요.",
				"hint": "택배 메일의 받는 사람과 자재비 정산 메일을 보세요. 윤재는 전화와 문자에서, 방 안을 보지 않으면 알 수 없는 말을 했습니다.",
			},
			{
				"lead": ["윤재가 이쯤에서 서윤이 얘기를 꺼냈을 거야.", "그 말도, 내 말도 믿지 마. 뭘 믿을지는 네가 정해."],
				"ask": "잠긴 편지에 거짓말이 한 줄 있어. 어느 줄이야?",
				"step_id": "c1_night_s4",
				"choices": [
					{"choice_id": "c1_night_s4_opt_coming", "label": "윤재가 온다는 줄이요.", "answer": "그건 네가 벌써 겪었잖아."},
					{"choice_id": "c1_night_s4_opt_did_not_enter", "label": "안 들어갔다는 줄이요.", "answer": "…그래. 뭘 보고 알았어? 보여 줘.", "right": true},
					{"choice_id": "c1_night_s4_opt_leave_light", "label": "불을 끄지 말라는 줄이요.", "answer": "방금 불을 꺼 봤잖아. 거짓말이었어?"},
				],
				"proof": ["place:night", "d1", "p6", "app:health", "voice:room"],
				"done_for": {"voice:room": "…그것까지 들었구나. 1시 13분. 네 방에서 난 소리야. 서윤이는 들어갔어. 무서워서 안 들어갔다고 쓴 거야. …그랬을 거야."},
				"near": {
					"web:trespass": "들어간 사람이 찾아볼 말이네. 가까워. 그래도 찾아본 것하고 들어간 건 달라. 그 시각에 이 폰이 있던 곳을 봐.",
					"web:report": "신고하려고 했던 건 맞아. 그런데 왜 못 했을까. 그 시각에 이 폰이 있던 곳을 봐.",
					"note:n2": "불을 켜 두고 나왔다고 썼네. 가까워. 그 시각에 이 폰이 방 안에 있었다는 게 더 확실해."},
				"weak": "그 기록은 편지와 부딪히지 않아. 25일 새벽, 이 폰이 어디 있었는지 봐.",
				"done": "맞아. 서윤이는 들어갔어. 남의 집에, 번호를 누르고. 무서워서 그렇게 쓴 거야. …그랬을 거야.",
				"nudge": "편지 속 한 문장이 12월 25일 새벽의 기록과 정면으로 부딪힙니다.",
				"hint": "편지는 창만 봤다고 합니다. 하지만 빈 방 사진은 방 안에서 찍혔고, 지도에는 이 폰이 3층에 46분 머문 기록이 있습니다.",
			},
		]},
		"morning": {"thread": "unknown", "steps": [
			{
				"lead": ["아침 사진 봤지. 건물 앞에 서 있는 사람은 윤재야.", "불이 꺼지기를 밤새 기다렸어."],
				"ask": "그럼 길 건너에서 그 사진을 찍은 나는, 누구야?",
				"step_id": "c1_morning_s1",
				"choices": [
					{"choice_id": "c1_morning_s1_opt_neighbor", "label": "맞은편에 사는 분이요.", "answer": "맞은편 사람이, 이 폰이 문 앞에 놓인 바로 그 시각에 복도에 있었을까."},
					{"choice_id": "c1_morning_s1_opt_accomplice", "label": "윤재 씨와 한패요.", "answer": "그랬으면 벽을 보라고 하지 않았겠지."},
					{"choice_id": "c1_morning_s1_opt_phone_owner", "label": "이 폰을 두고 간 사람이요.", "until": "suspects_her", "answer": "…그 사람이 왜 나와. 서윤이는 이 폰을 두고 갔잖아. 뭘 보고 그렇게 생각했어?", "right": true},
					{"choice_id": "c1_morning_s1_opt_seoyun", "label": "한서윤 씨죠.", "needs": "suspects_her", "answer": "…그 이름이 왜 나와. 서윤이는 이 폰을 두고 갔잖아. 뭘 보고 그렇게 생각했어?", "right": true},
				],
				"proof": ["mail:trade", "p2", "p3", "place:last", "note:n3", "note:habit", "cloud:vault", "app:clock", "web:tradein", "bank:cafe"],
				"done_for": {
					"note:habit": "…그것부터 하고. 내가 어젯밤에도 그랬어? 엄마가 고치라고 했는데. 맞아. 내가 한서윤이야.",
					"app:clock": "…여섯 시 반, 창밖 확인. 밤을 버티면 아침에 꼭 밖을 보라고 내가 맞춰 둔 알람이야. 그리고 십 분 뒤에 사진을 올렸지. 맞아. 내가 한서윤이야.",
					"cloud:vault": "…잠긴 백업까지 열었구나. 맞아. 혼자라고 알면 윤재가 겁내지 않을 것 같아서, 쓰던 폰으로 문자를 보냈어. 내가 한서윤이야.",
					"bank:cafe": "…카드 쓴 것까지 봤구나. 밤 열한 시에 한 잔, 해 뜨기 전에 또 한 잔. 여기 창가에서는 네 창이 보여. 맞아. 내가 한서윤이야.",
					"web:tradein": "…팔려던 폰을 도로 찾아왔지. 지금 너한테 문자하는 게 그 폰이야. 맞아. 내가 한서윤이야.",
				},
				"near": {"news:window": "거기 서 있던 건 윤재야. 묻는 건 길 건너에 있던 나고. 이 폰이 문 앞에 놓인 시각을 봐.", "web:cafe": "밤새 있을 데를 찾은 사람이 있었네. 길 건너, 창가 자리. 그게 누구인지까지 보여 줘.", "p7": "아침 사진은 내가 여기 있다는 것만 말해 줘. 내가 누구인지는 폰이 문 앞에 놓인 순간에 있어."},
				"weak": "그걸로 어떻게 서윤이라는 거야. 이 폰이 문 앞에 놓인 시각과, 그걸 찍은 기종을 봐.",
				"done": "맞아. 22시 51분에 폰을 내려놓고, 2분 뒤에 케이블을 감은 사람. 쓰던 폰을 팔지 않고 다시 켠 사람. 내가 한서윤이야.",
				"nudge": "문 앞 사진 두 장을 열고 ⓘ를 눌러, 찍은 기종을 확인해 보세요. 그 이름이 다른 앱에도 남아 있습니다.",
				"hint": "문 앞 사진 두 장은 이 폰이 302호에 도착한 바로 그 시각에 찍혔습니다. 찍은 기종은 모델 12입니다. 메일함에서 모델 12를 찾아보세요.",
			},
			{
				"lead": ["네 문패, 내가 만들었어. 302.", "호수는 외우면서 누가 사는지는 몰랐어. 그래서 이름을 못 썼어."],
				"ask": "마지막 하나는 나도 몰라서 묻는 거야. 어댑터는 다섯 개였는데, 주소 폴더는 네 개야. 하나는 어디 있을까?",
				"step_id": "c1_morning_s2",
				"choices": [
					{"choice_id": "c1_morning_s2_opt_workshop", "label": "작업실에 남아 있어요.", "answer": "내가 다 뒤졌어. 빈 상자뿐이었어."},
					{"choice_id": "c1_morning_s2_opt_extra_in_room", "label": "제 방에 하나 더 있어요.", "answer": "불 껐을 때 빛난 데는 한 군데였잖아."},
					{"choice_id": "c1_morning_s2_opt_left_workshop", "label": "작업실 밖으로 나갔어요.", "until": "saw_fifth", "answer": "…나갔다고? 어디로? 기록이 있어?", "right": true},
					{"choice_id": "c1_morning_s2_opt_other_home", "label": "다른 집으로 보냈어요.", "needs": "saw_fifth", "answer": "…보냈다고? 어디로? 나간 기록이 있어?", "right": true},
				],
				"proof": ["mail:quick", "mail:buyer"],
				"near": {
					"mail:parcel": "그건 들어온 기록이야. 다섯 개. 나간 기록이 필요해.",
					"bank:share": "남는 자재 하나. …나 그날 그 돈으로 떡볶이 먹었어. 판 게 뭐였는지, 어디로 갔는지 메일함을 봐.",
					"note:folder": "거기 적힌 건 네 집뿐이야. 다섯 번째가 없어.",
				},
				"weak": "거기에는 다섯 번째가 없어. 메일함을 처음부터 다시 봐.",
				"done": "중화동. …문가영. 그 집에도 사람이 살아. 그 사람도 모를 거야.",
				"nudge": "들어온 개수와 폴더 개수가 하나 차이 납니다. 작업실 밖으로 나간 기록을 찾아보세요.",
				"hint": "택배 메일에는 어댑터가 다섯 개, 메모에는 주소 폴더가 네 개입니다. 메일함의 퀵 접수 확인과 중고마켓 알림을 읽어 보세요.",
			},
		]},
	}
	continues = "light"
	plate = {"ending": "truth", "scene": "nameplate_name", "at": Rect2(330, 588, 216, 102)}
	epilogue = {
		"title": "다섯 번째 주소",
		"ending": "truth",
		"next": "다음 사건 보기",
		"case": "lost",
		"body": "작업실에 도착한 어댑터는 다섯 개.\n주소 폴더는 네 개.\n\n남은 하나는 12월 4일, 누군가의 부탁으로 중화동에 갔습니다. 받는 사람 칸에는 이름이 적혀 있었습니다. 문가영.\n\n그 사람은 12월 11일 밤에 집을 나갔습니다. 그리고 막차 좌석에서, 그 사람의 폰이 발견됩니다.\n\n폰은 켜져 있었습니다.\n위치 공유도, 누군가에게 켜진 채였습니다.\n\n다음 사건, 「콩이 나이를 물어보세요」.",
	}
	morning_photo_id = "p7"
	morning_notices = [{"app": "photos", "title": "공유 앨범", "body": "새로운 사진 1장이 추가되었습니다.", "time": "6:40"}]
	promo = {"app": "store", "title": "스토어", "body": "예약하신 ‘CCTV Room 301’이 출시되었습니다. 지금 받을 수 있어요.", "product": true}
	morning_messages = [
		{"thread": "bank", "text": NIGHT_TEXT % "12/27 23:04 카페 스물넷 성미산로점\n4,500원 (실물 카드)\n12/28 06:12 카페 스물넷 성미산로점\n5,200원 (실물 카드)", "time": "7:00", "record": "bank:cafe"},
		{"thread": "yunjae", "text": MORNING_LIT},
		{"thread": "unknown", "text": "아침이 됐네. 불은 아직 켜져 있지."},
	]

	mail_passcode = "0109"
	mail_home = "편지함"
	mail_sealed = "암호로 보호된 편지"
	mail_prompt = "이 편지는 잠겨 있습니다.\n네 자리 암호를 입력하세요."
	cloud_passcode = "1225"
	cloud_wait = "이 백업은 12월 28일 06:40에 복원됩니다.\n그 전에는 열 수 없습니다."
	decoys = {
		"lock": {"0803": "월을 먼저, 일을 나중에"},
		"mail": {"1225": MAIL_CLUE, "0308": MAIL_CLUE, "0114": MAIL_CLUE, "2251": MAIL_CLUE},
		"cloud": {"0109": CLOUD_CLUE, "0308": CLOUD_CLUE, "1227": CLOUD_CLUE, "1217": CLOUD_CLUE},
	}
	cloud_question = "이 주소에 처음 머문 날의 월과 일"
	cloud_status = "5GB 중 4.8GB 사용 · 마지막 백업 12월 27일 22:49"

	map = {
		"image": "city_map", "focus": "window", "route": ["hapjeong", "window", "last"], "status": "공유하는 사람 없음",
		"names": [["망원동", Vector2(0.10, 0.60)], ["합정동", Vector2(0.20, 0.13)], ["성산동", Vector2(0.80, 0.42)], ["성미산", Vector2(0.75, 0.2)], ["한강", Vector2(0.62, 0.93), Color("6b7f92")], ["성미산로", Vector2(0.655, 0.30), Color("9a7420"), 12]],
	}
	weather = {
		"place": "마포구", "now": "2°", "sky": "비 그친 뒤 흐림", "range": "최고 6°  최저 -1°", "note": "비는 22시 50분경 그쳤습니다. 새벽 한때 빗방울이 떨어집니다.",
		"hours": [2, 2, 1, 1, 0, 0, -1, -1, 0, 1, 3, 4, 5, 6], "lows": [-1, -3, -5, -4, -2, 0], "highs": [6, 3, 2, 3, 5, 7], "clear_days": [2, 3],
	}
	memory = {"scene": "window", "over": "어젯밤까지", "title": "성미산로"}
	note_widget = {"title": "보내기 전에", "body": "전원을 끄지 말 것.\n긴급 연락처를 이 주소로 바꿔 두었다."}
	agenda = "오늘은 더 이상 일정 없음"
	camera = {
		"scene": "room", "title": "지금 이 방", "caption": "방금 이 폰으로 찍은 당신의 방. 어디선가 본 구도다.",
		"dark": {"scene": "room_dark", "glow": Vector2(0.703, 0.634), "title": "불 끈 방", "caption": "불을 끄고 찍은 당신의 방. 벽 콘센트에서 보랏빛 점이 빛난다."},
		"morning": {"scene": "hall", "title": "현관", "caption": "방금 이 폰으로 찍은 현관. 문은 아직 잠겨 있다."},
	}
	first_shot = 1843
	wifi = {
		"name": "성미산로-302",
		"rows": [{"title": "성미산로-302", "sub": "마지막 연결 12월 27일 22:51"}, {"title": "자동 연결", "value": "켬"}, {"title": "처음 연결한 날", "value": "12월 25일"}],
		"footer": "이 네트워크의 암호가 이 휴대폰에 저장되어 있습니다.",
	}
	charged = "12월 27일 22:30까지"
	cable = "충전선 꽂기"
	drafts = {"mom": "엄마, 나 사실 그날 일은 엄마한테 제일 먼저 말하고 싶었는데"}
	secrets = [
		{"by": "read:voice:room", "title": "1시 13분의 숨소리", "tease": "음성 메모에 아주 짧은 파일이 하나 있습니다."},
		{"by": "read:note:habit", "title": "그것부터 하고", "tease": "메모에 서윤이 고치고 싶어 하던 말이 있습니다."},
		{"by": "read:note:names", "title": "이름 모르는 분들", "tease": "서윤은 호수만 아는 집들에 대해 적어 두었습니다."},
		{"by": "is:mom_told", "title": "엄마의 대답", "tease": "엄마에게 사실대로 말하면 돌아오는 말이 있습니다."},
		{"by": "is:plugged_told", "title": "충전선을 본 사람", "tease": "배터리가 바닥날 때 충전선을 꽂아 보세요."},
		{"by": "is:at_the_door", "title": "세 자리에서 멈춘 번호", "tease": "불을 오래 꺼 두면 문밖에서 소리가 납니다."},
		{"by": "is:deleted_seen", "title": "지운 사진 한 장", "tease": "삭제된 사진은 30일 동안 남습니다."},
		{"by": "read:news:window", "title": "창을 올려다본 사람", "tease": "아침 뉴스에 이 창이 나옵니다."},
	]
	location = {"on": false, "rows": [{"title": "위치 서비스"}, {"title": "내 위치를 보는 사람", "value": "없음"}, {"title": "위치 공유 기록", "value": "공유한 적 없음"}], "footer": "12월 27일 22:51 이후 꺼져 있습니다. 이전 기록은 지도에 남아 있습니다."}


	account = "seoyun.han@메일 · 클라우드"
	storage = "128GB 중 101GB 사용"
	extras = ["browser", "clock", "voice", "feed", "health", "contacts"]
	everyday = ["music", "calendar", "news", "bank", "delivery", "transit", "market", "store"]
	auto_lock = "안 함"
	other_devices = "확인하려면 암호가 필요합니다."
	life = [
		{"id": "life_desk", "title": "책상", "scene": "life_sy_desk", "taken": "12월 24일 15:10", "place": "마포구", "file": "IMG_1788.JPG", "caption": "창가 책상. 커피와 스케치북."},
		{"id": "life_plant", "title": "창틀", "scene": "life_sy_plant", "taken": "12월 23일 16:42", "place": "마포구", "file": "IMG_1779.JPG", "caption": "비 오는 오후, 창틀의 화분."},
		{"id": "life_market", "title": "장보기", "scene": "life_sy_market", "taken": "12월 22일 19:05", "place": "마포구", "file": "IMG_1764.JPG", "caption": "귤과 우유. 영수증은 접어 두었다."},
		{"id": "life_shoes", "title": "현관", "scene": "life_sy_shoes", "taken": "12월 21일 08:18", "place": "마포구", "file": "IMG_1751.JPG", "caption": "출근 전에 벗어 둔 운동화."},
		{"id": "life_shake_a", "title": "엄마 베란다", "scene": "life_sy_geranium_a", "taken": "11월 8일 14:21", "place": "위치 없음", "file": "IMG_1402.JPG", "caption": "창가의 빨간 제라늄 화분 두 개. 걸으면서 찍어 심하게 흔들렸다."},
		{"id": "life_shake_b", "title": "엄마 베란다", "scene": "life_sy_geranium_b", "taken": "11월 8일 14:21", "place": "위치 없음", "file": "IMG_1403.JPG", "caption": "같은 화분. 이번에도 흔들렸다. 지우지 않고 남겨 두었다."},
		{"id": "life_geranium", "title": "엄마 베란다", "scene": "portrait_geranium", "taken": "11월 8일 14:22", "place": "위치 없음", "file": "IMG_1404.JPG", "caption": "엄마 집 베란다의 제라늄 화분 두 개. 세 번째 만에 제대로 찍혔다."},
		{"id": "me_mirror", "title": "거울", "scene": "sy_mirror", "taken": "10월 18일 13:06", "place": "마포구", "file": "IMG_1311.JPG", "caption": "작업실 거울에 비친 서윤. 앞치마에 나뭇가루가 묻어 있다."},
		{"id": "me_cafe", "title": "카페", "scene": "sy_cafe", "taken": "11월 1일 15:32", "place": "마포구", "file": "IMG_1371.JPG", "caption": "웃다가 입을 가린 서윤. 맞은편에서 해인이 찍었다."},
		{"id": "me_mom", "title": "엄마랑", "scene": "sy_mom", "taken": "11월 8일 14:25", "place": "위치 없음", "file": "IMG_1405.JPG", "caption": "제라늄 화분 앞의 서윤과 엄마. 이날 둘이 찍은 사진은 이 한 장이다."},
		{"id": "me_friend", "title": "해인이랑", "scene": "sy_friend", "taken": "11월 21일 20:48", "place": "마포구", "file": "IMG_1488.JPG", "caption": "밤 골목에서 해인과. 플래시가 터졌다."},
		{"id": "me_yunjae", "title": "빈 문패", "scene": "sy_yunjae", "taken": "12월 2일 17:20", "place": "마포구", "file": "IMG_1603.JPG", "caption": "아직 아무것도 새기지 않은 놋쇠판을 든 서윤. 실장님이 찍었고, 옆에 선 윤재는 얼굴이 반쯤 잘렸다."},
		{"id": "life_bed", "title": "잘못 찍힌 사진", "scene": "life_sy_bed", "taken": "12월 20일 04:12", "place": "마포구", "file": "IMG_1744.JPG", "caption": "이불 위로 흔들린 얼굴 반쪽. 손이 미끄러져 찍힌 듯하다."},
	]
	pockets = {
		"music": {"title": "음악", "now": "밤 버스", "detail": "일시 정지 · 어제 23:08", "elapsed": "1:12", "length": "3:29",
			"songs": {"사포질 소리": "sandpaper", "오후 세 시의 먼지": "dust_at_three", "라디오를 켜 둔 채로": "radio_left_on", "황동": "brass", "창가 자리": "window_seat", "우산 하나": "one_umbrella", "창틀": "window_frame", "막차 시간표": "last_bus", "젖은 신발": "wet_shoes", "성미산로": "seongmisan_ro", "가로등 세 개": "three_streetlights", "아직 켜진 집": "still_lit", "밤 버스": "night_bus"},
			"covers": {"작업실": "life_sy_desk", "비 오는 날": "life_sy_plant", "걸어갈 때": "wallpaper"}, "rows": [
			["작업실", "재생 목록 · 5곡", "사포질 소리\n오후 세 시의 먼지\n라디오를 켜 둔 채로\n황동\n창가 자리"],
			["비 오는 날", "재생 목록 · 4곡", "우산 하나\n창틀\n막차 시간표\n젖은 신발"],
			["걸어갈 때", "재생 목록 · 4곡", "성미산로\n가로등 세 개\n아직 켜진 집\n밤 버스"]], "played_at": {"작업실": "12월 26일 23:08"},
			"footer": "마지막 재생은 12월 26일 23:08입니다."},
		"health": {"title": "건강", "stats": [["걸음", "9,204"], ["수면", "1시간 40분"], ["평균 수면", "이번 주 3시간"]], "rows": [["12월 25일", "01:09부터 46분 동안 걸음 61"], ["이번 주", "잠든 시각이 매일 새벽 네 시 이후입니다"]], "footer": "12월 25일 새벽, 한 건물 안에서 46분 동안 거의 움직이지 않았습니다.",
			"chart": {"title": "12월 25일, 시간별 걸음", "mark": 1, "unit": "보", "bars": [1240, 61, 1310, 0, 0, 0, 0, 0, 0, 40, 210, 380, 520, 260, 190, 330, 480, 610, 390, 150, 90, 60, 20, 0]},
			"charts": [{"title": "수면 시간", "labels": ["최근 기록", "이번 주 평균"], "bars": [100, 180], "unit": "분", "tint": "5552a2"}]},
		"calendar": {"title": "캘린더", "rows": [
			["12월 17일", "윤재 · 성미산로 현장 마감", "공유한 사람: 강윤재\n\n오전에 콘센트, 오후에 문패. 새 입주자는 저녁에 들어온다고 함. 열쇠 없음, 도어락 초기 번호."],
			["12월 24일", "작업실 마감", "오후 7시까지 정리.\n공용 컴퓨터 끄기 전에 주문 파일 옮길 것."],
			["12월 26일", "쓰던 폰 찾아오기", "센터 마감 오후 9시. 신분증.\n취소는 전화로 해 둠."],
			["12월 27일", "일정 없음"]], "footer": "12월 17일은 302호에 새 사람이 들어온 날입니다."},
		"news": {"title": "뉴스",
			"luck": {"year": "2001년생", "text": "맡긴 물건은 곧 주인을 찾는다. 돌아보지 말고 걸을 것. 다만 걸음을 멈춘 자리에서 불빛 하나는 끝까지 볼 것.", "extra": "행운의 색 놋쇠색 · 피할 것 서두른 약속"},
			"luck_morning": {"year": "2001년생", "text": "밤새 기다린 답은 말보다 먼저 온다. 잘못한 일이 있다면 오늘은 숨기지 않는 쪽이 가볍다.", "extra": "행운의 색 아침 하늘색 · 피할 것 빈속"},
			"draft": {"article": "news:camera", "text": "만약에 그런 걸 먼저 알게 된 사람은 어떻게 해야 하나요. 그 집 사람한테 말해 주고 싶은데, 이름을 몰라요. 제가 아는 건", "when": "12월 25일 02:41에 쓰다가 멈춤"},
			"articles": [
				{"id": "news:window", "morning": true, "near": true, "rank": 1, "short": "[아침 한 줄] 불 켜진 집 하나", "paper": "마포동네신문", "section": "아침 한 줄", "title": "“새벽 다섯 시, 골목에 불 켜진 집이 딱 하나 있었습니다”", "by": "독자 투고 · 신문 배달 19년차", "when": "12월 28일 07:00", "talk": 38, "body": "‘아침 한 줄’은 밤사이 독자가 보내온 짧은 글을 싣습니다.\n\n성미산로를 도는 건 늘 다섯 시쯤입니다. 연말이라 다들 집을 비웠는지 창이 전부 깜깜한데, 한 건물 3층에 딱 한 집만 불이 켜져 있었습니다.\n\n19년을 돌았지만 그런 불을 보면 지금도 마음이 놓입니다. 나 말고 깨어 있는 사람이 하나 더 있구나 싶어서요. 누구신지는 모르지만, 밤새 고생하셨습니다.\n\n그런데 그 불을 보고 있는 사람이 저만은 아니었습니다. 건물 앞에 한 분이 고개를 들고 가만히 서 계셨어요. 인사를 했는데 못 들으신 것 같았습니다.\n\n그분도 저처럼, 그 불에 위로를 받으셨던 걸까요.", "comments": [
					["새벽우유**", "우리 아기 새벽 수유할 때 저도 그래요. 불 켜진 집 보면 반가워요.", 214, "12월 28일 07:04"],
					["dawn****", "따뜻한 글인데 마지막 두 줄이 왜 무섭지", 189, "12월 28일 07:06"],
					["배달19년", "글쓴이입니다. 돌아오는 길에 보니 그분 아직 계시더라고요. 날이 추운데 걱정이네요.", 97, "12월 28일 07:09", true]]},
				{"id": "news:five", "morning": true, "rank": 2, "short": "카메라 한 개의 행방 아직 몰라", "paper": "새벽통신", "section": "사회", "title": "빈집 수리 카메라, 나온 것보다 산 것이 하나 많았다", "by": "표지우 기자", "when": "12월 28일 06:20", "talk": 126, "body": "빈집을 고치며 카메라를 숨긴 작업자의 구매 기록에서, 벽에서 나온 것보다 산 것이 한 개 더 많은 것으로 확인됐다.\n\n경찰은 남은 한 개가 이미 다른 곳에서 쓰이고 있을 가능성을 살피고 있다. 작업자는 “개수까지는 기억나지 않는다”고 진술했다.\n\n수사 관계자는 “이런 사건은 찾아낸 숫자보다 찾지 못한 숫자가 중요하다”며 “들어온 수와 나온 수를 끝까지 맞춰 보고 있다”고 말했다.\n\n이 사건은 경기 남부의 한 도시에서 지난 11월 처음 신고됐다.", "comments": [
					["세어보기**", "하나가 남았다는 말이 제일 무섭다", 902, "12월 28일 06:31"],
					["mina****", "그 하나 꽂힌 집은 지금도 모르고 자고 있겠네", 655, "12월 28일 06:40"]]},
				{"id": "news:ice", "morning": true, "flash": true, "near": true, "paper": "새벽통신", "section": "날씨", "title": "서울 전역 빙판길 주의, 마포 -1도", "by": "날씨팀", "when": "12월 28일 06:05", "scene": "life_dh_umbrella", "caption": "비가 그친 골목 입구에 접힌 우산이 놓여 있다. 자료 사진", "body": "밤사이 내린 비가 얼어붙으면서 서울 골목 곳곳이 미끄럽다. 마포구의 아침 기온은 영하 1도다.\n\n소방 당국은 이면도로와 계단에서 넘어지는 사고가 많다며, 손을 주머니에서 빼고 걸어 달라고 당부했다."},
				{"id": "news:lasttrain", "at": [28, 0, 40], "flash": true, "paper": "새벽통신", "section": "교통", "title": "지하철 막차 운행 종료, 두고 내린 물건 확인하세요", "by": "야간데스크", "when": "12월 28일 00:40", "scene": "lost_platform", "caption": "막차가 떠난 6호선의 한 승강장. 자료 사진", "body": "28일 서울 지하철 막차 운행이 모두 끝났다.\n\n연말에는 종점에서 발견되는 휴대전화가 평소의 두 배로 늘어난다. 역에서는 하루 동안 보관한 뒤 유실물 센터로 보낸다. 받으러 올 때는 신분증이 필요하다."},
				{"id": "news:dark", "at": [27, 23, 36], "flash": true, "near": true, "paper": "새벽통신", "section": "지역", "title": "성산동 일부 정전, 8분 만에 복구", "by": "야간데스크", "when": "12월 27일 23:36", "scene": "lost_alley", "caption": "불이 꺼진 주택가 골목. 자료 사진", "talk": 41, "body": "27일 밤 11시 24분쯤 마포구 성산동 일부 주택가가 정전됐다가 8분 만에 복구됐다. 다친 사람은 없다.\n\n전력 회사 관계자는 “비에 젖은 설비를 점검하고 있다”고 밝혔다. 망원동과 성미산로 일대는 정전 구역에 들지 않았다.\n\n주민 정 모 씨는 “불이 꺼지고 나서야 옆집에 누가 사는지 처음 봤다”며 “다들 복도로 나와 서로 얼굴을 비춰 줬다”고 말했다.", "comments": [
					["성산동산**", "우리 집만 나간 줄 알고 차단기만 다섯 번 올렸음", 77, "12월 27일 23:38"],
					["hall****", "깜깜한데 계단에서 발소리 나서 심장 떨어지는 줄", 58, "12월 27일 23:40"],
					["성산동산**", "그거 저예요 죄송합니다", 133, "12월 27일 23:41", true]]},
				{"id": "news:camera", "rank": 1, "near": false, "saved": "12월 24일 20:31에 저장", "short": "빈집 수리하며 카메라 설치", "paper": "새벽통신", "section": "사회", "title": "빈집 수리하며 카메라 설치… 입주자는 석 달 뒤에 알았다", "by": "표지우 기자", "when": "12월 24일 09:12", "edited": "12월 26일 14:03", "talk": "1,284", "body": "빈집을 고치던 작업자가 새 입주자의 방을 몰래 찍어 온 사실이 뒤늦게 드러났다.\n\n경기 남부의 한 도시에 사는 ㄱ씨는 이사한 지 석 달 만에 벽에 있던 물건이 자기 것이 아니라는 걸 알았다. 처음에는 집을 고친 사람이 두고 간 것으로 여겼다.\n\n“편하라고 해 준 줄 알고 고맙다는 인사까지 했어요. 그 사람은 웃으면서, 불편한 게 있으면 언제든 부르라고 했고요.”\n\n경찰에 따르면 작업자는 입주 전에 정해진 현관문 번호를 그대로 알고 있었다. ㄱ씨는 번호를 바꾸지 않았다.\n\nㄱ씨가 이상하다고 느낀 건 사소한 말 때문이었다. 전등을 옮긴 날 저녁, 작업자가 안부 문자에 “방이 더 넓어 보이겠어요”라고 적었다. 전등을 옮겼다고 말한 적은 없었다.\n\n전문가들은 뜯어내기 전에 있는 그대로 사진을 남기고, 날짜와 시각을 적어 두라고 조언한다. 상대가 했던 말도 증거가 된다. 보지 않고는 할 수 없는 말이 있기 때문이다.\n\n경찰은 같은 작업자가 손댄 다른 집도 확인하고 있다.", "mark": "ㄱ씨가 이상하다고 느낀 건 사소한 말 때문이었다. 전등을 옮긴 날 저녁, 작업자가 안부 문자에 “방이 더 넓어 보이겠어요”라고 적었다. 전등을 옮겼다고 말한 적은 없었다.", "marked": "12월 24일 20:33에 밑줄", "poll": {"ask": "이사한 뒤 현관문 번호를 바꾸셨나요?", "options": [["첫날 바로 바꿨다", 34], ["며칠 지나서 바꿨다", 23], ["아직 그대로다", 43]], "after": ["첫날 바꾼 분은 4,102명입니다.", "며칠 뒤에 바꾼 분은 2,776명입니다.", "아직 그대로인 분은 당신까지 5,187명입니다."]}, "comments": [
					["초록대문**", "고맙다고 인사했다는 대목에서 소름. 나라도 했을 것 같아서", "3,411", "12월 24일 09:40"],
					["jiho****", "이 기사 읽고 우리 집 벽 전부 확인했다. 세 시간 걸림", "2,087", "12월 24일 10:02"],
					["도배30년", "같은 일 하는 사람입니다. 부끄럽고 화가 납니다. 저희는 일이 끝나면 번호부터 바꾸시라고 합니다. 꼭 바꾸세요.", "1,950", "12월 24일 12:15"],
					["초록대문**", "사장님 같은 분께 맡기고 싶네요", 802, "12월 24일 12:31", true],
					["moon****", "댓글 보고 지금 번호 바꾸러 일어남", 640, "12월 25일 00:12"]]},
				{"id": "news:plates", "near": true, "rank": 4, "saved": "12월 13일 09:05에 저장", "short": "이름이 사라진 문, 숫자만 남았다", "paper": "마포동네신문", "section": "사람", "title": "이름이 사라진 문… “열에 아홉은 숫자만 새겨 달래요”", "by": "맹소담 기자", "when": "12월 13일 08:00", "scene": "nameplate_walnut", "caption": "망원동 작업실에서 새긴 문패. 이달 주문은 전부 호수만 적혀 있다. 작업실 제공", "talk": 52, "body": "망원동 골목 안쪽, 문을 열면 사포 냄새가 먼저 나온다. 문패를 만드는 한 모 씨(25)의 작업실이다.\n\n예전 문패에는 사는 사람의 이름이 있었다. 지금은 다르다. “열에 아홉은 숫자만 새겨 달라고 하세요. 이름을 쓰면 불안하대요. 이해는 가요. 그런데 가끔은, 제가 만든 문 뒤에 누가 사는지 궁금하죠.”\n\n같은 작업실의 강 모 씨는 빈집을 고친다. 도배와 전기를 마치고 문패까지 달면 일이 끝난다. “입주하시기 전에 그 집에서 제일 마지막으로 나오는 사람이 저예요. 불 다 끄고, 문 닫고. 그때가 제일 뿌듯해요.”\n\n한 씨의 꿈은 이름을 새기는 작은 조각기를 사는 것이다. 만들고 싶은 문패가 있느냐고 묻자 한참 생각하더니 말했다.\n\n“이름을 모르는 분의 문패요. 언젠가 이름을 알게 되면, 그 밑에 하나 더 달아 드리고 싶어요.”", "comments": [
					["망원토박이", "저희 가게 간판도 여기서 했어요. 손님들이 자꾸 만져요ㅎㅎ", 61, "12월 13일 10:20"],
					["전주엄마", "우리 딸입니다. 세 번 읽었습니다.", 208, "12월 13일 11:47"],
					["문패한씨", "엄마 제발", 312, "12월 13일 11:52", true]]},
				{"id": "news:station", "rank": 3, "short": "주인이 둘인 휴대전화", "paper": "나루일보", "section": "사회", "title": "“제 폰입니다” 하는 사람이 둘일 때, 역무원은 무엇을 묻나", "by": "도은결 기자", "when": "12월 22일 07:30", "scene": "lost_counter", "caption": "서울의 한 종점 역 유실물 창구. 나루일보", "talk": 318, "body": "막차가 끊긴 종점 역. 야간 근무자는 빈 객차를 끝까지 걸으며 좌석 밑을 들여다본다. 가장 많이 나오는 물건은 우산, 그다음이 휴대전화다.\n\n“잃어버린 분을 찾는 건 쉬워요. 어려운 건 찾으러 온 분이 둘일 때죠.”\n\n서울의 한 종점 역에서 일하는 근무자는 얼마 전 새벽을 잊지 못한다고 했다. 한 대의 휴대전화를 두고 가족이라는 사람이 둘 연락해 왔다. 둘 다 이름과 나이를 정확히 알았다.\n\n“이름은 화면에도 나오잖아요. 그래서 다른 걸 물었어요. 정말 가족이면 알고, 아니면 절대 모르는 걸로요.”\n\n무엇을 물었는지는 끝내 말해 주지 않았다. 다만 이렇게 덧붙였다.\n\n“아주 사소한 거였어요. 나이요. 사람 나이는 아니고요.”", "comments": [
					["종점사람**", "사람 나이가 아니면 뭔데요!!! 기자님!!!", 1530, "12월 22일 08:02"],
					["puppy****", "나 알 것 같음. 근데 틀리면 슬플 것 같음", 744, "12월 22일 08:15"]]},
				{"id": "news:dorm", "rank": 5, "short": "기숙사 앱 점호, 대신 눌러도 몰라", "paper": "나루일보", "section": "교육", "title": "버튼 하나로 끝나는 점호… 방에 없어도 ‘입실 완료’", "by": "도은결 기자", "when": "12월 23일 18:10", "scene": "life_sr_campus", "caption": "방학을 앞둔 서울의 한 대학 교정. 자료 사진", "talk": 207, "body": "대학 생활관의 야간 점호가 휴대전화 버튼 하나로 바뀌면서, 방에 없는 학생이 ‘입실 완료’로 남는 일이 늘고 있다.\n\n룸메이트의 휴대전화로 대신 눌러 주는 데 걸리는 시간은 3초. 학생들은 “서로 돕는 것”이라고 말한다.\n\n한 생활관 당직자의 말은 다르다. “명단에 다 있으면 아무도 찾지 않아요. 진짜로 못 돌아온 사람이 있어도요.”", "comments": [
					["야간당직**", "우리도 이번 주에 난리 났었음. 자세히는 못 말함", 421, "12월 23일 18:44"]]},
				{"id": "news:hotel", "paper": "하루생활", "section": "생활", "title": "[이럴 땐] 퇴실한 방에 두고 온 물건, 며칠까지 맡아 줄까", "by": "생활팀", "when": "12월 20일 10:00", "scene": "room_lobby", "caption": "성수동의 한 호텔 로비. 자료 사진", "talk": 19, "body": "Q. 체크아웃한 뒤 휴대전화를 두고 온 걸 알았습니다. 배우자가 대신 찾으러 가도 되나요?\n\nA. 호텔은 투숙한 본인에게만 돌려주는 것이 원칙입니다. 배우자라고 해도 본인의 확인이 필요합니다. 배우자가 아닌 사람이 배우자라고 말하는 일이 생각보다 많기 때문입니다.\n\nQ. 퇴실 처리가 되면 그 방은 바로 비나요?\n\nA. 기록으로는 그렇습니다.", "comments": [
					["front****", "프런트 7년차인데 마지막 답변 쓰신 분 호텔에서 일해 보신 분이다", 266, "12월 20일 10:41"]]},
				{"id": "news:taxi", "near": true, "paper": "마포동네신문", "section": "사람", "title": "새벽 두 시 손님은 왜 집 앞에서 내리지 않을까", "by": "맹소담 기자", "when": "12월 24일 07:20", "scene": "life_dk_street", "caption": "비 온 새벽, 합정동의 한 골목. 자료 사진", "talk": 64, "body": "택시를 26년 몬 기사는 목적지보다 먼저 내리는 손님을 기억한다.\n\n“집 앞까지 가 놓고 한 골목 전에 세워 달라고 해요. 요금 때문은 아니에요. 집을 알려 주기 싫은 거지. 그럴 땐 아무것도 안 묻고, 들어갈 때까지 전조등을 켜 둡니다.”\n\n가끔은 반대도 있다. 내리고 나서도 자꾸 뒤를 돌아보는 손님이다.\n\n“그럴 땐 내가 먼저 봐요. 뒤에 뭐가 있나.”", "comments": [
					["nightcab**", "전조등 켜 주시는 기사님들 진짜 감사합니다", 288, "12월 24일 08:10"]]},
				{"id": "news:play", "saved": "12월 21일 23:50에 저장", "paper": "나루일보", "section": "문화", "title": "연희동 소극장 낭독극 「받는 사람 없음」 전 회차 매진", "by": "문화부", "when": "12월 21일 15:00", "talk": 23, "body": "연희동의 한 소극장이 올리는 연말 낭독극 「받는 사람 없음」이 전 회차 매진됐다.\n\n배우 한 명이 무대에 앉아, 이름을 몰라 부치지 못한 편지 스물세 통을 읽는다. 관객은 자리마다 놓인 봉투 하나씩을 집에 가져간다. 봉투는 집에 가서 열어야 한다.\n\n극을 쓴 작가는 말했다. “편지는 이름을 아는 사람에게 가는 게 아니라, 읽은 사람에게 가는 거라고 생각해요.”", "mark": "극을 쓴 작가는 말했다. “편지는 이름을 아는 사람에게 가는 게 아니라, 읽은 사람에게 가는 거라고 생각해요.”", "marked": "12월 21일 23:52에 밑줄", "comments": [
					["seat****", "제 봉투에는 '불 끄고 주무세요'라고 적혀 있었어요. 울었습니다", 91, "12월 22일 01:20"]]},
				{"id": "news:market", "near": true, "paper": "마포동네신문", "section": "지역", "title": "성미산 주말 시장 두 주 쉽니다… 귤 상자는 어디로", "by": "맹소담 기자", "when": "12월 26일 09:00", "scene": "life_sy_market", "caption": "연말 장바구니. 독자 제공", "talk": 12, "body": "성미산 아래 주말 시장이 연말을 맞아 두 주 동안 쉰다. 상인회는 1월 첫 주말에 다시 문을 연다고 알렸다.\n\n팔고 남은 귤 열한 상자는 근처 경로당과 파출소에 나눠 보냈다. 파출소에서는 “연말 새벽에는 이런 게 제일 힘이 된다”고 했다."},
			],
			"records": {
				"news:plates": {"title": "문패 작업실 인터뷰 기사", "record": "마포동네신문 12월 13일\n강 모 씨: “입주하시기 전에 그 집에서 제일 마지막으로 나오는 사람이 저예요.”"},
				"news:window": {"title": "불 켜진 집 독자 글", "record": "마포동네신문 12월 28일 07:00\n새벽 다섯 시, 3층에 한 집만 불이 켜져 있었고 건물 앞에 한 사람이 서 있었다."},
			}},
		## The app itself stops at its login. The payments are read in the bank's text messages, which bank_texts() writes.
		"bank": {"title": "은행", "brand": BANK, "login": "한*윤", "visited": "12월 27일 22:49", "text": "bank",
			"days": [
				{"day": "12월 28일 월요일", "date_parts": {"month": 12, "day": 28, "weekday_id": "mon"}, "entries": [
					{"id": "bank:cafe", "morning": true, "time": "06:12", "title": "카페 스물넷", "memo": "성미산로점", "amount": -5200, "how": "실물 체크카드"},
				]},
				{"day": "12월 27일 일요일", "date_parts": {"month": 12, "day": 27, "weekday_id": "sun"}, "entries": [
					{"id": "bank:cafe", "morning": true, "time": "23:04", "title": "카페 스물넷", "memo": "성미산로점", "amount": -4500, "how": "실물 체크카드"},
					{"time": "18:21", "title": "고속버스 예매", "memo": "승차권 취소", "amount": 23800, "how": "카드 취소", "transaction_type": "cancel"},
				]},
				{"day": "12월 26일 토요일", "date_parts": {"month": 12, "day": 26, "weekday_id": "sat"}, "entries": [
					{"time": "20:49", "title": "편의점", "memo": "신용산역점", "amount": -33000, "how": "체크카드", "transaction_type": "purchase"},
					{"time": "20:28", "title": "중고폰 보상센터", "memo": "선지급금 반환", "amount": -180000, "how": "계좌 이체"},
					{"time": "17:46", "title": "망원 생활용품", "memo": "", "amount": -8900, "how": "체크카드", "transaction_type": "purchase"},
				]},
				{"day": "12월 25일 금요일", "date_parts": {"month": 12, "day": 25, "weekday_id": "fri"}, "entries": [
					{"time": "14:20", "title": "엄마", "memo": "케이크 잘 먹었어. 너도 뭐 사 먹어", "amount": 100000, "how": "계좌 입금"},
					{"time": "04:16", "title": "새벽죽집", "memo": "배달 취소", "amount": 11000, "how": "카드 취소", "transaction_type": "cancel"},
					{"time": "04:12", "title": "새벽죽집", "memo": "배달", "amount": -11000, "how": "체크카드", "transaction_type": "purchase"},
				]},
				{"day": "12월 24일 목요일", "date_parts": {"month": 12, "day": 24, "weekday_id": "thu"}, "entries": [
					{"time": "17:30", "title": "망원 작업실", "memo": "12월 문패 네 점", "amount": 640000, "how": "계좌 입금"},
					{"time": "11:05", "title": "전주 하얀제과", "memo": "배달", "amount": -32000, "how": "체크카드", "transaction_type": "purchase"},
				]},
				{"day": "12월 23일 수요일", "date_parts": {"month": 12, "day": 23, "weekday_id": "wed"}, "entries": [
					{"time": "19:32", "title": "골목칼국수", "memo": "배달", "amount": -11500, "how": "체크카드", "transaction_type": "purchase"},
				]},
				{"day": "12월 22일 화요일", "date_parts": {"month": 12, "day": 22, "weekday_id": "tue"}, "entries": [
					{"time": "19:02", "title": "망원시장 과일", "memo": "", "amount": -11400, "how": "체크카드", "transaction_type": "purchase"},
					{"time": "13:15", "title": "중고폰 보상센터", "memo": "모델 12 선지급", "amount": 180000, "how": "계좌 입금"},
				]},
				{"day": "12월 21일 월요일", "date_parts": {"month": 12, "day": 21, "weekday_id": "mon"}, "entries": [
					{"time": "08:27", "title": "교통카드 충전", "memo": "", "amount": -20000, "how": "체크카드", "transaction_type": "purchase"},
				]},
				{"day": "12월 20일 일요일", "date_parts": {"month": 12, "day": 20, "weekday_id": "sun"}, "entries": [
					{"time": "21:10", "title": "고속버스 예매", "memo": "서울에서 전주", "amount": -23800, "how": "체크카드", "transaction_type": "purchase"},
					{"time": "10:00", "title": "월세", "memo": "자동 이체", "amount": -480000, "how": "자동 이체"},
				]},
				{"day": "12월 16일 수요일", "date_parts": {"month": 12, "day": 16, "weekday_id": "wed"}, "entries": [
					{"time": "18:52", "title": "김가네 찌개", "memo": "배달", "amount": -24000, "how": "체크카드", "transaction_type": "purchase"},
				]},
				{"day": "12월 10일 목요일", "date_parts": {"month": 12, "day": 10, "weekday_id": "thu"}, "entries": [
					{"time": "11:20", "title": "을지로 황동", "memo": "황동판, 사포", "amount": -86000, "how": "체크카드", "transaction_type": "purchase"},
				]},
				{"day": "12월 4일 금요일", "date_parts": {"month": 12, "day": 4, "weekday_id": "fri"}, "entries": [
					{"id": "bank:share", "time": "18:40", "title": "강윤재", "memo": "떡볶이값. 남는 자재 하나 팔았어요 :)", "amount": 20000, "how": "계좌 입금"},
					{"time": "18:33", "title": "망원분식", "memo": "배달", "amount": -19500, "how": "체크카드", "transaction_type": "purchase"},
				]},
			],
			"records": {
				"bank:cafe": {"app": "문자", "title": "카페 스물넷 결제", "record": "12월 27일 23:04 · 4,500원\n12월 28일 06:12 · 5,200원\n성미산로점, 실물 체크카드"},
				"bank:share": {"app": "문자", "title": "윤재의 떡볶이값 입금", "record": "12월 4일 18:40 · 강윤재 · 20,000원\n떡볶이값. 남는 자재 하나 팔았어요 :)"},
			}},
		"store": {"title": "스토어", "note": "한서윤 님의 계정으로 받은 앱입니다.",
			"game": {"name": "CCTV Room 301", "line": "되감는 보안 카메라 추리", "maker": "INTEREST", "link": "https://apps.apple.com/app/id6845007772",
				"facts": [["장르", "추리", "어드벤처"], ["가격", "무료", "광고 포함"], ["한 사건", "10분", "안팎"]],
				"about": "사라진 입주자. 남은 것은 건물의 보안 카메라 영상뿐입니다.\n\n영상을 되감아 이상한 점을 찾고, 보고서를 완성하세요. 대사 없이, 화면에 남은 것만으로 추리합니다."},
			"updates": [
				["배달", "주문 화면이 더 빨라졌습니다.", "12월 24일", ["icon", "file", "#f4702a"]],
				["교통", "막차 알림을 고쳤습니다.", "12월 19일", ["icon", "clock", "#3b6fd4"]],
				["음성 메모", "받아쓰기가 더 정확해졌습니다.", "12월 11일", ["icon", "mic", "#3a3a40"]],
			],
			"records": {"store:cctv": {"title": "예약한 게임 출시 알림", "record": "CCTV Room 301\n서윤이 예약해 둔 게임. 사건과는 관계없다."}}},
		"delivery": {"title": "배달", "address": "망원 작업실", "others": "저장한 주소 · 집, 엄마 집 (전주)", "note": "주문 내역은 석 달 동안 보관됩니다.",
			"account": {"name": "한서윤", "payment": "등록 카드", "relay": "사용", "ask": "작업실 문 앞에 두고 가 주세요."},
			"favorites": ["골목칼국수", "합정 샌드위치", "망원분식"],
			"addresses": [["최근 배송지", "망원 작업실"], ["저장 배송지", "집"], ["엄마 집", "전주"]],
			"days": [
				{"day": "12월 25일 금요일", "date_parts": {"month": 12, "day": 25, "weekday_id": "fri"}, "entries": [
					{"time": "04:12", "time_minutes": 252, "title": "새벽죽집", "menu": "흰죽 1", "state": "취소됨", "tile": ["letter", "죽", "#b9b2a4"], "items": [["흰죽 1", 9000], ["배달비", 2000]], "total": 11000, "to": "집", "ask": "초인종 말고 문자로 알려 주세요. 자는 사람은 없는데, 소리가 싫어서요.", "cancelled": "주문하신 분이 4분 뒤에 취소했습니다.\n조리 전이라 전액 환불되었습니다."},
				]},
				{"day": "12월 24일 목요일", "date_parts": {"month": 12, "day": 24, "weekday_id": "thu"}, "entries": [
					{"id": "delivery:cake", "time": "11:05", "time_minutes": 665, "title": "전주 하얀제과", "menu": "딸기 케이크 1", "state": "배달 완료", "tile": ["letter", "빵", "#e88fa0"], "items": [["딸기 케이크 1", 29000], ["초 두 개", 0], ["배달비", 3000]], "total": 32000, "to": "엄마 집 (전주)", "ask": "딸이 보냈다고 전해 주세요. 연말엔 꼭 간다고도요.", "answer": "어머님이 문 앞에서 한참 들고 계셨어요. 사진 찍어 보내 달라고 하셔서 저희가 찍어 드렸습니다."},
				]},
				{"day": "12월 23일 수요일", "date_parts": {"month": 12, "day": 23, "weekday_id": "wed"}, "entries": [
					{"time": "19:32", "time_minutes": 1172, "title": "골목칼국수", "menu": "바지락칼국수 1", "state": "배달 완료", "tile": ["letter", "면", "#7fa88b"], "items": [["바지락칼국수 1", 9500], ["배달비", 2000]], "total": 11500, "to": "망원 작업실", "ask": "비 오는데 천천히 오세요.", "stars": 5, "review": "비 오는 날 혼자 먹기 좋은 양이에요. 국물이 끝까지 뜨거웠습니다.", "answer": "천천히 오라고 적어 주신 분이죠? 기사님이 그 메모를 사진으로 찍어 두셨대요."},
				]},
				{"day": "12월 18일 금요일", "date_parts": {"month": 12, "day": 18, "weekday_id": "fri"}, "entries": [
					{"time": "13:05", "time_minutes": 785, "delivered": "13:36", "delivered_minutes": 816, "title": "합정 샌드위치", "menu": "클럽샌드위치 1, 아메리카노 1", "state": "배달 완료", "tile": ["letter", "샌", "#886b3e"], "items": [["클럽샌드위치와 아메리카노", 11800]], "total": 11800, "to": "망원 작업실", "ask": "작업실 2층 문 앞에 두고 가 주세요."},
				]},
				{"day": "12월 16일 수요일", "date_parts": {"month": 12, "day": 16, "weekday_id": "wed"}, "entries": [
					{"time": "18:52", "time_minutes": 1132, "title": "김가네 찌개", "menu": "김치찌개 2, 계란말이 1", "state": "배달 완료", "tile": ["letter", "찌", "#d8654f"], "items": [["김치찌개 2", 17000], ["계란말이 1", 5000], ["배달비", 2000]], "total": 24000, "to": "망원 작업실", "ask": "수저 두 벌 부탁드려요.", "stars": 5, "review": "내일이 마감이라 둘이서 급하게 먹었어요. 같이 일하는 분이 계란말이를 저한테 다 밀어 줬습니다."},
				]},
				{"day": "12월 4일 금요일", "date_parts": {"month": 12, "day": 4, "weekday_id": "fri"}, "entries": [
					{"time": "18:33", "time_minutes": 1113, "title": "망원분식", "menu": "떡볶이 2, 모둠튀김 1", "state": "배달 완료", "tile": ["letter", "떡", "#e2641f"], "items": [["떡볶이 2", 11000], ["모둠튀김 1", 6500], ["어묵 국물", 0], ["배달비", 2000]], "total": 19500, "to": "망원 작업실", "ask": "작업실 문은 열려 있어요. 사포 소리가 커서 벨을 못 들을 수 있어요.", "stars": 5, "review": "작업실 사람이 한턱냈어요. 좋은 일이 있었나 봐요.", "answer": "만들어 주신 황동 간판, 손님들이 자꾸 만져서 반짝반짝해요!"},
				]},
			],
			"records": {"delivery:cake": {"title": "엄마에게 보낸 케이크", "record": "12월 24일 · 전주 하얀제과 · 딸기 케이크\n요청: 딸이 보냈다고 전해 주세요. 연말엔 꼭 간다고도요."}}},
		"transit": {"title": "교통", "charged": 22350, "last": "마지막 하차 · 12월 27일 21:08 합정역", "note": "걸어서 이동한 기록은 남지 않습니다.",
			"ticket": {"title": "서울 → 전주", "sub": "12월 31일 목요일 09:10 출발", "state": "취소됨", "lines": [["구간", "서울고속버스터미널 → 전주"], ["출발", "12월 31일 목요일 09:10"], ["좌석", "우등 1석, 창가"], ["예매", "12월 20일 21:10"], ["취소", "12월 27일 18:20"], ["환불", "23,800원 · 수수료 없음"]]},
			"days": [
				{"day": "12월 27일 일요일", "date_parts": {"month": 12, "day": 27, "weekday_id": "sun"}, "entries": [
					{"from": "망원역", "to": "합정역", "on": "21:03", "on_minutes": 1263, "off": "21:08", "off_minutes": 1268, "line": "지하철 6호선", "color": "#b5642a", "fare": 1550},
				]},
				{"day": "12월 26일 토요일", "date_parts": {"month": 12, "day": 26, "weekday_id": "sat"}, "entries": [
					{"from": "신용산역 정류장", "to": "망원역 정류장", "on": "22:36", "on_minutes": 1356, "off": "23:27", "off_minutes": 1407, "line": "시내버스", "color": "#2f7d4f", "fare": 1500},
					{"from": "망원역", "to": "신용산역", "on": "18:34", "on_minutes": 1114, "off": "19:09", "off_minutes": 1149, "line": "지하철 6호선 · 삼각지 환승 · 4호선", "color": "#b5642a", "fare": 1550},
				]},
				{"day": "12월 25일 금요일", "date_parts": {"month": 12, "day": 25, "weekday_id": "fri"}, "empty": "이용 내역이 없습니다.", "entries": []},
				{"day": "12월 10일 목요일", "date_parts": {"month": 12, "day": 10, "weekday_id": "thu"}, "entries": [
					{"from": "을지로3가역", "to": "망원역", "on": "11:41", "on_minutes": 701, "off": "12:14", "off_minutes": 734, "line": "지하철 2호선 · 합정 환승 · 6호선", "color": "#2f9e58", "fare": 1550},
					{"from": "망원역", "to": "을지로3가역", "on": "10:22", "on_minutes": 622, "off": "10:54", "off_minutes": 654, "line": "지하철 6호선 · 합정 환승 · 2호선", "color": "#b5642a", "fare": 1550},
				]},
			]},
		"market": {"title": "중고마켓", "name": "문패하는사람", "about": "망원동 · 거래 12번 · 답장이 빨라요", "words": ["황동판", "작업등", "조각기", "자투리 나무"],
			"other": ["망원 작업실 (공용)", "로그인 필요", "작업실에서 같이 쓰는 계정입니다. 암호는 실장님이 관리합니다.\n이 계정의 알림은 작업실 메일로 갑니다."],
			"items": [
				{"id": "market:names", "title": "이름 문패 주문 문의", "price": "가격 상담", "state": "예약 중", "live": true, "tile": ["plate", "이름"], "when": "12월 23일에 받은 문의", "with": "새벽우유님과 나눈 대화", "text": "황동 문패를 만듭니다. 호수도, 이름도, 하고 싶은 말도 새겨 드려요. 글자 수는 상관없습니다.", "chat": [
					["them", "안녕하세요. 혹시 이름도 새겨 주시나요?", {"month": 12, "day": 23, "minutes": 1262}],
					["me", "네. 요즘은 다들 호수만 부탁하셔서, 이름 주문은 정말 반가워요.", {"month": 12, "day": 23, "minutes": 1265}],
					["them", "지난주에 아이가 태어났어요. 이제 셋이 사는 집이라 세 사람 이름을 다 넣고 싶어요.", {"month": 12, "day": 23, "minutes": 1267}],
					["me", "축하드려요! 아기 이름은 제일 크게 새길게요.", {"month": 12, "day": 23, "minutes": 1268}],
					["them", "아직 못 정했어요ㅎㅎ 남편이랑 매일 싸워요.", {"month": 12, "day": 23, "minutes": 1269}],
					["me", "천천히 정하세요. 이름이 정해질 때까지 자리는 비워 둘게요.", {"month": 12, "day": 23, "minutes": 1271}],
					["me", "죄송해요. 이번 주에는 못 만들 것 같아요. 먼저 끝내야 하는 일이 하나 생겼어요.", {"month": 12, "day": 27, "minutes": 1030}],
					["me", "끝나면 제일 먼저 만들게요. 꼭이요.", {"month": 12, "day": 27, "minutes": 1031}],
					["them", "괜찮아요. 저희도 아직 이름을 못 정했거든요. 기다릴게요!", {"month": 12, "day": 27, "minutes": 1044}]]},
				{"title": "쓰던 폰 모델 12", "price": "210,000원", "state": "판매 중지", "tile": ["icon", "phone", "#5b6472"], "when": "12월 19일에 올린 글", "with": "빨간자전거님과 나눈 대화", "text": "대학 때부터 쓴 폰입니다. 모서리에 찍힌 자국이 하나 있고, 켜지는 데는 문제없어요. 배터리는 82퍼센트입니다.", "chat": [
					["them", "아직 있나요?", {"month": 12, "day": 19, "minutes": 1214}],
					["me", "네, 있어요.", {"month": 12, "day": 19, "minutes": 1215}],
					["them", "5만 원만 빼 주시면 지금 출발합니다.", {"month": 12, "day": 19, "minutes": 1215}],
					["me", "죄송해요. 이미 싸게 올린 거라서요.", {"month": 12, "day": 19, "minutes": 1218}],
					["them", "그럼 자전거랑 바꾸실래요? 벨도 달려 있어요.", {"month": 12, "day": 19, "minutes": 1219}],
					["me", "제가 자전거를 못 타요.", {"month": 12, "day": 19, "minutes": 1221}],
					["them", "이참에 배우시면 되죠.", {"month": 12, "day": 19, "minutes": 1221}],
					["me", "…그냥 보상판매로 보낼게요.", {"month": 12, "day": 22, "minutes": 760}]]},
				{"title": "잘못 새긴 문패 나눔", "price": "무료 나눔", "state": "나눔 완료", "tile": ["plate", "우리짐"], "when": "12월 13일에 올린 글", "with": "이삿짐곰님과 나눈 대화", "text": "'우리집'을 새기다가 '우리짐'이 되었습니다. 다시 녹일 수도 없고 버리기는 아까워서 나눔합니다. 튼튼합니다.", "chat": [
					["them", "저 이거 꼭 받고 싶습니다. 이삿짐센터 합니다.", {"month": 12, "day": 13, "minutes": 930}],
					["me", "네? 정말요?", {"month": 12, "day": 13, "minutes": 931}],
					["them", "창고 문에 달 겁니다. 이보다 맞는 문패가 없어요.", {"month": 12, "day": 13, "minutes": 932}],
					["me", "그럼 나사 구멍도 뚫어서 드릴게요ㅋㅋ", {"month": 12, "day": 13, "minutes": 934}],
					["them", "달았습니다. 직원들이 사장님 센스 있다고 합니다. 오타라는 말은 안 했습니다.", {"month": 12, "day": 14, "minutes": 552}]]},
			],
			"records": {"market:names": {"title": "이름 문패 주문", "record": "세 사람 이름을 넣어 달라는 주문.\n12월 27일 17:11 답장: 끝나면 제일 먼저 만들게요. 꼭이요."}}},
		"browser": {"title": "브라우저", "open_tabs": [
			{"title": "충전기 불빛이 밤에만 보여요", "hits": [["생활 질문", "작은 표시등은 방을 어둡게 했을 때 더 잘 보일 수 있어요."]]},
			"web:cafe", "web:tradein"], "bookmarks": ["web:cafe"], "draft_query": "창가 자리 있는 카페", "days": [
			{"day": "12월 27일", "date_parts": {"month": 12, "day": 27}, "entries": [
				{"id": "web:cafe", "time": "18:50", "title": "성미산로 24시 카페", "hits": [
					["성미산로 근처, 밤새 여는 카페 3곳", "창가 자리와 콘센트가 있는 곳을 모았습니다. 두 곳은 큰길이 내려다보이는 2층입니다."],
					["새벽에 혼자 있어도 괜찮은 자리", "주문은 한 번만 해도 됩니다. 새벽 다섯 시에 한 시간 청소합니다."]]},
			]},
			{"day": "12월 26일", "date_parts": {"month": 12, "day": 26}, "entries": [
				{"id": "web:tradein", "time": "14:40", "title": "중고폰 보상판매 취소 방문수령", "hits": [
					["보상판매를 취소하려면", "검수가 끝나기 전이면 취소할 수 있습니다. 신분증을 가지고 접수한 매장에 오시면 쓰던 폰을 돌려받습니다."],
					["돌려받은 폰을 바로 쓸 수 있나요", "초기화하지 않았다면 그대로 켜집니다. 선불 유심을 꽂으면 새 번호로 바로 쓸 수 있습니다."]]},
			]},
			{"day": "12월 25일", "date_parts": {"month": 12, "day": 25}, "entries": [
				{"id": "web:report", "time": "02:34", "title": "빈집 무단침입 불법촬영 제보", "hits": [
					["들어가서 찍은 증거도 증거가 되나요", "상황에 따라 다릅니다. 다만 들어간 사실은 따로 조사를 받습니다."],
					["익명으로 제보할 수 있나요", "가능합니다. 하지만 현장을 본 사람이 누구인지는 결국 묻게 됩니다."]]},
				{"id": "web:trespass", "time": "02:26", "title": "주거침입 초범 처벌", "hits": [
					["문이 열려 있어도 주거침입인가요", "번호를 알고 있었더라도, 사는 사람의 허락이 없었다면 해당할 수 있습니다."],
					["훔친 것이 없어도 처벌받나요", "들어간 것만으로도 문제가 됩니다. 이유가 있었다면 그 이유를 남겨 두라고 합니다."]]},
			]},
			{"day": "12월 24일", "date_parts": {"month": 12, "day": 24}, "entries": [
				{"id": "web:infrared", "time": "20:19", "title": "적외선 카메라 스마트폰 확인", "hits": [
					["어두운 방에서 폰 카메라로 비춰 보세요", "사람 눈에는 보이지 않는 빛이 화면에는 보랏빛 점으로 나타나기도 합니다."],
					["불을 켜면 왜 안 보이나요", "주변이 밝으면 그 빛은 묻힙니다. 밝은 동안에는 빛을 내지 않는 제품도 있습니다."]]},
				{"id": "web:socket", "time": "20:14", "title": "콘센트형 몰래카메라 구별법", "hits": [
					["충전기처럼 생겼는데 구멍이 하나 더 있다면", "USB 구멍 옆의 작은 점을 보세요. 직접 산 적 없는 어댑터라면 뽑기 전에 사진부터 남기세요."],
					["뽑으면 상대가 아나요", "연결이 끊기면 알림이 가는 제품이 있습니다."]]},
			]},
		]},
		"clock": {"title": "시계", "alarms": [
			{"half": "오전", "time": "6:30", "time_minutes": 390, "name": "창밖 확인", "when": "12월 28일", "on": true},
			{"half": "오전", "time": "9:30", "time_minutes": 570, "name": "작업실", "when": "월~금", "on": false},
			{"half": "오후", "time": "8:00", "time_minutes": 480, "name": "센터 마감 전", "when": "12월 26일", "on": false},
			{"half": "오후", "time": "11:00", "time_minutes": 660, "name": "문단속", "when": "매일", "on": false},
		], "footer": "켜 둔 알람은 12월 28일 오전 6:30, 창밖 확인입니다.\n마지막으로 끈 알람은 12월 26일 오후 8:00, 센터 마감 전입니다."},
		"feed": {"title": "피드", "name": "망원 문패 작업실", "short": "문패", "about": "작은 황동과 나무로 집의 이름을 만듭니다.\n주문 제작 · 마포구 망원동", "posts": [
			{"id": "post:plate302", "title": "302호 문패 게시물", "scene": "nameplate_302", "when": "12월 16일 16:40", "text": "성미산로 302호 마감. 새 입주자분 잘 지내시길.", "comments": [["강윤재", "서윤 씨 이번 문패도 깔끔하네요. 내일 제가 문에 예쁘게 달아 놓을게요 :)", "12월 16일 17:05"]]},
			{"id": "post:numbers", "title": "성산동 문패 게시물", "scene": "nameplate_walnut", "when": "12월 12일 15:12", "text": "성산동 현장. 이번 달은 전부 호수만 새기는 주문이다.", "comments": [["강윤재", "번호만 있는 게 오래 봐도 질리질 않아요. 고생하셨어요!", "12월 12일 15:40"]]},
			{"id": "post:pair", "title": "망원동 문패 게시물", "scene": "nameplate_pair", "when": "12월 8일 14:20", "text": "망원동 두 곳 완료. 작업실 옆 동네라 걸어서 전해 드렸다.", "comments": []},
		]},
		"voice": {"title": "음성 메모", "footer": "", "memos": [
			{"id": "voice:room", "title": "새로운 녹음 2", "when": "12월 25일 01:13", "seconds": 9, "sound": "memo_breath", "lines": [[0.3, "(가쁜 숨소리. 냉장고 도는 소리.)"], [3.0, "…있다. 진짜 있어."], [6.2, "(옷이 스치는 소리.)"]]},
			{"id": "voice:plate", "title": "302 문패 확인", "when": "12월 16일 15:10", "seconds": 14, "sound": "memo_plate", "lines": [[0.2, "(사포질하는 소리. 문이 열린다.)"], [4.5, "윤재: 서윤 씨, 커피 두고 갈게요. 내일 성미산로 마감 들어가요."], [11.0, "(문이 닫힌다. 사포 소리는 다시 나지 않는다.)"]]},
			{"id": "voice:rain", "title": "빗소리", "when": "12월 9일 21:40", "seconds": 18, "sound": "memo_rain", "lines": [[0.3, "(창틀에 떨어지는 빗소리.)"]]},
		]},
	}


	if edition == "jp":
		_load_japanese_pilot()


func _load_japanese_pilot() -> void:
	_jp = JSON.parse_string(FileAccess.get_file_as_string("res://data/story/jp/addressee.json"))
	japanese_flow = JSON.parse_string(FileAccess.get_file_as_string("res://data/story/jp/addressee_flow.json"))
	edition_id = "jp"
	locale_id = "ja"
	photo_assets = _jp["assets"]
	plate["at"] = Rect2(290, 395, 225, 54)
	plate["photo_size"] = Vector2(864, 1152)
	portraits[_jp["people"]["yunjae"]] = "jp_c1_kuroda_technician"
	title = _jp["title"]
	owner = _jp["owner"]
	owner_short = _jp["owner_short"]
	portraits[owner_short] = "jp_c1_mio_workshop"
	age = _jp["age"]
	birthday = _jp["birthday"]
	medical_memo = _jp["medical_memo"]
	emergency_name = _jp["emergency_name"]
	emergency_detail = _jp["emergency_detail"]
	passcode_hint = "ロック画面の「緊急」からメディカルIDを開いてください。誕生日を月、日の順に4桁で入力します。"
	weather.merge({"place": "杉並区", "sky": "雨のち曇り", "range": "最高6°　最低−1°",
		"note": "22時50分ごろに雨はやみました。明け方に一時、小雨が降る見込みです。"}, true)
	camera.merge({"title": "今いる部屋", "caption": "今いる部屋を撮影した。どこかで見た構図。"}, true)
	camera["dark"].merge({"title": "明かりを消した部屋", "caption": "照明を消して撮った。コンセントに紫の点が光っている。"}, true)
	camera["morning"].merge({"title": "玄関", "caption": "今撮った玄関。鍵はまだかかっている。"}, true)
	strangers = [_jp["people"]["unknown"], emergency_name]
	first_text = pilot_text("first_contact", FIRST_CONTACT)
	mail_home = "手紙"
	mail_sealed = "暗証番号で保護された手紙"
	mail_prompt = "この手紙はロックされています。\n4桁の暗証番号を入力してください。"
	cloud_question = "初めてこの住所に滞在した日の月と日"
	cloud_wait = "12月28日 06:40にバックアップが復元されます。"
	for code in decoys["mail"]:
		decoys["mail"][code] = "ヒント\nあの部屋に着いた時刻の時と分。"
	for code in decoys["cloud"]:
		decoys["cloud"][code] = "初めてこの住所に滞在した日の月と日。"
	for i in prologue.size():
		prologue[i].merge(_jp["prologue"][i], true)
	prologue[3]["scene"] = "jp_c1_alley_window"
	prologue[4]["scene"] = "jp_c1_door_302"
	people[0]["scene"] = "jp_c1_mio_workshop"
	people[1]["scene"] = "jp_c1_kuroda_technician"
	caller = _jp["people"]["yunjae"]
	call_lines.assign(_jp["first_call"])
	followup.merge(_jp["call_followup"], true)
	morning_messages[1]["text"] = pilot_text("morning_lit", MORNING_LIT)
	morning_messages[2]["text"] = "朝になった。まだ明かりは点いてるな。"
	morning_notices[0].merge({"title": "共有アルバム", "body": "新しい写真が1枚追加されました。"}, true)
	var overnight := PackedStringArray()
	for transaction: Dictionary in japanese_flow["bank"]["transactions"]:
		if transaction.get("morning", false):
			overnight.append(_jp_bank_line(transaction))
		elif transaction.get("id") == "bank:share":
			pockets["bank"]["records"]["bank:share"] = {"app": "メッセージ", "title": "黒田からのお弁当代", "record": _jp_bank_line(transaction)}
	morning_messages[0]["text"] = "［空見銀行］夜間のご利用明細\n" + "\n".join(overnight)
	pockets["bank"]["records"]["bank:cafe"] = {"app": "メッセージ", "title": "喫茶 二十四時の支払い", "record": "\n".join(overnight)}
	for contact: Dictionary in contacts:
		if contact.has("thread"):
			contact["name"] = _jp["people"][contact["thread"]]
		if contact.get("record_id") == "c1_ev_contact_yunjae":
			contact.merge({"org": "高円寺工房", "memo": "壁紙と電気工事を担当。現場の仕上げも一緒に行う。"}, true)
	contacts[2].merge({"name": "大野 遥", "org": "友人", "memo": "中学からの友人。電話より会って話すのが好き。"}, true)
	contacts[3].merge({"name": "神田真鍮店", "org": "取引先", "memo": "真鍮板と紙やすりを注文。木曜の午後が締め切り。"}, true)
	contacts[4].merge({"name": "工房長", "org": "高円寺工房", "memo": "共用メールとパソコンを管理。材料費の精算を共有。"}, true)
	contacts_footer = "連絡先5件・着信拒否の登録なし"
	map["status"] = "位置情報を共有している相手はいません"
	var map_labels := ["高円寺", "新宿", "阿佐ヶ谷", "高円寺南", "善福寺川", "高円寺南二丁目"]
	for i in map_labels.size():
		map["names"][i][0] = map_labels[i]
	epilogue.merge(_jp["epilogue"], true)
	for i in people.size():
		var copy: Dictionary = japanese_flow["people"][i].duplicate()
		var later: Array = copy.get("later", [])
		copy.erase("later")
		people[i].merge(copy, true)
		for j in later.size():
			people[i]["later"][j].merge(later[j], true)
	for phase in inquiry:
		for step: Dictionary in inquiry[phase]["steps"]:
			var copy: Dictionary = japanese_flow["inquiry"][step["step_id"]]
			var choices: Dictionary = copy["choices"]
			for choice: Dictionary in step["choices"]:
				var choice_key := str(choice["choice_id"]).trim_prefix(step["step_id"] + "_opt_")
				choice.merge(choices[choice_key], true)
			for key in copy:
				if key != "choices":
					step[key] = copy[key]
	for phase in moments:
		var moment: Dictionary = moments[phase]
		var copy: Dictionary = japanese_flow["moments"][phase]
		moment["question"] = copy["question"]
		for reply: Dictionary in moment["replies"]:
			reply.merge(copy["replies"][reply["choice_id"]], true)
	var apps: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lifestyle/jp/addressee.json"))["lifestyleApps"]
	for app: Dictionary in apps.values():
		app["locale_id"] = locale_id
	var feed: Dictionary = apps["feed"]
	for post: Dictionary in feed["posts"]:
		post["when"] = LifeApp.display_date_time(post, false, locale_id)
		post["comments"] = post["comments"].map(func(comment: Dictionary) -> Array:
			return [comment["author"], comment["text"], LifeApp.display_date_time(comment, false, locale_id)])
	for event: Dictionary in feed["activity"]:
		event["when"] = LifeApp.display_date_time(event, false, locale_id)
	pockets.merge(apps, true)
	life = _pilot_records("photos", life)
	life[0].merge({"scene": "jp_c1_mio_workshop", "title": "工房の作業台",
		"place": "高円寺工房", "caption": "真鍮の表札を彫る美緒。作業台に金属の粉が散っている。"}, true)
	pockets["calendar"] = japanese_flow["calendar"].duplicate(true)
	pockets["bank"].merge({"brand": "空見銀行", "title": "銀行", "login": "林＊緒", "currencyCode": "JPY"}, true)
	var news: Dictionary = pockets["news"]
	news.merge({"title": "ニュース",
		"luck": {"year": "2001年生まれ", "text": "預けた物は持ち主の手へ。振り返らずに歩いて。立ち止まった場所で、明かりを一つ見届けよう。", "extra": "吉色：真鍮色　急な約束は控えて"},
		"luck_morning": {"year": "2001年生まれ", "text": "一晩待った答えは言葉より先に来ます。話しそびれたことは、隠すより伝えて。", "extra": "吉色：朝の空色　空腹に注意"},
		"draft": {"article": "news:camera", "text": "もし最初に気づいた人が私だったら、どうすればいいですか。知らせたいけど、あの家の人の名前が分からなくて。私が知っているのは", "when": "12月25日 02:41 に入力を中断"}}, true)
	for article: Dictionary in news["articles"]:
		article.merge(japanese_flow["news"][article["id"]], true)
	for id in news["records"]:
		var article: Dictionary = japanese_flow["news"][id]
		news["records"][id] = {"title": article["title"], "record": article["body"]}
	pockets["health"].merge({"title": "ヘルスケア",
		"stats": [["歩数", "9,204"], ["睡眠", "1時間40分"], ["平均睡眠", "今週3時間"]],
		"rows": [["12月25日", "1時9分から46分間で61歩"], ["今週", "就寝はいずれも4時以降"]],
		"footer": "12月25日未明、同じ建物で46分間ほとんど動かなかった。"}, true)
	pockets["health"]["chart"]["title"] = "12月25日・時間別の歩数"
	pockets["health"]["chart"]["unit"] = "歩"
	pockets["health"]["charts"][0].merge({"title": "睡眠時間", "labels": ["最近の記録", "今週の平均"], "unit": "分"}, true)
	pockets["browser"]["open_tabs"][0] = {"title": "充電器のランプが夜だけ気になります", "hits": [["暮らしの質問", "部屋を暗くすると、小さな表示灯が目立つことがあります。"]]}
	pockets["browser"]["draft_query"] = "窓際の席がある喫茶店"
	for day: Dictionary in pockets["browser"]["days"]:
		day["day"] = LifeApp.display_date(day["date_parts"], false, locale_id)
		for entry: Dictionary in day["entries"]:
			entry.merge(japanese_flow["browser"].get(entry["id"], {}), true)
	for memo: Dictionary in pockets["voice"]["memos"]:
		var copy: Dictionary = japanese_flow["voice"][memo["id"]]
		memo["title"] = copy["title"]
		for i in memo["lines"].size():
			memo["lines"][i][1] = copy["captions"][i]


func pilot_text(key: String, fallback: String) -> String:
	return japanese_flow.get("variants", {}).get(key, _jp.get("variants", {}).get(key, fallback))


func photo_ink(scene: String) -> Array:
	match scene:
		"paper":
			return _jp.get("memo_ink", [])
		"jp_c1_mio_workshop":
			return [_jp["workshop_sign"]]
	return []


func table_followup(accepted: bool) -> Dictionary:
	var reply := ASK_TABLE if accepted else ASK_PLACE
	return reply.merged(_jp.get("call_choices", {}).get(reply["choice_id"], {}), true)


func _pilot_records(section: String, items: Array, prefix := "") -> Array:
	var patches: Dictionary = _jp.get(section, {}).merged(japanese_flow.get(section, {}))
	var metadata: Dictionary = japanese_flow.get("metadata", {}).get(section, {})
	if patches.is_empty():
		return items
	for item: Dictionary in items:
		item.merge(patches.get(prefix + item["id"], {}), true)
		item.merge(metadata.get(item["id"], {}), true)
		if item.has("date_parts") and section in ["notes", "places", "photos"]:
			item["taken" if section == "photos" else "when"] = LifeApp.display_date_time(item, false, locale_id)
		if section == "photos":
			if item.has("camera"):
				item["camera"] = "モデル12"
			if item.has("left"):
				item["left"] = "27日"
	return items


func new_run() -> CaseRuntime:
	return AddresseeRun.new()


func new_story() -> StoryDirector:
	return AddresseeStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "윤재", "body": "서윤아 전화 좀 받아. 지금 어디야?", "thread": "yunjae", "time": "23:16"},
		{"app": "phone", "title": "윤재", "body": "부재중 전화 (3)", "time": "23:16"},
		{"app": "messages", "title": "알 수 없음", "body": CABLE_TEXT, "thread": "unknown", "time": "22:54"},
	]


## One text for every entry of the bank pocket, as banks send them. What was paid between 23:00 and 07:00
## comes together at seven, so the café of this night is not known before the morning.
func bank_texts() -> Array:
	if edition_id == "jp":
		var texts: Array = [{"from": "them", "text": "［空見銀行］夜間のご利用通知を設定しました。23時から翌朝7時までの明細は、朝7時にまとめてお知らせします。", "day": 2, "time": "10:12"}]
		for transaction: Dictionary in japanese_flow["bank"]["transactions"]:
			if transaction.get("morning", false):
				continue
			var sent := {"from": "them", "text": "［空見銀行］\n" + _jp_bank_line(transaction),
				"day": transaction["day"], "time": LifeApp.display_time(transaction["minutes"])}
			if transaction.has("id"):
				sent["record"] = transaction["id"]
			texts.append(sent)
		for line: Dictionary in texts:
			StoryClock.fill_sort_minutes(line, clock[0])
		return texts
	var texts: Array = [{"from": "them", "text": "[Web발신]\n[%s] 야간 알림 모아 받기를 신청하셨습니다.\n23시부터 7시까지의 이용 내역은 아침 7시에 한 번에 보내 드립니다." % BANK, "time": "10:12", "day": 2}]
	var days: Array = pockets["bank"]["days"].duplicate()
	days.reverse()
	for day in days:
		var date: int = day["date_parts"]["day"]
		var entries: Array = day["entries"].filter(func(entry: Dictionary) -> bool: return not entry.has("morning"))
		entries.reverse()
		var night := PackedStringArray()
		for entry in entries:
			if str(entry["time"]) < "07:00":
				night.append("12/%d %s %s\n%s%s" % [date, entry["time"], entry["title"], LifeApp.won(absi(entry["amount"])), " 승인 취소" if entry["amount"] > 0 else ""])
		if not night.is_empty():
			texts.append({"from": "them", "text": NIGHT_TEXT % "\n".join(night), "time": "7:00", "day": date})
		for entry in entries:
			if str(entry["time"]) < "07:00":
				continue
			var message := {"from": "them", "text": _bank_text(entry, date), "time": entry["time"], "day": date}
			if entry.has("id"):
				message["record"] = entry["id"]
			texts.append(message)
	for line: Dictionary in texts:
		StoryClock.fill_sort_minutes(line, clock[0])
	return texts


func _jp_bank_line(transaction: Dictionary) -> String:
	var label := GamePreferences.ui("apps.bank.txTypes." + str(transaction["type"]), {}, "", "ja")
	var amount := LifeApp.won(absi(int(transaction["amount"])), false, "JPY")
	var line := "12月%d日 %s　%s\n%s　%s" % [transaction["day"], LifeApp.display_time(transaction["minutes"]), transaction["merchant"], label, amount]
	var memo: String = transaction.get("memo", "")
	return line if memo.is_empty() else line + "\n" + memo


func _bank_text(entry: Dictionary, date: int) -> String:
	var amount := int(entry["amount"])
	var sum := LifeApp.won(absi(amount))
	var when := "12/%d %s" % [date, entry["time"]]
	match entry.get("transaction_type", ""):
		"purchase":
			return "[Web발신]\n%s 체크 승인\n한*윤님\n%s\n%s\n%s" % [BANK, sum, when, entry["title"]]
		"cancel":
			return "[Web발신]\n%s 체크 취소\n한*윤님\n%s\n%s\n%s" % [BANK, sum, when, entry["title"]]
	var memo := "" if entry["memo"] == "" else "\n메모: " + str(entry["memo"])
	return "[Web발신]\n[%s] %s\n%s %s\n%s%s" % [BANK, when, "입금" if amount > 0 else "출금", sum, entry["title"], memo]


func threads() -> Array:
	var texts := bank_texts()
	var items := [
		{
			"id": "yunjae",
			"name": "윤재",
			"preview": "서윤아 전화 좀 받아. 지금 어디야?",
			"time": "23:16",
			"unread": true,
			"messages": [
				{"from": "them", "text": "공용 컴퓨터, 네가 켜 놨지? 폴더도 하나 열려 있던데.", "time": "19:20", "day": 24},
				{"from": "me", "text": "무슨 폴더?", "time": "19:41", "day": 24},
				{"from": "them", "text": "아니야. 현장 사진이라 지저분해서.", "time": "19:42", "day": 24},
				{"from": "them", "text": "아까 한 얘기, 오해야. 네 폰에 있는 거 잠깐만 보여 줘. 보고 풀자.", "time": "21:04"},
				{"from": "me", "text": "폰은 벌써 보낼 데를 정했어.", "time": "21:11"},
				{"from": "them", "text": "어디. 설마 경찰이야?", "time": "21:12"},
				{"from": "me", "text": "아니. 제일 먼저 알아야 하는 사람한테.", "time": "21:18"},
				{"from": "them", "text": "너 요즘 잠도 못 자잖아. 걱정돼서 그래.", "time": "21:20"},
				{"from": "them", "text": "서윤아 전화 좀 받아. 지금 어디야?", "time": "23:16"},
			],
			"replies": [
				{"choice_id": "c1_reply_opt_11", "label": "누구세요?", "until": "call_handled", "answer": "강윤재라고 해요. 서윤이랑 작업실을 같이 써요. 저녁부터 연락이 안 돼서 계속 찾고 있었어요."},
				{"choice_id": "c1_reply_opt_12", "label": "서윤 씨는 어디 있어요?", "answer": "저도 몰라서 찾고 있어요. 요즘 누가 지켜보는 것 같다고 무서워했거든요. 모르는 번호로 문자가 오면 믿지 마세요.", "stays": true},
			],
		},
		{
			"id": "mom",
			"name": "엄마",
			"preview": "밥은 먹었니. 전화해.",
			"time": "19:42",
			"unread": false,
			"messages": [
				{"from": "them", "text": "새해엔 집에 올 거지?", "time": "18:10"},
				{"from": "me", "text": "이번엔 못 가. 미안. 내가 잘못한 게 하나 있어서, 그것부터 하고.", "time": "18:22"},
				{"from": "them", "text": "무슨 잘못. 엄마한테 말해.", "time": "18:25"},
				{"from": "them", "text": "밥은 먹었니. 전화해.", "time": "19:42"},
			],
			"replies": [
				{"choice_id": "c1_mom_opt_phone_found", "label": "따님 폰이 이 주소에 있습니다.", "answer": "이 주소요? 서윤이가 그런 말은 안 했어요. 지금 어디예요?", "next": [
					{"choice_id": "c1_reply_opt_13", "label": "윤재라는 분이 폰을 찾아요.", "until": "says_coming", "answer": "윤재요? 집 고치는 일 하는 그 사람이요? 서윤이가 그 사람한테 폰을 맡긴다고 한 적은 없어요.", "mom_told": true},
					{"choice_id": "c1_reply_opt_14", "label": "윤재 씨가 폰을 찾으러 온대요.", "needs": "says_coming", "answer": "윤재요? 집 고치는 일 하는 그 사람이요? 서윤이가 그 사람한테 폰을 맡긴다고 한 적은 없어요.", "mom_told": true},
				]},
			],
		},
		{
			"id": "unknown",
			"name": "알 수 없음",
			"preview": CABLE_TEXT,
			"time": "22:54",
			"unread": true,
			"messages": [
				{"from": "them", "text": "서윤아, 정말 그 문 앞에 둘 거야? 알았어. 길 건너에서 보고 있을게.", "time": "22:41"},
				{"from": "them", "text": "", "photo": 0, "time": "22:52"},
				{"from": "them", "text": "", "photo": 1, "time": "22:54"},
				{"from": "them", "text": CABLE_TEXT, "time": "22:54"},
			],
			"replies": [
				{"choice_id": "c1_reply_opt_11", "label": "누구세요?", "answer": "그건 말 못 해. 너는 서윤이가 아니지. 열흘 전에 이사 온 사람이잖아."},
				{"choice_id": "c1_reply_opt_15", "label": "잘못 보낸 것 같아요.", "answer": "주소는 맞는데. 302호."},
			],
		},
		{
			"id": "bank",
			"name": BANK,
			"service": true,
			"preview": texts.back()["text"],
			"time": texts.back()["time"],
			"day": texts.back()["day"],
			"unread": false,
			"messages": texts,
			"replies": [],
		},
	]
	if edition_id == "jp":
		for thread: Dictionary in items:
			var id: String = thread["id"]
			thread["name"] = _jp["people"][id]
			var messages: Dictionary = _jp["initial_messages"].get(id, {})
			for entry: Dictionary in thread["messages"]:
				if not entry.has("photo"):
					entry["text"] = messages.get(entry["time"], entry["text"])
			thread["preview"] = thread["messages"].back()["text"]
			_localize_replies(thread["replies"], _jp["initial_replies"].get(id, {}))
	return items


func _localize_replies(replies: Array, copy: Dictionary) -> void:
	for reply: Dictionary in replies:
		reply.merge(copy.get(reply["choice_id"], {}), true)
		if reply.has("next"):
			_localize_replies(reply["next"], copy)


func photos() -> Array:
	return _pilot_records("photos", [
		{"id": "p1", "title": "창밖", "scene": "window", "tone": Color(0.16, 0.22, 0.34), "taken": "12월 27일 22:48", "place": "마포구 성미산로", "file": "IMG_1842.JPG", "caption": "길 건너에서 본 건물. 302호 창에만 불이 켜져 있다."},
		{"id": "p4", "title": "메모 사진", "scene": "paper", "tone": Color(0.42, 0.36, 0.28), "taken": "12월 26일 18:05", "place": "위치 없음", "file": "IMG_1830.JPG", "caption": "전원을 끄지 말라는 손글씨. 긴급 연락처를 이 주소로 바꿔 두었다는 문장."},
		{"id": "p5", "title": "버스 창", "scene": "bus", "tone": Color(0.18, 0.28, 0.32), "taken": "12월 26일 23:14", "place": "마포구", "file": "IMG_1831.JPG", "caption": "마포 쪽 버스. 쓰던 폰을 찾아 돌아오는 길. 창 아래쪽에 어두운 패딩이 흐리게 비친다."},
		{"id": "p6", "title": "빈 방", "scene": "room_empty", "tone": Color(0.24, 0.22, 0.28), "taken": "12월 25일 01:09", "place": "위치 없음", "file": "IMG_1804.JPG", "caption": "스탠드 하나만 켜진 빈 방. 침대 옆 콘센트에 검은 어댑터가 꽂혀 있고, 스탠드 선이 거기로 이어진다."},
	])


## Sent by the unknown number. The first was taken in the minute this phone reached the door,
## and the cable is tangled in one and coiled in the other, so whoever took them also handled the phone.
func received_photos() -> Array:
	return _pilot_records("photos", [
		{"id": "p2", "title": "문 앞", "scene": "door", "taken": "12월 27일 22:51", "place": "성미산로 12", "file": "IMG_0417.JPG", "camera": "모델 12", "caption": "302호 문 앞에 놓인 이 폰. 충전선이 엉켜 있다. 찍은 건 다른 폰이다."},
		{"id": "p3", "title": "케이블", "scene": "cable", "taken": "12월 27일 22:53", "place": "성미산로 12", "file": "IMG_0418.JPG", "camera": "모델 12", "caption": "2분 뒤. 엉켜 있던 충전선이 가지런히 감겨 있다."},
	])


func deleted_photos() -> Array:
	return _pilot_records("photos", [
		{"id": "d1", "title": "안에서", "scene": "inside", "taken": "12월 25일 01:14", "place": "위치 없음", "file": "IMG_1805.JPG", "left": "27일", "caption": "현관 안쪽에서 문을 보고 찍었다. 회색 문과 타일, 흩어진 슬리퍼가 당신의 현관과 같다."},
	])


func notes() -> Array:
	return _pilot_records("notes", [
		{
			"id": "n1",
			"title": "보내기 전에",
			"when": "12월 27일 21:40", "month": 12, "day": 27,
			"locked": false,
			"body": "전원을 끄지 말 것.\n긴급 연락처를 이 주소로 바꿔 두었다. 이름은 모른다.\n내가 전화를 받지 않으면, 그 사람이 먼저 열어 볼 것이다.",
		},
		{
			"id": "n2",
			"title": "잠긴 메모",
			"when": "12월 27일 22:35", "month": 12, "day": 27,
			"locked": true,
			"body": "윤재에게는 말하지 말 것.\n302호의 불은 내가 켜 두고 나왔다.\n\n그 사람은 불이 켜진 집에는 들어가지 않는다.\n사람이 있다는 뜻이니까.",
		},
		{
			"id": "folder",
			"title": "주소 폴더",
			"when": "12월 24일 19:05", "month": 12, "day": 24,
			"locked": false,
			"body": "작업실 공용 컴퓨터에 폴더가 네 개 있다.\n이름이 전부 주소다. 망원 둘, 성산 하나, 성미산로 12-302.\n\n302 폴더는 12월 17일에 만들어졌다. 안에는 영상과 메모 파일이 있다. 같은 방이 같은 각도로 몇 시간씩.\n침대 옆 벽, 무릎보다 조금 높은 데서 찍고 있다.\n\n메모는 전부 한 줄이다. \"스탠드 옮김\". \"오늘은 11시에 불 끔\".\n이름은 없고 호수만 적혀 있다.\n\n네 곳 다 내가 문패를 만든 집이다.\n호수는 전부 외우는데, 사는 사람 이름은 하나도 모른다. 그 사람들도 이걸 모른다.",
		},
		{
			"id": "n3",
			"title": "장보기",
			"when": "12월 26일 17:20", "month": 12, "day": 26,
			"locked": false,
			"body": "우유\n건전지\n충전 케이블 하나 더",
		},
		{
			"id": "blank",
			"title": "새로운 메모",
			"when": "12월 26일 11:20", "month": 12, "day": 26,
			"locked": false,
			"body": "안녕하세요. 문패 만든 사람인데요\n\n안녕하세요, 놀라지 마세요.\n(이러면 놀란다)\n\n저는 그 집 문패를 만들었습니다. 불을 켜 두는 게\n\n이름을 몰라서 뭐라고 부를지 모르겠다\n\n안녕하세요. 저는",
		},
		{
			"id": "money",
			"title": "12월에 쓴 돈",
			"when": "12월 26일 21:30", "month": 12, "day": 26,
			"locked": false,
			"body": "이름 새기는 조각기까지 112만 / 180만.\n\n4일 떡볶이. 오늘은 윤재 씨가 냈다. 이런 날도 있네.\n10일 황동은 손이 닿을수록 밝아진다. 비싸도 이게 맞다.\n22일 귤, 우유. 사장님이 귤 두 개를 더 넣어 주셨다.\n24일 문패 네 점 값. 네 집 다 숫자만 새겼다. 숫자는 이름보다 금방 끝난다.\n26일 한 번 준 걸 도로 달라고 하니 직원이 두 번 물어봤다. 조각기 통장은 다시 채우면 된다.",
		},
		{
			"id": "habit",
			"title": "고칠 말버릇",
			"when": "12월 19일 23:52", "month": 12, "day": 19,
			"locked": false,
			"body": "괜찮아요: 안 괜찮을 때 제일 많이 함\n다음에요: 다음이 없음\n그것부터 하고: 엄마가 세어 봤는데 하루에 열한 번\n\n오늘은 '괜찮아요' 여섯 번.\n'그것부터 하고'는 세다가 잊어버림.",
		},
		{
			"id": "names",
			"title": "이름 모르는 분들",
			"when": "12월 14일 22:10", "month": 12, "day": 14,
			"locked": false,
			"body": "망원 201호. 현관에 아이 자전거. 종이 조금 비뚤다.\n망원 402호. 화분이 세 개였는데 네 개가 됐다.\n성산 204호. 문패를 받고 숫자가 웃는 것 같다고 했다.\n성미산로 302호. 아직 이사 전. 어떤 분일까.\n\n주문서에는 호수만 있어서 이렇게라도 적어 둔다.\n언젠가 이름을 물어볼 것.",
		},
	], "note:")


func calls() -> Array:
	return [
		{"name": "윤재", "person_id": "yunjae", "kind": "missed", "time": "23:16", "day": 27, "count": 3},
		{"name": "알 수 없음", "person_id": "unknown", "kind": "missed", "time": "22:58", "day": 27, "count": 1},
		{"name": "엄마", "person_id": "mom", "kind": "missed", "time": "19:40", "day": 27, "count": 1},
		{"name": "윤재", "person_id": "yunjae", "kind": "outgoing", "time": "20:57", "day": 26, "count": 1},
	]


func places() -> Array:
	return _pilot_records("places", [
		{
			"id": "studio",
			"name": "망원 작업실",
			"when": "12월 26일 18:02",
			"detail": "윤재와 같이 쓰는 작업실. 메모 사진과 가까운 시각이다.",
			"x": 0.22,
			"y": 0.72,
		},
		{
			"id": "hapjeong",
			"name": "합정",
			"when": "12월 27일 21:08",
			"detail": "윤재에게 답장하기 직전. 오늘 밤의 이동이 여기서 시작된다.",
			"x": 0.30,
			"y": 0.28,
		},
		{
			"id": "window",
			"name": "성미산로 맞은편",
			"when": "12월 27일 22:46",
			"detail": "길 건너편에서 4분 머물렀다. 창밖 사진과 같은 시각이다.",
			"x": 0.610,
			"y": 0.546,
		},
		{
			"id": "last",
			"name": "성미산로 12",
			"when": "12월 27일 22:51",
			"detail": "이 폰이 302호 문 앞에 도착한 시각. 이 뒤로 위치 서비스가 끊겼다. 이 폰의 위치를 공유받는 사람은 없다.",
			"x": 0.648,
			"y": 0.564,
		},
		{
			"id": "night",
			"name": "성미산로 12, 3층",
			"when": "12월 25일 01:09",
			"detail": "46분 머물렀다. 이 주소에 남은 가장 오래된 기록이다.",
			"x": 0.655,
			"y": 0.580,
		},
	])


func mails() -> Array:
	var items := _pilot_records("mails", [
		{
			"id": "trade",
			"from": "중고폰 보상센터",
			"subject": "보상 판매 취소 안내",
			"time": "12월 26일 20:31", "sort_minutes": 591631,
			"locked": false,
			"body": "한서윤 님, 신청하신 보상 판매가 취소되었습니다.\n\n기종: 모델 12\n상태: 기기 반환 완료 (12월 26일 방문 수령)\n\n초기화하지 않은 기기는 그대로 다시 쓰실 수 있습니다.",
		},
		{
			"id": "parcel",
			"from": "한빛택배",
			"subject": "배송 완료",
			"time": "12월 3일 16:20", "sort_minutes": 558260,
			"locked": false,
			"body": "망원 작업실 앞으로 상자가 도착했습니다.\n작업실 공용 메일로 함께 안내드립니다.\n\n받는 분: 강윤재\n품목: 콘센트형 어댑터 (녹화 기능) 5개",
		},
		{
			"id": "buyer",
			"from": "중고마켓 알림",
			"subject": "Re: 어댑터 1개만 살 수 있나요",
			"time": "12월 4일 11:20", "sort_minutes": 559400,
			"locked": false,
			"body": "작업실 공용 계정으로 올린 글에 새 답장이 왔습니다.\n\n네, 남은 1개 말씀하신 금액으로 살께요.\n제가 직접 못 가서 그러는데, 퀵으로 중화동 문가영 씨 문 앞에만 두면 되요. 벨 누르지 말고 충전기 사은품처럼 놔두시면 되요.\n입금했습니다.",
		},
		{
			"id": "refund",
			"from": "강윤재",
			"to": "실장님, 참조 망원 작업실",
			"subject": "Re: 성미산로 자재비 정산 건",
			"time": "12월 16일 17:42", "sort_minutes": 577062,
			"locked": false,
			"body": "실장님, 이번 달 현장 네 곳 침대 옆 콘센트 교체비는 청구서에서 뺐습니다. 제 걸로 서비스해 드렸어요.\n\n제가 손댄 집은 새 사람이 들어오고 나서도 잘 쓰는지 한동안 봐야 마음이 놓여서요. 신경 안 쓰셔도 됩니다.\n\n302호는 내일까지 깔끔하게 끝내 놓겠습니다. 작업실 공용 메일에도 같이 남겨 둡니다.\n\n윤재 드림",
		},
		{
			"id": "quick",
			"from": "한빛퀵",
			"subject": "접수 확인",
			"time": "12월 4일 13:47", "sort_minutes": 559547,
			"locked": false,
			"body": "망원 작업실에서 보내신 물품이 접수되었습니다.\n작업실 공용 메일로 함께 안내드립니다.\n\n보내는 분: 강윤재\n받는 곳: 중랑구 중화동, 문가영 님\n품목: 충전 어댑터 1개\n요청: 벨은 누르지 말고 문 앞에 두어 주세요.",
		},
		{
			"id": "keep",
			"from": "서윤",
			"subject": "임시 보관",
			"time": "12월 26일 18:11", "sort_minutes": 591491,
			"locked": false,
			"body": "편지함은 그 방에 도착한 시각으로 잠가 두었다.\n사진은 위치를 남기지 않았다. 지도는 지우지 못했다.",
		},
		{
			"id": "studio",
			"from": "망원 작업실",
			"subject": "12월 현장 정리",
			"time": "12월 18일 11:04", "sort_minutes": 579544,
			"locked": false,
			"body": "이번 달에 마감한 집입니다. 도배와 전기는 윤재 씨가, 문패는 서윤 씨가 맡았습니다.\n\n망원동 2곳\n성산동 1곳\n성미산로 12, 302호 (17일 입주 전 마감)\n\n도어락 초기 번호는 입주하신 분이 직접 바꾸시도록 안내해 주세요.",
		},
		{
			"id": "draft",
			"to": "이 주소의 거주자",
			"from": "임시 보관",
			"subject": "이 주소의 거주자에게",
			"time": "12월 27일 22:30", "sort_minutes": 593190,
			"locked": true,
			"body": "이 주소의 거주자에게.\n\n이름을 몰라서 이렇게 씁니다.\n문에 붙은 302라는 문패는 제가 만들었습니다. 그 안에 누가 사는지는 모릅니다.\n\n폰을 끄지 말아 주세요. 이 안의 기록이 그 사람이 가진 것보다 먼저, 당신에게 있어야 합니다.\n\n나는 그 집에 들어간 적이 없습니다. 창만 봤습니다.\n윤재에게는 말하지 마세요. 그는 폰을 찾으러 왔다고 할 겁니다.\n\n문을 열지 마세요. 그리고 불이 켜져 있던 방을, 한 번만 다시 봐 주세요.",
		},
	], "mail:")
	if edition_id == "jp":
		for item: Dictionary in items:
			item["time"] = LifeApp.display_date_time(item, false, locale_id)
	return items


func cloud_files() -> Array:
	return _pilot_records("cloud", [
		{
			"id": "note",
			"size": "텍스트 · 1KB",
			"title": "백업 메모",
			"locked": false,
			"body": "위치 기록은 지우지 말 것.\n보안 질문은 이 주소에 처음 머문 날이다.\n월과 일, 네 자리.",
		},
		{
			"id": "places",
			"size": "텍스트 · 4KB",
			"title": "위치 기록 사본",
			"locked": false,
			"body": "12월 25일 기록이 남아 있다.\n원본 사진은 최근 삭제된 항목으로 옮겨졌다.\n그날 일은 잠긴 백업에만 적었다.",
		},
		{
			"id": "vault",
			"size": "잠긴 백업 · 3.1MB",
			"title": "삭제된 사진",
			"locked": true,
			"photo": "inside",
			"photo_name": "IMG_1805.JPG",
			"photo_facts": "12월 25일 01:14\n원본에서 삭제됨",
			"body": "복구된 기록\n\n12월 25일 01:09. 성미산로 12, 302호.\n영상 속 방이 정말 있는지 보려고 갔다. 도어락은 초기 번호 그대로였다.\n나는 들어갔다.\n\n벽에 어댑터가 있었다. 뽑으면 그 사람이 안다. 그래서 그대로 두었다. 스탠드를 끄는 것도 잊었다.\n현관에 편지를 두려다 도로 가져왔다.\n\n편지에는 창만 봤다고 적었다. 들어갔다고 쓰면, 이 사람은 윤재보다 나를 먼저 신고할 것이다.\n그래서 이 사람이 스스로 찾게 한다. 나는 끝까지 보고 있을 것이다.\n\n쓰던 폰으로 내 번호에 문자를 한 통 보냈다. 혼자라고 알면 윤재는 겁내지 않는다. 밖에서 같이 보는 사람이 있는 척해야 했다.",
		},
	], "cloud:")


func morning_photo() -> Dictionary:
	var photo := {
		"id": "p7",
		"title": "아침 창밖",
		"scene": "watch",
		"taken": "12월 28일 06:40",
		"place": "마포구 성미산로",
		"file": "IMG_1850.JPG",
		"camera": "모델 12",
		"caption": "공유 앨범에 새로 올라온 사진. 302호 창은 켜져 있고, 건물 앞에 사람이 서 있다. 길 건너에서 찍었다.",
	}
	return _pilot_records("photos", [photo])[0]


## Written the night before and sent on a timer, in the same polite voice as the letter. It must not say who
## took the morning photo, because the first question of the morning asks exactly that.
func morning_mail() -> Dictionary:
	if edition_id == "jp":
		return {"id": "morning", "from": "林 美緒（予約送信）", "to": emergency_name, "subject": "朝になったら",
			"time": "12月28日 06:52", "sort_minutes": 593692, "locked": false,
			"body": "このメールが届いたなら、朝まで持ちこたえたんですね。\n\n明るくなってもドアを開けないでください。黒田さんはスマホだけでなく、壁の物も持っていくつもりです。\n\nクラウドのバックアップがそろそろ開くはずです。手紙に書けなかったことを残しました。"}
	return {
		"id": "morning",
		"from": "한서윤 (예약 발송)",
		"to": "이 주소의 거주자",
		"subject": "아침에",
		"time": "12월 28일 06:52", "sort_minutes": 593692,
		"locked": false,
		"body": "이 메일이 도착했다면, 아침까지 버티신 겁니다.\n\n날이 밝아도 문을 열지 마세요. 윤재는 폰만 가지러 오는 게 아닙니다. 벽에 있는 것도 가져가려 할 겁니다.\n\n지금쯤 클라우드의 백업도 열 수 있을 겁니다. 거기에 편지에 쓰지 못한 말을 적어 두었습니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if tid == "unknown" and run.call("proved", "morning", 0):
		return {"answer": _as_herself(item, run, again)}
	## Sending one photo too early must not block the question once both have been seen.
	if tid == "unknown" and item in ["p2", "p3"] and run.get("saw_entrance") and run.get("saw_cable") and not run.get("sender_asked"):
		return {"answer": pilot_text("sender_pair", "폰이 놓이는 걸 제일 가까이서 본 사람. 누군지는 나중에. 지금은 문이 먼저야."), "asked_sender": true}
	if again:
		return {"answer": _again(tid, run)}
	if tid == "unknown" and item in ["p2", "p3"] and not run.get("sender_asked"):
		return {"answer": pilot_text("sender_single", "한 장만 보고 뭘 안다는 거야.")}
	var said := _said(tid, item, run)
	return {"answer": said if said != "" else _brush(tid, run)}


func _again(tid: String, run: CaseRuntime) -> String:
	match tid:
		"mom":
			return pilot_text("again_mom_known", "아까 보내 주신 거 맞죠? 서윤이는 괜찮은 거죠?") if run.call("mom_knows") else pilot_text("again_mom", "아까 보내 준 거 맞지?")
		"yunjae":
			return pilot_text("again_yunjae", "아까 본 기록이네요.")
		_:
			return pilot_text("again_unknown", "이미 봤어. 다른 걸 찾아.")


func _brush(tid: String, run: CaseRuntime) -> String:
	match tid:
		"mom":
			if run.call("mom_knows"):
				return pilot_text("brush_mom_known", "저는 그런 건 봐도 잘 몰라요. 서윤이한테 무슨 일 생긴 거면 바로 경찰에 신고해 주세요. 부탁이에요.")
			return pilot_text("brush_mom", "엄마는 그런 건 봐도 잘 몰라. 너 지금 어디니. 전화 좀 받아.")
		"yunjae":
			return pilot_text("brush_yunjae", "그런 것까지 보실 필요 없어요. 폰만 탁자에 두시면 제가 조용히 가져갈게요.")
		_:
			if run.inquiry_open or run.choice_offered and not run.morning:
				return pilot_text("brush_inquiry", "그거 말고. 지금 묻는 것부터 봐.")
			if run.morning:
				return pilot_text("brush_morning", "그거 말고. 창밖 사진이랑 클라우드부터 봐.")
			return pilot_text("brush_letter", "그거 말고. 편지에 적힌 것부터 다시 봐.") if run.mail_opened else pilot_text("brush_locked", "그거 말고. 편지랑 메일, 지도부터 제대로 봐. 시간 없어.")


## A plain line, or [until, before, after]: until is the night question (0 to 3) that has to be solved first,
## so nobody gives an answer away. "morning" and "mom" wait for the morning, or for the mother to know who is writing.
func _said(tid: String, item: String, run: CaseRuntime) -> String:
	var line: Variant = _japanese_reaction(tid, item, run) if edition_id == "jp" else _lines(tid, run).get(item, "")
	if line is String:
		return line
	var ready: bool = run.morning if line[0] is String else run.call("proved", "night", line[0])
	return line[2] if ready else line[1]


func _japanese_reaction(tid: String, item: String, run: CaseRuntime) -> Variant:
	var group := "mom_informed" if tid == "mom" and run.call("mom_knows") else tid
	var extra: Dictionary = japanese_flow["reaction_variants"].get(group, {}).get(item, {})
	if not extra.is_empty():
		var ready := false
		match extra["when"]:
			"called":
				ready = run.call_accepted
			"counted":
				ready = run.already_shown("yunjae", "mail:parcel")
			"sold":
				ready = run.already_shown("yunjae", "mail:quick") or run.already_shown("yunjae", "mail:buyer")
			"found":
				ready = run.call("proved", "night", 1)
			"dark":
				ready = run.room_dark
			"solved":
				ready = run.solved("morning")
		if ready or extra.has("before"):
			return extra["after"] if ready else extra["before"]
	return japanese_flow["reactions"].get(group, {}).get(item, "")


func _lines(tid: String, run: CaseRuntime) -> Dictionary:
	match tid:
		"yunjae":
			## He says all five are in the workshop until someone shows him the one he sold.
			var sold := run.already_shown(tid, "mail:quick") or run.already_shown(tid, "mail:buyer")
			var counted := run.already_shown(tid, "mail:parcel")
			return {
				"p1": [2, "그 창은 왜 찍었대요. 서윤이가 거기 갔었어요?", "길 건너에서 찍었네요. 거기를 또 갔었구나."],
				"p2": "어라, 문 앞에 있던 거네요? 저는 그 시간에 거기 없었어요. 누가 찍은 거예요. 서윤이예요?",
				"p3": "선을 누가 가지런히 감아 뒀네요. 저는 아니에요. 옆에 누가 있었어요?",
				"p4": "전원을 끄지 말라고요? 끄고 저한테 주세요. 그게 그쪽한테도 좋아요.",
				"p5": "그날 밤 어디 다녀온 거래요. 저한테는 집이라고 했는데.",
				"me_mirror": "서윤이네요. 요즘은 이런 얼굴을 통 못 봤어요. 그래서 걱정이고요.",
				"me_cafe": "처음 보는 사진이네요. 누가 찍어 준 거래요?",
				"me_friend": "친구분이네요. 그분한테는 연락하지 마세요. 괜히 놀라요.",
				"me_mom": "어머님이시네요. 걱정하실 테니까, 어머님께는 제가 말씀드릴게요.",
				"me_yunjae": "아, 저 잘렸네요. 실장님이 찍어 주신 거예요. 이런 것도 안 지우고 갖고 있었구나.",
				"p6": [0, "어라, 서윤이가 이런 사진도 찍었어요? 남의 집 같은데, 지우시는 게 좋겠어요.", "어, 저건 302호잖아요. 서윤이가 왜 저 날 새벽에 들어가서 찍었지."],
				"d1": "현관 안쪽에서 찍었네요. 그럼 걔가 남의 집에 들어간 거잖아요. 신고할 사람은 걔예요.",
				"note:n1": "서윤이가 요즘 많이 예민해요. 괜히 이상한 말에 흔들리지 마세요.",
				"note:n2": "불을 켜 두고 나갔다고요? …그래서 켜져 있었구나.",
				"note:blank": "편지 쓰다 만 거네요. 걔가 원래 말을 끝까지 못 해요.",
				"note:habit": "맞아요, 그 말 달고 살아요. 하루 종일 들어요.",
				"note:names": "이런 걸 왜 적어 뒀대요. 남의 집 화분까지 세고. 걔가 더 이상하지 않아요?",
				"note:folder": "아, 그거 현장 마감 사진이에요. 서윤이가 오해를 크게 했네요. 그 메모는 지우세요.",
				"mail:draft": "서윤이가 그런 것까지 썼어요? 직접 만나서 설명드릴게요. 문만 열어 주세요.",
				"mail:keep": "그 방에 도착한 시각이요? 무슨 편지인데요.",
				"mail:parcel": "공구랑 같이 시킨 충전기예요. 콘센트 교체할 때 쓰는 거라. " + ("하나 판 것 말고는 다 작업실에 있어요." if sold else "다섯 개 다 작업실에 있어요."),
				"mail:quick": ("아, 다섯 개 다 있다고 했죠. 하나는 팔았어요. 깜빡했네요." if counted else "남는 거 하나 중고로 팔아서 대신 보내 준 거예요. 신경 안 쓰셔도 돼요."),
				"mail:buyer": ("아, 그 다섯 개 중에 하나는 팔았어요. 깜빡했네요." if counted else "남는 거 하나 판 거예요. 누군지는 저도 몰라요. 그쪽하고는 상관없잖아요."),
				"mail:refund": "맞아요. 제가 손댄 집은 늘 깔끔하게 마무리해 드려요. 그 방은 특히 신경 썼고요.",
				"cam:room": "방 예쁘게 정리해 두셨네요. 그 스탠드, 처음에는 반대쪽에 두셨죠.",
				"cam:room_dark": "…어두워서 잘 안 보이네요. 눈 나빠져요. 폰은 내려놓고 그대로 주무세요.",
				"mail:studio": "그 집 전기는 제가 봤죠. 그러니까 제가 가서 한번 봐 드릴게요.",
				"cloud:vault": "보세요. 들어갔다고 자기 입으로 썼네요. 나쁜 건 걔예요.",
				"cloud:note": [2, "처음 머문 날이요? 서윤이가 거기 간 적이 있어요?", "제 말이 맞죠. 걔가 거기 들어갔었다니까요."],
				"p7": "…누가 찍었어요. 서윤이 지금 어디 있어요.",
				"app:calls": "저랑 통화한 거잖아요. 그걸 왜 보내세요." if run.call_accepted else "전화를 왜 안 받으세요. 계속 보고 계시면서.",
				"place:last": "거기서 끊겼네요. …공유 표시가 없다고요? 잠깐 켜 줬다가 껐나 보죠. 그건 지금 중요한 게 아니에요.",
				"place:night": [2, "25일 새벽에 거기 46분이나 있었대요? 경찰 부르면 서윤이가 곤란해지는데.", "거봐요. 46분이나 있었네요. 경찰 부르면 서윤이가 곤란해져요."],
				"post:plate302": "제가 달아 드린 거 맞아요. 똑바로 달렸죠? 매일 보시잖아요.",
				"post:numbers": "호수만 있으면 됐죠. 누가 사는지는 살다 보면 알게 되니까.",
				"voice:room": [2, "…이거 어디서 녹음한 거래요.", "…이거까지 녹음했네요. 들어갔다니까요, 걔가."],
				"voice:plate": "그걸 녹음하고 있었어요? 저한테는 말 안 했는데.",
				"web:socket": "서윤이가 그런 걸 찾아봤어요? 요즘 예민하더라고요. 그냥 충전기예요.",
				"web:infrared": "그런 거 따라 하지 마세요. 불은 켜 두시고요. …아니, 편한 대로 하세요.",
				"web:trespass": "보세요. 자기가 뭘 했는지 아는 거예요.",
				"news:plates": "아, 그 기사 보셨어요? 제 말도 실렸죠. 사진은 쑥스러워서 저는 빠졌어요.",
				"news:window": "신문 배달하시는 분이 저를 보셨나 보네요. 위로라니, 재미있는 분이네.",
				"bank:share": "떡볶이값이네요. 제가 그 정도는 챙기는 사람이에요. 서윤이도 그날 많이 웃었어요.",
				"bank:cafe": "서윤이가 카드를 썼네요. 성미산로 어디요? 가게 이름만 알려 주세요.",
				"store:cctv": "CCTV요? …게임이네요. 그런 걸 왜 저한테 보내세요.",
				"delivery:cake": "어머니께는 제가 잘 말씀드릴게요. 걱정하시잖아요. 폰만 주세요.",
				"market:names": "이름까지 새기면 번거롭기만 하죠. 호수만 있으면 충분해요.",
				"web:report": "제보요? 그런 거 하면 제일 곤란해지는 게 서윤이예요.",
				"web:cafe": "밤새 여는 카페를 찾아봤네요. 어디로 갔는지도 나와 있어요?",
				"app:health": [2, "25일 새벽에 46분이요? 걔가 그 시간에 어디 있었대요.", "46분을 서 있었네요. 남의 집에서요."],
				"app:clock": "창밖 확인이요? 누구더러 보라고 맞춰 둔 거래요.",
				"place:window": "길 건너에 4분이나 서 있었네요. 뭘 보고 있었을까요.",
				"cloud:places": "25일 기록이 남아 있다고요? 그거, 저한테 먼저 보여 주세요.",
				"talk:unknown": "모르는 번호잖아요. 그런 문자는 믿지 마세요.",
				"talk:mom": "어머님께는 제가 말씀드릴게요. 괜히 놀라세요.",
				"web:tradein": "쓰던 폰을 찾았다고요? 그럼 지금 그 폰을 들고 있겠네요.",
			}
		"unknown":
			var letters := [2, "몇 개인지 세어 봤어? 폴더도 세어 봐.", "친절한 척하면서 네 방 벽에 그걸 꽂아 뒀어. 절대 문 열지 마."]
			var found: bool = run.call("proved", "night", 1)
			return {
				"p1": "그 창, 아직 켜져 있지.",
				"p2": "내가 찍어서 보낸 거잖아. 전원 끄지 마.",
				"p3": "내가 찍어서 보낸 거잖아. 충전선 묶어 뒀으니까, 전원 끄지 마.",
				"p4": "전원을 끄지 마. 그 메모대로.",
				"p5": "유리창에 흐리게 비친 사람. 서윤이지.",
				"me_mirror": "서윤이 얼굴이네. 그거 말고, 네 방을 봐.",
				"me_cafe": "잘 웃었네. …이 일하고는 상관없어.",
				"me_friend": "친구는 이 일하고 상관없어. 끌어들이지 마.",
				"me_mom": "그 사람 어머니는 끌어들이지 마. 걱정만 하실 거야.",
				"me_yunjae": "얼굴이 잘린 쪽을 봐. 하필 그 사람만 안 보이지.",
				"p6": "그 사진에서 찾을 건 찾았어. 이제 누가 꽂았는지야." if found else [0, "…그 사진, 그냥 넘기지 마. 어디서 본 방 같지 않아?", "침대 옆 벽을 봐. 스탠드 말고. 지금 네 방에도 있는지."],
				"d1": [3, "삭제된 것까지 열었네. …누가 들어갔는지는 나중에 따져. 지금은 문이 먼저야.", "현관 안쪽이지. 창만 봤다는 편지하고는 안 맞아."],
				"note:n1": "그 메모를 읽었구나. 끄지 마.",
				"note:n2": "그 메모는 윤재에게 보내지 마.",
				"note:blank": "하고 싶은 말은 많은데, 첫 줄을 못 썼네.",
				"note:habit": ["morning", "…그건 그냥 넘겨.", "…그런 것까지 적어 뒀었네."],
				"note:names": "이름을 모르니까 그렇게 적은 거야. 너는 아직 '어떤 분일까'네.",
				"note:folder": "네 집만이 아니야. 서윤이가 문패를 만든 집 네 곳이 다 들어 있어.",
				"mail:draft": "읽었으면 문을 열지 마.",
				"mail:keep": "편지함 암호는 그 방에 도착한 시각이야.",
				"mail:parcel": letters,
				"mail:quick": "…잠깐. 하나를 다른 데로 보냈다고? 그건 나도 못 본 메일이야. 나중에 다시 얘기해.",
				"mail:buyer": "이 말투, 윤재는 아니야. …누군지는 나도 몰라.",
				"mail:refund": [2, "한동안 봐야 마음이 놓인다고. 그 말, 두 번 읽어 봐.", letters[2]],
				"cam:room": "그래, 네 방. 그 어댑터는 아직 뽑지 마. 뽑으면 그 사람이 알아." if found else [0, "낯익지. 어디서 본 방이야?", "…네 방 맞지. 거기 벽에 네가 안 산 물건이 하나 있을 거야."],
				"cam:room_dark": "보라색 점 보이지. 지금도 보고 있어. 얼른 불부터 다시 켜." if run.room_dark else "보라색 점 보이지. 그 사진, 지우지 마.",
				"mail:trade": ["morning", "…그 메일은 지금 볼 거 아니야. 오늘 밤 일이 먼저야.", "…그 메일은 왜 봤어."],
				"mail:studio": "그 집 번호를 아는 사람이 몇 명인지 생각해 봐.",
				"cloud:note": "보안 질문은 네가 맞춰 봐. 답은 거기 안 적혀 있어.",
				"cloud:vault": "편지에는 창만 봤다고 적혀 있지. 기록은 다르고.",
				"p7": "아침 창밖. 서 있는 사람 말고, 찍은 사람도 생각해 봐.",
				"place:last": "공유받는 사람이 없지. 그럼 윤재는 네가 거기 있는 걸 어떻게 알았을까.",
				"post:plate302": "그 문패, 네 문에 달린 거야. 단 사람 이름도 거기 있지.",
				"voice:room": [3, "…1시 13분. 누구 숨소리인지는 조금 있다가 얘기해.", "그 방에서 난 소리지. 서윤이가 거기 있었다는 소리."],
				"place:night": [3, "…그 기록, 잘 갖고 있어. 누가 거기 있었는지는 조금 있다가 얘기해.", "3층에 46분. 창만 본 사람이 남길 기록은 아니지."],
				"place:window": "길 건너에서 4분. 네 창에 불이 켜진 걸 확인하고 간 거야.",
				"cloud:places": "25일. 그 날짜, 기억해 둬.",
				"app:health": [3, "…그 걸음 수는 조금 있다가 얘기해.", "46분 동안 예순한 걸음. 거의 서 있기만 한 거야."],
				"app:calls": "22시 58분에 내가 한 번 걸었지. 받으라고 한 게 아니라, 벨소리를 들으라고.",
				"web:report": [3, "제보하려고 했네. 왜 못 했는지는 조금 있다가.", "들어간 걸 말해야 하니까, 끝까지 못 한 거야."],
				"web:cafe": ["morning", "…그건 그냥 넘겨.", "밤새 네 창이 보이는 자리를 찾은 사람이 있었네."],
				"post:numbers": "다들 호수만 새겨 달라고 했대. 그래서 이름을 몰라.",
				"talk:mom": "어머니는 아무것도 모르셔. 끌어들이지 마.",
				"voice:plate": "커피 두고 간다던 날이네. 다정한 사람이었어. 다들 그렇게 알았고.",
				"web:socket": "찾아본 날짜를 봐. 폴더를 본 날이야.",
				"web:infrared": "그 방법대로 해서 찾았잖아." if found else "그 방법, 기억해 둬. 곧 필요해.",
				"web:trespass": [3, "…그걸 왜 찾아봤는지는 조금 있다가. 지금 위험한 건 윤재야.", "들킬까 봐 무서웠던 거겠지. 그래도 지금 위험한 건 윤재야."],
				"web:tradein": "…그건 왜 봤어.",
				"news:plates": "마지막으로 나오는 사람. 그 말을 자랑처럼 했네. 아무도 안 물어봤는데.",
				"news:window": "너를 본 사람이 하나 더 있었네. 네 불 보고 마음이 놓였대.",
				"bank:share": "잘 웃고, 잘 사 주는 사람이었어. 그래서 아무도 몰랐던 거야.",
				"bank:cafe": "…그 카드를 누가 긁었는지는, 네가 생각해 봐.",
				"store:cctv": "그건 그냥 게임이야. 이 일하고는 상관없어. 하던 것부터 봐.",
				"delivery:cake": "그건 윤재하고 상관없어. 지금은 네 방부터 봐.",
				"market:names": "이름을 새겨 달라는 사람도 있구나. …너는 문패에 이름이 없지.",
				"app:clock": ["morning", "…신경 쓰지 마. 아침 될 때까지 불만 켜 둬.", "너더러 밖을 보라고 맞춰 둔 알람이네. 십 분 뒤에 사진이 올라왔고."],
				"talk:yunjae": "그 사람 말을 천천히 다시 읽어 봐. 문밖에서 알 수 없는 게 섞여 있어.",
			}
		"mom":
			return _mom_told_who() if run.call("mom_knows") else _mom_unaware()
	return {}


## Once her name is out, the unknown number stops speaking of 서윤 as someone else.
func _as_herself(item: String, run: CaseRuntime, again: bool) -> String:
	var solved: bool = run.solved("morning")
	if again and not item in ["mail:quick", "mail:buyer"]:
		return pilot_text("again_herself", "그건 아까 봤어.")
	if edition_id == "jp":
		var reply: String = _japanese_reaction("herself", item, run)
		if not reply.is_empty():
			return reply
		return pilot_text("brush_herself_solved", "") if solved else pilot_text("brush_herself", "")
	var line := str({
		"p1": "두고 가기 전에 한 번 더 올려다봤어. 네 창이 켜져 있어서 다행이라고 생각했어.",
		"p2": "내려놓고 바로 찍었어. 선이 엉킨 것도 모르고.",
		"p3": "그냥 갈 수가 없어서, 선만 다시 감아 놨어.",
		"p4": "내가 쓴 거야. 꺼지면 다 끝나니까.",
		"p5": "거기 비친 거, 나야. 쓰던 폰을 찾아오던 길.",
		"me_mirror": "그때는 잠을 잤어. 얼굴이 다르지.",
		"me_cafe": "해인이가 찍어 준 거야. 저렇게 웃은 게 언제였나 싶네.",
		"me_friend": "해인이한테는 아무 말도 못 했어. 걱정할까 봐.",
		"me_mom": "엄마가 하루만 더 자고 가라고 했어. 나는 다음에 온다고 했고.",
		"me_yunjae": "저 판에는 이름을 새기고 싶었어. 다들 호수만 주문하니까. 옆에 선 사람은… 그때는 몰랐어.",
		"p6": "내가 찍었어. 네가 없는 네 방에서. …미안해.",
		"p7": "길 건너에서 찍었어. 손이 시려서 한 장밖에 못 찍었어.",
		"d1": "현관에서 찍었어. 지웠는데, 남아 있었네.",
		"place:night": "46분이나 있었어. 금방 나올 생각이었는데.",
		"note:n1": "이름을 알았으면 이름을 적었을 거야.",
		"note:n2": "네 스탠드를 켜 둔 채로 나왔어. 많이 놀랐지.",
		"note:blank": "첫 줄만 몇 번을 썼어. 결국 못 보냈고.",
		"note:habit": "엄마가 세어 봤대. 열한 번.",
		"note:names": "아직 네 이름을 모르네.",
		"note:folder": "네 집 다 내가 문패를 만들었어. 그래서 못 본 척할 수가 없었어.",
		"mail:draft": "거짓말을 한 줄 썼어. 들어갔다고 쓰면, 네가 나머지도 안 믿을 것 같았어.",
		"mail:keep": "지도는 지우지 못했어. 지우면 증거도 같이 없어지니까.",
		"mail:parcel": "들어온 건 다섯 개야. 폴더는 네 개고.",
		"mail:quick": "중화동. 거기 사는 사람한테도 알려야 해." if solved else "…나간 기록이네. 그게 답이야.",
		"mail:buyer": "이 말투, 윤재는 아니야. …누군지는 나도 몰라.",
		"mail:refund": "한동안 봐야 마음이 놓인다니. 이제는 무슨 뜻인지 알겠지.",
		"mail:trade": "그때 팔았으면, 너한테 문자도 못 했겠지.",
		"mail:studio": "초기 번호 그대로였어. 그래서 나도 들어갈 수 있었던 거야.",
		"cam:room": "네 방이네. 그날은 스탠드만 켜져 있었어.",
		"cam:room_dark": "아직 벽에 있지. 뽑지 말고 그대로 둬.",
		"cloud:note": "네가 지도까지 볼 거라고 믿었어.",
		"cloud:vault": "거기 적은 게 전부야. 더 숨긴 건 없어.",
		"post:plate302": "만든 건 나고, 단 건 윤재야.",
		"voice:room": "…내 숨소리야. 그날은 냉장고 소리도 무서웠어.",
		"voice:plate": "저 때는 고마웠어. 다정한 사람인 줄 알았으니까.",
		"web:socket": "폴더를 본 날 찾아봤어. 아니기를 바라면서.",
		"web:infrared": "찾아보기만 했어. 직접 해 본 건 너야.",
		"web:trespass": "…그게 무서워서 신고를 못 했어.",
		"web:tradein": "직원이 두 번 물어봤어. 정말 취소할 거냐고.",
		"bank:share": "그날 떡볶이는 윤재가 냈어. 뭘 판 돈인지는 안 물어봤고.",
		"bank:cafe": "커피 두 잔이면 밤을 새우더라. 거기 창가에서 네 창이 보여.",
		"store:cctv": "예약해 둔 걸 잊고 있었네. 나중에 할 거야. 지금은 네 답이 먼저야.",
		"delivery:cake": "엄마한테는 케이크만 보냈어. 다음에는 내가 가야지.",
		"market:names": "그 사람은 이름을 알려 줬어. 그래서 새길 수 있어.",
		"app:clock": "밤을 버티면 아침에 밖을 보라고, 내가 맞춰 둔 알람이야.",
		"app:health": "그날 예순한 걸음밖에 못 걸었어. 발이 안 떨어져서.",
		"app:calls": "벨이 울리면 네가 문을 열어 볼 것 같아서, 한 번 걸었어.",
		"place:window": "4분 동안 네 창을 봤어. 집에 있는 걸 확인하고 올라간 거야.",
		"place:last": "여기서 폰을 내려놨어. 그 뒤로는 쓰던 폰으로 너한테 말한 거고.",
		"cloud:places": "그날 기록은 하나도 안 지웠어. 네가 볼 수 있게.",
		"web:report": "제보하려다 말았어. 현장을 본 사람이 누구냐고 물을 테니까.",
		"web:cafe": "밤새 네 창이 보이는 자리를 찾았어.",
		"news:window": "그분도 네 불을 보고 있었네. 나 혼자 본 게 아니었어.",
		"news:plates": "그 사람 말, 그때는 그냥 웃고 넘겼어.",
		"talk:mom": "엄마한테는 내가 직접 말할게.",
		"talk:yunjae": "나도 몇 번을 다시 읽었어. 전에는 이상한 줄도 몰랐던 말들.",
	}.get(item, ""))
	if line != "":
		return line
	return "그건 됐어. 이제 네가 정하면 돼." if solved else "그거 말고. 다섯 번째부터 찾자. 그것부터 하고."


## She thinks her daughter is writing, so she speaks to her daughter.
func _mom_unaware() -> Dictionary:
	return {
		"p3": "선은 누가 이렇게 감아 놨어. 너 거기 있는 거야?",
		"p5": "밤에 버스 타고 어디 다녀왔어.",
		"p7": "이 사람은 누구야. 왜 남의 집 앞에 서 있어.",
		"note:n1": "네가 전화를 안 받으면이라니. 그게 무슨 말이야.",
		"note:n2": "윤재한테 말하지 말라는 게 뭐야. 둘이 무슨 일 있었어?",
		"note:money": "통장을 다시 채우면 된다니. 무슨 일에 쓴 거야.",
		"mail:refund": "윤재가 이런 것도 해 줬어? 그런데 한동안 본다는 게 무슨 말이야.",
		"cloud:vault": "남의 집에 들어갔다고? …그래서 못 온다고 한 거야?",
		"talk:yunjae": "윤재가 왜 이런 말을 해. 둘이 무슨 일 있었어?",
		"web:cafe": "집 놔두고 왜 밤새 여는 카페를 찾아.",
		"web:report": "제보라니. 네가 뭘 본 거야.",
		"app:health": "그 새벽에 안 자고 어디 있었던 거야.",
		"app:clock": "아침에 창밖은 왜 봐. 잠이나 더 자.",
		"p1": "여기가 어디야. 밤늦게 밖에 있는 거야?",
		"p2": "네 폰을 왜 남의 집 문 앞에 둬. 무슨 일이야.",
		"p4": "네 글씨네. 전원을 끄지 말라니, 무슨 말이야.",
		"me_mirror": "앞치마 좀 털고 다녀. 밥은 먹고 일하는 거지?",
		"me_cafe": "우리 딸 웃는 거 오랜만에 보네. 누가 찍어 준 거야?",
		"me_friend": "해인이랑 만났구나. 그 애는 잘 지내지?",
		"me_mom": "화분은 세 번이나 찍더니, 엄마랑은 한 장만 찍고 갔잖아. 다음에는 많이 찍자.",
		"me_yunjae": "옆에 있는 사람이 윤재야? 얼굴이 잘렸네. 키가 크다.",
		"p6": "이 방은 어디야. 네 작업실이 아닌데.",
		"d1": "이 집이 어디야. 너 여기 들어갔어?",
		"note:habit": "엄마가 세어 봤다니까. 열한 번. 그래도 '괜찮아요'가 더 걱정이야.",
		"note:blank": "누구한테 쓰다 만 거야. 엄마한테는 끝까지 말해.",
		"note:names": "너는 참. 남의 집 화분까지 세고 다녀.",
		"note:folder": "남의 집 영상이라니. 잘못한 게 있다더니, 이걸 본 거였어?",
		"mail:draft": "누구한테 쓴 편지야. 문을 열지 말라니. 너 다친 데는 없지?",
		"mail:parcel": "녹화 기능이 뭐야. 집 고치는 사람이 이런 게 왜 필요해.",
		"mail:trade": "그 폰 대학 때 쓰던 거잖아. 팔았다더니 도로 찾았네.",
		"post:plate302": "예쁘게 만들었네. 어릴 때도 이름표를 그렇게 정성껏 썼어.",
		"voice:room": "이거 네 숨소리잖아. 어디야. 울고 있는 거 아니지?",
		"voice:plate": "윤재 목소리네. 너한테 잘해 준다고만 들었는데.",
		"web:trespass": "처벌이라니. 뭘 했길래 이런 걸 찾아봐.",
		"place:night": "그 새벽에 거기는 왜 갔어. 46분이나.",
		"bank:cafe": "밤새 밖에 있었어? 집에는 왜 안 들어가고.",
		"news:plates": "그 기사 세 번 읽었다니까. 이모한테도 보냈어. 댓글은 안 지울 거야.",
		"news:window": "너도 이 시간까지 안 잤어? 목소리 좀 들려줘.",
		"bank:share": "떡볶이도 사 주고, 착한 사람이네. 그런데 왜 싸웠어.",
		"store:cctv": "게임도 좋은데 밥부터 먹어.",
		"delivery:cake": "케이크 잘 먹었다니까. 초는 안 켜고 놔뒀어. 너 오면 같이 켜려고.",
		"market:names": "꼭 만들어 줘. 너 이름 새길 때 제일 신나 하잖아.",
	}


## She knows a stranger holds the phone.
func _mom_told_who() -> Dictionary:
	return {
		"p3": ["morning", "선이 가지런하네요. 누가 감아 줬을까요.", "저렇게 감는 건 우리 서윤이 버릇이에요. 어릴 때부터 그랬어요."],
		"p5": "버스 창에 비친 거, 우리 애 같아요. 저 패딩은 제가 사 준 거예요.",
		"note:n1": "이름도 모르는 분한테 이렇게 큰일을 맡겼네요. 죄송해요.",
		"mail:refund": "돈을 안 받았다고요? 한동안 봐야 한다니, 말이 좀 이상하네요.",
		"web:cafe": "그럼 지금 카페에 있는 걸까요. 밥은 먹었을지 모르겠어요.",
		"web:report": "신고하려고 했던 거네요. 혼자서 얼마나 무서웠을까.",
		"app:health": [3, "그 새벽에 안 자고 어디 있었을까요.", "46분을 혼자 서 있었던 거네요. 얼마나 무서웠으면."],
		"app:clock": "아침에 밖을 보라고 맞춰 둔 건가 봐요. 서윤이가 그런 건 꼼꼼해요.",
		"p1": "그 집 창문이에요? 우리 애가 밖에서 이걸 찍고 있었던 거예요?",
		"p2": "왜 이름도 모르는 분 댁 문 앞에 폰을 두고 갔을까요. 경찰에 알려야 하지 않겠어요?",
		"p4": "서윤이 글씨 맞아요. 급하게 쓸 때 꼭 저렇게 써요.",
		"me_mirror": "우리 서윤이에요. 혹시 보시면, 엄마가 기다린다고만 전해 주세요.",
		"me_cafe": "원래 이렇게 잘 웃는 애예요. …사진을 보니까 더 보고 싶네요.",
		"me_friend": "옆에 있는 애는 해인이에요. 중학교 때부터 친구예요. 그 애한테도 물어볼게요.",
		"me_mom": "제 옆에 있는 애가 서윤이에요. 그날도 다음에 온다고 하고 갔어요.",
		"me_yunjae": "옆에 선 사람이 윤재예요? 하필 얼굴이 안 보이네요.",
		"p6": [0, "이 방은 어디예요. 서윤이 작업실이 아닌데.", "설마 지금 계신 댁이에요? 서윤이가 왜 거기를 찍었대요."],
		"d1": [3, "이 집이 어디예요. 서윤이가 여기 들어갔어요?", "남의 집에 들어갔다고요? 잘못한 게 하나 있다더니… 이거였구나."],
		"place:night": [3, "그 새벽에 거기는 왜 갔을까요. 46분이나.", "남의 집에 들어갔다고요? 잘못한 게 하나 있다더니… 이거였구나."],
		"note:n2": "윤재에게 말하지 말라고요? 무슨 일이에요.",
		"note:habit": "제가 세어 봤어요. 열한 번. 전화하면서 동그라미를 쳤거든요.",
		"note:blank": "원래 그래요. 어려운 말은 꼭 하다 말아요. 저한테도 늘 그랬어요.",
		"note:names": "우리 애가 이래요. 남의 집 화분이 늘면 자기가 좋아해요.",
		"note:folder": "남의 집 영상이요? 서윤이가 잘못한 게 있다더니, 이걸 본 거였구나.",
		"mail:draft": "서윤이가 이런 편지를 남겼어요? 얼마나 겁이 났으면 이름도 모르는 분한테… 다친 데는 없겠죠?",
		"mail:parcel": "세상에. 집 고치는 사람이 왜 이런 걸 사요. 절대 문 열어 주지 마세요.",
		"mail:trade": "모델 12면 서윤이가 대학 때 쓰던 폰이에요. 팔았다더니 도로 찾았네.",
		"talk:yunjae": "말은 참 다정하네요. 그런데 왜 이렇게 무서워요. 문 열어 주지 마세요.",
		"cloud:vault": "들어갔다고요? 그 애가 그래서 못 온다고 했구나.",
		"p7": "창밖에 사람이 서 있어요? 문을 열면 안 되겠어요.",
		"post:plate302": "서윤이가 만든 거네요. 어릴 때도 이름표를 그렇게 정성껏 썼어요.",
		"voice:room": "이거 서윤이 숨소리예요. 얘 지금 어디 있어요. 울고 있는 거 아니죠?",
		"voice:plate": "윤재 목소리네요. 우리 애한테 잘해 준다고만 들었는데.",
		"bank:cafe": "서윤이가 카드를 썼다고요? 그럼… 무사한 거네요. 아, 다행이다. 정말 다행이다.",
		"news:plates": "그 기사, 뽑아서 냉장고에 붙여 뒀어요. 이름 모르는 분의 문패라더니… 그게 그 댁 얘기였나 봐요.",
		"news:window": "혹시 지금 계신 댁이에요? 앞에 서 있던 사람은 누구예요. 문 열지 마세요.",
		"bank:share": "떡볶이값이요? 그렇게 살갑게 굴던 사람이, 뒤에서는….",
		"store:cctv": "게임이에요? 우리 애가 추리하는 걸 좋아해요. 드라마도 범인부터 맞혀요.",
		"delivery:cake": "그 케이크, 아직 초도 못 켰어요. 서윤이 오면 같이 켜려고 놔뒀거든요.",
		"market:names": "우리 애는 이름 새길 때 제일 신나 해요. 약속했으면 꼭 만들 거예요.",
		"web:trespass": "처벌이라니. 우리 서윤이가 뭘 했길래 이런 걸 찾아봤을까요.",
	}


func ending(ending_id: String) -> Dictionary:
	if edition_id == "jp":
		return _jp["ending"].duplicate() if ending_id == "truth" else japanese_flow["endings"].get(ending_id, japanese_flow["endings"]["intro"]).duplicate()
	match ending_id:
		"door":
			return {
				"title": "열린 문",
				"body": "그가 나간 뒤, 침대 옆 벽에는 빈 구멍 두 개만 남았습니다. 당신은 그에게 콘센트 이야기를 한 적이 없습니다.\n\n알 수 없는 번호가 연락할 곳은 없어졌습니다. 나머지 세 집의 주소도 폰과 함께 사라졌습니다.\n\n그날 밤 당신은 불을 끄지 못합니다.",
			}
		"police":
			return {
				"title": "넘겨진 폰",
				"body": "경찰은 벽에서 어댑터를 뽑아 봉투에 담았습니다. 저장된 영상은 열흘 치였습니다. 당신이 이 집에서 산 날 전부입니다.\n\n강윤재는 새벽에 작업실에서 붙잡혔습니다.\n\n받지 못한 그 번호로 다시 걸었을 때, 전화기는 꺼져 있었습니다. 길 건너 카페의 창가 자리에는 식은 커피 한 잔만 남아 있었습니다.\n\n고맙다는 말을 어디로 보내야 하는지, 당신은 모릅니다.",
			}
		"light":
			return {
				"title": "켜 둔 불",
				"body": "불빛은 문틈을 지나 계단까지 새어 나갔습니다. 문밖의 사람도 그걸 보고 있었습니다.\n\n당신은 벽의 어댑터에 수건을 덮고, 스탠드 옆에 앉아 아침을 기다립니다.\n\n길 건너 어딘가에도 이 불을 보고 있는 사람이 있습니다. 누구인지는 아직 모릅니다.",
			}
		"open":
			return {
				"title": "아침의 문",
				"body": "길 건너에 있던 사람이 3층까지 뛰어왔을 때, 문은 열려 있고 벽은 비어 있었습니다.\n\n한서윤은 남의 집에 들어간 일로 혼자 조사를 받습니다. 왜 들어갔는지 보여 줄 기록은 이제 없습니다.\n\n그 기록을 받은 사람은 당신 하나였습니다.",
			}
		"truth":
			return {
				"title": "수신인",
				"body": "문밖에는 버스 창에 비치던 그 어두운 패딩 차림의 사람이 서 있었습니다. 한서윤은 먼저 고개를 숙였습니다. 허락 없이 들어갔다고, 편지에 거짓말을 적었다고 했습니다.\n\n네 집의 벽에서 어댑터 네 개가 나왔습니다. 두 사람은 같은 차를 타고 경찰서로 갔습니다.\n\n며칠 뒤, 302호 문패 아래에 작은 문패가 하나 더 붙었습니다. 이번에는 숫자가 아니었습니다.",
			}
		"stay":
			return {
				"title": "켜 둔 아침",
				"body": "당신은 혼자 어댑터를 뽑고 도어락 번호를 바꿨습니다.\n\n한서윤은 끝내 올라오지 않았습니다. 당신이 부르지 않았다는 것을 알아들었습니다.\n\n다른 세 집의 창에도 밤마다 불이 꺼집니다. 거기 사는 사람들은 아직 모릅니다. 아는 사람은 이제 둘입니다.",
			}
		_:
			return {
				"title": "그날 밤",
				"body": "이름을 밝힌 사람은 서윤을 걱정합니다. 이름을 숨긴 사람은 불을 끄지 말라고만 합니다.\n\n믿기 쉬운 쪽은 정해져 있습니다.\n\n하지만 둘 다, 당신이 알려 준 적 없는 것을 알고 있습니다.\n\n한서윤이 당신 앞으로 쓴 편지는 메일함에 잠겨 있습니다.",
			}


## The endings, lived through on the phone. Each card afterwards only says what the phone could not show.
## 윤재 stays polite to the last line. 서윤 drops her blunt disguise at the moment she asks for a name.
func scene(ending_id: String) -> Array:
	var beats := _scene(ending_id)
	if edition_id != "jp":
		return beats
	var lines: Dictionary = japanese_flow["scenes"].get(ending_id, {})
	for index in beats.size():
		var beat: Array = beats[index]
		var line: Variant = lines.get(str(index))
		match beat[1]:
			"say", "hear":
				beat[3] = line
			"voice", "ring", "missed":
				beat[2] = line
			"ask":
				beat[3]["label"] = line
			"wipe", "name", "dial":
				for i in line.size():
					beat[3 + i if beat[1] != "dial" else 2 + i] = line[i]
	return beats


func _scene(ending_id: String) -> Array:
	match ending_id:
		"light":
			return [
				[3.0, "clock", [28, 2, 58]],
				[4.4, "hear", "gate", HEARD["gate"], -14.0, 0],
				[4.0, "hear", "steps_up", HEARD["steps_up"], -9.0, 0],
				[4.6, "say", "yunjae", "불이 아직 켜져 있네요."],
				[4.4, "hear", "lid", HEARD["lid"], -4.0, 90],
				[2.8, "say", "unknown", "대답하지 마. 불만 켜 둬."],
				[5.0, "say", "yunjae", "불만 꺼 주시면 그냥 갈게요. 폰은 안 가져가도 돼요."],
				[6.0, "guard"],
				[4.0, "say", "yunjae", "…안 끄시네요."],
				[3.6, "hear", "steps_down", HEARD["steps_down"], -6.0, 0],
				[4.2, "hear", "gate", HEARD["gate"], -16.0, 0],
				[3.6, "typing", "unknown", true],
				[2.6, "say", "unknown", LIGHT_TEXT],
			]
		"door":
			return [
				[2.8, "hear", "steps_up", HEARD["steps_up"], -7.0, 0],
				[3.6, "hear", "knock", "[노크 소리]", -4.0, 0],
				[2.4, "say", "yunjae", "저예요. 문 앞이에요. 폰만 받고 바로 갈게요."],
				[0.8, "ask", "yunjae", {"choice_id": "c1_reply_opt_16", "label": "지금 열게요."}],
				[1.8, "hear", "door", "[잠금이 풀리고 문이 열리는 소리]", -4.0, 40],
				[3.2, "voice", "윤재: 늦게 죄송해요. 와, 방이 따뜻하네요."],
				[4.4, "voice", "윤재: 온 김에 침대 옆 콘센트 좀 봐 드릴게요."],
				[4.8, "say", "unknown", "그 폰 주지 마."],
				[2.2, "voice", "윤재: 폰은 이리 주세요."],
				[2.2, "hands", "held"],
				[0.6, "voice", "[윤재가 폰을 받아 화면을 넘깁니다]"],
				[2.6, "wipe", "notes", "메모 8개를 삭제하겠습니까?", "이 동작은 취소할 수 없습니다."],
				[4.0, "wipe", "photos", "사진을 모두 삭제하겠습니까?", "이 동작은 취소할 수 없습니다."],
				[3.8, "say", "unknown", "문 열었어?"],
				[2.8, "voice", "윤재: 거봐요. 아무것도 아니었죠?"],
				[2.8, "voice", "[윤재가 폰의 전원을 끕니다]"],
				[1.6, "off"],
			]
		"police":
			return [
				[3.0, "dial", "112", ["네, 112입니다. 무슨 일이세요?", "나: 제 방 벽에 카메라가 숨겨져 있어요. 단 사람이 지금 오고 있어요.", "주소가 어떻게 되세요?", "나: 성미산로 12, 302호요.", "바로 출동합니다. 도착할 때까지 문 열지 마세요."]],
				[3.0, "say", "yunjae", "방금 어디에 전화하셨어요?"],
				[4.4, "say", "yunjae", "오해예요. 만나서 설명드릴게요. 문만 열어 주세요."],
				[3.6, "hear", "siren", "[사이렌 소리가 가까워집니다]", -9.0, 0],
				[3.4, "say", "yunjae", "그거 제가 한 거 아니에요. 서윤이가"],
				[1.8, "hear", "steps_run", "[누군가 계단을 뛰어 내려가는 소리]", -5.0, 0],
				[4.6, "hear", "knock", "[노크 소리]", -4.0, 0],
				[2.2, "voice", "경찰입니다. 신고하신 분 계십니까?"],
				[4.6, "voice", "이 폰은 증거물로 가져가겠습니다."],
				[2.6, "hands", "evidence"],
				[0.8, "voice", "[폰이 증거물 봉투에 담깁니다]"],
				[3.0, "ring", "알 수 없음"],
				[7.0, "missed", "알 수 없음"],
				[2.4, "say", "unknown", "잘했어. …고마워."],
			]
		"open":
			return [
				[3.0, "say", "yunjae", "저 3층이에요. 폰만 주시면 돼요."],
				[0.8, "ask", "yunjae", {"choice_id": "c1_reply_opt_16", "label": "지금 열게요."}],
				[1.6, "say", "unknown", "아니야. 열지 마."],
				[1.5, "say", "unknown", "내가 잘못 말했어. 열지 마."],
				[1.5, "say", "unknown", "지금 뛰어가고 있어"],
				[1.2, "hear", "door", "[잠금이 풀리고 문이 열리는 소리]", -4.0, 40],
				[2.8, "voice", "윤재: 고마워요. 금방 끝나요."],
				[2.8, "hands", "held"],
				[1.8, "voice", "윤재: 서윤이가 이런 걸 다 적어 놨구나."],
				[3.4, "hands", "bag"],
				[0.6, "voice", "[폰이 윤재의 가방 속으로 들어갑니다]"],
				[1.8, "hear", "steps_run", "[계단을 내려가는 소리. 가방이 흔들립니다]", -9.0, 60],
				[3.4, "ring", "알 수 없음"],
				[7.4, "missed", "알 수 없음"],
				[1.6, "say", "unknown", "계단이야. 거의 다 왔어."],
				[3.0, "voice", "[윤재가 폰을 꺼내 전원을 끕니다]"],
				[1.6, "off"],
			]
		"truth":
			return [
				[3.2, "say", "unknown", "경찰에는 내가 먼저 전화했어. 내 이름으로."],
				[4.0, "hear", "siren", "[사이렌 소리가 건물 앞에서 멈춥니다]", -10.0, 0],
				[4.8, "say", "yunjae", "서윤이 거기 있죠. 바꿔 주세요."],
				[4.0, "say", "unknown", "윤재는 지금 경찰하고 있어. 이제 나도 올라갈게."],
				[3.8, "hear", "steps_up", "[계단을 천천히 올라오는 발소리]", -8.0, 0],
				[4.0, "say", "unknown", "3층이야. 문 앞에 서 있어."],
				[2.2, "typing", "unknown", true],
				[1.6, "typing", "unknown", false],
				[1.4, "typing", "unknown", true],
				[2.0, "say", "unknown", "이름이 어떻게 되세요?"],
				[0.6, "name", "unknown", "나중에 말할게요.", "%s 씨. …이제 편지 첫 줄을 쓸 수 있겠어요.", "…괜찮아요. 저도 이름 대신 주소만 적었으니까요."],
				[2.8, "say", "unknown", "저는 한서윤이에요. 노크 세 번 할게요."],
				[3.0, "hear", "knock", "[똑. 똑. 똑.]", -3.0, 0],
				[1.6, "ask", "unknown", {"choice_id": "c1_reply_opt_16", "label": "지금 열게요."}],
				[1.8, "hear", "door", "[잠금이 풀리고 문이 열리는 소리]", -4.0, 40],
				[3.0, "voice", "서윤: …불, 아직 켜 두셨네요."],
			]
		"stay":
			return [
				[3.0, "say", "yunjae", "문은 안 여실 거예요?"],
				[4.6, "say", "yunjae", "그럼 콘센트는 건드리지 마세요. 감전돼요."],
				[4.6, "clock", [28, 8, 10]],
				[0.8, "voice", "[한 시간이 지났습니다]"],
				[4.4, "say", "yunjae", "오늘은 그냥 갈게요. 불편한 데 있으면 언제든 부르세요."],
				[4.2, "typing", "unknown", true],
				[2.4, "typing", "unknown", false],
				[1.8, "typing", "unknown", true],
				[1.8, "say", "unknown", "나 올라가도 돼?"],
				[2.8, "take_back", "unknown"],
				[2.4, "typing", "unknown", true],
				[2.6, "say", "unknown", "아니야. 문 번호부터 바꿔. 잘 있어."],
			]
	return []


## The phone is back with 한서윤, and the fifth address answers.
func after() -> Dictionary:
	if edition_id == "jp":
		var story: Dictionary = _jp["after"].duplicate(true)
		for thread_id in ["office", "person"]:
			var thread: Dictionary = story[thread_id]
			thread["messages"] = thread["messages"].map(func(item: Dictionary) -> Array:
				return [LifeApp.display_time(item["minutes"]), item["text"]])
		story["date"] = LifeApp.display_date(story["date_parts"], true, locale_id)
		story["clock"] = story["person"]["messages"].back()[0]
		return story
	return {
		"needs": ["truth", "lost_witness"], "date": "12월 29일 화요일", "clock": "19:22", "seal": "다섯 번째 주소: 연결 완료",
		"office": {"name": "담당 수사팀", "messages": [
			["14:10", "[사건 병합 안내] 제출하신 12월 4일 퀵 접수 메일과 중고마켓 구매 문의 기록이, 12월 12일 중랑구에서 접수된 스토킹·불법촬영 사건과 병합되었습니다. 물건을 보낸 사람과 산 사람의 대조 확인이 끝났습니다."],
		]},
		"person": {"name": "저장되지 않은 번호", "known": "문가영", "number": "010-••••-0926", "messages": [
			["19:20", "한서윤 씨 맞으신가요. 문자드려도 된다는 말씀을 경찰분께 전해 듣고 조심스럽게 연락드립니다."],
			["19:20", "중화동 문가영입니다. 12월 4일에 제 문 앞에 왔던 검은 어댑터, 그쪽 폰에 있던 메일 덕분에 보낸 사람이 밝혀졌습니다."],
			["19:21", "그날 밤 봉화산역 근무자분이 제 폰을 지켜 주셨을 때만 해도, 송장엔 '망원 작업실'이라고만 적혀 있었거든요."],
			["19:21", "'살께요', '되요'라고 메일을 보낸 사람이 서재현이라는 것도 이제 같이 묶였답니다."],
			["19:22", "남의 일처럼 지나치지 않고 전원을 켜 두셔서 고맙습니다. 성미산로 302호 분께도 전해 주세요."],
		], "answers": [
			["괜찮으셔서 다행이에요.", "네, 이제 밤에 불 끄고 잘 수 있을 것 같아요. 서윤 씨도, 302호 분도 편히 주무세요."],
			["봉화산역 분도 잘 계세요?", "네, 진술서까지 같이 써 주셨어요. 이제 저도 혼자가 아니에요."],
			["지금은 안전한 곳에 계세요?", "네. 성수의 한 호텔에 있다가 15일에 나왔어요. 그런데 경찰이 18일 밤 6층 일을 묻길래, 조금 걸렸습니다."],
		]},
	}


## The letter she could not begin, written to the end once every ending has been seen. Its last part only says what
## the epilogue already told about the next phone.
func letter(name: String) -> Dictionary:
	if edition_id == "jp":
		var paper: Dictionary = _jp["letter"].duplicate(true)
		var greeting: String = paper["addressed"] % name if name != "" else paper["anonymous"]
		paper["paragraphs"].push_front({"text": greeting})
		return paper
	var dear := "%s 님께." % name if name != "" else "302호에 사는 분께.\n작은 문패를 이름 없이 두셨으니, 저도 이렇게 부르겠습니다."
	return {"title": "끝까지 쓴 편지", "from": "한서윤", "postscript_at": 9, "body": dear + """

안녕하세요. 저는 한서윤입니다. 302호의 문패를 만든 사람입니다.

이 한 줄을 쓰는 데 오래 걸렸습니다. 이름을 몰라서 첫 줄을 못 쓰는 줄 알았습니다. 사실은 제 이름을 적기가 무서웠습니다.

저는 그 집에 들어갔습니다. 12월 25일 새벽 1시 9분입니다. 창만 봤다는 말은 거짓말이었습니다.

영상 속 방이 정말 있는지 확인하고 싶었습니다. 초기 번호를 누르니 문이 열렸습니다. 벽에는 어댑터가 있었고, 저는 냉장고 소리에도 놀라면서 46분을 서 있었습니다. 스탠드를 끄는 것도 잊었습니다.

돌아와서 그 불을 보셨을 때 얼마나 무서우셨을지, 그때는 생각하지 못했습니다. 저는 도우러 간 줄로만 알았습니다. 하지만 모르는 사람이 다녀간 방이 됐다는 점에서는, 제가 한 일도 다르지 않았습니다. 죄송합니다.

그래서 제가 한 일까지 다 들어 있는 폰을 두고 왔습니다. 그날 밤 길 건너에서 창을 보고 있었습니다. 불이 한 번 꺼졌을 때는 숨도 못 쉬었습니다. 다시 켜졌을 때, 저도 혼자가 아니라는 걸 알았습니다.

불을 끄지 말아 달라던 말은 이제 거두겠습니다.
오늘 밤에는 불을 끄고, 편히 주무세요.

한서윤 드림

추신.
어댑터 하나가 간 중화동에 다녀왔습니다. 벨을 눌러도 대답이 없었습니다. 문가영 씨는 12월 11일 밤에 집을 나갔고, 폰만 막차 좌석에서 발견됐다고 합니다. 켜진 채로요.

그날 밤 그 폰을 맡은 사람이 있습니다.
이번에는 그 사람이 수신인입니다."""}
