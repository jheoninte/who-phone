class_name LostLines
extends RefCounted
## What each of them answers to a record. The first three are one man, so none of them ever says anything he could
## not know: he has never met the dog, and does not know it died.

const HIS := ["jaehyun", "new", "center"]
const AGE := "콩이요? 세 살이죠. 그건 왜요? 그냥 폰만 가지고 나오면 되요."
## Once he has been shown the day the dog died.
const AGE_GONE := "세 살에 갔잖아요. 그건 왜요? 그냥 폰만 가지고 나오면 되요."
const AGE_CENTER_GONE := "상담 기록상 반려견은 세 살에 떠난 것으로 기재되어 있습니다. 확인되셨으니 하차 역만 알려 주시면 %s."
const AGE_CENTER := "상담 기록상 반려견은 세 살로 기재되어 있습니다. 확인되셨으니 하차 역만 알려 주시면 %s."
const AGE_CENTER_EXIT := "상담 기록상 반려견은 세 살로 기재되어 있습니다. 확인되셨으니 약수역 출구 번호만 알려 주시면 %s."
const AGE_CENTER_GONE_EXIT := "상담 기록상 반려견은 세 살에 떠난 것으로 기재되어 있습니다. 확인되셨으니 약수역 출구 번호만 알려 주시면 %s."
const TRAP := ["note:leave", "place:yaksu", "platform"]
const EVIDENCE_GROUPS := {"c2_evg_window_outside": ["c2_ev_window_bowed", "c2_ev_window_eye"]}
const OUTSIDE := EVIDENCE_GROUPS["c2_evg_window_outside"]


static func answer(tid: String, item: String, run: LostRun, again: bool) -> Dictionary:
	if tid == "sister" and not run.morning:
		return {"answer": ""}
	var key := "outside" if item in OUTSIDE else item
	if again:
		return {"answer": _again(tid, run)}
	match tid:
		"mom":
			return {"answer": _mom(key, run)}
		"sister":
			return {"answer": _sister(key, run)}
	var reply := {}
	if item == "kongi":
		reply["age"] = tid
		if run.knows_gone:
			reply["age_gone"] = tid
	if item == "memorial" and tid in HIS:
		reply["gone"] = true
	if item in TRAP:
		reply["trapped"] = true
	if tid == "new" and item == "me_walk":
		reply["walk"] = true
	match tid:
		"jaehyun":
			reply["answer"] = AGE_GONE if key == "kongi" and run.knows_gone else _jaehyun(key)
			if item in ["ticket", "mail:bus"]:
				reply["inside"] = true
		"new":
			reply["answer"] = AGE_GONE if key == "kongi" and run.knows_gone else _new(key)
		"center":
			reply["answer"] = _center(key, run)
			if key == "kongi":
				reply["slips"] = true
	return reply


static func _again(tid: String, run: LostRun) -> String:
	match tid:
		"mom":
			return "그건 아까 봤어요. 가영이는 괜찮은 거죠?"
		"sister":
			return "네, 그건 아까 봤어요. 지우지 말고 그대로 두세요."
		"center":
			return CaseFile.localized("c2_center_repeat_post_trap", "이미 확인한 자료입니다. 약수역 출구 번호를 회신해 주십시오.") if run.trapped else CaseFile.localized("c2_center_repeat_pre_trap", "이미 확인한 자료입니다. 하차 역을 회신해 주십시오.")
	return "그건 아까 봤어요. 폰 이야기나 해요."


static func _jaehyun(item: String) -> String:
	return {
		"kongi": AGE,
		"memorial": "…콩이가 죽었어요? 아니, 지금 그런 거 볼 때가 아니에요.",
		"mail:order": "그런 서류는 부부 일이에요. 괜히 끼어들지 마세요. 폰만 가지고 나오세요.",
		"note:leave": "…약수요. 고마워요.",
		"place:yaksu": "약수역이요? 거기서 내렸어요?",
		"platform": "막차 타기 전이네요. 약수역이요? 거기서 내렸어요?",
		"gift": "그건 통신사 사은품인가 보죠. 왜 저한테 보내요.",
		"ticket": "속초 간다길래 걱정돼서 그래요. 표는 문틈으로 잠깐 봤어요.",
		"mail:bus": "그 표, 식탁에 있던 거네요. 버스 떠날 때까지 봤는데 안 탔어요.",
		"porridge": "아파 보여서 두고 온 거예요. 그게 죄예요?",
		"alley": "그냥 지나가는 차예요. 가영이가 예민해서 찍은 거예요.",
		"doorlock": "번호가 바뀐 줄은 몰랐어요. 걱정돼서 눌러 본 거예요.",
		"outside": "추워서 기둥 옆에 서 있는 거예요. 사진은 지우고 나오세요.",
		"window": "안에 계신 거 보여서 찍은 거예요. 숨지 마세요.",
		"exit": "제가 보낸 거잖아요. 거기 서 있다니까요.",
		"bag": "가방 하나만 들고 나갔네요. 어디로 간 거예요.",
		"sindang": "그날 치과 간다고 했어요. 거기 치과 없던데요.",
		"waiting": "치과는 저한테도 말했어요. 그건 진짜더라고요.",
		"cloud:log": "가영이가 예민해서 적은 거예요. 저는 밥만 두고 왔어요.",
		"note:kong": "목걸이 날짜요? 저는 그런 거 못 들었어요. 폰만 주세요.",
		"note:saturday": "언니 전화가 꺼져 있다고요. …그래서 연락이 안 됐네요.",
		"voice:porridge": "걱정돼서 부른 거예요. 남편이 아내 이름도 못 불러요?",
		"voice:door": "문이 안 열려서 놀랐어요. 안에서 쓰러진 줄 알고요.",
		"post:blanket": "댓글 단 건 맞아요. 가영이가 바빠서 답을 못 한 거예요.",
		"news:order": "그런 기사는 남의 얘기예요. 저희는 부부라니까요.",
		"talk:sister": "언니가 요즘 오해가 많아요. 신경 쓰지 마세요.",
		"talk:new": "처형한테도 연락이 갔나 보네요. 누구한테 주셔도 돼요. 빨리만 주세요.",
		"talk:center": "상담소 말은 듣지 마세요. 부부 사이를 갈라놓는 데예요.",
		"talk:mom": "장모님이 저를 아직 잘 모르세요. 식을 안 올려서요.",
		"me_walk": "…누구예요, 앞에 있는 사람. 가영이는 아니네요.",
		"me_cafe": "카페에 누구랑 간 거예요? 저한테는 말 안 했는데.",
	}.get(item, "그런 거 보지 말고 폰만 가지고 나오세요. 역 앞에서 기다리고 있어요.")


static func _new(item: String) -> String:
	return {
		"kongi": AGE,
		"memorial": "그 액자는 처음 봐요. …아니, 오랜만에 봐서요. 폰 얘기부터 해요.",
		"mail:order": "그건 제부가 알아서 할 거예요. 신경 쓰지 마세요.",
		"note:leave": "가영이가 약수에서 내렸어요? 고마워요.",
		"place:yaksu": "약수역이요? 알겠어요.",
		"platform": "약수역 승강장이네요. 알겠어요. 고마워요.",
		"ticket": "속초 표는 저도 들었어요. 얼른 폰부터 주세요.",
		"mail:bus": "속초 표는 저도 들었어요. 얼른 폰부터 주세요.",
		"outside": "어, 그 남자 아직 거기 있네요. 무서우니까 옆 출구로 저한테만 주세요.",
		"note:kong": "네, 저도 알죠. 목걸이요. 그러니까 저한테 주세요.",
		"talk:sister": "…그건 예전 번호예요.",
		"talk:jaehyun": "제부가 급해서 그래요. 나쁜 사람은 아니에요.",
		"talk:mom": "엄마한테는 말하지 마세요. 놀라시니까요.",
		## She does not recognise her own back.
		"me_walk": "어, 이거 누구예요? 가영이 친구인가. 그런 건 됐고 폰부터 주세요.",
		"me_cafe": "카페 사진이네요. 저는 거기 안 가 봤어요. 폰부터 주세요.",
	}.get(item, "그런 건 저한테 안 보내셔도 돼요. 폰만 주세요.")


static func _center(item: String, run: LostRun) -> String:
	var variant := "_post_trap" if run.trapped else "_pre_trap"
	if item == "kongi":
		var case := CaseFile.current as LostCase
		if case.edition_id == "jp" and not run.knows_gone:
			var key := "center_reply_kongi" + variant + ("_clean" if run.center_slipped or run.trapped else "_typo")
			return case.pilot_text(key, "")
		var age: String
		if run.trapped:
			age = AGE_CENTER_GONE_EXIT if run.knows_gone else AGE_CENTER_EXIT
		else:
			age = AGE_CENTER_GONE if run.knows_gone else AGE_CENTER
		var key := "c2_center_kongi" + variant + ("_gone" if run.knows_gone else "_living")
		return CaseFile.localized(key + ("_formal" if run.center_slipped else "_slip"), age % ("됩니다" if run.center_slipped else "되요"))
	if run.trapped:
		return _center_line(item, variant, {
			"mail:order": "저희가 보낸 문서입니다. 약수역 출구 번호를 회신해 주십시오.",
			"mail:ieum": "…그 안내는 예전 규정입니다.",
			"note:leave": "확인했습니다. 감사합니다.",
			"place:yaksu": "확인했습니다. 감사합니다.",
			"platform": "약수역이군요. 확인했습니다. 감사합니다.",
			"outside": "접근금지 대상자가 현장에 있는 상황입니다. 신속히 약수역 출구 번호를 회신해 주십시오.",
		}, "본 건과 관련이 없습니다. 약수역 출구 번호를 회신해 주십시오.")
	return _center_line(item, variant, {
		"mail:order": "저희가 보낸 문서입니다. 하차 역을 회신해 주십시오.",
		"mail:ieum": "…그 안내는 예전 규정입니다.",
		"note:leave": "확인했습니다. 감사합니다.",
		"place:yaksu": "확인했습니다. 감사합니다.",
		"platform": "약수역이군요. 확인했습니다. 감사합니다.",
		"outside": "접근금지 대상자가 현장에 있는 상황입니다. 신속히 하차 역을 회신해 주십시오.",
	}, "본 건과 관련이 없습니다. 하차 역을 회신해 주십시오.")


static func _center_line(item: String, variant: String, lines: Dictionary, fallback: String) -> String:
	var key := item.replace(":", "_") if lines.has(item) else "default"
	var case := CaseFile.current as LostCase
	if not lines.has(item) and case.edition_id == "jp":
		return case.pilot_text("center_reply_default" + variant, fallback)
	return CaseFile.localized("c2_center_" + key + variant, lines.get(item, fallback))



static func _mom(item: String, run: LostRun) -> String:
	match item:
		## These two answer her questions, so she reads them only after the question has been put.
		"mail:order":
			if not run.proved("night", 0):
				if not run.knows_unmarried:
					return "잠깐만요, 손이 떨려서 못 읽겠어요. 누가 우리 가영이한테 이런 짓을 한 거예요?"
				return "잠깐만요, 손이 떨려서 못 읽겠어요. 그 서재현이라는 사람이 우리 가영이랑 어떤 사이인지부터 말해 주세요."
		"note:leave", "place:yaksu", "platform":
			if not run.proved("night", 3):
				return "저는 이것만 봐서는 잘 모르겠어요. 조금 있다가 가영이가 어디로 갔는지 같이 봐 주세요."
			return "일부러 폰을 두고 내렸구나. 그 사람한테는 주지 마세요."
		"outside":
			if run.proved("night", 2):
				return "저 남자가 저기 서서 언니랑 상담소인 척 문자를 보낸 거예요? 절대 문 열지 마세요."
			return "저 사람이에요? 문 꼭 잠그고 계세요."
	return {
		"kongi": "우리 콩이네요. 생일에 찍은 거예요. 그때도 다들 어린 강아지인 줄 알았어요.",
		"memorial": "떠난 날 찍은 거예요. 목걸이는 나영이가 챙겨 갔어요.",
		"mail:order": "세상에, 접근금지라니… 엄마가 걱정할까 봐 말도 안 했구나.",
		"porridge": "호수를 어떻게 알고 문 앞까지 왔대요. 너무 무섭네요.",
		"alley": "그 차가 거기 있었다고요? 그래서 집을 나섰구나.",
		"doorlock": "우리 애 집 문이에요? 누가 번호를 누르고 있었던 거예요?",
		"gift": "충전기 사은품인가 보네요. 가영이가 따로 시킨 건 아닌 것 같은데.",
		"ticket": "속초 표라니… 저한테는 간다는 말 한마디도 안 했어요. 왜 식탁 위에 꺼내 뒀을까요.",
		"mail:bus": "속초요? 저한테는 이번 주말에 언니랑 있을 거라고 했어요.",
		"voice:porridge": "…이 목소리는 누구예요? 우리 애 이름을 왜 저렇게 불러요.",
		"voice:kongi": "우리 가영이 목소리네요. 콩이 부르는 소리가 참 오랜만이에요.",
		"home:log": "문 앞까지 왔다는 소리네요. 번호를 바꿨다고는 저한테 말도 안 했어요.",
		"cloud:log": "이걸 날짜까지 다 적어 뒀어요? 혼자서 얼마나 무서웠을까.",
		"note:kong": "네, 구월 이십육일. 그날 데려왔어요. 벌써 오래전이네요.",
		"me_walk": "우리 나영이 뒷모습이네요. 콩이 산책은 늘 큰애가 앞장섰어요.",
		"me_cafe": "나영이랑 콩이네요. 가영이가 언니 사진을 참 좋아했어요.",
	}.get(item, "저는 봐도 잘 모르겠어요. 가영이가 안전할 때까지 문 꼭 잠그고 계세요.")


static func _sister(item: String, run: LostRun) -> String:
	var knows: bool = run.proved("morning", 0)
	match item:
		"gift":
			return "송장에 망원 작업실이라고만 있네요. 누가 보냈는지는 안 적혀 있어요." if knows else "4일이면 결정이 나온 다음 날이네요."
		"ticket":
			return "가영이가 렌즈 앞에 놓은 거예요." if knows else "표 말고, 뒤쪽을 봐 주세요."
		"cloud:vault":
			return "가영이가 이 글을 쓰면서 많이 무서웠을 거예요."
	return {
		"kongi": "열네 살이었어요. 그 나이를 아는 사람은 우리 가족뿐이에요.",
		"collar": "네, 제가 보낸 거예요. 뒷면에 콩이 이름도 있어요.",
		"memorial": "그날 하늘이 참 맑았어요. 목걸이는 제가 풀어 줬어요.",
		"mail:order": "그날 저도 같이 있었어요. 그 사람은 가족이 아니에요.",
		"talk:new": "제 이름으로 이런 말을 했네요. 저는 콩이 나이를 틀린 적이 없어요.",
		"talk:center": "상담소인 척까지 했어요? 말투가 셋 다 똑같네요.",
		"talk:jaehyun": "밤새 이런 문자를 혼자 받으셨어요? 정말 죄송하고 고맙습니다.",
		"outside": "역무실 밖에서 문자 치는 모습까지 찍어 두셨네요. 경찰에 낼 때 꼭 같이 내 주세요.",
		"window": "안에 계신 걸 이렇게 찍어 보냈어요? 이것도 지우지 마세요.",
		"home:log": "저한테도 온 알림이에요. 9일 밤에는 놀라서 바로 전화했어요.",
		"cloud:log": "저도 같은 걸 받았어요. 문 앞, 골목, 도어락. 전부 그 사람이에요.",
		"post:blanket": "2년 전 사진에 이제 와서 댓글을 단 거예요. 콩이가 떠난 줄도 모르고요.",
		"note:leave": "네, 그 메모대로 한 거예요. 말렸는데, 이번에는 가영이가 정했어요.",
		"me_walk": "저예요. 가영이가 뒤에서 몰래 찍은 거. 콩이가 앞으로 가자고 막 끌었어요.",
		"me_cafe": "저랑 콩이예요. 창밖 보는 사이에 찍혔네요. 커피 한 잔은 가영이 거예요.",
	}.get(item, "지우지 말고 그대로 두세요. 다 필요할 거예요.")
