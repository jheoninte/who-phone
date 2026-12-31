extends Node
## 물음마다 답 세 개를 가능한 모든 순서로 눌러 회신을 모은다.
func perms(a: Array) -> Array:
	if a.size() < 2: return [a]
	var out := []
	for i in a.size():
		var rest := a.duplicate(); rest.remove_at(i)
		for p in perms(rest): out.append([a[i]] + p)
	return out

func _ready() -> void:
	for case in [AddresseeCase.new(), LostCase.new()]:
		CaseFile.current = case
		for moment in case.inquiry:
			for step in case.inquiry[moment]["steps"].size():
				var labels: Array = case.inquiry[moment]["steps"][step]["choices"].map(func(c): return c["label"])
				var seen := {}
				var paths := {}
				var bad := 0
				for order in perms(labels):
					var run: CaseRuntime = case.new_run()
					run.morning = moment == "morning"
					run.start_inquiry(); run.inquiry_step = step; run.open_step()
					var tid := run.inquiry_thread()
					var path := []
					for label in order:
						var found: Array = run.thread_by_id(tid)["replies"].filter(func(r): return r["label"] == label)
						if found.is_empty():
							continue
						var r: Dictionary = found[0]
						run.send_reply(tid, label, "1:00", r)
						run.hold_choices(tid, r)
						if path.any(func(p): return p[1] == r["answer"]): bad += 1
						path.append([label, r["answer"]])
						seen[label] = r["answer"]
						if r["deduce"]:
							run.inquiry_proving = true
						else:
							run.miss(); run.thread_by_id(tid)["replies"] = run.inquiry_left
							if run.inquiry_left.any(func(x): return x["label"] == label): bad += 100
					var after: int = run.thread_by_id(tid)["replies"].size()
					paths[" > ".join(path.map(func(p): return p[0]))] = after
				print("\n## ", case.id, " ", moment, " ", step + 1, " repeats/leftover errors: ", bad)
				for p in paths: print("  ", p, "   [정답 뒤 남은 선택지 ", paths[p], "]")
	# center: 약수역을 먼저 알려 준 뒤
	CaseFile.current = LostCase.new()
	for order in [["yaksu", "who"], ["socks", "who", "yaksu"], ["who", "socks", "yaksu"], ["yaksu", "socks", "who"], ["socks","yaksu","who"]]:
		var run: LostRun = CaseFile.current.new_run()
		run.note_opened = true; run.saw_ticket = true; run.center_in = true; run.fit_center()
		print("\ncenter ", order)
		for id in order:
			var f: Array = run.thread_by_id("center")["replies"].filter(func(r): return r["id"] == id)
			if f.is_empty(): print("   (", id, " 없음)"); continue
			run.send_reply("center", f[0]["label"], "1:00")
			run.center_slipped = true
			if f[0].has("trapped"): run.trapped = true
			run.fit_center()
			print("   나: ", f[0]["label"], "  /  ", f[0]["answer"])
		print("   남음 ", run.thread_by_id("center")["replies"].map(func(r): return r["label"]))
	# 전화
	for case in [AddresseeCase.new(), LostCase.new()]:
		for c in case.contacts:
			if not c.has("closed"): print(case.id, " 전화 ", c["name"], ": ", case.call_results.get(c["name"], "응답 없음"))
	# 사건 1: 두 번째 전화 뒤, 받은 뒤 통화 기록, 엄마
	CaseFile.current = AddresseeCase.new()
	var r1: AddresseeRun = CaseFile.current.new_run()
	r1.call_handled = true; r1.call_accepted = true
	print("받은 뒤 통화 기록 보냄: ", CaseFile.current.reaction("yunjae", "app:calls", r1, false))
	print("엄마 첫 답 뒤 선택지: ", r1.thread_by_id("mom")["replies"][0]["next"], " 전화 전에도 있음")
	r1.send_reply("mom", "따님 폰이 이 주소에 있습니다.", "23:20")
	print("엄마 news:window: ", CaseFile.current.reaction("mom", "news:window", r1, false))
	r1.final_sent = false; r1.mail_opened = true; r1.saw_entrance = true; r1.replied["yunjae"] = "x"
	print("편지를 먼저 연 뒤에도 마지막 문자: ", r1.can_send_final())
	get_tree().quit()
