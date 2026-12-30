class_name AddresseeCase
extends CaseFile
## Case 1, "불을 끄지 마세요": a stranger's phone arrives, and its emergency contact is this address.
## The truth: 윤재 hid cameras in homes he repaired. 서윤, who made their nameplates, found the footage, walked
## into 302 to check, and left her phone there. She is also the unknown number, watching from across the street.

const FIRST_CONTACT := "폰 주웠지. 그 방 불, 끄지 마."
const CABLE_TEXT := "충전선은 같이 묶어 뒀어. 꺼지면 안 되니까."
const LIGHT_TEXT := "아직 켜져 있네. 불이 켜진 집에는 못 들어와."
const FINAL_TEXT := "불을 끄지 마. 그 집에 있는 사람이 너라는 걸, 이제 알겠어. 편지함에 네 앞으로 쓴 편지가 있어."
const READ_NO_ANSWER := "읽으셨네요. 폰 들고 계시면서 왜 답이 없어요."
const SECOND_CALL := ["방금 문자 읽으셨죠.", "…불 끄고 주무세요. 그럼 제가 문 앞에서 폰만 가져갈게요.", "아무한테도 말하지 말고요."]
const SECOND_DECLINED := "안 받으셔도 돼요. 화면 보고 계신 거 아니까."
const SECOND_TAKEN := "폰은 탁자에 그대로 두시고, 불만 꺼 주세요. 늦었잖아요."
const STILL_ON := "아직 켜져 있네. 열어 본 사람, 너지."
## 윤재 sees the room through the adapter, so he can tell what the finder is doing. 서윤 only sees the window.
const WATCHED := [
	["yunjae", "아까부터 폰만 들여다보시네요. 뭘 그렇게 열심히 보세요?"],
	["yunjae", "별로 기분 좋은 내용 아닐 텐데. 그만 덮어 두세요."],
	["unknown", "창가에서 폰 들고 있는 거, 밖에서도 보여. 편지부터 찾아."],
]
const WATCHED_REPLIES := [{"label": "지금 저를 보고 있어요?", "answer": "아니요. 창에 불이 켜져 있길래요. 저는 아직 멀리 있어요."}]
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
const MOM_CALLED := "방금 윤재라는 사람이 전화했어요. 서윤이 폰이 어디 있냐고 묻길래, 모른다고 했어요."
const MOM_REPLIES := [{"label": "잘하셨어요. 문은 열지 마세요.", "answer": "네. 서윤이한테 연락이 되면, 엄마가 걱정한다고 전해 주세요."}]
const EARLY_SHOT := "응. 아까 불 껐을 때 찍은 사진 있지. 그걸 보내 봐. 그런 건 사람 눈에는 안 보여도 폰 카메라에는 보여."
const EARLY_DARK := "응. 아까 불 껐을 때, 카메라로 벽도 봤어? 다시 끄고 찍어서 보내. 오래 끄지는 말고."
const MAIL_CLUE := "암호 힌트\n그 방에 도착한 시각, 시와 분"
const CLOUD_CLUE := "시각이나 생일이 아닙니다.\n이 주소에 처음 머문 날의 월과 일"
const MORNING_WAIT := "아침인데, 창밖은 봤어?"


func _init() -> void:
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
			"body": "창밖을 내다봅니다.\n맞은편은 전부 꺼져 있습니다.\n이 건물에서 불이 켜진 집도\n여기 하나뿐입니다.\n\n밖에서는 지금,\n당신만 보입니다.",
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
		{"name": "윤재", "thread": "yunjae", "org": "망원 작업실", "memo": "도배·전기 담당. 현장 마감 같이 진행."},
		{"name": "을지로 황동", "closed": true, "org": "거래처", "memo": "황동판·사포 주문. 목요일 오후 마감."},
		{"name": "작업실 실장님", "closed": true, "org": "망원 작업실", "memo": "공용 메일·PC 관리. 자재 정산 공유."},
	]
	contacts_footer = "연락처 4개 · 차단된 번호 없음"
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
	call_lines = ["여보세요. …서윤이가 아니네.", "놀라지 마요. 그 폰, 방금 탁자 위에 올려놨죠.", "거기 그대로 둬요. 내가 지금 가지러 갈게요.", "경찰은 부르지 말고. 서로 귀찮아지니까."]
	followup = {"thread": "yunjae", "accepted": "그 폰은 탁자 위에 그대로 두세요. 문만 열어 주시면 돼요.", "declined": "왜 안 받아요. 지금 화면 보고 있으면서."}
	missed = 4
	read_mail = ["studio", "keep"]

	moments = {
		"night": {"thread": "unknown", "question": "이제 문 앞에 누가 오는지 알겠지. 문을 열 거야?", "replies": [
			{"label": "문을 열게요.", "answer": "…그럼 어댑터부터 뽑아. 그 사람이 먼저 뽑기 전에.", "ending": "door"},
			{"label": "경찰에 알릴게요.", "answer": "그럼 그 폰은 네 손에서 떠난다. 기록도 같이.", "ending": "police"},
			{"label": "불은 켜 둘게요.", "answer": "문은 열지 마. 아침까지만 불을 남겨 둬.", "ending": "light", "last_word": LIGHT_TEXT},
		]},
		"morning": {"thread": "unknown", "question": "이제 다 알았네. 어떻게 할 거야? 네가 고른 대로 할게.", "replies": [
			{"label": "문을 열게요.", "answer": "그럼 창밖은 보지 마.", "morning": "open"},
			{"label": "같이 경찰서로 가요.", "answer": "…그래. 내가 들어간 것까지, 다 말할게.", "morning": "truth"},
			{"label": "불은 그대로 둘게요.", "answer": "그래. 꺼질 때까지 보고 있을게.", "morning": "stay"},
		]},
	}
	inquiry = {
		"night": {"thread": "unknown", "steps": [
			{
				"lead": ["편지를 읽었구나.", "윤재는 곧 다시 와. 문을 열기 전에, 네가 뭘 본 건지 같이 맞춰야 해."],
				"ask": "25일 새벽 1시 9분에 찍힌 빈 방 사진. 거기가 어디야?",
				"choices": [
					{"label": "서윤 씨 작업실이요.", "answer": "작업실에는 침대가 없어. 그 시각에 폰이 어디 있었는지 봐."},
					{"label": "제 방이요. 302호.", "answer": "…그래. 내가 말해 주면 안 믿을 거잖아. 네 눈으로 본 걸 보내 봐.", "right": true},
					{"label": "맞은편 건물이요.", "answer": "맞은편에서는 창만 보여. 그 사진은 안에서 찍혔어."},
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
				"choices": [
					{"label": "켜져 있던 스탠드요.", "answer": "스탠드는 네 거잖아. 불만 켜져 있었던 거지."},
					{"label": "벽의 검은 어댑터요.", "answer": "응. 지금도 켜져 있는지는 나도 몰라. 그런 건 어두워지면 눈을 떠. 사람 눈에는 안 보여도 폰 카메라에는 보여. 찍어서 보내. 불은 오래 끄지 말고.", "right": true},
					{"label": "창가의 커튼이요.", "answer": "커튼은 네가 이사 오기 전부터 있었어."},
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
				"nudge": "눈에는 안 보이지만 폰 카메라에는 찍히는 빛이 있습니다. 방의 상태를 바꿔 보세요.",
				"hint": "카메라 앱의 '방 불 끄기'를 누르고 셔터를 누르세요. 찍은 사진은 ＋ 목록 맨 위쪽에 있습니다. 불은 오래 끄지 않는 편이 좋습니다.",
			},
			{
				"ask": "그럼 그걸 네 방에 꽂은 사람은?",
				"choices": [
					{"label": "한서윤 씨요.", "answer": "서윤이가 그 방에 들어간 건 25일이야. 폴더는 그보다 먼저 만들어졌고."},
					{"label": "윤재 씨요.", "answer": "말만으로는 경찰이 안 움직여. 그 사람이라는 걸 보여 주는 기록을 네가 갖고 있어야 해.", "right": true},
					{"label": "지금 문자하는 당신이요.", "answer": "나라면 너한테 벽을 다시 보라고 하지 않았겠지."},
				],
				"proof": ["mail:parcel", "mail:refund", "talk:yunjae"],
				"near": {
					"note:folder": "그 폴더는 작업실 공용 컴퓨터에 있었어. 누가 만들었는지는 그 메모에 없어.",
					"post:plate302": "문패를 달러 네 방에 간 사람이 누군지는 알겠네. 이제 그 사람이 뭘 꽂았는지. 물건 쪽 기록을 찾아.",
					"voice:plate": "내일 성미산로에 들어간다고 했네. 들어간 건 그 사람이 맞아. 뭘 들고 갔는지가 남았어.",
				},
				"weak": "그 기록에는 그 사람이 없어. 이름이 적혔거나, 보고 있지 않으면 모를 말을 한 기록이어야 해.",
				"done": "어댑터를 시킨 사람. 네가 폰을 탁자에 올려놓은 걸, 문밖에서 알던 사람. 맞아.",
				"nudge": "그 물건이 작업실에 어떻게 들어왔는지, 누가 방 안 사정을 먼저 알았는지 떠올려 보세요.",
				"hint": "택배 메일의 받는 사람과 자재비 정산 메일을 보세요. 윤재는 전화와 문자에서, 방 안을 보지 않으면 알 수 없는 말을 했습니다.",
			},
			{
				"lead": ["윤재가 뭐라고 했구나.", "그 말도, 내 말도 믿지 마. 뭘 믿을지는 네가 정해."],
				"ask": "잠긴 편지에 거짓말이 한 줄 있어. 어느 줄이야?",
				"choices": [
					{"label": "윤재가 온다는 줄이요.", "answer": "그건 네가 벌써 겪었잖아."},
					{"label": "안 들어갔다는 줄이요.", "answer": "…그래. 뭘 보고 알았어? 보여 줘.", "right": true},
					{"label": "불을 끄지 말라는 줄이요.", "answer": "방금 불을 꺼 봤잖아. 거짓말이었어?"},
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
				"choices": [
					{"label": "맞은편에 사는 분이요.", "answer": "맞은편 사람이, 이 폰이 문 앞에 놓인 바로 그 분에 복도에 있었을까."},
					{"label": "윤재 씨와 한패요.", "answer": "그랬으면 벽을 보라고 하지 않았겠지."},
					{"label": "한서윤 씨죠.", "answer": "…나를 신고할 수도 있는 사람한테 묻는 거야. 뭘 보고 나라고 했어?", "right": true},
				],
				"proof": ["mail:trade", "p2", "p3", "place:last", "note:n3", "cloud:vault", "app:clock", "web:tradein"],
				"done_for": {
					"app:clock": "…여섯 시 반, 창밖 확인. 밤을 버티면 아침에 꼭 밖을 보라고 내가 맞춰 둔 알람이야. 그리고 십 분 뒤에 사진을 올렸지. 맞아. 내가 한서윤이야.",
					"cloud:vault": "…잠긴 백업까지 열었구나. 맞아. 혼자라고 알면 윤재가 겁내지 않을 것 같아서, 쓰던 폰으로 문자를 보냈어. 내가 한서윤이야.",
					"web:tradein": "팔려던 폰을 도로 찾아왔지. 지금 너한테 문자하는 게 그 폰이야. 맞아. 내가 한서윤이야.",
				},
				"near": {"web:cafe": "밤새 있을 데를 찾은 사람이 있었네. 길 건너, 창가 자리. 그게 누구인지까지 보여 줘.", "p7": "아침 사진은 내가 여기 있다는 것만 말해 줘. 내가 누구인지는 폰이 문 앞에 놓인 순간에 있어."},
				"weak": "그것만으로는 나인지 모르잖아. 이 폰이 문 앞에 놓인 시각과, 그걸 찍은 기종을 봐.",
				"done": "맞아. 22시 51분에 폰을 내려놓고, 2분 뒤에 케이블을 감은 사람. 쓰던 폰을 팔지 않고 다시 켠 사람. 내가 한서윤이야.",
				"nudge": "문 앞 사진 두 장을 찍은 기종을 확인해 보세요. 그 이름이 다른 앱에도 남아 있습니다.",
				"hint": "문 앞 사진 두 장은 이 폰이 302호에 도착한 바로 그 시각에 찍혔습니다. 찍은 기종은 모델 12입니다. 메일함에서 모델 12를 찾아보세요.",
			},
			{
				"lead": ["네 문패, 내가 만들었어. 302.", "호수는 외우면서 누가 사는지는 몰랐어. 그래서 이름을 못 썼어."],
				"ask": "마지막 하나는 나도 몰라서 묻는 거야. 어댑터는 다섯 개였는데, 주소 폴더는 네 개야. 하나는 어디 있을까?",
				"choices": [
					{"label": "작업실에 남아 있어요.", "answer": "내가 다 뒤졌어. 빈 상자뿐이었어."},
					{"label": "제 방에 하나 더 있어요.", "answer": "불 껐을 때 빛난 데는 한 군데였잖아."},
					{"label": "다른 집으로 보냈어요.", "answer": "…보냈다고? 어디로? 나간 기록이 있어?", "right": true},
				],
				"proof": ["mail:quick", "mail:buyer"],
				"near": {
					"mail:parcel": "그건 들어온 기록이야. 다섯 개. 나간 기록이 필요해.",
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
		"body": "작업실에 도착한 어댑터는 다섯 개.\n주소 폴더는 네 개.\n\n남은 하나는 12월 4일, 누군가의 부탁으로 중화동에 갔습니다. 받는 사람 칸에는 이름이 적혀 있었습니다. 문가영.\n\n그 사람은 12월 11일 밤에 집을 나갔습니다. 그리고 막차 좌석 밑에서, 그 사람의 폰이 발견됩니다.\n\n폰은 켜져 있었습니다.\n위치 공유도, 누군가에게 켜진 채였습니다.\n\n다음 사건, 「유실물」.",
	}
	morning_photo_id = "p7"
	morning_notices = [{"app": "photos", "title": "공유 앨범", "body": "새로운 사진 1장이 추가되었습니다.", "time": "6:40"}]
	morning_messages = [
		{"thread": "yunjae", "text": "좋은 아침이에요. 불은 밤새 켜 두셨네요. 저 지금 건물 앞이에요."},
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
		"image": "city_map", "focus": "window", "route": ["hapjeong", "window", "last"], "status": "위치 서비스 꺼짐",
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
	location = {"on": false, "rows": [{"title": "위치 서비스"}], "footer": "12월 27일 22:51 이후 꺼져 있습니다. 이전 기록은 지도에 남아 있습니다."}


	account = "seoyun.han@메일 · 클라우드"
	storage = "128GB 중 101GB 사용"
	extras = ["browser", "clock", "voice", "feed", "health", "contacts"]
	everyday = ["music", "calendar", "news", "bank", "delivery", "transit", "market"]
	auto_lock = "안 함"
	other_devices = "확인하려면 암호가 필요합니다."
	life = [
		{"id": "life_desk", "title": "책상", "scene": "life_sy_desk", "taken": "12월 24일 15:10", "place": "마포구", "file": "IMG_1788.JPG", "caption": "창가 책상. 커피와 스케치북."},
		{"id": "life_plant", "title": "창틀", "scene": "life_sy_plant", "taken": "12월 23일 16:42", "place": "마포구", "file": "IMG_1779.JPG", "caption": "비 오는 오후, 창틀의 화분."},
		{"id": "life_market", "title": "장보기", "scene": "life_sy_market", "taken": "12월 22일 19:05", "place": "마포구", "file": "IMG_1764.JPG", "caption": "귤과 우유. 영수증은 접어 두었다."},
		{"id": "life_shoes", "title": "현관", "scene": "life_sy_shoes", "taken": "12월 21일 08:18", "place": "마포구", "file": "IMG_1751.JPG", "caption": "출근 전에 벗어 둔 운동화."},
	]
	pockets = {
		"music": {"title": "음악", "now": "밤 버스", "detail": "일시 정지 · 어제 23:08", "elapsed": "1:12", "length": "3:48", "rows": [
			["작업실", "재생 목록 · 18곡", "사포질 소리\n오후 세 시의 먼지\n라디오를 켜 둔 채로\n황동\n창가 자리"],
			["비 오는 날", "재생 목록 · 11곡", "우산 하나\n창틀\n막차 시간표\n젖은 신발"],
			["걸어갈 때", "재생 목록 · 7곡", "성미산로\n가로등 세 개\n아직 켜진 집\n밤 버스"]], "footer": "마지막 재생은 12월 26일 23:08입니다."},
		"health": {"title": "건강", "stats": [["걸음", "9,204"], ["수면", "1시간 40분"], ["평균 수면", "이번 주 3시간"]], "rows": [["12월 25일", "01:09부터 46분 동안 걸음 61"], ["이번 주", "잠든 시각이 매일 새벽 네 시 이후입니다"]], "footer": "12월 25일 새벽, 한 건물 안에서 46분 동안 거의 움직이지 않았습니다.",
			"chart": {"title": "12월 25일, 시간별 걸음", "mark": 1, "bars": [1240, 61, 1310, 0, 0, 0, 0, 0, 0, 40, 210, 380, 520, 260, 190, 330, 480, 610, 390, 150, 90, 60, 20, 0]}},
		"calendar": {"title": "캘린더", "rows": [
			["12월 17일", "윤재 · 성미산로 현장 마감", "공유한 사람: 강윤재\n\n오전에 콘센트, 오후에 문패. 새 입주자는 저녁에 들어온다고 함. 열쇠 없음, 도어락 초기 번호."],
			["12월 24일", "작업실 마감", "오후 7시까지 정리.\n공용 컴퓨터 끄기 전에 주문 파일 옮길 것."],
			["12월 26일", "쓰던 폰 찾아오기", "센터 마감 오후 9시. 신분증.\n취소는 전화로 해 둠."],
			["12월 27일", "일정 없음"]], "footer": "12월 17일은 302호에 새 사람이 들어온 날입니다."},
		"news": {"title": "뉴스", "rows": [
			["날씨", "마포구, 밤사이 흐리고 새벽 한때 빗방울", "27일 밤 마포구에 내리던 비는 오후 11시 전에 그치고, 새벽에 한때 빗방울이 다시 떨어진다. 기온은 영하 1도까지 내려간다.\n\n젖은 골목이 얼 수 있어 이른 아침 출근길에 주의가 필요하다."],
			["사회", "빈집 수리하며 카메라 설치… 입주자는 석 달 뒤에 알았다", "빈집을 고치던 작업자가 새 입주자의 방을 몰래 찍어 온 사실이 뒤늦게 드러났다.\n\n입주자는 벽에 있던 물건을 집을 고친 사람이 두고 간 것으로 여겼다고 말했다. “편하라고 해 준 줄 알고 고맙다는 인사까지 했어요.”\n\n경찰은 같은 작업자가 손댄 다른 집도 확인하고 있다."],
			["지역", "성미산 일대 주말 시장 휴무", "성미산 아래 주말 시장이 연말을 맞아 두 주 동안 쉰다. 상인회는 1월 첫 주말에 다시 문을 연다고 알렸다."],
			["문화", "연희동 소극장 연말 공연 매진", "연희동의 한 소극장이 올리는 연말 낭독 공연이 전 회차 매진됐다. 제목은 「받는 사람 없음」이다."]], "footer": "관심 지역은 마포구입니다."},
		"bank": {"shut": ["은행", "로그인이 만료되었습니다."]},
		"delivery": {"shut": ["배달", "로그인이 만료되었습니다.\n최근 배달지: 마포구 망원동 작업실"]},
		"transit": {"shut": ["교통", "최근 이동\n망원역 → 합정역 (12월 27일 21:08 하차)"]},
		"market": {"shut": ["중고마켓", "로그인이 만료되었습니다."]},
		"browser": {"title": "브라우저", "days": [
			{"day": "12월 27일", "entries": [
				{"id": "web:cafe", "time": "18:50", "title": "성미산로 24시 카페", "hits": [
					["성미산로 근처, 밤새 여는 카페 3곳", "창가 자리와 콘센트가 있는 곳을 모았습니다. 두 곳은 큰길이 내려다보이는 2층입니다."],
					["새벽에 혼자 있어도 괜찮은 자리", "주문은 한 번만 해도 됩니다. 새벽 다섯 시에 한 시간 청소합니다."]]},
			]},
			{"day": "12월 26일", "entries": [
				{"id": "web:tradein", "time": "14:40", "title": "중고폰 보상판매 취소 방문수령", "hits": [
					["보상판매를 취소하려면", "검수가 끝나기 전이면 취소할 수 있습니다. 신분증을 가지고 접수한 매장에 오시면 쓰던 폰을 돌려받습니다."],
					["돌려받은 폰을 바로 쓸 수 있나요", "초기화하지 않았다면 그대로 켜집니다. 선불 유심을 꽂으면 새 번호로 바로 쓸 수 있습니다."]]},
			]},
			{"day": "12월 25일", "entries": [
				{"id": "web:report", "time": "02:34", "title": "빈집 무단침입 불법촬영 제보", "hits": [
					["들어가서 찍은 증거도 증거가 되나요", "상황에 따라 다릅니다. 다만 들어간 사실은 따로 조사를 받습니다."],
					["익명으로 제보할 수 있나요", "가능합니다. 하지만 현장을 본 사람이 누구인지는 결국 묻게 됩니다."]]},
				{"id": "web:trespass", "time": "02:26", "title": "주거침입 초범 처벌", "hits": [
					["문이 열려 있어도 주거침입인가요", "번호를 알고 있었더라도, 사는 사람의 허락이 없었다면 해당할 수 있습니다."],
					["훔친 것이 없어도 처벌받나요", "들어간 것만으로도 문제가 됩니다. 이유가 있었다면 그 이유를 남겨 두라고 합니다."]]},
			]},
			{"day": "12월 24일", "entries": [
				{"id": "web:infrared", "time": "20:19", "title": "적외선 카메라 스마트폰 확인", "hits": [
					["어두운 방에서 폰 카메라로 비춰 보세요", "사람 눈에는 보이지 않는 빛이 화면에는 보랏빛 점으로 나타나기도 합니다."],
					["불을 켜면 왜 안 보이나요", "주변이 밝으면 그 빛은 묻힙니다. 밝은 동안에는 빛을 내지 않는 제품도 있습니다."]]},
				{"id": "web:socket", "time": "20:14", "title": "콘센트형 몰래카메라 구별법", "hits": [
					["충전기처럼 생겼는데 구멍이 하나 더 있다면", "USB 구멍 옆의 작은 점을 보세요. 직접 산 적 없는 어댑터라면 뽑기 전에 사진부터 남기세요."],
					["뽑으면 상대가 아나요", "연결이 끊기면 알림이 가는 제품이 있습니다."]]},
			]},
		]},
		"clock": {"title": "시계", "alarms": [
			{"half": "오전", "time": "6:30", "name": "창밖 확인", "when": "12월 28일", "on": true},
			{"half": "오전", "time": "9:30", "name": "작업실", "when": "월~금", "on": false},
			{"half": "오후", "time": "8:00", "name": "센터 마감 전", "when": "12월 26일", "on": false},
			{"half": "오후", "time": "11:00", "name": "문단속", "when": "매일", "on": false},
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


func threads() -> Array:
	return [
		{
			"id": "yunjae",
			"name": "윤재",
			"preview": "서윤아 전화 좀 받아. 지금 어디야?",
			"time": "23:16",
			"unread": true,
			"messages": [
				{"from": "them", "text": "공용 컴퓨터 네가 켰지. 폴더 열어 봤어?", "time": "19:20", "day": 24},
				{"from": "me", "text": "무슨 폴더?", "time": "19:41", "day": 24},
				{"from": "them", "text": "아니야. 현장 사진이라 지저분해서.", "time": "19:42", "day": 24},
				{"from": "them", "text": "오늘 말한 거, 없던 일로 하자. 네 폰에 있는 것만 나한테 줘.", "time": "21:04"},
				{"from": "me", "text": "폰은 벌써 보낼 데를 정했어.", "time": "21:11"},
				{"from": "them", "text": "어디. 경찰이야?", "time": "21:12"},
				{"from": "me", "text": "아니. 제일 먼저 알아야 하는 사람한테.", "time": "21:18"},
				{"from": "them", "text": "서윤아 전화 좀 받아. 지금 어디야?", "time": "23:16"},
			],
			"replies": [
				{"label": "누구세요?", "answer": "서윤이랑 작업실 같이 쓰는 사람이에요. 그 폰만 돌려받으면 돼요."},
				{"label": "탁자에 둔 걸 어떻게 아세요?", "answer": "…그냥요. 보통 탁자에 두잖아요.", "stays": true},
				{"label": "서윤 씨는 어디 있어요?", "answer": "저도 찾고 있어요. 걔가 요즘 이상한 소리를 하고 다녀요. 믿지 마세요.", "stays": true},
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
				{"label": "따님 폰이 이 주소에 있습니다.", "answer": "이 주소요? 서윤이가 그런 말은 안 했어요. 지금 어디예요?", "next": [
					{"label": "윤재 씨가 폰을 찾으러 온대요.", "answer": "윤재요? 집 고치는 일 하는 그 사람이요? 서윤이가 그 사람한테 폰을 맡긴다고 한 적은 없어요.", "mom_told": true},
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
				{"label": "누구세요?", "answer": "주인을 찾는 사람. 너는 주인이 아니지."},
				{"label": "잘못 보낸 것 같아요.", "answer": "주소는 맞는데. 302호."},
			],
		},
	]


func photos() -> Array:
	return [
		{"id": "p1", "title": "창밖", "scene": "window", "tone": Color(0.16, 0.22, 0.34), "taken": "12월 27일 22:48", "place": "마포구 성미산로", "file": "IMG_1842.JPG", "caption": "길 건너에서 본 건물. 302호 창에만 불이 켜져 있다."},
		{"id": "p4", "title": "메모 사진", "scene": "paper", "tone": Color(0.42, 0.36, 0.28), "taken": "12월 26일 18:05", "place": "위치 없음", "file": "IMG_1830.JPG", "caption": "전원을 끄지 말라는 손글씨. 긴급 연락처를 이 주소로 바꿔 두었다는 문장."},
		{"id": "p5", "title": "버스 창", "scene": "bus", "tone": Color(0.18, 0.28, 0.32), "taken": "12월 26일 23:14", "place": "마포구", "file": "IMG_1831.JPG", "caption": "마포 쪽 버스. 쓰던 폰을 찾아 돌아오는 길. 창 아래쪽에 어두운 패딩이 흐리게 비친다."},
		{"id": "p6", "title": "빈 방", "scene": "room_empty", "tone": Color(0.24, 0.22, 0.28), "taken": "12월 25일 01:09", "place": "위치 없음", "file": "IMG_1804.JPG", "caption": "스탠드 하나만 켜진 빈 방. 침대 옆 콘센트에 검은 어댑터가 꽂혀 있고, 스탠드 선이 거기로 이어진다."},
	]


## Sent by the unknown number. The first was taken in the minute this phone reached the door,
## and the cable is tangled in one and coiled in the other, so whoever took them also handled the phone.
func received_photos() -> Array:
	return [
		{"id": "p2", "title": "문 앞", "scene": "door", "taken": "12월 27일 22:51", "place": "성미산로 12", "file": "IMG_0417.JPG", "camera": "모델 12", "caption": "302호 문 앞에 놓인 이 폰. 충전선이 엉켜 있다. 찍은 건 다른 폰이다."},
		{"id": "p3", "title": "케이블", "scene": "cable", "taken": "12월 27일 22:53", "place": "성미산로 12", "file": "IMG_0418.JPG", "camera": "모델 12", "caption": "2분 뒤. 엉켜 있던 충전선이 가지런히 감겨 있다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "d1", "title": "안에서", "scene": "inside", "taken": "12월 25일 01:14", "place": "위치 없음", "file": "IMG_1805.JPG", "left": "27일", "caption": "현관 안쪽에서 문을 보고 찍었다. 회색 문과 타일, 흩어진 슬리퍼가 당신의 현관과 같다."},
	]


func notes() -> Array:
	return [
		{
			"id": "n1",
			"title": "보내기 전에",
			"when": "12월 27일 21:40",
			"locked": false,
			"body": "전원을 끄지 말 것.\n긴급 연락처를 이 주소로 바꿔 두었다. 이름은 모른다.\n내가 전화를 받지 않으면, 그 사람이 먼저 열어 볼 것이다.",
		},
		{
			"id": "n2",
			"title": "잠긴 메모",
			"when": "12월 27일 22:35",
			"locked": true,
			"body": "윤재에게는 말하지 말 것.\n302호의 불은 내가 켜 두고 나왔다.\n\n그 사람은 불이 켜진 집에는 들어가지 않는다.\n사람이 있다는 뜻이니까.",
		},
		{
			"id": "folder",
			"title": "주소 폴더",
			"when": "12월 24일 19:05",
			"locked": false,
			"body": "작업실 공용 컴퓨터에 폴더가 네 개 있다.\n이름이 전부 주소다. 망원 둘, 성산 하나, 성미산로 12-302.\n\n302 폴더는 12월 17일에 만들어졌다. 안에는 영상과 메모 파일이 있다. 같은 방이 같은 각도로 몇 시간씩.\n침대 옆 벽, 무릎보다 조금 높은 데서 찍고 있다.\n\n메모는 전부 한 줄이다. \"스탠드 옮김\". \"오늘은 11시에 불 끔\".\n이름은 없고 호수만 적혀 있다.\n\n네 곳 다 내가 문패를 만든 집이다.\n호수는 전부 외우는데, 사는 사람 이름은 하나도 모른다. 그 사람들도 이걸 모른다.",
		},
		{
			"id": "n3",
			"title": "장보기",
			"when": "12월 26일 17:20",
			"locked": false,
			"body": "우유\n건전지\n충전 케이블 하나 더",
		},
	]


func calls() -> Array:
	return [
		{"name": "윤재", "kind": "부재중", "time": "23:16", "day": 27, "count": 3},
		{"name": "알 수 없음", "kind": "부재중", "time": "22:58", "day": 27, "count": 1},
		{"name": "엄마", "kind": "수신", "time": "19:40", "day": 27, "count": 1},
		{"name": "윤재", "kind": "발신", "time": "20:57", "day": 26, "count": 1},
	]


func places() -> Array:
	return [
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
			"x": 0.46,
			"y": 0.40,
		},
		{
			"id": "last",
			"name": "성미산로 12",
			"when": "12월 27일 22:51",
			"detail": "이 폰이 302호 문 앞에 도착한 시각. 이 뒤로 위치 서비스가 끊겼다.",
			"x": 0.62,
			"y": 0.56,
		},
		{
			"id": "night",
			"name": "성미산로 12, 3층",
			"when": "12월 25일 01:09",
			"detail": "46분 머물렀다. 이 주소에 남은 가장 오래된 기록이다.",
			"x": 0.68,
			"y": 0.62,
		},
	]


func mails() -> Array:
	return [
		{
			"id": "trade",
			"from": "중고폰 보상센터",
			"subject": "보상 판매 취소 안내",
			"time": "12월 26일 20:31",
			"locked": false,
			"body": "한서윤 님, 신청하신 보상 판매가 취소되었습니다.\n\n기종: 모델 12\n상태: 기기 반환 완료 (12월 26일 방문 수령)\n\n초기화하지 않은 기기는 그대로 다시 쓰실 수 있습니다.",
		},
		{
			"id": "parcel",
			"from": "한빛택배",
			"subject": "배송 완료",
			"time": "12월 3일 16:20",
			"locked": false,
			"body": "망원 작업실 앞으로 상자가 도착했습니다.\n작업실 공용 메일로 함께 안내드립니다.\n\n받는 분: 강윤재\n품목: 콘센트형 어댑터 (녹화 기능) 5개",
		},
		{
			"id": "buyer",
			"from": "중고마켓 알림",
			"subject": "Re: 어댑터 1개만 살 수 있나요",
			"time": "12월 4일 11:20",
			"locked": false,
			"body": "작업실 공용 계정으로 올린 글에 새 답장이 왔습니다.\n\n네, 남은 1개 말씀하신 금액으로 살께요.\n제가 직접 못 가서 그러는데, 퀵으로 중화동 문가영 씨 문 앞에만 두면 되요. 벨 누르지 말고 충전기 사은품처럼 놔두시면 되요.\n입금했습니다.",
		},
		{
			"id": "refund",
			"from": "강윤재",
			"to": "실장님, 참조 망원 작업실",
			"subject": "Re: 성미산로 자재비 정산 건",
			"time": "12월 16일 17:42",
			"locked": false,
			"body": "실장님, 이번 달 현장 네 곳 침대 옆 콘센트 교체비는 청구서에서 뺐습니다. 제 걸로 서비스해 드렸어요.\n\n제가 손댄 집은 새 사람이 들어오고 나서도 잘 쓰는지 한동안 봐야 마음이 놓여서요. 신경 안 쓰셔도 됩니다.\n\n302호는 내일까지 깔끔하게 끝내 놓겠습니다. 작업실 공용 메일에도 같이 남겨 둡니다.\n\n윤재 드림",
		},
		{
			"id": "quick",
			"from": "한빛퀵",
			"subject": "접수 확인",
			"time": "12월 4일 13:47",
			"locked": false,
			"body": "망원 작업실에서 보내신 물품이 접수되었습니다.\n작업실 공용 메일로 함께 안내드립니다.\n\n보내는 분: 강윤재\n받는 곳: 중랑구 중화동, 문가영 님\n품목: 충전 어댑터 1개\n요청: 벨은 누르지 말고 문 앞에 두어 주세요.",
		},
		{
			"id": "keep",
			"from": "서윤",
			"subject": "임시 보관",
			"time": "12월 26일 18:11",
			"locked": false,
			"body": "편지함은 그 방에 도착한 시각으로 잠가 두었다.\n사진은 위치를 남기지 않았다. 지도는 지우지 못했다.",
		},
		{
			"id": "studio",
			"from": "망원 작업실",
			"subject": "12월 현장 정리",
			"time": "12월 18일 11:04",
			"locked": false,
			"body": "이번 달에 마감한 집입니다. 도배와 전기는 윤재 씨가, 문패는 서윤 씨가 맡았습니다.\n\n망원동 2곳\n성산동 1곳\n성미산로 12, 302호 (17일 입주 전 마감)\n\n도어락 초기 번호는 입주하신 분이 직접 바꾸시도록 안내해 주세요.",
		},
		{
			"id": "draft",
			"to": "이 주소의 거주자",
			"from": "임시 보관",
			"subject": "이 주소의 거주자에게",
			"time": "12월 27일 22:30",
			"locked": true,
			"body": "이 주소의 거주자에게.\n\n이름을 몰라서 이렇게 씁니다.\n문에 붙은 302라는 문패는 제가 만들었습니다. 그 안에 누가 사는지는 모릅니다.\n\n폰을 끄지 말아 주세요. 이 안의 기록이 그 사람이 가진 것보다 먼저, 당신에게 있어야 합니다.\n\n나는 그 집에 들어간 적이 없습니다. 창만 봤습니다.\n윤재에게는 말하지 마세요. 그는 폰을 찾으러 왔다고 할 겁니다.\n\n문을 열지 마세요. 그리고 불이 켜져 있던 방을, 한 번만 다시 봐 주세요.",
		},
	]


func cloud_files() -> Array:
	return [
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
	]


func morning_photo() -> Dictionary:
	return {
		"id": "p7",
		"title": "아침 창밖",
		"scene": "watch",
		"taken": "12월 28일 06:40",
		"place": "마포구 성미산로",
		"file": "IMG_1850.JPG",
		"camera": "모델 12",
		"caption": "공유 앨범에 새로 올라온 사진. 302호 창은 켜져 있고, 건물 앞에 사람이 서 있다. 길 건너에서 찍었다.",
	}


## Written the night before and sent on a timer, in the same polite voice as the letter. It must not say who
## took the morning photo, because the first question of the morning asks exactly that.
func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "한서윤 (예약 발송)",
		"to": "이 주소의 거주자",
		"subject": "아침에",
		"time": "12월 28일 06:52",
		"locked": false,
		"body": "이 메일이 도착했다면, 아침까지 버티신 겁니다.\n\n날이 밝아도 문을 열지 마세요. 윤재는 폰만 가지러 오는 게 아닙니다. 벽에 있는 것도 가져가려 할 겁니다.\n\n지금쯤 클라우드의 백업도 열 수 있을 겁니다. 거기에 편지에 쓰지 못한 말을 적어 두었습니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	## Sending one photo too early must not block the question once both have been seen.
	if tid == "unknown" and item in ["p2", "p3"] and run.get("saw_entrance") and run.get("saw_cable") and not run.get("sender_asked"):
		return {"answer": "폰이 놓이는 걸 제일 가까이서 본 사람. 25일에도 여기 있었어.", "asked_sender": true}
	if again:
		return {"answer": _again(tid, run)}
	if tid == "unknown" and item in ["p2", "p3"] and not run.get("sender_asked"):
		return {"answer": "한 장만 보고 뭘 안다는 거야."}
	var said := _said(tid, item, run)
	return {"answer": said if said != "" else _brush(tid, run)}


func _again(tid: String, run: CaseRuntime) -> String:
	match tid:
		"mom":
			return "아까 보내 주신 거 맞죠? 서윤이는 괜찮은 거죠?" if run.call("mom_knows") else "아까 보내 준 거 맞지?"
		"yunjae":
			return "아까 본 기록이네요."
		_:
			return "이미 봤어. 다른 걸 찾아."


func _brush(tid: String, run: CaseRuntime) -> String:
	match tid:
		"mom":
			if run.call("mom_knows"):
				return "저는 그런 건 봐도 잘 몰라요. 서윤이한테 무슨 일 생긴 거면 바로 경찰에 신고해 주세요. 부탁이에요."
			return "엄마는 그런 건 봐도 잘 몰라. 너 지금 어디니. 전화 좀 받아."
		"yunjae":
			return "그런 것까지 보실 필요 없어요. 폰만 탁자에 두시면 제가 조용히 가져갈게요."
		_:
			if run.morning:
				return "그거 말고. 창밖 사진이랑 클라우드부터 봐."
			return "그거 말고. 지금 묻는 것부터 봐." if run.mail_opened else "그거 말고. 편지랑 메일, 지도부터 제대로 봐. 시간 없어."


## A plain line, or [until, before, after]: until is the night question (0 to 3) that has to be solved first,
## so nobody gives an answer away. "morning" and "mom" wait for the morning, or for the mother to know who is writing.
func _said(tid: String, item: String, run: CaseRuntime) -> String:
	var line: Variant = _lines(tid, run).get(item, "")
	if line is String:
		return line
	var ready: bool = run.morning if line[0] is String else run.call("proved", "night", line[0])
	return line[2] if ready else line[1]


func _lines(tid: String, run: CaseRuntime) -> Dictionary:
	match tid:
		"yunjae":
			return {
				"p1": "그 창은 왜 찍었대요. 서윤이가 거기 갔었어요?",
				"p2": "어라, 문 앞에 있던 거네요? 저는 그 시간에 거기 없었어요. 누가 찍은 거예요. 서윤이예요?",
				"p3": "선을 누가 감아 뒀네요. 저는 그 시간에 거기 없었어요. 옆에 누가 있었어요?",
				"p4": "전원을 끄지 말라고요? 끄고 저한테 주세요. 그게 그쪽한테도 좋아요.",
				"p5": "그날 밤 어디 다녀온 거래요. 저한테는 집이라고 했는데.",
				"p6": [0, "어라, 서윤이가 이런 사진도 찍었어요? 남의 집 같은데, 지우시는 게 좋겠어요.", "어, 저건 302호잖아요. 서윤이가 왜 저 날 새벽에 들어가서 찍었지."],
				"d1": "현관 안쪽에서 찍었네요. 그럼 걔가 남의 집에 들어간 거잖아요. 신고할 사람은 걔예요.",
				"note:n1": "서윤이가 요즘 많이 예민해요. 괜히 이상한 말에 흔들리지 마세요.",
				"note:n2": "불을 켜 두고 나갔다고요? …그래서 켜져 있었구나.",
				"note:folder": "아, 그거 현장 마감 사진이에요. 서윤이가 오해를 크게 했네요. 그 메모는 지우세요.",
				"mail:draft": "서윤이가 그런 것까지 썼어요? 직접 만나서 설명드릴게요. 문만 열어 주세요.",
				"mail:keep": "그 방에 도착한 시각이요? 무슨 편지인데요.",
				"mail:parcel": "공구랑 같이 시킨 충전기예요. 콘센트 교체할 때 쓰는 거라. 다섯 개 다 작업실에 있어요.",
				"mail:quick": "남는 거 하나 중고로 팔아서 대신 보내 준 거예요. 신경 안 쓰셔도 돼요.",
				"mail:buyer": "남는 거 하나 판 거예요. 누군지는 저도 몰라요. 그쪽하고는 상관없잖아요.",
				"mail:refund": "맞아요. 제가 손댄 집은 늘 깔끔하게 마무리해 드려요. 그 방은 특히 신경 썼고요.",
				"cam:room": "방 예쁘게 정리해 두셨네요. 그 스탠드, 처음에는 반대쪽에 두셨죠.",
				"cam:room_dark": "…어두워서 잘 안 보이네요. 눈 나빠져요. 폰은 내려놓고 그대로 주무세요.",
				"mail:studio": "그 집 전기는 제가 봤죠. 그러니까 제가 가서 한번 봐 드릴게요.",
				"cloud:vault": "보세요. 들어갔다고 자기 입으로 썼네요. 나쁜 건 걔예요.",
				"cloud:note": "처음 머문 날이요? 서윤이가 거기 간 적이 있어요?",
				"p7": "…누가 찍었어요. 서윤이 지금 어디 있어요.",
				"app:calls": "전화를 왜 안 받으세요. 계속 보고 계시면서.",
				"place:night": "25일 새벽에 거기 46분이나 있었대요? 경찰 부르면 서윤이가 곤란해지는데.",
				"post:plate302": "제가 달아 드린 거 맞아요. 똑바로 달렸죠? 매일 보시잖아요.",
				"post:numbers": "호수만 있으면 됐죠. 누가 사는지는 살다 보면 알게 되니까.",
				"voice:room": "…이거 어디서 녹음한 거래요. 들어갔네요, 걔가.",
				"voice:plate": "그걸 녹음하고 있었어요? 저한테는 말 안 했는데.",
				"web:socket": "서윤이가 그런 걸 찾아봤어요? 요즘 예민하더라고요. 그냥 충전기예요.",
				"web:infrared": "그런 거 따라 하지 마세요. 불은 켜 두시고요. …아니, 편한 대로 하세요.",
				"web:trespass": "보세요. 자기가 뭘 했는지 아는 거예요.",
				"web:tradein": "쓰던 폰을 찾았다고요? 그럼 지금 그 폰을 들고 있겠네요.",
			}
		"unknown":
			var letters := [2, "몇 개인지 세어 봤어? 폴더도 세어 봐.", "친절한 척하면서 네 방 벽에 그걸 꽂아 뒀어. 절대 문 열지 마."]
			return {
				"p1": "그 창, 아직 켜져 있지.",
				"p2": "내가 찍어서 보낸 거잖아. 전원 끄지 마.",
				"p3": "내가 찍어서 보낸 거잖아. 충전선 묶어 뒀으니까, 전원 끄지 마.",
				"p4": "전원을 끄지 마. 그 메모대로.",
				"p5": "유리창에 흐리게 비친 사람. 서윤이지.",
				"p6": [0, "…그 사진, 그냥 넘기지 마. 어디서 본 방 같지 않아?", "침대 옆 벽을 봐. 스탠드 말고. 지금 네 방에도 있는지."],
				"d1": "삭제된 것까지 열었네. …누가 들어갔는지는 나중에 따져. 지금은 문이 먼저야.",
				"note:n1": "그 메모를 읽었구나. 끄지 마.",
				"note:n2": "그 메모는 윤재에게 보내지 마.",
				"note:folder": "네 집만이 아니야. 서윤이가 문패를 만든 집 네 곳이 다 들어 있어.",
				"mail:draft": "읽었으면 문을 열지 마.",
				"mail:keep": "편지함 암호는 그 방에 도착한 시각이야.",
				"mail:parcel": letters,
				"mail:quick": "…잠깐. 하나를 다른 데로 보냈다고? 그건 나도 못 본 메일이야. 나중에 다시 얘기해.",
				"mail:buyer": "이 말투, 윤재는 아니야. …누군지는 나도 몰라.",
				"mail:refund": [2, "한동안 봐야 마음이 놓인다고. 그 말, 두 번 읽어 봐.", letters[2]],
				"cam:room": [0, "낯익지. 어디서 본 방이야?", "…네 방 맞지. 거기 벽에 네가 안 산 물건이 하나 있을 거야."],
				"cam:room_dark": "보라색 점 보이지. 지금도 보고 있어. 얼른 불부터 다시 켜." if run.room_dark else "보라색 점 보이지. 그 사진, 지우지 마.",
				"mail:trade": ["morning", "…그 메일은 지금 볼 거 아니야. 오늘 밤 일이 먼저야.", "…그 메일은 왜 봤어."],
				"mail:studio": "그 집 번호를 아는 사람이 몇 명인지 생각해 봐.",
				"cloud:note": "보안 질문은 네가 맞춰 봐. 답은 적어 두지 않았어.",
				"cloud:vault": "편지에는 창만 봤다고 적혀 있지. 기록은 다르고.",
				"p7": "아침 창밖. 서 있는 사람 말고, 찍은 사람도 생각해 봐.",
				"post:plate302": "그 문패, 네 문에 달린 거야. 단 사람 이름도 거기 있지.",
				"voice:room": "…그건 지운 줄 알았는데.",
				"voice:plate": "커피 두고 간다던 날이네. 다정한 사람이었어. 다들 그렇게 알았고.",
				"web:socket": "찾아본 날짜를 봐. 폴더를 본 날이야.",
				"web:infrared": "그 방법, 기억해 둬. 곧 필요해.",
				"web:trespass": "…그것까지 봤어? 들킬까 봐 무서웠던 거야. 그래도 지금 위험한 건 윤재야.",
				"web:tradein": "…그건 왜 봤어.",
				"app:clock": ["morning", "…신경 쓰지 마. 아침 될 때까지 불만 켜 둬.", "너더러 밖을 보라고 맞춰 둔 알람이네. 십 분 뒤에 사진이 올라왔고."],
				"talk:yunjae": "그 사람 말을 천천히 다시 읽어 봐. 문밖에서 알 수 없는 게 섞여 있어.",
			}
		"mom":
			return _mom_told_who() if run.call("mom_knows") else _mom_unaware()
	return {}


## She thinks her daughter is writing, so she speaks to her daughter.
func _mom_unaware() -> Dictionary:
	return {
		"p1": "여기가 어디야. 밤늦게 밖에 있는 거야?",
		"p2": "네 폰을 왜 남의 집 문 앞에 둬. 무슨 일이야.",
		"p4": "네 글씨네. 전원을 끄지 말라니, 무슨 말이야.",
		"p6": "이 방은 어디야. 네 작업실이 아닌데.",
		"d1": "이 집이 어디야. 너 여기 들어갔어?",
		"note:folder": "남의 집 영상이라니. 잘못한 게 있다더니, 이걸 본 거였어?",
		"mail:draft": "누구한테 쓴 편지야. 문을 열지 말라니. 너 다친 데는 없지?",
		"mail:parcel": "녹화 기능이 뭐야. 집 고치는 사람이 이런 게 왜 필요해.",
		"mail:trade": "그 폰 대학 때 쓰던 거잖아. 팔았다더니 도로 찾았네.",
		"post:plate302": "예쁘게 만들었네. 어릴 때도 이름표를 그렇게 정성껏 썼어.",
		"voice:room": "이거 네 숨소리잖아. 어디야. 울고 있는 거 아니지?",
		"voice:plate": "윤재 목소리네. 너한테 잘해 준다고만 들었는데.",
		"web:trespass": "처벌이라니. 뭘 했길래 이런 걸 찾아봐.",
		"place:night": "그 새벽에 거기는 왜 갔어. 46분이나.",
	}


## She knows a stranger holds the phone.
func _mom_told_who() -> Dictionary:
	return {
		"p1": "그 집 창문이에요? 우리 애가 밖에서 이걸 찍고 있었던 거예요?",
		"p2": "왜 이름도 모르는 분 댁 문 앞에 폰을 두고 갔을까요. 경찰에 알려야 하지 않겠어요?",
		"p4": "서윤이 글씨 맞아요. 급하게 쓸 때 꼭 저렇게 써요.",
		"p6": [0, "이 방은 어디예요. 서윤이 작업실이 아닌데.", "그 댁 방이라고요? 서윤이가 왜 거기를 찍었대요."],
		"d1": [3, "이 집이 어디예요. 서윤이가 여기 들어갔어요?", "남의 집에 들어갔다고요? 잘못한 게 하나 있다더니… 이거였구나."],
		"place:night": [3, "그 새벽에 거기는 왜 갔을까요. 46분이나.", "남의 집에 들어갔다고요? 잘못한 게 하나 있다더니… 이거였구나."],
		"note:n2": "윤재에게 말하지 말라고요? 무슨 일이에요.",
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
		"web:trespass": "처벌이라니. 우리 서윤이가 뭘 했길래 이런 걸 찾아봤을까요.",
	}


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"door":
			return {
				"title": "열린 문",
				"body": "윤재는 폰을 받아 들고도 돌아가지 않습니다. 온 김에 콘센트를 봐 주겠다고 합니다. 당신은 콘센트 이야기를 한 적이 없습니다.\n\n그가 나간 뒤, 침대 옆 벽에는 빈 구멍 두 개만 남았습니다.\n\n알 수 없는 번호는 더 이상 연락하지 않습니다. 나머지 세 집의 주소는 폰과 함께 사라졌습니다.\n\n그날 밤 당신은 불을 끄지 못합니다.",
			}
		"police":
			return {
				"title": "넘겨진 폰",
				"body": "경찰은 벽에서 어댑터를 뽑아 봉투에 담았습니다. 저장된 영상은 열흘 치였습니다. 당신이 이 집에서 산 날 전부입니다.\n\n강윤재는 새벽에 작업실에서 붙잡혔습니다.\n\n빈칸은 하나 남았습니다. 이 폰을 문 앞에 두고, 밤새 불을 지켜본 사람입니다. 알 수 없는 번호는 꺼져 있었습니다. 맞은편 골목에는 젖지 않은 자리 하나만 남아 있었습니다.\n\n고맙다는 말을 어디로 보내야 하는지, 당신은 모릅니다.",
			}
		"light":
			return {
				"title": "켜 둔 불",
				"body": "불을 끄지 않았습니다. 벽의 어댑터에는 수건을 덮었습니다.\n\n새벽 세 시, 도어락 덮개가 올라가는 소리가 났습니다. 번호를 누르는 소리는 나지 않았습니다. 문틈으로 새는 불빛을, 문밖의 사람도 보고 있었습니다.\n\n발소리가 계단을 내려갔습니다. 그리고 알 수 없는 번호가 한 줄을 남깁니다.\n\n아직 켜져 있네.",
			}
		"open":
			return {
				"title": "아침의 문",
				"body": "문을 열자 윤재가 서 있습니다. 그는 폰보다 당신의 어깨 너머, 침대 옆 벽을 먼저 봅니다.\n\n길 건너에 있던 사람이 뛰어왔을 때는 이미 늦었습니다. 폰도 어댑터도 그의 가방 안에 있었습니다.\n\n한서윤은 남의 집에 들어간 일로 혼자 조사를 받습니다. 왜 들어갔는지 보여 줄 기록은 이제 없습니다.\n\n그 기록을 받은 사람은 당신 하나였습니다.",
			}
		"truth":
			return {
				"title": "수신인",
				"body": "길을 건너온 사람은 버스 창에 비치던 그 어두운 패딩 차림이었습니다. 한서윤은 먼저 고개를 숙였습니다. 허락 없이 들어갔다고, 편지에 거짓말을 적었다고 했습니다.\n\n강윤재는 건물 앞에서 붙잡혔습니다. 네 집의 벽에서 어댑터 네 개가 나왔습니다.\n\n경찰서로 가는 차 안에서 한서윤이 물었습니다.\n이름이 어떻게 되세요.\n\n며칠 뒤, 302호 문패 아래에 작은 문패가 하나 더 붙었습니다. 당신의 이름이었습니다.",
			}
		"stay":
			return {
				"title": "켜 둔 아침",
				"body": "문은 열리지 않았습니다. 302호의 불은 아침에도 켜져 있습니다.\n\n윤재는 여덟 시가 넘어서야 자리를 떴습니다. 길 건너의 한서윤도 끝내 올라오지 않았습니다. 당신이 부르지 않았다는 것을 알아들었습니다.\n\n당신은 혼자 어댑터를 뽑고 도어락 번호를 바꿨습니다.\n\n다른 세 집의 창에도 밤마다 불이 꺼집니다. 거기 사는 사람들은 아직 모릅니다. 아는 사람은 이제 둘입니다.",
			}
		_:
			return {
				"title": "그날 밤",
				"body": "불을 끄라는 사람과, 끄지 말라는 사람이 있습니다.\n\n한 사람은 당신이 폰을 탁자에 올려놓은 것을 압니다. 한 사람은 이 폰이 문 앞에 놓인 순간을 압니다.\n\n둘 다, 여기 없으면 모를 일을 알고 있습니다.\n\n한서윤이 당신 앞으로 쓴 편지는 메일함에 잠겨 있습니다.",
			}
