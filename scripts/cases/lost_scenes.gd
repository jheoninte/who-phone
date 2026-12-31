class_name LostScenes
extends RefCounted
## The six endings, as they happen on the phone. What the phone cannot show is heard, or written on the station's paper.

const DIAL := ["네, 112입니다.", "나: 봉화산역 역무실입니다. 접근금지 대상자가 개찰구 앞에 있습니다.", "문 잠그고 계세요. 바로 출동하겠습니다."]
const HER_LINES := ["여보세요. …그거, 제 폰이에요.", "밤새 켜 두셨다고 들었어요. 고맙습니다.", "혹시, 콩이 사진도 보셨어요?"]
const HER_CHOICE := "열네 살이었죠."
const HER_ANSWER := ["…네. 열네 살이었어요.", "물어봐 주는 사람이, 이제 한 명 더 있네요."]
const HER_TEXTS := ["가영이예요. 언니 폰으로 써요. 그거, 제 폰이에요.", "밤새 켜 두셨다고 들었어요. 고맙습니다.", "혹시, 콩이 사진도 보셨어요?"]
const PICK_UP := "가영이가 거는 전화예요. 번호는 안 뜰 거예요. 받아 주세요."
const OFFICE := "봉화산역 역무실"


static func beats(ending_id: String, run: LostRun) -> Array:
	match ending_id:
		"lost_hand":
			return _hand(run)
		"lost_police":
			return _police(run)
		"lost_keep":
			return _keep(run)
		"lost_first":
			return [
				[2.4, "hear", "shutter_up", "[셔터가 끝까지 올라가는 소리]", -3.0, 60],
				[3.2, "hear", "steps_slow", "[느린 발소리]", -5.0, 0],
				[3.6, "paper", {"title": "유실물 보관 대장", "office": OFFICE, "rows": [["번호", "31"], ["물건", "휴대전화 1대, 전원 켜짐"], ["찾은 곳", "막차 끝 칸 좌석"]], "sign": "수령인 서명", "stamp": "수령 완료"}],
				[5.0, "paper_off"],
				[0.8, "hands", "held"],
				[2.6, "off", "sister", "저 방금 개찰구 앞이에요. 그 사람한테 주신 건 아니죠?", 2.4],
			]
		"lost_sister":
			return [
				[2.4, "hear", "door", "[아침 역무실 문이 열리는 소리]", -4.0, 40],
				[3.0, "paper", {"title": "본인 확인", "office": OFFICE, "rows": [["신분증", "문나영", "check"], ["목걸이", "09.26", "check"], ["가족에게 반환", "완료", "check"]]}],
				[4.4, "paper_off"],
				[1.0, "hear", "steps_run", "[출구 계단을 뛰어 올라가는 발소리]", -5.0, 0],
				[3.0, "write", "mom", "엄마, 나 나영이. 가영이 폰 받았어. 바로 데려다줄게."],
				[3.4, "say", "mom", "고맙다. 둘 다 조심해서 와."],
				[3.0, "hands", "held"],
				[1.6, "share"],
				[0.8, "voice", "[나영이 위치 공유를 끈다]"],
				[3.4, "say", "jaehyun", "언니분한테 갔네요. 어차피 집으로 돌아오면 바로 알아요."],
				[3.8, "hands", "asleep"],
			]
	return _witness(run)


static func _hand(run: LostRun) -> Array:
	var trapped := run != null and run.trapped
	var scene := [
		[2.4, "hear", "shutter_up", "[역무실 셔터가 반쯤 올라가는 소리]", -3.0, 60],
		[3.4, "hear", "steps_slow", "[찬 바람. 바로 앞에서 멈추는 발소리]", -5.0, 0],
		[3.4, "hands", "held"],
		[0.6, "voice", "(남자 목소리) 고맙습니다. …고맙습니다."],
		[3.4, "share"],
		[0.6, "voice", "[그가 공유 대상에서 자기 이름부터 지운다]"],
		[4.6, "drive", "yaksu" if trapped else "away", [[12, 1, 30], [12, 2, 0]]],
		[1.6, "voice", "[폰은 그의 차를 타고 %s]" % ("약수역으로 간다" if trapped else "역을 떠난다")],
		[7.4, "voice", "[그가 화면을 끈다]"],
		[1.6, "hands", "asleep"],
	]
	return scene


static func _police(run: LostRun) -> Array:
	var slip := {"title": "습득물 접수 확인", "office": "봉화산역 현장", "rows": [["물건", "휴대전화 1대"], ["구분", "단순 습득물"], ["현장 확인", "대상자 미발견"]], "sign": "접수자"}
	if run != null and run.knows_inside:
		slip["foot"] = "누락된 내용: 문 안쪽 식탁의 표를 어떻게 보았는지는 적히지 않았다."
	return [
		[2.4, "dial", "112", DIAL],
		[3.0, "hear", "siren", "[멀리서 가까워지는 사이렌]", -9.0, 0],
		[4.6, "say", "jaehyun", "경찰까지 부르셨네요. 다음에 또 뵙겠습니다."],
		[3.4, "show", "new"],
		[0.8, "voice", "[그가 보낸 문자를 스스로 지운다]"],
		[1.2, "unsend", "new"],
		[1.6, "show", "center"],
		[1.4, "unsend", "center"],
		[2.0, "hear", "knock", "[역무실 문을 두드리는 소리]", -4.0, 0],
		[2.6, "home"],
		[0.8, "paper", slip],
		[6.6, "paper_off"],
		[0.8, "hands", "evidence"],
	]


static func _keep(run: LostRun) -> Array:
	var from: int = run.chose_at if run != null else 0
	var hours := [[12, 1, 55], [12, 4, 20], [12, 5, 30]].filter(func(at: Array) -> bool: return (at[0] * 24 + at[1]) * 60 + at[2] > from)
	return [
		[3.4, "hear", "tap", "[유리창을 두 번 두드리는 소리]", -3.0, 60],
		[3.0, "say", "jaehyun", "안 나오시면 아침까지 여기서 기다릴께요."],
		[4.0, "home"],
		[0.6, "hear", "buzz", LostCase.HEARD["buzz"], -8.0, 200],
		[2.4, "dark", "lost_outside_look", hours, true],
		[0.4, "hear", "train", LostCase.HEARD["train"], -7.0, 400],
	]


static func _witness(run: LostRun) -> Array:
	var proofs := evidence_rows(run)
	var kept := proofs.filter(func(row: Array) -> bool: return row[2] == "stamp").size()
	return [
		[3.0, "paper", {"title": "인계 증거 목록", "office": OFFICE, "rows": proofs, "button": "증거 묶음 인계하기"}],
		[0.2, "paper_off"],
		[1.0, "hear", "car_door", "[순찰차 문이 닫히는 소리]", -4.0, 40],
		[2.6, "hear", "steps_back", "[급히 뒷걸음질 치는 발소리]", -5.0, 0],
		[4.0, "say", "sister", "경찰분이랑 같이 가영이한테 전화했어요. 무사해요."],
		[4.6, "say", "sister", "송장의 '망원 작업실'은 아직 누가 보냈는지 못 찾았대요. 그래도 언젠가는 잡히겠죠."],
		[5.0, "her_call"],
		[2.4, "paper", {"title": "진술서", "office": "습득 경위와 간밤에 본 것", "rows": [["본 곳", "봉화산역 역무실"], ["본 때", "12월 12일 새벽"]], "field": "진술하는 사람", "button": "이름 적기"}],
		[0.2, "paper_off"],
		[0.8, "hands", "evidence"],
		[2.6, "paper", {"title": "유실물 보관 대장", "office": OFFICE, "rows": [["번호", "31"], ["물건", "휴대전화 1대"], ["인계", "증거 %d건" % kept], ["확인자", "봉화산역 근무자"]], "stamp": "인계 완료"}],
		[4.6, "paper_off"],
	]


## [what, word on the stamp, mark]. Only what this player really found is stamped.
static func evidence_rows(run: LostRun) -> Array:
	var found := func(what: String, yes: bool) -> Array: return [what, "확보" if yes else "미확인", "stamp" if yes else "blank"]
	var rows := [
		found.call("접근금지 결정 뒤 세 번호로 보낸 문자", run != null and run.mail_opened),
		found.call("콩이 나이를 세 살이라고 답한 대화", run != null and not run.age_said.is_empty()),
		found.call("12월 4일 문 앞의 사은품 (송장: 망원 작업실)", run != null and run.saw_gift),
		found.call("유리창 밖에서 문자를 치는 남자", run != null and run.shot_outside()),
		found.call("클라우드 백업 「표를 둔 이유」", run != null and run.cloud_opened),
	]
	if run != null and run.trapped:
		rows.append(["상담소를 사칭해 하차 역을 물은 문자. 답한 사람: 근무자 본인.", "확보", "stamp"])
	return rows
