class_name LostApps
extends RefCounted
## What is in 문가영's other apps. She left this phone to be read, so every one of them opens. None of them names the
## station she got off at: that is the last question of the night, and only the locked note and the map know it.

const BANK := "온담은행"


static func pockets() -> Dictionary:
	return {
		"health": {"title": "건강", "stats": [["어제 걸음", "6,204"], ["어젯밤 수면", "2시간 50분"], ["평균 수면", "3시간 20분"]], "rows": [
			["12월 11일", "23:08부터 00:04까지 걸음 1,840, 그 뒤로 0"],
			["12월 9일", "22:15부터 4분 동안 심박수 121 bpm, 같은 시각 걸음 0"],
			["12월 5일~11일", "평균 수면 3시간 20분, 매일 새벽 네 시 전에 깼습니다"],
		], "footer": "12월 11일 23:08부터 00:04까지 걸음 1,840. 그 뒤로 걸음 0.",
			"charts": [
				{"title": "자정을 넘긴 걸음 · 12월 11~12일", "mark": 0, "labels": ["23:08–00:00", "00:00–00:04", "00:04 이후"], "bars": [1606, 234, 0], "unit": "보"},
				{"title": "12월 9일 · 심박수와 움직임", "mark": 1, "labels": ["22:15 전", "22:15–22:19", "22:19 이후"], "bars": [null, 121, null], "unit": " bpm", "line": true, "sample_notes": ["", "같은 시간 걸음 0보"]},
				{"title": "최근 7일 수면", "mark": 6, "labels": ["12/5", "12/6", "12/7", "12/8", "12/9", "12/10", "12/11"], "bars": [248, 218, 196, 235, 180, 153, 170], "unit": "분", "tint": "5552a2"},
			]},
		"calendar": {"title": "캘린더", "rows": [
			["11월 19일", "오후 2시", "제목 없음\n메모: 없음"],
			["12월 2일", "치과", "오전 10시 10분, 면목 바른치과\n메모: 10분 일찍"],
			["12월 10일", "관리비 이체", "매달 10일\n이번 달은 냈다."],
			["12월 11일", "야근", "오후 9시까지"],
			["12월 12일", "언니 만나는 날", "종일\n메모: 콩이한테도 인사하고 오기"],
			["12월 15일", "치과 스케일링 체크", "오전 중에 전화하기"],
		], "footer": "12월 12일, 언니 만나는 날.\n11월 19일 오후 2시, 제목 없는 일정이 하나 있습니다."},
		"music": {"title": "음악", "now": "막차 시간표", "detail": "잠 못 드는 밤", "elapsed": "2:11", "length": "3:20",
			"played_at": {"잠 못 드는 밤": "12월 11일 23:42", "산책길": "2024년 10월"},
			"songs": {"창가 자리": "window_seat", "사포질 소리": "sandpaper", "막차 시간표": "last_bus", "라디오를 켜 둔 채로": "radio_left_on", "오후 세 시의 먼지": "dust_at_three"},
			"covers": {"출근길": "lost_platform", "잠 못 드는 밤": "life_gy_window", "산책길": "gy_path"}, "rows": [
				["출근길", "재생 목록 · 14곡", "창가 자리\n일곱 시 반\n환승 통로\n겨울 아침\n식은 커피"],
				["잠 못 드는 밤", "재생 목록 · 9곡", "막차 시간표\n라디오를 켜 둔 채로\n창문 닫고\n복도 센서등\n새벽 세 시\n아직 깨어 있음"],
				["산책길", "재생 목록 · 11곡", "오후 세 시의 먼지\n작은 발소리\n가을 저녁\n공원 벤치\n집에 가는 길"],
			], "footer": "마지막 재생은 12월 11일 23:42, 막차 시간표입니다.\n'산책길'은 2024년 10월 뒤로 재생한 적이 없습니다."},
		"clock": {"title": "시계", "alarms": [
			{"half": "오전", "time": "7:50", "time_minutes": 470, "name": "언니 전화", "when": "12월 12일", "on": true},
			{"half": "오전", "time": "7:30", "time_minutes": 450, "name": "출근", "when": "월~금", "on": false},
			{"half": "오후", "time": "7:30", "time_minutes": 1170, "name": "콩이 산책", "when": "매일", "on": false},
			{"half": "오후", "time": "9:00", "time_minutes": 1260, "name": "콩이 저녁 약", "when": "매일", "on": false},
			{"half": "오후", "time": "11:05", "time_minutes": 1385, "name": "나가기", "when": "12월 11일", "on": false},
		], "footer": "켜 둔 알람은 12월 12일 오전 7:50, 언니 전화입니다.\n마지막으로 끈 알람은 12월 11일 오후 11:05, 나가기입니다."},
		"browser": {"title": "브라우저", "open_tabs": ["web:lasttrain", "web:share", "web:order"],
			"bookmarks": ["web:sleep"], "draft_query": "막차 유실물 확인", "days": [
			{"day": "12월 11일", "date_parts": {"month": 12, "day": 11}, "entries": [
				{"id": "web:share", "time": "21:40", "title": "폰을 두고 나가면 위치가 어떻게 보이나요", "hits": [
					["공유를 끄면 상대에게 알림이 갈 수 있습니다", "앱에 따라 '위치 공유가 해제되었습니다'라는 안내가 상대의 화면에 남습니다."],
					["알리지 않고 끄는 방법이 있나요", "기기를 두고 움직이면 위치는 그 기기가 있는 곳으로 나옵니다."]]},
				{"id": "web:lasttrain", "time": "21:32", "title": "지하철 막차 유실물 어디로", "hits": [
					["종점 역무실에서 보관하고, 확인한 뒤 돌려줍니다", "막차에서 나온 물건은 종점의 야간 근무자가 대장에 적습니다."],
					["다음 날 찾으러 가도 되나요", "신분증이 필요합니다. 본인이 아니면 관계를 확인합니다."]]},
			]},
			{"day": "12월 10일", "date_parts": {"month": 12, "day": 10}, "entries": [
				{"id": "web:sokcho", "time": "22:50", "title": "속초 심야버스 예매", "hits": [
					["출발 뒤에는 환불되지 않습니다", "심야 우등은 출발 10분 전까지 자리에 앉아 주세요."],
					["혼자 가기 좋은 겨울 바다", "새벽에 내리면 문을 연 곳이 많지 않습니다."]]},
			]},
			{"day": "12월 9일", "date_parts": {"month": 12, "day": 9}, "entries": [
				{"id": "web:doorlock", "time": "22:40", "title": "도어락 번호 바꾸는 법", "hits": [
					["바꾼 뒤에는 예전 번호를 모두 지우세요", "여러 번 틀리면 잠시 눌리지 않게 하는 기능도 켜 두는 편이 좋습니다."]]},
			]},
			{"day": "12월 8일", "date_parts": {"month": 12, "day": 8}, "entries": [
				{"id": "web:alarm", "time": "23:12", "title": "호신용 경보기 편의점 구매", "hits": [
					["편의점에서도 살 수 있나요", "일부 매장에만 있습니다. 가방 바깥쪽에 다는 것이 좋습니다."],
					["소리가 나면 사람들이 돌아볼까요", "큰길에서는 돌아봅니다. 골목에서는 불이 켜집니다."]]},
			]},
			{"day": "12월 6일", "date_parts": {"month": 12, "day": 6}, "entries": [
				{"id": "web:sleep", "time": "03:40", "title": "잠 설칠 때 두통", "hits": [
					["잠이 모자라면 머리가 조이듯 아플 수 있습니다", "사흘 넘게 이어지면 병원에 가 보세요. 잠을 못 자는 까닭이 있다면 그것부터 살펴야 합니다."]]},
			]},
			{"day": "12월 5일", "date_parts": {"month": 12, "day": 5}, "entries": [
				{"id": "web:order", "time": "20:30", "title": "접근금지 어기면", "hits": [
					["어긴 날짜와 시각을 적고, 문자와 사진을 남기세요", "한 번이라도 어기면 신고할 수 있습니다."],
					["증거가 제 말뿐인데 괜찮을까요", "다른 사람이 함께 본 것이 있으면 더 도움이 됩니다."]]},
			]},
		]},
		"voice": {"title": "음성 메모", "footer": "", "memos": [
			{"id": "voice:door", "title": "문밖", "when": "12월 9일 22:16", "seconds": 12, "sound": "memo_lock", "lines": [[0.4, "(도어락 버튼음.)"], [4.6, "(멈춤.)"], [7.0, "(다시 버튼음.)"]]},
			{"id": "voice:porridge", "title": "새로운 녹음", "when": "12월 5일 19:39", "seconds": 11, "sound": "memo_call", "lines": [[0.8, "(두드리는 소리 두 번.)"], [4.2, "가영아."], [6.2, "불 켜져 있잖아."]]},
			{"id": "voice:kongi", "title": "콩이", "when": "2024년 10월 12일 18:20", "seconds": 9, "sound": "memo_paws", "lines": [[0.3, "(작은 발소리.)"], [3.4, "(숨소리.)"], [6.0, "콩이야, 여기."]]},
		]},
		"news": _news(),
		"bank": {"title": "은행", "brand": BANK, "login": "문*영", "visited": "12월 10일 23:01", "text": "bank"},
	}.merged(lifestyle_pockets())


## The Japanese pilot loads only the four apps. The main Japanese story is a separate dataset.
static func lifestyle_pockets(edition_id := "kr", locale_id := "ko") -> Dictionary:
	var path := "res://data/lifestyle/jp/lost.json" if edition_id == "jp" else "res://data/lifestyle/lost.json"
	var apps: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))["lifestyleApps"]
	for app: Dictionary in apps.values():
		app["locale_id"] = locale_id
	return {"feed": _feed(apps["feed"], locale_id), "delivery": apps["delivery"],
		"home": home_pocket(apps["smarthome"], locale_id), "transit": _transit(apps["transit"], locale_id)}



static func _feed(feed: Dictionary, locale_id: String) -> Dictionary:
	for post: Dictionary in feed["posts"]:
		post["when"] = LifeApp.display_dated_time(post)
		post["comments"] = post["comments"].map(func(comment: Dictionary) -> Array:
			return [comment["author"], comment["text"], LifeApp.display_dated_time(comment)])
	feed["requests"] = feed["requests"].map(func(request: Dictionary) -> Array:
		return [request["handle"], LifeApp.display_date(request["date_parts"], false, locale_id)])
	feed["activity"] = feed["activity"].map(func(event: Dictionary) -> Array:
		return [event["text"], LifeApp.display_date(event["date_parts"], false, locale_id)])
	return feed


static func home_pocket(home: Dictionary, locale_id: String) -> Dictionary:
	var since_format := "%sから" if locale_id == "ja" else str(TranslationServer.translate("%s부터", "smart home mode start"))
	home["since"] = since_format % LifeApp.display_date_time(home["modeSince"], false, locale_id)
	home["log"] = home["logs"].map(func(event: Dictionary) -> Array:
		var caption: String = event["title"]
		var detail: String = event.get("detail", "")
		if not detail.is_empty():
			caption = "%s · %s" % [caption, detail]
		return [LifeApp.display_date_time(event, false, locale_id), caption, event.get("severity", "normal")])
	var evidence: Dictionary = home["logsEvidence"]
	var lines := PackedStringArray()
	for entry: Array in home["log"]:
		lines.append("%s %s" % [entry[0], entry[1]])
	home["records"] = {evidence["evidenceId"]: {"title": evidence["shareLabel"], "record": "\n".join(lines)}}
	return home


static func _transit(transit: Dictionary, locale_id: String) -> Dictionary:
	transit["title"] = transit["appName"]
	var records := {}
	for ticket in transit.get("tickets", []):
		var evidence: Dictionary = ticket.get("evidence", {})
		if evidence.has("evidenceId"):
			records[evidence["evidenceId"]] = {"title": evidence["shareLabel"],
				"record": "%s → %s\n%s · %s\n%s" % [ticket["departure"], ticket["arrival"], LifeApp.display_date_time(ticket["departAt"], true, locale_id), ticket["seat"], ticket["statusLabel"]]}
	transit["records"] = records
	return transit


## The bank app stops at its login. What she paid is in the bank's own texts.
static func bank_texts() -> Array:
	return [
		["[Web발신]\n%s 체크 승인\n문*영님\n14,300원\n12/02 18:33\n중화 우리마트" % BANK, "18:33", 2],
		["[Web발신]\n%s 체크 승인\n문*영님\n6,000원\n12/09 23:06\n24시 만물열쇠\n(도어락 건전지)" % BANK, "23:06", 9],
		["[Web발신]\n[%s] 12/10 08:10\n출금 87,400원\n관리비" % BANK, "08:10", 10],
		["[Web발신]\n%s 체크 승인\n문*영님\n26,300원\n12/10 23:02\n고속버스 예매" % BANK, "23:02", 10],
		["[Web발신]\n[%s] 12/11 18:20\n출금 300,000원\n현금 인출\n잔액은 앱에서 확인하세요" % BANK, "18:20", 11],
	].map(func(line: Array) -> Dictionary: return {"from": "them", "text": line[0], "time": line[1], "day": line[2]})


static func _news() -> Dictionary:
	return {"title": "뉴스",
		"luck": {"sign": "소띠", "year": "1997년생", "text": "두고 온 것이 너를 대신해 말한다. 서두르지 말고, 문이 닫히기 전에 내릴 것.", "extra": "행운의 색 남색 · 피할 것 익숙한 길"},
		"luck_morning": {"sign": "소띠", "year": "1997년생", "text": "밤새 켜 둔 것이 있다면 헛되지 않다. 처음 보는 사람이 네 편이 된다.", "extra": "행운의 색 은색 · 피할 것 빈속"},
		"draft": {"article": "news:order", "text": "번호를 세 번 바꿔서 왔어요. 다 같은 사람인데, 그걸 아는 사람이 저밖에 없어요.", "when": "12월 10일 01:24에 쓰다 멈춤"},
		"articles": [
			{"id": "news:cold", "rank": 2, "near": true, "short": "중랑구, 아침까지 영하권", "paper": "새벽통신", "section": "날씨", "title": "중랑구, 아침까지 영하권", "by": "날씨팀", "when": "12월 11일 22:10", "scene": "life_gy_coat", "caption": "현관에 걸린 겨울 외투. 자료 사진", "body": "12일 새벽 중랑구의 기온은 영하 4도까지 내려간다. 하늘은 맑지만 찬 바람이 불어 체감 온도는 영하 8도 안팎이 되겠다.\n\n새벽에 밖에 오래 서 있어야 한다면 목과 손을 따로 감싸는 것이 좋다."},
			{"id": "news:order", "rank": 1, "saved": "12월 10일 01:20에 저장", "short": "번호 바꿔 연락해도 처벌 대상", "paper": "나루일보", "section": "사회", "title": "접근금지 뒤 번호 바꿔 연락해도 처벌 대상", "by": "도은결 기자", "when": "12월 9일 18:00", "talk": 512, "body": "접근금지 결정을 받은 사람이 번호를 바꾸거나 다른 사람인 척 연락해도 결정을 어긴 것으로 본다.\n\n최근에는 가족이나 기관을 사칭해 안부와 위치를 묻는 일이 늘고 있다. 받는 사람은 여러 명에게 연락을 받는다고 느끼지만, 보낸 사람은 하나인 경우가 많다.\n\n경찰은 “문자와 통화 기록을 지우지 말고, 다른 사람과 함께 확인해 두는 것이 수사에 큰 도움이 된다”고 말했다.", "mark": "받는 사람은 여러 명에게 연락을 받는다고 느끼지만, 보낸 사람은 하나인 경우가 많다.", "marked": "12월 10일 01:21에 밑줄", "poll": {"ask": "모르는 번호가 가족이라고 하면 어떻게 하시나요?", "options": [["전화를 끊고 다시 건다", 41], ["가족만 아는 것을 묻는다", 38], ["일단 믿는다", 21]], "after": ["다시 건다는 분은 2,310명입니다.", "가족만 아는 것을 묻는 분은 2,142명입니다.", "일단 믿는 분은 당신까지 1,184명입니다."]}, "comments": [
				["dawn****", "여러 번호로 오면 진짜 여러 명인 줄 알았어요. 말투가 똑같아서 알았습니다", 733, "12월 9일 18:40"],
				["문단속**", "우리 집은 가족끼리 정해 둔 질문이 있어요. 창피해서 뭔지는 말 못 함", 401, "12월 9일 19:12"],
				["dawn****", "그거 정말 좋네요. 저희도 정해야겠어요", 95, "12월 9일 19:15", true]]},
			{"id": "news:lasttrain", "rank": 3, "near": true, "saved": "12월 11일 21:35에 저장", "short": "6호선 막차 시간 안내", "paper": "중랑동네신문", "section": "지역", "title": "6호선 막차 시간 안내", "by": "생활팀", "when": "12월 11일 09:00", "scene": "lost_platform", "caption": "막차를 기다리는 승강장. 자료 사진", "talk": 38, "body": "평일과 금요일 심야의 봉화산행 막차는 자정이 지난 뒤까지 정상 운행한다.\n\n종점 역에서 나온 유실물은 당직 근무자가 보관 대장에 올린 뒤, 본인 확인을 거쳐 돌려준다. 운영 기관은 “급하다고 하셔도 확인은 건너뛰지 않는다”고 밝혔다.", "comments": [
				["종점주민", "졸다가 종점까지 가면 근무자분이 깨워 주심. 감사합니다", 122, "12월 11일 09:30"],
				["neri****", "작년에 여기서 장갑 한 짝 찾음. 대장에 '왼쪽'이라고 적혀 있었음", 260, "12월 11일 10:02"]]},
			{"id": "news:river", "rank": 4, "near": true, "short": "중랑천 겨울 산책로 야간 조명", "paper": "중랑동네신문", "section": "문화", "title": "중랑천 겨울 산책로 야간 조명 운영", "by": "생활팀", "when": "12월 10일 11:00", "scene": "gy_path", "caption": "중랑천 산책로. 독자 제공", "talk": 17, "body": "연말을 맞아 중랑천 산책로 일부 구간의 조명을 자정까지 켠다. 구는 어두운 구간의 점등 시간도 한 시간 늘리기로 했다.\n\n저녁마다 강아지와 걷는다는 한 주민은 “불이 하나 더 켜지면 한 바퀴를 더 돌게 된다”고 말했다.", "comments": [
				["뭉치아빠", "저희 개는 불 들어오는 순간을 기다렸다가 출발합니다", 84, "12월 10일 11:52"]]},
			{"id": "news:cat", "paper": "하루생활", "section": "생활", "title": "[이럴 땐] 개 나이를 사람 나이로 바꾸면 몇 살일까", "by": "생활팀", "when": "12월 8일 10:00", "talk": 77, "body": "Q. 작은 개는 나이가 들어도 얼굴이 어려 보입니다. 겉모습으로 나이를 알 수 있나요?\n\nA. 어렵습니다. 털이 하얀 작은 개는 열 살이 넘어도 어린 강아지로 보이는 일이 많습니다. 정확한 나이는 함께 산 사람만 압니다.\n\nQ. 사람 나이로 바꾸면요?\n\nA. 크기에 따라 다르지만, 숫자보다 함께 보낸 해를 세어 보시기를 권합니다.", "comments": [
				["보리누나", "열두 살인데 아직도 산책 나가면 몇 개월이냐고 물어보심ㅋㅋ", 310, "12월 8일 10:31"]]},
		], "records": {
			"news:order": {"title": "번호 바꿔 연락해도 처벌 기사", "record": "나루일보 12월 9일\n“받는 사람은 여러 명에게 연락을 받는다고 느끼지만, 보낸 사람은 하나인 경우가 많다.”"},
		}}
