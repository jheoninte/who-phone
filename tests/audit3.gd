extends "res://tests/audit2.gd"
## 두 사건을 전화 받는 방식만 바꿔 끝까지 돌린다. mode: ignore, decline, hangup
var mode := ""
var calls := []
var p
var last := false
func _process(_d):
	if p == null or not is_instance_valid(p): return
	var c = p.phone_call
	if c.visible and c._incoming and not last:
		last = true
		var who: String = c.who
		calls.append(StoryClock.clock_text() + " " + who)
		if mode == "decline":
			get_tree().create_timer(1.0).timeout.connect(func(): c._reply(false))
		elif mode == "hangup":
			get_tree().create_timer(1.0).timeout.connect(func():
				c._reply(true)
				get_tree().create_timer(0.8).timeout.connect(func(): c.hang_up()))
	elif not (c.visible and c._incoming): last = false
	## 배터리 알림은 닫는다
	if p.alert.visible: p.alert.visible = false
func upto(what, f: Callable, s := 900.0) -> bool:
	var left: float = s
	while left > 0 and not f.call():
		await wait(0.5); left -= 0.5
	if not f.call(): print("   멈춤: ", what, " scene=", p.run.scene, " step=", p.run.scene_step); return false
	return true
func inquiry(run, moment, proofs) -> bool:
	for i in proofs.size():
		if CaseFile.current.inquiry[moment]["steps"][i].has("tell"):
			if not await upto("말해 주기", func(): return run.inquiry_telling and run.inquiry_step == i): return false
			p.director.reply_sent(run.inquiry_thread(), run.thread_by_id(run.inquiry_thread())["replies"][0])
		if not await upto("%s %d" % [moment, i], func(): return run.inquiry_moment == moment and run.inquiry_open and run.inquiry_step == i and run.thread_by_id(run.inquiry_thread())["replies"].any(func(r): return r.get("deduce", false))): return false
		var tid = run.inquiry_thread()
		if proofs[i].begins_with("cam"):
			p.director.room_light(false); await wait(1); run.add_capture()
		p.director.reply_sent(tid, run.thread_by_id(tid)["replies"].filter(func(r): return r.get("deduce", false))[0])
		if not await upto("proving", func(): return run.inquiry_proving): return false
		for th in run.threads: th["unread"] = false
		p.director.evidence_sent(tid, proofs[i]); await wait(4)
		if run.room_dark: p.director.room_light(true)
	return true
func through(run) -> bool:
	var left := 600.0
	while not p.ending.visible and left > 0:
		await wait(0.5); left -= 0.5
		if p.paper.showing and p.paper.modulate.a > 0.95:
			for b in ["증거 묶음 인계하기", "이름 적기"]:
				if p.paper.find_children("*", "Label", true, false).any(func(l): return l.text == b) and run.scene_step < 99: p.paper.pressed_button.emit()
		if run.name_asked != "": p.director.name_given("")
		for th in run.threads:
			for r in th["replies"]:
				if r.has("goes_on"): p.director.reply_sent(th["id"], r); break
	if left <= 0: print("   멈춤: 결말 ", run.scene, " ", run.scene_step); return false
	return true
func see_all(run):
	run.mail_opened = true; run.note_opened = true; run.cloud_opened = run.morning; run.deleted_unlocked = true; run.deleted_seen = true
	for m in run.inbox(): run.read_mail[m["id"]] = true
	for pl in CaseFile.current.places(): run.place_read[pl["id"]] = true
func _ready():
	Engine.time_scale = 15.0
	mode = OS.get_environment("MODE")
	for end in ["truth", "police", "open"]:
		calls = []
		p = await begin(AddresseeCase.new()); StoryClock.reset(); StoryClock.running = true
		var run = p.run
		p.director.unlocked()
		if not await upto("첫 전화", func(): return run.call_handled): continue
		await wait(8)
		## 두 번째 전화가 오도록 답하지 않고 기다린다
		if not await upto("두 번째 전화까지", func(): return run.pressure >= 1): continue
		await wait(40)
		p.director.photo_seen("p2"); p.director.photo_seen("p3")
		p.director.reply_sent("unknown", run.thread_by_id("unknown")["replies"][0])
		if not await upto("마지막 문자", func(): return run.final_sent): continue
		run.final_seen = true; run.thread_by_id("unknown")["unread"] = false; p.director.stepped_away()
		await wait(3); p.ending.visible = false; p.director._after_night_card()
		see_all(run); p.director.progressed()
		if not await inquiry(run, "night", ["place:night", "cam:room_dark", "mail:parcel", "place:night"]): continue
		p.director.progressed()
		if not await upto("밤의 선택", func(): return run.choice_offered): continue
		var pick = "police" if end == "police" else "light"
		p.director.reply_sent("unknown", run.thread_by_id("unknown")["replies"].filter(func(r): return r.get("ending","") == pick)[0]); await wait(3)
		if not await through(run): continue
		if end != "police":
			p.ending.visible = false; p.director._begin_morning(); await wait(3)
			see_all(run); run.morning_mail_read = true; p.director.photo_seen("p7")
			if not await inquiry(run, "morning", ["mail:trade", "mail:quick"]): continue
			if not await upto("아침의 선택", func(): return run.morning_asked): continue
			p.director.reply_sent("unknown", run.thread_by_id("unknown")["replies"].filter(func(r): return r.get("morning","") == end)[0]); await wait(3)
			if not await through(run): continue
		print("사건1 [", mode, "] 결말 ", run.ending_id, " ", run.morning_ending, " 도착. 전화: ", calls, " 전화 화면 남음: ", p.phone_call.visible)
	for end in ["lost_witness", "lost_hand"]:
		calls = []
		p = await begin(LostCase.new()); StoryClock.reset(); StoryClock.running = true
		var run = p.run
		p.director.unlocked()
		if not await upto("첫 전화", func(): return run.call_handled): continue
		await wait(5)
		if not await upto("두 번째 전화까지", func(): return run.step >= 3): continue
		if run.call_accepted: print("   받고 바로 끊었을 때 확인한 사실: ", run.facts().filter(func(f): return "전화로" in f[1]))
		see_all(run); run.age_said["new"] = true
		p.director.reply_sent("mom", run.thread_by_id("mom")["replies"][0]); await wait(8)
		p.director.reply_sent("mom", run.thread_by_id("mom")["replies"][0]); await wait(10)
		run.center_slipped = true
		if not await inquiry(run, "night", ["mail:order", "talk:new", "mail:ieum", "note:leave"]): continue
		if not await upto("창밖", func(): return run.outside_open): continue
		run.saw_outside = true; p.director.progressed()
		if not await upto("밤의 선택", func(): return run.choice_offered): continue
		if run.heard_man: print("   받고 바로 끊었을 때 heard_man 사실: ", run.facts().filter(func(f): return "남자 목소리" in f[1]))
		var pick = "lost_hand" if end == "lost_hand" else "lost_keep"
		p.director.reply_sent("jaehyun", run.thread_by_id("jaehyun")["replies"].filter(func(r): return r.get("ending","") == pick)[0]); await wait(3)
		if not await through(run): continue
		if end != "lost_hand":
			p.ending.visible = false; p.director._begin_morning(); await wait(3)
			see_all(run); run.cloud_opened = true; run.morning_mail_read = true; p.director.photo_seen("collar")
			if not await inquiry(run, "morning", ["ticket", "note:leave"]): continue
			if not await upto("아침의 선택", func(): return run.morning_asked): continue
			p.director.reply_sent("sister", run.thread_by_id("sister")["replies"].filter(func(r): return r.get("morning","") == end)[0]); await wait(3)
			if not await through(run):
				print("   가영의 전화를 계속 이렇게 두면 결말이 기다린다. 전화: ", calls.slice(-4)); 
				var keep = mode; mode = "hangup"
				if not await through(run): continue
				mode = keep
		print("사건2 [", mode, "] 결말 ", run.ending_id, " ", run.morning_ending, " 도착. 전화: ", calls, " 전화 화면 남음: ", p.phone_call.visible)
	## 아직 개편하지 않은 세 사건: 두 번의 전화 뒤에 무엇이 오고, 마지막 물음까지 가는지
	for case in [RoomCase.new(), DormCase.new(), TaxiCase.new()]:
		calls = []
		p = await begin(case); StoryClock.reset(); StoryClock.running = true
		var run = p.run
		var m = marks(run)
		p.director.unlocked()
		if not await upto("첫 전화", func(): return run.call_handled): continue
		if not await upto("도착까지", func(): return run.arrived): continue
		await wait(8)
		for key in ["saw_612", "saw_hidden_photo", "saw_face", "saw_mirror", "saw_room", "saw_chat", "saw_sangsu", "saw_hapjeong"]:
			if key in run: run.set(key, true)
		see_all(run); p.director.progressed()
		if not await upto("밤의 물음", func(): return run.choice_offered): continue
		dump(run, m)
		print(case.title, " [", mode, "] 마지막 물음까지 도착. 전화: ", calls)
	get_tree().quit()
