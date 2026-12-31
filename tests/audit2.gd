extends Node
var main: Node
func say(t, only := []):
	print("== ", t)
func dump(run, from := {}):
	for th in run.threads:
		var s: int = from.get(th["id"], 0)
		for e in th["messages"].slice(s):
			if th["id"] == "bank": continue
			print("   ", e["time"], " [", th["name"], "] ", "나: " if e["from"] == "me" else "", e["text"], " (사진)" if e.has("photo") else "")
func marks(run): 
	var m := {}
	for th in run.threads: m[th["id"]] = th["messages"].size()
	return m
func begin(case):
	if main: main.queue_free(); await get_tree().process_frame
	AutoSave.folder = OS.get_environment("XDG_DATA_HOME") + "/"
	AutoSave.erase(case)
	main = load("res://scripts/main.gd").new()
	add_child(main)
	await get_tree().process_frame
	for c in main.get_children(): pass
	main._pick_up(case)
	await get_tree().create_timer(1.0).timeout
	var p = main._phone
	p.locked = false
	return p
func wait(s): await get_tree().create_timer(s).timeout
func _ready():
	Engine.time_scale = 12.0
	# 1. 전화 거절, 답하지 않음, 불을 오래 끔
	var p = await begin(AddresseeCase.new())
	StoryClock.reset(); StoryClock.running = true
	var m = marks(p.run)
	p.director.call_finished(false)
	await wait(8)
	p.director.room_light(false)
	await wait(180)
	say("사건1: 거절, 무응답, 불을 계속 끔"); dump(p.run, m); print("   불 꺼짐: ", p.run.room_dark, " 화면 전화: ", p.phone_call.visible)
	# 2. 불을 껐다 켠 뒤 두 번째 전화를 받음
	p = await begin(AddresseeCase.new()); StoryClock.reset(); StoryClock.running = true
	m = marks(p.run)
	p.director.call_finished(false); await wait(8)
	p.director.room_light(false); await wait(30); p.director.room_light(true); await wait(150)
	say("사건1: 거절, 불을 껐다가 켬, 그 뒤 두 번째 전화"); dump(p.run, m); print("   전화 울림: ", p.phone_call.visible)
	# 3. 편지를 먼저 염
	p = await begin(AddresseeCase.new()); StoryClock.reset(); StoryClock.running = true
	m = marks(p.run)
	p.director.call_finished(true); await wait(8)
	for mail in AddresseeCase.new().mails(): if mail["id"] == "draft": p.director.mail_seen(mail)
	p.director.photo_seen("p2")
	p.director.reply_sent("yunjae", p.run.thread_by_id("yunjae")["replies"][0]); await wait(20)
	say("사건1: 편지를 먼저 읽음"); dump(p.run, m)
	# 4. 사건 2: 빨리 풀었을 때 도착까지
	p = await begin(LostCase.new()); StoryClock.reset(); StoryClock.running = true
	m = marks(p.run)
	p.director.call_finished(false); await wait(10)
	var run = p.run
	run.age_said["new"] = true
	var mom = func(): return run.thread_by_id("mom")["replies"]
	p.director.reply_sent("mom", mom.call()[0]); await wait(8)
	p.director.reply_sent("mom", mom.call()[0]); await wait(16)
	while run.step < 2: await wait(2)
	var proofs := ["mail:order", "talk:new", "talk:center", "note:leave"]
	run.mail_opened = true; run.read_mail["order"] = true; run.note_opened = true
	run.center_slipped = true
	for i in 4:
		while not run.inquiry_open or run.inquiry_step != i or mom.call().is_empty(): await wait(0.5)
		var right = mom.call().filter(func(r): return r.get("deduce", false))[0]
		p.director.reply_sent("mom", right)
		while not run.inquiry_proving: await wait(0.5)
		run.thread_by_id("new")["unread"] = false; run.thread_by_id("center")["unread"] = false
		p.director.evidence_sent("mom", proofs[i]); await wait(5)
	while not run.arrived: await wait(1)
	await wait(6)
	say("사건2: 거절, 네 물음을 막힘없이 풂"); dump(run, m)
	print("   재현 선택지: ", run.thread_by_id("jaehyun")["replies"].map(func(r): return r["label"] + " / " + r["answer"]))
	# 5. 같은 선택지 두 번
	CaseFile.current = LostCase.new()
	var r: LostRun = LostRun.new()
	r.suggest("jaehyun", LostCase.TERMINAL_REPLIES)
	r.send_reply("jaehyun", "터미널은 왜요?", "1:00")
	r.suggest("jaehyun", LostCase.HERE_REPLIES)
	print("터미널은 왜요를 물은 뒤 도착: ", r.thread_by_id("jaehyun")["replies"].map(func(x): return x["label"]+" / "+x["answer"]))
	for it in ["memorial", "kongi"]: print("재현 ", it, ": ", LostLines.answer("jaehyun", it, r, false)["answer"])
	print("엄마, 물음 전 결정문: ", LostLines.answer("mom", "mail:order", r, false)["answer"])
	r.trapped = true
	for it in ["ticket"]: print("상담소, 약수역을 안 뒤: ", LostLines.answer("center", it, r, false)["answer"])
	get_tree().quit()
