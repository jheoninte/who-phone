class_name TaxiCase
extends CaseFile
## Case 5, "야간 택시": a passenger left the phone on the seat in Hapjeong,
## and two numbers ask for it back with different stories.

const VOICEMAIL_OPEN := "지안아, 나 괜찮아. 머리만 좀 아파. 너 어디야."
const VOICEMAIL_NIGHT := "[무언가 두드리는 소리] 잠깐만, 누가… [들리지 않음]"
const VOICEMAIL_CLEAR := "[문 두드리는 소리] 잠깐만, 누가 왔다.\n\n(문 너머) 하린아, 언니야. 문 열어."
const SCREEN_WAKE := [
	{"minute": 1, "time": "02:21", "cause": "도경의 문자"},
	{"minute": 4, "time": "02:24", "cause": "하린의 전화"},
	{"minute": 9, "time": "02:29", "cause": "도경의 문자"},
	{"minute": 14, "time": "02:34", "cause": "도경의 문자"},
	{"minute": 15, "time": "02:35", "cause": "화면 사용 · 약 5분", "length": 5},
]
const JIAN_LINES := [
	"제 폰 도둑맞았어요. 합정역 4번 출구 앞 편의점입니다. 빌린 폰으로 보냅니다.",
	"망원 쪽에서 전화 왔으면 절대 주지 마세요. 그 여자가 훔친 겁니다.",
	"아저씨, 검은 후드 코트 입고 있었어요. 제발 여기로 돌려주세요.",
]
const SAFE_REPLY := {"choice_id": "c5_reply_opt_safe_pickup", "label": "네, 금방 가겠습니다.", "answer": "그래요. 열어 보지는 마세요.", "stays": true}
const NAME_REPLY := {"choice_id": "c5_reply_opt_02", "label": "기록에는 임지안입니다. 머리는요?", "answer": "언니 명의로 쓴 폰이라 그래요. 저는 단발이고, 망원 오피스텔에 혼자 살아요. 확인만 하지 말고 빨리 오세요.", "caught_name": true, "stays": true}
const DROP_REPLY := {"choice_id": "c5_reply_opt_03", "label": "손님은 합정에서 내렸습니다.", "answer": "중간에 잠깐 내렸다가 걸어왔어요. 폰 화면만 끄고 계세요. 2분이면 나갈게요.", "caught_drop": true, "stays": true}
const EXPOSE_REPLY := {"choice_id": "c5_reply_opt_04", "label": "임도경 씨죠? 하린이 아니에요.", "answer": "보셨네요. 하린 아니에요. 지안이 언니예요. 그 안에 집안일이 다 들어 있어요. 지금 내려가고 있으니 거기 서 계세요.", "expose": true, "stays": true}
const SAW_HIDDEN := "그 사진은 보지 마세요. 폰은 잠근 채로 두세요."
const SAW_CHAT := "그 대화는 지운 줄 알았어요. 열지 말았어야 해요."
const SAW_NOTE := "그 메모는 집안일이에요. 폰을 가져오세요. 거기 서 계세요."
const FIRST_JIAN := "아저씨 이 문자 보시죠"
const HERE := "아저씨, 저쪽 골목 비상등 켜진 택시 맞죠? 그 여자 말 듣지 마세요. 3분이면 갑니다."
const HERE_REPLIES := [
	{"choice_id": "c5_reply_opt_read_note", "label": "메모를 읽었어요.", "answer": "그럼 제가 왜 폰을 두고 내렸는지 아시겠네요. 망원 쪽에는 주지 마세요.", "waits": 3},
	{"choice_id": "c5_reply_opt_wait_for_police", "label": "경찰이 오기 전에는 못 드려요.", "answer": "경찰이요? 저는 폰만 받으러 가는 거예요.", "waits": -2},
]
const READ_NO_ANSWER := "읽고도 답이 없네요. 아직 합정 쪽에 있어요."
const SECOND_CALL := ["아저씨, 제 폰이에요.", "망원에서 온 전화는 받지 마세요.", "저는 합정에 있어요."]
const SECOND_DECLINED := "안 받으셔도 돼요. 그거 제 폰이에요. 망원에서 온 전화는 받지 마세요. 저는 아직 합정에 있어요."
const SECOND_CUT := "끊으셨네요. 그거 제 폰이에요. 저는 합정에 있어요. 망원에는 주지 마세요."
const SECOND_TAKEN := "기사님, 저는 합정에 있어요. 그 폰은 망원에 주지 마세요."
const SISTER_WAIT := "기사님, 지금 어디세요? 망원 골목으로 오고 계시죠? 안 보여서요."
const SISTER_WAIT_READ := "읽고 계신 거 알아요. 폰 화면만 끄고 와 주세요."
const SISTER_CLOSE := "움직이지 마세요. 300m 앞입니다. 폰 그대로 건네시면 돈은 말씀하신 대로 드립니다."
const MORNING_PUSH := "아침이에요. 그 폰, 아직 차에 있죠. 상수동 소식은 보셨나요."


func _init(edition := "kr") -> void:
	id = "taxi"
	save_name = "case_taxi.save"
	title = "방금 내린 손님입니다"
	blurb = "당신은 야간 택시 기사입니다. 합정에서 내린 손님의 폰이 뒷좌석에 남아 있고, 하린이라는 사람이 그 폰을 가져다 달라고 합니다."
	notice = "사고와 은폐를 다룹니다."
	genre = "범죄 드라마"
	level = "어려움"
	tags = ["사고", "은폐"]
	price = "₩5,500"
	prologue = [
		{"scene": "taxi_wallpaper", "title": "방금 내린 손님", "body": "26년째 밤에 택시를 몹니다.\n손님의 이름은 묻지 않습니다.\n다만 내린 뒤에는\n들어갈 때까지 전조등을 켜 둡니다.\n그래서 어디서 내렸는지는\n틀린 적이 없습니다."},
		{"scene": "taxi_coat", "title": "검은 코트", "body": "새벽 2시 18분, 상수동.\n젖은 코트를 입은 사람이 탔습니다.\n우산은 없었습니다.\n망원동까지 가자더니\n한 바퀴만 돌아 달라고 했습니다.\n라디오는 켜 두라고 했습니다."},
		{"scene": "taxi_street", "title": "합정에서", "body": "2시 40분.\n손님은 집까지 가지 않고\n합정역 뒷길에서 내렸습니다.\n가로등 밑에서 한 번 돌아보았습니다.\n차가 아니라\n뒷좌석을 보는 것 같았습니다."},
		{"scene": "taxi_seat", "title": "뒷좌석", "body": "폰 하나가 놓여 있었습니다.\n떨어뜨린 자리가 아니라\n가운데에, 반듯하게.\n소리는 꺼져 있었습니다.\n암호도 없었습니다."},
		{"scene": "taxi_mirror", "title": "새벽 2시 47분", "body": "창문을 내리고 뒷길을 보았지만\n손님은 이미 없었습니다.\n와이퍼가 두 번 지나갔습니다.\n그때 소리 없이 폰 화면이 켜졌습니다.\n저장되지 않은 번호였습니다."},
	]
	clock = [23, 2, 47, 38]
	night_until = [23, 3, 55]
	morning_until = [23, 7, 50]
	morning_clock = [23, 7, 10, 23]
	battery_timeline = [[23, 2, 47, 38], [23, 3, 55, 31], [23, 7, 10, 23], [23, 8, 0, 21]]
	wallpaper = "taxi_wallpaper"
	home_dim = 0.34

	owner = "임지안"
	owner_short = "지안"
	age = "만 31세"
	birthday = "1995년 4월 18일"
	passcode = ""
	emergency_name = "언니"
	emergency_detail = "저장되지 않은 번호 · 휴대전화"
	strangers = ["010-****-7741", "010-****-9012"]
	contacts = [
		{"name": "정하린", "thread": "harin"},
		{"name": "010-****-7741", "thread": "sister"},
		{"name": "010-****-9012", "thread": "unknown"},
	]
	call_results = {"sister": "busy", "unknown": "busy"}

	first_thread = "unknown"
	first_text = "아저씨 이 문자 보시죠"
	caller = "010-****-7741"
	caller_id = "sister"
	call_lines = [
		"(나) 여보세요. 택시 기사입니다. 손님이 폰을 두고 내리셔서요.",
		"…기사님. 방금 망원동에서 내린 손님인데요.",
		"뒷좌석에 폰을 두고 내렸어요. 제 우산도 거기 있을 거예요.",
		"망원 골목 끝 편의점 앞으로 와 주실 수 있을까요? 요금은 따로 드릴게요.",
	]
	followup = {
		"thread": "sister",
		"accepted": "통화 고마워요. 열어 보지 말고 망원 골목 끝 편의점 앞으로 와 주세요.",
		"declined": "전화를 안 받으시네요. 저 하린이에요. 방금 망원동에서 내리면서 뒷좌석에 폰을 두고 왔어요. 제 우산도 거기 있을 거예요. 열어 보지 말고 망원 골목 끝 편의점 앞으로 가져다 주세요.",
		"cut": "전화가 끊겼네요. 저 하린이에요. 방금 망원동에서 내린 손님인데, 뒷좌석에 폰을 두고 왔어요. 제 우산도 거기 있을 거예요. 열어 보지 말고 망원 골목 끝 편의점 앞으로 와 주세요.",
	}
	missed = 0
	read_mail = ["ride", "fare"]

	inquiry = {"morning": {"thread": "detective", "steps": [_cabin_question(), _voicemail_question()]}}
	moments = {
		"night": {"thread": "sister", "question": "기사님, 지금 어디세요? 폰은 언제 받을 수 있을까요?", "replies": [
			{"choice_id": "c5_night_opt_taxi_dokyeong", "label": "언니분께 드릴게요.", "answer": "고마워요. 폰 그대로 가져와 주세요.", "ending": "taxi_dokyeong"},
			{"choice_id": "c5_night_opt_taxi_police", "label": "지구대에 맡길게요.", "answer": "경찰이요? 그 폰은 집 일이에요.", "ending": "taxi_police"},
			{"choice_id": "c5_night_opt_taxi_keep", "label": "합정으로 돌아갈게요.", "answer": "", "ending": "taxi_keep"},
		]},
		"morning": {"thread": "detective", "question": "어디로 모실까?", "replies": [
			{"choice_id": "c5_morning_opt_taxi_morning_dokyeong", "label": "제가 대신 말할게요.", "answer": "", "morning": "taxi_morning_dokyeong"},
			{"choice_id": "c5_morning_opt_taxi_morning_jian", "label": "집 앞까지 모실게요.", "answer": "", "morning": "taxi_morning_jian"},
			{"choice_id": "c5_morning_opt_taxi_morning_dark", "label": "가시던 곳까지 갈게요.", "answer": "", "morning": "taxi_morning_dark"},
		]},
	}
	epilogue = {
		"ending": "taxi_morning_dark", "only": true, "case": "addressee", "title": "성미산로 12", "last_pause": 3.0, "next": "처음부터 다시",
		"body": "이틀 뒤, 12월 25일 새벽.\n비가 그친 길에서 한 사람이 탔습니다.\n목적지는 성미산로 12.\n\n그 사람은 집 앞에서 한참 창을 올려다보았습니다.\n3층에는 불이 꺼져 있었습니다.\n\n당신은 아무것도 묻지 않았습니다.\n들어갈 때까지 전조등을 켜 두었습니다.\n잠시 뒤, 3층 창에 불이 켜졌습니다.\n\n이틀이 더 지나면, 그 집 문 앞에 휴대폰 하나가 놓입니다.",
	}
	continues = "taxi_keep"
	continue_label = "아침까지 기다리기"
	morning_photo_id = "morningseat"
	morning_messages = [
		{"thread": "sister", "text": "기사님, 지안이 좀 설득해 주세요. 변호사는 제가 구할게요. 이번에도 제가 다 책임질게요."},
		{"thread": "detective", "text": "새벽에 402호 신고하신 기사님 맞으시죠. 남기철입니다. 아래층에서 2시 31분에 큰 소리를 들었습니다. 그 시각에 임지안 씨가 어디 있었는지가 중요합니다."},

	]

	mail_passcode = ""
	mail_home = "메일"
	mail_sealed = ""
	mail_prompt = ""
	album_passcode = "0402"
	album_prompt = "앨범을 열려면\n상수동 402호를 네 자리로 넣으십시오."
	note_passcode = "0240"
	note_decoy = "0241"
	note_decoy_hint = "앱이 적은 시각이 아닐지도 모른다. 내가 적은 시각은 따로 있다."
	note_prompt = "이 메모는 잠겨 있습니다.\n손님이 실제로 내린 시각을 네 자리로 입력하세요."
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
	camera = {"scene": "taxi_mirror", "title": "백미러", "caption": "백미러에 비친 합정 뒷길. 사람은 보이지 않는다."}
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
	extras = ["voicemail", "music", "health", "calendar", "news", "browser", "clock"]
	everyday = ["bank", "market", "delivery", "transit", "lighting"]
	life = []
	var case_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lifestyle/taxi.json"))
	device_visual = case_data.get("deviceVisual", {})
	var life_config: Dictionary = case_data["lifestyleApps"]
	pockets = {
		"market": life_config["fleamarket"].merged({"title": life_config["fleamarket"]["appName"], "locale_id": locale_id}),
		"delivery": life_config["parcel"].merged({"title": life_config["parcel"]["appName"]}),
		"transit": {"title": "교통", "rows": [["연희동 소극장 → 망원역", "12월 22일 21:40 하차 · 버스"]]},
		"lighting": life_config["lightingTimer"].merged({"title": life_config["lightingTimer"]["appName"]}),
		"voicemail": {"title": "음성 메시지", "records": {
			"c5_ev_voicemail_night": {"title": "하린의 음성 메시지", "record": "02:24 · 14초\n" + VOICEMAIL_OPEN + "\n" + VOICEMAIL_NIGHT},
			"c5_ev_voicemail_clear": {"title": "하린의 음성 메시지 · 다시 듣기", "record": "02:24 · 14초\n" + VOICEMAIL_OPEN + "\n" + VOICEMAIL_CLEAR},
		}},
		"screen_wake": {"title": "설정", "records": {
			"phone:wake": {"title": "화면 켜짐 기록", "record": "02:21 도경의 문자\n02:24 하린의 전화\n02:29 도경의 문자\n02:34 도경의 문자\n02:35 화면 사용 · 약 5분"},
		}},
		"driver": {"title": "기사석", "records": {
			"driver:cabin_raw": {"title": "실내 영상 원본", "record": "2020년 1월 4일 21:05. 뒷좌석에 사람이 있다. 블랙박스 시계는 실제 날짜와 다르다.", "scene": "taxi_cabin_lit"},
			"driver:aligned": {"title": "맞춘 화면", "record": "2026년 12월 23일 02:24, 02:29, 02:34. 폰 화면 켜짐 간격과 실내 영상이 일치한다. 검은 코트의 임지안이 뒷좌석에 있다.", "scene": "taxi_cabin_lit"},
			"driver:log": {"title": "운행일지 12월 23일", "record": "상수동에서 한 사람을 태워 합정역 뒷길에서 세움."},
			"driver:front": {"title": "내린 손님", "record": "전방 영상. 합정역 뒷길 가로등 아래, 검은 코트의 손님.", "scene": "taxi_street"},
			"driver:umbrella": {"title": "우산 없음", "record": "02:18 상수동 골목. 손님 한 사람. 검은 코트가 젖어 있었고 우산은 없었음."},
			"driver:first_call": {"title": "첫 전화 기록", "record": "02:47 · 7741. 망원동에서 내렸고 뒷좌석에 우산을 두고 왔다는 말."},
		}},
		"music": {"title": "음악", "now": "밤 운전", "detail": "일시 정지 · 01:46", "elapsed": "1:12", "length": "3:40", "rows": [["밤 운전", "재생 목록 · 11곡"], ["아침", "재생 목록 · 6곡"]], "footer": "01:46에 멈춘 뒤로 다시 재생하지 않았습니다."},
		"health": {"title": "건강", "stats": [["심박", "01:21 · 132"], ["걸음", "01:54 이후 적음"], ["수면", "기록 없음"]], "rows": [["오늘 밤", "01:21 이후 심박이 높게 유지됨"]], "footer": "최근 기록은 이 휴대폰에 저장되어 있습니다."},
		"calendar": {"title": "캘린더", "rows": [["12월 22일", "22:10 입금"], ["12월 23일", "상수 402"], ["12월 24일", "추심 예정"]], "footer": "24일 이후 일정은 비워 두었습니다."},
		"news": {"title": "뉴스", "rows": [["날씨", "마포구, 새벽까지 비"], ["교통", "합정 이면도로, 빗길 서행"], ["지역", "망원시장 새벽 배송 지연"]], "footer": "관심 지역은 마포구입니다."},
		"bank": {"title": "은행", "balance": "25,014,200원", "account": "주거래 · 생활비", "rows": [["12월 22일", "22:10 · 입금 25,000,000원 · 임도경"], ["12월 22일", "메모 · 합의 마무리"], ["12월 21일", "편의점 · 2,400원"]], "footer": "입금자명은 임도경이고, 메모는 합의 마무리입니다."},
	}


	var browser_history: Array = case_data.get("browser", [])
	if edition == "jp":
		var jp_data := preload("res://scripts/cases/japanese_case_apps.gd").load_pilot(self)
		browser_history = jp_data.get("browser", [])
		var voices: Dictionary = pilot_story["voicemailRecords"]
		for variant in ["night", "clear"]:
			var voice: Dictionary = voices[variant]
			var record: Dictionary = pockets["voicemail"]["records"][voice["evidenceId"]]
			record["title"] = "凛の留守番電話" + ("・聞き直し" if variant == "clear" else "")
			record["record"] = "02:24 · 14秒\n%s\n%s" % [voices["opening"], voice["subtitle"]]
		inquiry["morning"]["steps"][1]["near"]["c5_ev_voicemail_night"] = voices["night"]["morningRejectReply"]
	_fill_phone_apps(edition == "jp", browser_history)
	var market: Dictionary = pockets["market"]
	market["records"] = {}
	for listing: Dictionary in market["listings"]:
		var evidence: Dictionary = listing.get("evidence", {})
		if not evidence.get("unlockOnView", false):
			continue
		var prices: Array = listing.get("priceHistory", [listing["price"]]).map(func(price: int) -> String:
			return LifeApp.won(price, false, market["currencyCode"]))
		market["records"][evidence["evidenceId"]] = {
			"title": evidence["shareLabel"],
			"record": "%s · %s\n%s\n%s" % [LifeApp.display_date(listing["date_parts"], false, locale_id),
				listing["statusLabel"], listing["title"], " → ".join(prices)],
			"replies": evidence["replies"],
		}


func _fill_phone_apps(japanese: bool, browser_history: Array) -> void:
	var health: Dictionary = pockets["health"]
	health["charts"] = [{"title": "今夜の心拍数" if japanese else "오늘 밤 심박수", "labels": ["01:21"], "bars": [132], "unit": " bpm", "line": true}]
	if japanese:
		health["stats"] = [["心拍数", "01:21 · 132"], ["歩数", "01:54以降は少なめ"], ["睡眠", "記録なし"]]
		health["rows"] = [["今夜", "01:21以降、心拍数が高い状態が続いています。"]]
		health["footer"] = "最近の記録はこの端末に保存されています。"
	var music: Dictionary = pockets["music"]
	var night_list := "夜の運転" if japanese else "밤 운전"
	var morning_list := "朝" if japanese else "아침"
	var bus := "夜のバス" if japanese else "밤 버스"
	var window := "窓辺の席" if japanese else "창가 자리"
	music.merge({
		"now": "夜を走る" if japanese else "밤 운전", "detail": night_list, "songs": {bus: "night_bus", window: "window_seat"},
		"covers": {night_list: "taxi_wallpaper", morning_list: "life_dk_cafe"},
		"rows": [[night_list, "4曲" if japanese else "재생 목록 · 4곡", "%s\n%s\n%s" % [
			"夜を走る" if japanese else "밤 운전", bus, "ワイパーの跡\n閉店のあと" if japanese else "와이퍼 자국\n셋업 끝나고"]],
			[morning_list, "3曲" if japanese else "재생 목록 · 3곡", "%s\n%s" % [
				window, "湯気の向こう\n最初の青信号" if japanese else "커피 김 너머\n첫 파란불"]]],
		"played_at": {night_list: "01:46"}, "footer": "",
	}, true)
	pockets["news"]["rows"] = [
		["天気", "都内では明け方まで雨", "深夜は西側の住宅街でも雨が続きます。朝の通勤時間帯は橋の手前や横断歩道で滑らないよう注意してください。"] if japanese else
			["날씨", "마포구, 새벽까지 비", "새벽까지 가는 비가 이어집니다. 해 뜨기 전에는 한강 쪽에서 바람이 강해 빗길 보행에 주의해야 합니다."],
		["交通", "住宅街の生活道路、雨で徐行", "夜間は住宅街の路面が見えづらくなっています。歩行者が多い通りでは速度を落としてください。"] if japanese else
			["교통", "합정 이면도로, 빗길 서행", "비가 온 뒤 좁은 생활도로의 시야가 나빠졌습니다. 야간 운행 차량은 골목 입구와 횡단보도에서 서행해 주세요."],
		["地域", "早朝の搬入が一部遅れる見通し", "雨による荷物の積み替えで、商店街の朝の搬入が一部遅れる見通しです。開店時間の変更は各店舗が案内します。"] if japanese else
			["지역", "망원시장 새벽 배송 지연", "비를 피해 하역 장소를 옮기면서 일부 가게의 식재료 반입이 늦어집니다. 영업 시작 시각은 각 점포에서 안내합니다."],
		["舞台", "朗読劇『宛先のない手紙』に当日席", "年末の朗読劇で、当日のキャンセル分だけを受付で案内します。開場までの待ち時間は建物内の案内に従ってください。"] if japanese else
			["문화", "낭독극 「받는 사람 없음」 취소표 현장 안내", "연희동 소극장이 연말 낭독극의 당일 취소표를 안내합니다. 현장 대기는 공연장 안에서 시작하며 좌석이 생기는 순서대로 입장합니다."],
		["暮らし", "冷え込みを受け、学生寮が防寒対策を案内", "都内の学生寮で共有部の防寒対策を呼びかけています。不具合に気づいた場合は夜間の窓口へ。"] if japanese else
			["생활", "대학 생활관, 한파 대비 시설 점검", "서울 시내 일부 생활관이 공용 복도와 외부 계단을 점검합니다. 야간에는 결빙 구역 출입을 피하라고 안내했습니다."],
	]
	if japanese:
		pockets["news"]["footer"] = "登録地域は東京都です。"
	var topics := [
		["個人再生の相談に必要なもの", "暮らしの相談室", "毎月の収入と支出をメモしておくと、初回の相談が進めやすくなります。"] if japanese else
			["개인회생 첫 상담 준비물", "생활 상담 게시판", "월 수입과 고정 지출부터 적어두면 첫 상담 때 설명하기 편합니다."],
		["中古レンズ 売却相場", "中古機材の価格メモ", "箱がない場合でも、動作とレンズの状態が分かる写真を添えると比較しやすくなります。"] if japanese else
			["중고 렌즈 판매 시세", "중고 장비 시세 게시판", "박스가 없으면 렌즈 상태와 작동 여부를 먼저 적어 두세요."],
		["深夜 コインランドリー 営業時間", "深夜営業の確認", "営業時間は店舗ごとに異なります。出かける前にお店の案内を確認してください。"] if japanese else
			["심야 무인 빨래방 영업시간", "동네 생활 정보", "무인으로 운영해도 자정에 문을 닫는 곳이 있습니다. 출발 전에 영업시간을 확인하세요."],
	]
	var entries: Array = []
	for i in topics.size():
		var topic: Array = topics[i]
		entries.append({"id": "web:taxi_%s" % ["budget", "lens", "laundry"][i],
			"time": ["18:42", "16:15", "14:18"][i], "title": topic[0], "hits": [[topic[1], topic[2]]]})
	pockets["browser"] = {"title": "ブラウザ" if japanese else "브라우저",
		"days": [{"day": LifeApp.display_date({"month": 12, "day": 22}, false, locale_id), "entries": entries}],
		"open_tabs": [entries[0]["id"], entries[1]["id"], entries[2]["id"]], "bookmarks": [entries[1]["id"]],
		"draft_query": "コインランドリー 乾燥だけ" if japanese else "빨래방 건조기만"}
	for search: Dictionary in browser_history:
		var date := LifeApp.display_date(search["date_parts"], false, locale_id)
		pockets["browser"]["days"].append({"day": date, "entries": [{
			"id": search["id"], "title": search["query"], "time": LifeApp.display_time(search["minutes"]),
			"shareable": false, "hits": [[search["query"], search["snippet"]]],
		}]})
	pockets["clock"] = {"title": "アラーム" if japanese else "알람", "footer": "", "alarms": [
		{"half": "PM" if japanese else "오후", "time": "7:30", "time_minutes": 1170,
			"name": "劇場入り" if japanese else "극장 콜타임", "when": "公演日" if japanese else "공연일", "on": false},
		{"half": "AM" if japanese else "오전", "time": "8:10", "time_minutes": 490,
			"name": "姪の登園を確認" if japanese else "이서 등원 확인", "when": "平日" if japanese else "월~금", "on": false},
	]}


func _cabin_question() -> Dictionary:
	return {
		"ask": "폰이 그 택시에 있었다는 건 압니다. 사람이 타고 있었다는 건 뭐로 압니까?",
		"step_id": "c5_morning_s1",
		"choices": [
			{"choice_id": "c5_morning_s1_opt_ride_app", "label": "택시 앱 기록이요.", "answer": "택시 앱에는 망원동에서 내렸다고 나옵니다. 기사님이 내려 준 곳과 다르고요."},
			{"choice_id": "c5_morning_s1_opt_cabin_camera", "label": "실내 블랙박스요.", "answer": "얼굴과 어젯밤 시각이 함께 나오는 화면을 보내 주십시오.", "right": true},
			{"choice_id": "c5_morning_s1_opt_my_memory", "label": "제가 기억합니다.", "answer": "믿습니다. 그런데 기억은 서류에 못 붙입니다."},
		],
		"proof": ["driver:aligned"],
		"near": {
			"driver:cabin_raw": "얼굴은 보이는데 시계가 2020년입니다. 어젯밤이라는 걸 보여 주실 수 있습니까?",
			"phone:wake": "시각은 정확합니다. 누가 들고 있었는지는 없습니다.",
			"driver:log": "26년 치 일지면 저도 믿고 싶습니다. 그런데 손으로 쓴 겁니다.",
			"note:leave": "본인이 했다고 적은 글입니다. 이걸로는 그 시각에 어디 있었는지 알 수 없습니다.",
		},
		"done": "2시 24분, 창에 머리를 기대고 있네요. 29분에도, 34분에도 그대로고요. …2시 31분에 임지안 씨는 402호에 없었습니다.",
		"weak": "뒷좌석에 누가 타고 있었는지, 그 시각과 함께 확인할 수 있습니까?",
		"hint": "설정의 화면 켜짐 기록과 기사석의 실내 영상에서 불빛 사이 간격을 맞추세요.",
	}


func _voicemail_question() -> Dictionary:
	return {
		"ask": "그럼 그 시각에, 402호에는 누가 있었습니까?",
		"step_id": "c5_morning_s2",
		"choices": [
			{"choice_id": "c5_morning_s2_opt_harin_alone", "label": "하린 씨 혼자요.", "answer": "아래층에서는 큰 소리가 나기 전에 말소리를 들었다고 합니다. 혼자는 아니었습니다."},
			{"choice_id": "c5_morning_s2_opt_dokyeong", "label": "임도경 씨요.", "answer": "본인은 3시가 넘어서 갔고 그때는 이미 늦었다고 했습니다. 그 전에 402호에 있었다는 기록이 있습니까?", "right": true},
			{"choice_id": "c5_morning_s2_opt_downstairs", "label": "아래층 사람이요.", "answer": "신고해 주신 분입니다. 올라가지는 않았습니다."},
		],
		"proof": ["c5_ev_voicemail_clear"],
		"near": {"c5_ev_voicemail_night": "끝부분이 안 들립니다. 조용한 데서 다시 들어 보시죠.",
			"talk:sister": "가서 봤다고는 했네요. 본인 말로는 3시가 넘어서랍니다. 시각이 나오는 게 필요합니다."},
		"done": "‘언니야. 문 열어.’ …2시 24분. 정하린 씨는 살아 있었고, 문밖에 임도경 씨가 있었습니다.",
		"weak": "그 시각에 402호에 누가 있었는지 확인할 수 있는 기록이 필요합니다.",
		"hint": "시동이 꺼지고 비가 그친 아침에 음성 메시지의 ‘소리 키워 다시 듣기’를 누르세요.",
	}


func new_run() -> CaseRuntime:
	return TaxiRun.new()


func new_story() -> StoryDirector:
	return TaxiStory.new()


func notices() -> Array:
	return [
		{"app": "messages", "title": "택시 호출", "body": "호출이 02:41에 완료 처리되었습니다. 하차 장소 망원동.", "thread": "ride", "time": "02:41"},
		{"app": "messages", "title": "010-****-7741", "body": "원본 지운 거 맞지? 답장해.", "thread": "sister", "time": "2:36"},
		{"app": "bank", "title": "은행", "body": "입금 25,000,000원 · 임도경 · 합의 마무리", "time": "22:10"},
	]


func threads() -> Array:
	return [
		{"id": "ondam", "name": "온담은행", "service": true, "preview": "예약 이체 등록 · 임도경 25,000,000원", "time": "23:20", "day": 22, "unread": true,
			"messages": [
				{"from": "them", "text": "입금 25,000,000원 · 임도경", "time": "22:10", "day": 22},
				{"from": "them", "text": "예약 이체 등록 25,000,000원. 받는 분 임도경. 12월 23일 09:00. 메모: 돌려줄게", "time": "23:20", "day": 22},
			], "replies": []},
		{"id": "detective", "name": "남 형사", "preview": "", "time": "07:10", "day": 23, "unread": false, "messages": [], "replies": []},
		{
			"id": "sister",
			"name": "010-****-7741",
			"preview": "원본 지운 거 맞지? 답장해.",
			"time": "2:36",
			"day": 23,
			"unread": true,
			"messages": [
				{"from": "them", "text": "들어갔어?", "time": "22:38", "day": 22},
				{"from": "them", "text": "보낸 2,500 챙겼지? 하린이한테 원본 받기 전엔 집 오지 마.", "time": "22:42", "day": 22},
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
			"preview": "호출이 02:41에 완료 처리되었습니다.",
			"time": "02:41",
			"day": 23,
			"unread": false,
			"messages": [
				{"from": "them", "text": "02:18 승차. 상수–합정 인근. 목적지 망원동. 선결제 완료.", "time": "2:18", "day": 23},
				{"from": "them", "text": "호출이 02:41에 완료 처리되었습니다. 하차 장소 망원동.", "time": "02:41", "day": 23},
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
				{"choice_id": "c5_reply_opt_13", "label": "누구세요?", "answer": "임지안이에요. 기사님이 합정에서 내려 준 사람이에요. 폰은 제가 두고 내린 거예요.", "named": true, "stays": true},
			],
		},
	]


func calls() -> Array:
	return [
		{"name": "언니", "person_id": "sister", "kind": "missed", "time": "02:44", "day": 23, "count": 1},
		{"name": "언니", "person_id": "sister", "kind": "missed", "time": "02:42", "day": 23, "count": 1},
		{"name": "하린", "person_id": "harin", "kind": "missed", "time": "02:24", "day": 23, "count": 1, "long": "음성 메시지 14초"},
		{"name": "119", "kind": "outgoing", "time": "02:12", "day": 23, "count": 1, "long": "연결 안 됨 · 0초"},
		{"name": "언니", "person_id": "sister", "kind": "outgoing", "time": "22:15", "day": 22, "count": 1, "long": "1분 4초"},
		{"name": "오세라 감독님", "kind": "incoming", "time": "15:20", "day": 20, "count": 1, "long": "3분 5초"},
		{"name": "하린", "person_id": "harin", "kind": "incoming", "time": "13:04", "day": 20, "count": 1, "long": "3분 12초"},
	]


func photos() -> Array:
	return [
		{"id": "selfie", "title": "이 꼴로 가도 돼?", "scene": "taxi_selfie", "taken": "12월 23일 00:31", "place": "마포구 상수동", "file": "IMG_4084.JPG", "caption": "젖은 검은 후드 코트를 입은 임지안이 거울을 보고 있다. 긴 머리가 젖어 있고, 창밖은 밤이다."},
		{"id": "face", "title": "하린", "scene": "taxi_face", "taken": "11월 2일 15:20", "place": "마포구 망원동", "file": "IMG_3814.JPG", "caption": "정하린의 연락처 사진. 회색 니트."},
		{"id": "bath", "title": "욕실", "scene": "taxi_bath", "taken": "12월 19일 08:11", "place": "마포구 망원동", "file": "IMG_3889.JPG", "caption": "세면대 컵에 색이 다른 칫솔 두 개가 꽂혀 있다. 사람은 보이지 않는다."},
	]


const SISTER_CAPTURE := """12월 22일 22:44
도경: 하린아, 언니야. 그거 언니한테 주면 안 될까.
하린: 언니, 이거 지안이 인생이에요.
도경: 언니 인생도 있어. 이서도 있고.
하린: 알아요. 그래서 석 달 기다렸잖아요. 언니가 먼저 말하길.
도경: 얼마면 돼?
하린: …돈 얘기 하지 마세요. 저 언니 좋아했어요."""


func hidden_photos() -> Array:
	return [
		{"id": "sister_capture", "title": "너희 언니", "scene": "taxi_sister_capture", "taken": "12월 22일 23:46 받음", "place": "위치 없음", "file": "Screenshot_2244.JPG", "caption": SISTER_CAPTURE},
		{"id": "room", "title": "빈 방", "scene": "taxi_room", "taken": "12월 23일 01:28", "place": "마포구 상수동", "file": "IMG_4079.JPG", "caption": "불이 거의 꺼진 방. 의자가 넘어져 있고, 탁자 위 종이컵과 바닥의 흰 봉투가 보인다. 사람은 없다."},
		{"id": "coat", "title": "젖은 코트", "scene": "taxi_coat", "taken": "12월 23일 01:48", "place": "마포구 상수동", "file": "IMG_4083.JPG", "caption": "욕실 바닥에 젖은 검은 후드 코트와 가방이 뭉쳐 있다. 얼룩은 보이지 않고, 물기만 있다."},
	]


func deleted_photos() -> Array:
	return [
		{"id": "door", "title": "402호", "scene": "taxi_door", "taken": "12월 23일 01:36", "place": "마포구 상수동", "file": "IMG_4081.JPG", "left": "29일", "caption": "닫힌 문 위에 402가 붙어 있다. 복도에는 사람이 보이지 않는다."},
		{"id": "chat", "title": "01:22 캡처", "scene": "taxi_chat", "taken": "12월 23일 01:22", "place": "위치 없음", "file": "Screenshot_0122.JPG", "left": "29일", "caption": "정하린과의 대화 캡처. 01:21에 '지안아 잠깐만'이 있고, 그 아래는 비어 있다. 삭제 표시가 붙어 있다."},
	]


func notes() -> Array:
	return [
		{"id": "leave", "title": "내린 뒤에", "when": "12월 23일 02:38", "month": 12, "day": 23, "locked": true,
			"body": "이걸 읽는 분께.\n\n저는 임지안입니다. 오늘 새벽 2시 9분에 상수동 402호에서 제가 정하린을 죽였습니다.\n\n가방을 서로 당기다가 제가 놓았습니다. 하린이가 책상에 부딪혔고, 숨을 안 쉬었습니다.\n\n119를 누르다가 언니한테 먼저 연락했습니다. 언니가 간호사라서요. 언니가 가서 봤는데 이미 늦었다고 했습니다.\n\n언니는 아무 잘못이 없습니다. 하린이는 나쁜 말을 한 적이 없습니다. 이틀만 기다려 달라고 한 제가 나쁩니다.\n\n이 폰은 경찰에 주세요. 저도 곧 가겠습니다."},
		{
			"id": "home",
			"title": "귀가",
			"when": "12월 22일 22:42", "month": 12, "day": 22,
			"locked": false,
			"body": "원본 받기 전에는 집에 가지 말 것.\n위치는 켜 둔다.",
		},
		{
			"id": "debt",
			"title": "추심",
			"when": "12월 21일 15:10", "month": 12, "day": 21,
			"locked": false,
			"body": "12월 24일 강제추심.\n미납 원리금 24,180,000원.",
		},
	]


func places() -> Array:
	return [
		{"id": "police_walk", "name": "경찰서 걸어서", "when": "최근 검색 02:38", "detail": "합정역 뒷길에서 경찰서까지 걸어서 18분.", "x": 0.68, "y": 0.57},
		{"id": "walk_home", "name": "집까지 걷기", "when": "자주 가는 길", "detail": "합정역 뒷길에서 망원동 집까지 걸어서 21분.", "x": 0.64, "y": 0.38},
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
			"name": "합정역 뒷길",
			"when": "12월 23일",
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
		{"id": "insurance", "from": "다온손해보험", "subject": "사고 접수 확인", "time": "09월 22일 09:30", "sort_minutes": 446970, "locked": false,
			"body": "사고 일시: 9월 22일 01:40\n장소: 서교동 이면도로\n신고 운전자: 임지안\n진술서에 기재된 운전자 이름으로 접수했습니다."},
		{"id": "repair", "from": "한길공업사", "subject": "수리 접수증", "time": "09월 24일 11:20", "sort_minutes": 449960, "locked": false,
			"body": "고객명: 임도경\n연락처: 010-****-7741\n접수: 정하린\n내용: 앞 범퍼, 오른쪽 전조등 교체\n요청: 블랙박스 떼어서 폐기\n\n추석 연휴라 부품은 다음 주에 들어옵니다.\n소개해 주신 임지안 님께도 함께 보내 드립니다. 다음에 오시면 커피 살게. (이건 회사 말고 내가)"},
		{
			"id": "debt",
			"from": "캐피탈 채권관리팀",
			"subject": "[최종 독촉] 09/22 합의금 대납 대출금 미납 안내",
			"time": "12월 21일 14:30", "sort_minutes": 584070,
			"locked": false,
			"body": "임지안님, 상환 기한 경과로 오는 12월 24일 강제추심 절차가 예정되어 있습니다.\n미납 원리금: 24,180,000원",
		},
		{
			"id": "ride",
			"from": "택시 호출",
			"subject": "승차 안내",
			"time": "12월 23일 02:18", "sort_minutes": 586218,
			"locked": false,
			"body": "02:18 승차.\n상수–합정 인근에서 탔고, 목적지는 망원동입니다.\n선결제가 완료되었습니다.",
		},
		{
			"id": "fare",
			"from": "택시 호출",
			"subject": "하차 영수증",
			"time": "12월 23일 02:41", "sort_minutes": 586241,
			"locked": false,
			"body": "완료 시각 02:41\n완료 장소 망원동\n위치 기록의 마지막 지점은 합정입니다.",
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
			"body": "00:42 상수동 오피스텔 인근.\n01:28 빈 방.\n01:36 402호 문. 이후 삭제됨.\n01:49 거울.\n02:18 승차. 목적지 망원.\n02:41 망원 도착으로 처리됨. 이 폰의 마지막 위치는 합정.",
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
		"time": "12월 24일 09:12", "sort_minutes": 588072,
		"locked": false,
		"body": "12월 24일 아침, 마포구 상수동 오피스텔 402호에서 20대 여성이 숨진 채 발견되었습니다.\n경찰은 출입 기록을 확보했습니다.\n\n같은 밤 호출은 02:41에 망원 완료로 처리되었지만, 위치 기록의 마지막 지점은 합정입니다.",
	}


func reaction(tid: String, item: String, run: CaseRuntime, again: bool) -> Dictionary:
	if tid == "detective":
		if again:
			return {"answer": "같은 자료는 한 번만 기록해 두겠습니다."}
		if item == "sister_capture":
			return {"answer": "정하린 씨가 왜 원본을 안 줬는지는 알겠습니다."}
		return {"answer": "자료 받았습니다. 확인해 보겠습니다."}
	if run.morning:
		return {}
	if again:
		return {"answer": _again(tid)}
	var market_record: Dictionary = pockets["market"]["records"].get(item, {})
	var market_reply: String = market_record.get("replies", {}).get(tid, "")
	if not market_reply.is_empty():
		return {"answer": market_reply}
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
			"mirror": "뒷길이 비어 있다고요. 폰만 가져다 주세요.",
			"face": "하린이 사진이네요. 폰만 가져다 주세요.",
			"bath": "칫솔이 두 개라고요. 그건 집안일이에요.",
			"room": "그 방은 보지 마세요. 폰을 가져오세요.",
			"coat": "비에 젖은 옷이네요. 망원으로 오세요.",
			"selfie": "그 사진은 다른 사람한테 보내지 마세요. 화면만 꺼 주세요.",
			"door": "402호 사진이 왜 당신 손에 있어요.",
			"chat": "그 대화는 지운 줄 알았어요. 열지 말았어야 해요.",
			"note:leave": "그 메모까지 봤군요. 거기 서 계세요.",
			"mail:repair": "09/22 건은 이미 끝난 일이에요.",
			"mail:debt": "지안이 빚은 제가 막고 있어요.",
		},
		"unknown": {
			"face": "그 사진은 하린이예요.",
			"selfie": "그날 밤 그 코트를 입고 있었어요. 망원에는 주지 마세요.",
			"coat": "비에 젖어서 벗어 둔 거예요.",
			"room": "그 방은 하린이 방이에요. 저는 불을 끄고 나왔어요.",
			"door": "402호 문이에요. 그 사진은 지웠어야 했어요.",
			"chat": "하린이가 원본을 안 줬어요. 그 캡처는 망원에 보여 주지 마세요.",
			"note:leave": "읽으셨으면 아시겠죠. 망원에는 주지 마세요.",
			"bath": "하린이 집 욕실이에요.",
		},
	}
	return str(lines.get(tid, {}).get(item, ""))


func scene(ending_id: String) -> Array:
	match ending_id:
		"taxi_dokyeong":
			return [
				[0.5, "clock", [23, 4, 5]],
				[0.5, "hear", "car_door", "[망원 골목 끝 편의점. 뒷문이 열린다.]", -13.0, 0],
				[2.0, "voice", "(도경) 고맙습니다. 이거 드세요. 밤새 고생하셨어요."],
				[2.4, "taxi_delete_voicemail"],
				[2.6, "taxi_delete_chat"],
				[2.6, "taxi_look_at_note"],
				[3.0, "voice", "(도경) 기사님 차 카메라요. 시계 맞아요?"],
				[2.0, "paper", {"title": "백미러 너머", "office": "망원", "button": "안 맞아요."}],
				[0.5, "paper_off"],
				[0.4, "voice", "(도경) …다행이네요."],
				[2.8, "off"],
			]
		"taxi_police":
			return [
				[0.5, "clock", [23, 4, 12]],
				[0.5, "paper", {"title": "습득물 접수증", "office": "지구대", "rows": [["물품", "휴대전화 1대"], ["습득 장소", "택시 뒷좌석"]]}],
				[3.2, "paper_off"],
				[0.8, "paper", {"title": "운행일지", "office": "12월 23일", "rows": [["04:20", "홍대"], ["04:55", "공덕"], ["05:30", "서울역"]]}],
				[3.5, "paper_off"],
				[0.5, "clock", [23, 6, 18]],
				[1.1, "voice", "[블랙박스. 오래된 실내 영상부터 덮어쓰는 중.]"],
				[2.5, "clock", [23, 7, 40]],
				[0.6, "voice", "(남 형사) 폰이 택시에 있었다는 건 압니다. 사람이 있었다는 건 뭐로 압니까?"],
				[2.4, "taxi_overwritten"],
			]
		"taxi_keep":
			return [
				[0.5, "clock", [23, 4, 3]],
				[0.5, "hear", "door", "[빨래방 앞. 뒷문이 열렸다 닫히는 소리]", -13.0, 0],
				[2.0, "voice", "(지안) …왜 오셨어요."],
				[2.0, "paper", {"title": "빨래방 앞", "office": "합정", "button": "아직 덜 내려 드려서요."}],
				[0.5, "paper", {"title": "기사석", "office": "실내 영상은 시동이 켜져 있는 동안 덮어씁니다.", "button": "시동 끄기"}],
				[0.4, "paper_off"],
				[0.5, "taxi_engine_off"],
				[1.4, "clock", [23, 4, 18]],
				[0.5, "voice", "(119) 402호 신고하신 분이죠. 문을 열었습니다. …한 분 계셨는데, 신고하시기 한참 전에 이미 숨지신 것 같습니다."],
				[5.0, "voice", "(지안) 살아 있다면서요."],
			]
		"taxi_morning_dokyeong":
			return [
				[0.5, "clock", [23, 8, 10]],
				[0.6, "paper", {"title": "진술서", "office": "참고인 제출", "rows": [["진술인", "택시 기사"], ["승차", "상수동 골목"], ["탑승자", "임지안"], ["하차", "합정역 뒷길"], ["실내 영상", "남 형사에게 제출"], ["음성 메시지", "남 형사에게 제출"]]}],
				[4.2, "paper_off"],
				[0.5, "say", "detective", "임도경 씨는 402호 일을 인정했습니다."],
				[2.5, "say", "detective", "9월 사고는 부인합니다. 운전은 동생이 했다고 합니다. 임지안 씨는 아무 말도 안 합니다."],
				[2.4, "taxi_show_insurance"],
				[3.6, "voice", "(지안) 기사님이 다 말해 주셨잖아요. 저는 됐어요."],
			]
		"taxi_morning_jian":
			return [
				[0.5, "clock", [23, 8, 5]],
				[0.6, "hear", "car_door", "[망원동 집 앞. 뒷문이 닫힌다.]", -11.0, 0],
				[2.0, "voice", "(이서) 이모! 트리 불 켜 줘!"],
				[2.4, "voice", "(도경) 지안아. 나 잠깐 못 들어가. 이서 유치원 좀 데려다줘."],
				[3.4, "voice", "(도경) …그리고 그날 운전, 그거는 그냥 두자. 이서한테는 나밖에 없어."],
				[4.0, "voice", "(지안) …응."],
				[2.2, "clock", [23, 8, 42]],
				[0.5, "say", "ondam", "예약 이체가 취소되었습니다."],
			]
		"taxi_morning_dark":
			return [
				[0.5, "clock", [23, 7, 52]],
				[0.6, "hear", "taxi_engine_start", "[시동이 켜지고 무전기가 잠깐 치직거린다.]", -12.0, 0],
				[0.6, "paper", {"title": "증거 목록", "office": "남기철 형사에게 제출", "rows": [], "button": "목록 확인"}],
				[0.4, "paper_off"],
				[0.5, "clock", [23, 8, 0]],
				[0.5, "taxi_reserved_message"],
				[4.0, "hear", "taxi_horn", "[뒤차가 짧게 경적을 울린다.]", -13.0, 0],
				[1.4, "paper", {"title": "신호가 바뀌었습니다", "office": "합정", "button": "출발"}],
				[0.4, "paper_off"],
				[0.5, "clock", [23, 8, 7]],
				[0.7, "voice", "(지안) 이 폰, 여기 두고 내릴게요. 이따 형사님이 가지러 오신대요."],
				[2.6, "paper", {"title": "경찰서 앞", "office": "뒷좌석", "button": "또 두고 내리세요?"}],
				[0.4, "paper_off"],
				[0.6, "voice", "(지안) 어젯밤에도 두고 내린 거 아니에요. 기사님한테 드린 거예요."],
				[3.6, "taxi_unlock_notice"],
				[1.8, "voice", "(지안) 이름도 안 물어보시고, 들어갈 때까지 불 켜 두신다고 했잖아요. 그런 사람은 안 버릴 것 같았어요. …이번에는 제 자리에 앉을게요."],
				[4.6, "hear", "car_door", "[뒷문이 닫히는 소리]", -11.0, 0],
				[0.7, "taxi_headlights"],
				[1.5, "clock", [23, 9, 20]],
				[0.5, "taxi_insurance_update"],
				[2.6, "clock", [23, 9, 30]],
				[0.5, "taxi_relation_call"],
				[0.9, "paper", {"title": "참고인 확인", "office": "남 형사", "rows": [["관계", ""]], "button": "방금 내린 손님입니다."}],
				[0.5, "paper_off"],
				[0.5, "taxi_final_reply"],
			]
	return []


func ending(ending_id: String) -> Dictionary:
	match ending_id:
		"taxi_dokyeong":
			return {"title": "지워진 2시 24분", "body": "아침 여덟 시, 임지안은 경찰서에서 자기가 하지 않은 일을 말했습니다. 언니가 옆에서 손을 잡아 주었습니다. 이번이 두 번째였습니다."}
		"taxi_police":
			return {"title": "덮어쓴 밤", "body": "당신은 본 대로 말했습니다. 임지안은 하지 않은 대로 말했습니다. 기록이 남은 쪽은 임지안의 말이었습니다."}
		"taxi_keep":
			return {"title": "꺼진 시동", "body": "그 사람은 밤새 뒷좌석에 있었습니다. 당신은 라디오를 켜 주고 싶었지만, 시동을 걸 수 없었습니다."}
		"taxi_morning_dokyeong":
			return {"title": "대신 앉은 사람", "body": "당신은 본 것을 모두 말했습니다. 9월의 운전석은 보지 못했습니다. 그 자리에는 아직 임지안의 이름이 앉아 있습니다."}
		"taxi_morning_jian":
			return {"title": "불 켜진 집 앞", "body": "당신은 손님을 집 앞까지 모셨습니다. 들어갈 때까지 불도 켜 두었습니다. 그 집에서 무슨 부탁을 받는지는, 전조등이 닿지 않는 곳이었습니다."}
		_:
			return {"title": "방금 내린 손님입니다", "body": "당신은 한 사람을 두 번 태웠습니다. 두 번째에는, 그 사람이 가려던 곳에서 내려 주었습니다."}
