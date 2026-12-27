class_name CaseData
extends RefCounted

const OWNER_NAME := "한서윤"
const OWNER_SHORT := "서윤"
const PASSCODE := "0308"
const BIRTHDAY_LABEL := "2001년 3월 8일"
const ADDRESS := "서울 마포구 성미산로 12, 302호"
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
				{"label": "지금 받을게요.", "answer": "다행이다. 문 앞에 두고 갈게. 누구한테도 말하지 마."},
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
			"preview": "그 주소, 불이 아직 켜져 있더라.",
			"time": "23:02",
			"unread": true,
			"messages": [
				{"from": "them", "text": "서윤아. 폰 두고 가면 내가 주운 사람이 열 거야.", "time": "22:41"},
				{"from": "them", "text": "그 주소, 불이 아직 켜져 있더라.", "time": "23:02"},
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
		{"id": "p2", "title": "현관 앞", "scene": "door", "tone": Color(0.28, 0.24, 0.20), "taken": "12월 27일 22:51", "place": "성미산로 12", "file": "IMG_1843.JPG", "caption": "302호 문 앞 바닥에 폰이 놓여 있다."},
		{"id": "p3", "title": "충전 케이블", "scene": "cable", "tone": Color(0.20, 0.20, 0.22), "taken": "12월 27일 22:53", "place": "성미산로 12", "file": "IMG_1844.JPG", "caption": "폰에 케이블이 감겨 있다. 전원은 켜진 채로 보인다."},
		{"id": "p4", "title": "메모 사진", "scene": "paper", "tone": Color(0.42, 0.36, 0.28), "taken": "12월 26일 18:05", "place": "위치 없음", "file": "IMG_1830.JPG", "caption": "전원을 끄지 말라는 손글씨. 긴급 연락처를 이 주소로 바꾸라는 문장."},
		{"id": "p5", "title": "버스 창", "scene": "bus", "tone": Color(0.18, 0.28, 0.32), "taken": "12월 26일 23:14", "place": "마포구", "file": "IMG_1822.JPG", "caption": "전날 밤, 마포 쪽 버스 창에 비친 얼굴."},
		{"id": "p6", "title": "빈 방", "scene": "room", "tone": Color(0.24, 0.22, 0.28), "taken": "12월 25일 01:09", "place": "위치 없음", "file": "IMG_1804.JPG", "caption": "불이 하나 남은 빈 방."},
	]


static func notes() -> Array:
	return [
		{
			"id": "n1",
			"title": "보내기 전에",
			"locked": false,
			"body": "전원을 끄지 말 것.\n긴급 연락처를 이 주소로 바꿔 두었다.\n내가 전화를 받지 않으면, 그 사람이 먼저 열어 볼 것이다.",
		},
		{
			"id": "n2",
			"title": "잠긴 메모",
			"locked": true,
			"body": "윤재에게는 말하지 말 것.\n302호의 불은 내가 켜 두고 나왔다.",
		},
		{
			"id": "n3",
			"title": "장보기",
			"locked": false,
			"body": "우유\n건전지\n충전 케이블 하나 더",
		},
	]


static func calls() -> Array:
	return [
		{"name": "윤재", "kind": "부재중", "time": "23:16"},
		{"name": "윤재", "kind": "부재중", "time": "23:14"},
		{"name": "윤재", "kind": "부재중", "time": "23:11"},
		{"name": "엄마", "kind": "수신", "time": "19:40"},
		{"name": "알 수 없음", "kind": "부재중", "time": "22:58"},
	]
