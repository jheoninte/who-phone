class_name CaseData
extends RefCounted

const OWNER_NAME := "한서윤"
const OWNER_SHORT := "서윤"
const PASSCODE := "0308"
const BIRTHDAY_LABEL := "2001년 3월 8일"
const ADDRESS := "서울 마포구 성미산로 12, 302호"
const FIRST_CONTACT := "그 주소, 불이 아직 켜져 있더라."
const CABLE_TEXT := "충전선은 같이 묶어 뒀어. 꺼지면 안 되니까."
const EMERGENCY_NAME := "이 주소의 거주자"

const PASSCODE_HINT := "의료 정보에 적힌 생일의 월과 일을 네 자리로 넣으면 됩니다."


static func threads() -> Array:
	return [
		{
			"id": "yunjae",
			"name": "윤재",
			"preview": "서윤아 전화 좀 받아. 집 앞이야?",
			"time": "23:16",
			"unread": true,
			"messages": [
				{"from": "them", "text": "오늘 말한 거, 아직 유효해?", "time": "21:04"},
				{"from": "me", "text": "응. 폰은 그 주소로 보낼게.", "time": "21:11"},
				{"from": "them", "text": "진짜 괜찮은 거야? 모르는 사람한테.", "time": "21:12"},
				{"from": "me", "text": "모르는 사람이면 긴급 연락처에 안 적었어.", "time": "21:18"},
				{"from": "them", "text": "서윤아 전화 좀 받아. 집 앞이야?", "time": "23:16"},
			],
			"replies": [
				{"label": "지금 받을게요.", "answer": "다행이다. 문 앞에 폰이 없어서 놀랐어. 누구한테도 말하지 마."},
				{"label": "누구세요?", "answer": "…서윤이 아니야? 이 번호 맞지?"},
			],
		},
		{
			"id": "mom",
			"name": "엄마",
			"preview": "밥은 먹었니. 전화해.",
			"time": "19:42",
			"unread": false,
			"messages": [
				{"from": "them", "text": "이번 주말에 올 거지?", "time": "18:10"},
				{"from": "me", "text": "이번엔 못 가. 미안.", "time": "18:22"},
				{"from": "them", "text": "밥은 먹었니. 전화해.", "time": "19:42"},
			],
			"replies": [
				{"label": "먹었어요.", "answer": "그래. 목소리 듣고 싶어서 그랬어."},
				{"label": "나중에 전화할게요.", "answer": "알겠어. 너무 늦게까지 깨어 있지 마."},
			],
		},
		{
			"id": "unknown",
			"name": "알 수 없음",
			"preview": CABLE_TEXT,
			"time": "22:54",
			"unread": true,
			"messages": [
				{"from": "them", "text": "서윤아. 폰을 두고 가면, 주운 사람이 열어 볼 거야.", "time": "22:41"},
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


static func photos() -> Array:
	return [
		{"id": "p1", "title": "창밖", "scene": "window", "tone": Color(0.16, 0.22, 0.34), "taken": "12월 27일 22:48", "place": "마포구 성미산로", "file": "IMG_1842.JPG", "caption": "맞은편 건물, 302호 창에만 불이 켜져 있다."},
		{"id": "p4", "title": "메모 사진", "scene": "paper", "tone": Color(0.42, 0.36, 0.28), "taken": "12월 26일 18:05", "place": "위치 없음", "file": "IMG_1830.JPG", "caption": "전원을 끄지 말라는 손글씨. 긴급 연락처를 이 주소로 바꾸라는 문장."},
		{"id": "p5", "title": "버스 창", "scene": "bus", "tone": Color(0.18, 0.28, 0.32), "taken": "12월 26일 23:14", "place": "마포구", "file": "IMG_1831.JPG", "caption": "전날 밤, 마포 쪽 버스 창에 비친 얼굴."},
		{"id": "p6", "title": "빈 방", "scene": "room", "tone": Color(0.24, 0.22, 0.28), "taken": "12월 25일 01:09", "place": "위치 없음", "file": "IMG_1804.JPG", "caption": "불이 하나 남은 빈 방."},
	]


## Sent by the unknown number. The first was taken in the minute this phone reached the door,
## and the cable only appears in the second, so whoever took them also handled the phone.
static func received_photos() -> Array:
	return [
		{"id": "p2", "title": "문 앞", "scene": "door", "taken": "12월 27일 22:51", "place": "성미산로 12", "file": "IMG_0417.JPG", "camera": "iPhone 12", "caption": "302호 문 앞에 놓인 이 폰. 찍은 건 다른 폰이다."},
		{"id": "p3", "title": "케이블", "scene": "cable", "taken": "12월 27일 22:53", "place": "성미산로 12", "file": "IMG_0418.JPG", "camera": "iPhone 12", "caption": "2분 뒤. 앞 사진에는 없던 케이블이 감겨 있다."},
	]


static func deleted_photos() -> Array:
	return [
		{"id": "d1", "title": "안에서", "scene": "inside", "taken": "12월 25일 01:14", "place": "위치 없음", "file": "IMG_1805.JPG", "caption": "302호 안에서 찍은 사진. 위치 정보는 지워져 있다."},
	]


static func notes() -> Array:
	return [
		{
			"id": "n1",
			"title": "보내기 전에",
			"when": "12월 27일 21:40",
			"locked": false,
			"body": "전원을 끄지 말 것.\n긴급 연락처를 이 주소로 바꿔 두었다.\n내가 전화를 받지 않으면, 그 사람이 먼저 열어 볼 것이다.",
		},
		{
			"id": "n2",
			"title": "잠긴 메모",
			"when": "12월 27일 22:35",
			"locked": true,
			"body": "윤재에게는 말하지 말 것.\n302호의 불은 내가 켜 두고 나왔다.",
		},
		{
			"id": "n3",
			"title": "장보기",
			"when": "12월 26일 17:20",
			"locked": false,
			"body": "우유\n건전지\n충전 케이블 하나 더",
		},
	]


static func calls() -> Array:
	return [
		{"name": "윤재", "kind": "부재중", "time": "23:16", "day": 27, "count": 3},
		{"name": "알 수 없음", "kind": "부재중", "time": "22:58", "day": 27, "count": 1},
		{"name": "엄마", "kind": "수신", "time": "19:40", "day": 27, "count": 1},
		{"name": "윤재", "kind": "발신", "time": "20:57", "day": 26, "count": 1},
	]


const MAIL_PASSCODE := "0109"
const CLOUD_PASSCODE := "1225"


static func places() -> Array:
	return [
		{
			"id": "studio",
			"name": "망원 작업실",
			"when": "12월 26일 18:02",
			"detail": "메모 사진과 가까운 시각. 작업실 앞.",
			"x": 0.22,
			"y": 0.72,
		},
		{
			"id": "hapjeong",
			"name": "합정",
			"when": "12월 27일 21:08",
			"detail": "윤재에게 문자를 보낸 뒤, 이동이 여기서 시작된다.",
			"x": 0.30,
			"y": 0.28,
		},
		{
			"id": "window",
			"name": "성미산로 맞은편",
			"when": "12월 27일 22:46",
			"detail": "약 4분 머물렀다. 창밖 사진과 같은 시각이다.",
			"x": 0.46,
			"y": 0.40,
		},
		{
			"id": "last",
			"name": "성미산로 12",
			"when": "12월 27일 22:51",
			"detail": "마지막 위치. 받은 문 앞 사진과 같은 시각이다. 이 뒤로 위치 서비스가 끊겼다.",
			"x": 0.62,
			"y": 0.56,
		},
		{
			"id": "night",
			"name": "성미산로 12",
			"when": "12월 25일 01:09",
			"detail": "46분 머물렀다. 3층 부근. 빈 방 사진과 같은 시각.",
			"x": 0.68,
			"y": 0.62,
		},
	]


static func mails() -> Array:
	return [
		{
			"id": "parcel",
			"from": "한빛택배",
			"subject": "배송 완료",
			"time": "12월 27일 16:20",
			"locked": false,
			"body": "망원 작업실 앞으로 상자가 도착했습니다.\n부재 시 문 앞에 두었습니다.",
		},
		{
			"id": "keep",
			"from": "서윤",
			"subject": "임시 보관",
			"time": "12월 26일 18:11",
			"locked": false,
			"body": "편지함은 그 방에 도착한 시각으로 잠가 두었다.\n사진은 위치를 남기지 않았다.",
		},
		{
			"id": "studio",
			"from": "망원 작업실",
			"subject": "이번 주 마감",
			"time": "12월 26일 11:04",
			"locked": false,
			"body": "금요일까지 수정본을 보내 주세요.\n연락이 없으면 다음 주로 넘깁니다.",
		},
		{
			"id": "draft",
			"from": "임시 보관",
			"subject": "이 주소의 거주자에게",
			"time": "12월 27일 22:30",
			"locked": true,
			"body": "이 주소의 거주자에게.\n\n폰을 끄지 말아 주세요.\n끄면, 위치를 잃은 사람이 마지막으로 켜져 있던 곳으로 옵니다.\n\n나는 그 집에 들어간 적이 없습니다. 창만 봤습니다.\n윤재에게는 말하지 마세요. 그는 폰을 찾으러 왔다고 할 겁니다.\n\n문을 열지 마세요.",
		},
	]


static func cloud_files() -> Array:
	return [
		{
			"id": "note",
			"title": "백업 메모",
			"locked": false,
			"body": "위치 기록은 지우지 말 것.\n보안 질문은 이 주소에 처음 머문 날이다.\n월과 일, 네 자리.",
		},
		{
			"id": "places",
			"title": "위치 기록 사본",
			"locked": false,
			"body": "12월 25일 기록이 남아 있다.\n원본 사진은 최근 삭제된 항목으로 옮겨졌다.\n잠긴 백업을 열기 전에는 복구되지 않는다.",
		},
		{
			"id": "vault",
			"title": "삭제된 사진",
			"locked": true,
			"body": "복구된 기록\n\n12월 25일 01:09. 성미산로 12, 302호.\n불은 켜져 있었고, 안에는 사람이 없었다.\n나는 들어갔다.\n\n편지에는 창만 봤다고 적었다.\n그 사람이 문을 열게 하려면, 들어간 사실은 남겨 두면 안 된다.",
		},
	]


## Yunjae's side of the call, shown as live captions because the game has no voice acting.
static func call_lines() -> Array:
	return ["여보세요? 서윤이 맞지.", "…왜 말이 없어.", "문 앞에 있던 폰, 누가 가져갔어?", "누구한테도 말하지 마."]


static func morning_photo() -> Dictionary:
	return {
		"id": "p7",
		"title": "아침 창밖",
		"scene": "watch",
		"taken": "12월 28일 06:40",
		"place": "마포구 성미산로",
		"file": "IMG_1850.JPG",
		"caption": "맞은편에 사람이 서 있다. 302호 창의 불은 아직 켜져 있다.",
	}


static func morning_mail() -> Dictionary:
	return {
		"id": "morning",
		"from": "서윤",
		"subject": "아침에",
		"time": "12월 28일 06:52",
		"locked": false,
		"body": "윤재가 오면 문을 열지 마.\n그는 폰을 가지러 오는 게 아니야.\n창밖을 먼저 봐.",
	}


static func morning_ending(ending_id: String) -> Dictionary:
	match ending_id:
		"open":
			return {
				"title": "아침의 문",
				"body": "문을 열자 윤재가 서 있습니다. 그는 폰을 받아 들고, 창밖은 보지 않습니다.\n\n맞은편에 서 있던 사람은 그사이 자리를 비웠습니다.",
			}
		"truth":
			return {
				"title": "다음 날",
				"body": "한서윤은 12월 25일 새벽에 302호에 들어갔습니다. 창만 봤다는 편지는, 그 사실을 숨기려고 쓰였습니다.\n\n수신인을 이 주소의 거주자로 적은 이유는, 그 방에 남은 사람이 먼저 폰을 열게 하기 위해서였습니다.",
			}
		_:
			return {
				"title": "켜 둔 아침",
				"body": "문은 열리지 않았습니다. 302호의 불은 아침에도 켜져 있습니다.\n\n맞은편의 사람은, 불이 꺼질 때까지 자리를 뜨지 않았습니다.",
			}


static func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"door":
			return {
				"title": "열린 문",
				"body": "윤재가 돌아왔습니다. 그는 폰을 가져가며, 아무에게도 말하지 말라고 다시 말합니다.\n\n문이 닫힌 뒤 복도의 불은 꺼져 있습니다. 그 집에 들어간 적이 없다는 편지는, 01:09의 위치 기록과 맞지 않습니다.",
			}
		"police":
			return {
				"title": "넘겨진 폰",
				"body": "다음 날 아침, 경찰이 폰을 가져갑니다.\n\n의료 정보를 다시 열자 긴급 연락처 칸은 비어 있습니다. 누가 그 칸을 지웠는지는 통화 기록에 남아 있지 않습니다.",
			}
		"light":
			return {
				"title": "켜 둔 불",
				"body": "문은 열리지 않았습니다. 새벽, 알 수 없는 번호가 한 줄을 남깁니다.\n\n아직 켜져 있네. 그 집에 있는 사람은 그대로 두자.\n\n01:09의 위치 기록은 지워지지 않은 채 남아 있습니다.",
			}
		_:
			return {
				"title": "그날 밤",
				"body": "한서윤의 폰은 아직 켜져 있습니다.\n수신인은 이 주소의 거주자입니다.\n불을 끄지 말라는 말이\n이 집을 가리키고 있습니다.",
			}
