extends Node
## Plays the whole story with real pointer events and fails on the first missing step.
## godot --path . --fixed-fps 60 res://tests/playthrough.tscn -- --quick [--shots=/dir] [--fast=1] [--only=apps|music|news|people|edges|tour|after|switcher|endings|album|sender|saves|rewind|living|shelf|paywall|store|lost|lost_endings|lost_devices|lost_records|lost_silence|lost_replies|lost_calls|records|guide|pressure|trust|addressee_records|room|dorm|taxi]

var phone: PhoneShell
var shots := ""
var shot_count := 0
var fast := 1.0
var only := ""
var analytics_reports: Array = []
var quick := false
var failed := false
var finished := false
## Every analytics event so far, as "name:case:detail".
var events := PackedStringArray()


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		if arg.begins_with("--fast="):
			fast = float(arg.trim_prefix("--fast="))
		if arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	## With --fixed-fps 60, frames nobody looks at are not drawn, so a run takes seconds instead of minutes.
	quick = "--quick" in OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = not quick
	if quick:
		OS.low_processor_usage_mode = false
	IntroScreen.skip = true
	Analytics.tracked.connect(func(event_name: String, case_id: String, detail: String) -> void:
		events.append("%s:%s:%s" % [event_name, case_id, detail]))
	AutoSave.folder = "user://playthrough_%s_%d/" % [only, OS.get_process_id()]
	DirAccess.make_dir_recursive_absolute(AutoSave.folder)
	clean_up()
	if only == "analytics_progress":
		Analytics.reported.connect(func(event: String, params: Dictionary) -> void: analytics_reports.append([event, params]))
	if only not in ["paywall", "store", "analytics_progress"]:
		CaseShelf.grant_pack()
	if only not in ["shelf", "series_finale", "after", "paywall", "store", "game_settings", "ui_locale_apps", "lost_jp_content", "lost_jp_playthrough", "addressee_jp_content", "addressee_jp_playthrough", "room_jp_apps", "room_android_jp", "dorm_jp_apps", "taxi_jp_apps"]:
		CaseShelf.remember(_case_for(only))
	var tree := get_tree()
	await tree.process_frame
	tree.current_scene = null
	await load_game(tree.change_scene_to_file.bind("res://scenes/main.tscn"))
	Engine.time_scale = fast
	if only != "":
		await call(only)
	else:
		await story()
	check_events_are_ids()
	failed = failed or not finished
	get_tree().call_group("autosave", "stop")
	clean_up()
	DirAccess.remove_absolute(AutoSave.folder)
	print("PLAYTHROUGH ", "FAILED" if failed else "OK")
	get_tree().quit(1 if failed else 0)


## Nothing the player reads or types may leave the page: ids and counts have no Korean and no spaces.
func check_events_are_ids() -> void:
	var plain := RegEx.create_from_string("^[a-z_]+:(addressee|lost|room|dorm|taxi):[a-z0-9_:]*$")
	var codes := [AddresseeCase.new().passcode, LostCase.new().passcode, RoomCase.new().passcode, DormCase.new().passcode, TaxiCase.new().passcode]
	for event in events:
		if plain.search(event) == null or codes.any(func(code: String) -> bool: return event.contains(code)):
			check("analytics sends only ids: " + event, false)


func check_events(what: String, expected: Array) -> void:
	check(what, Array(events) == expected)
	if Array(events) != expected:
		print("       got ", events)


func _case_for(which: String) -> String:
	if which.begins_with("taxi"):
		return "taxi"
	if which.begins_with("dorm"):
		return "dorm"
	if which.begins_with("room"):
		return "room"
	if which.begins_with("lost") or which == "records":
		return "lost"
	return "addressee"


func clean_up() -> void:
	for file in DirAccess.get_files_at(AutoSave.folder):
		DirAccess.remove_absolute(AutoSave.folder + file)


## The runner sits beside the game, so the game's own restart button can reload its scene.
func load_game(start: Callable) -> void:
	var old := get_tree().current_scene
	await start.call()
	while get_tree().current_scene == null or get_tree().current_scene == old:
		await get_tree().process_frame
	await get_tree().process_frame
	await pass_prologue()
	phone = get_tree().current_scene._phone


func story() -> void:
	var case := CaseFile.current as AddresseeCase
	var japanese := case.edition_id == "jp"
	var ui := func(korean: String, translated: String) -> String: return translated if japanese else korean
	await snap("lock_dim")
	await until("first contact arrives", func() -> bool: return not phone.lock.asleep)
	await wait(1.0)
	await snap("lock_awake")
	await swipe(Vector2(195, 700), Vector2(195, 560), 0.25, false)
	await snap("lock_half_lift")
	await swipe(Vector2(195, 560), Vector2(195, 300), 0.15)
	await wait(0.6)
	await snap("passcode")
	await digits("1111")
	await wait(0.9)
	check("wrong code keeps it locked", phone.locked)
	await tap_text(GamePreferences.ui("passcode.emergencyButton"))
	await snap("emergency")
	await tap_text(GamePreferences.ui("passcode.medicalIdButton"))
	await wait(0.4)
	await snap("medical")
	await tap_text(GamePreferences.ui("common.done"))
	await digits("0308")
	await wait(1.0)
	check("unlocked", not phone.locked)
	await snap("home")
	await swipe(Vector2(300, 500), Vector2(60, 500), 0.2)
	await wait(0.8)
	await snap("home_page2")
	await swipe(Vector2(60, 500), Vector2(330, 500), 0.2)
	await wait(0.8)
	await tap(Vector2(57, 773))
	await wait(0.8)
	await snap("phone_recents")
	await until("call rings", func() -> bool: return phone.phone_call.visible)
	await wait(0.8)
	await snap("incoming")
	await tap_text(GamePreferences.ui("apps.phone.actions.accept"))
	await wait(2.6)
	await snap("in_call")
	await until("call ends", func() -> bool: return not phone.phone_call.visible, 40)
	await until("follow-up", banner_up)
	await wait(0.7)
	await snap("banner")
	await tap(Vector2(195, 90))
	await wait(0.9)
	check("banner opens the thread", phone.is_reading("yunjae"))
	await snap("thread")
	await tap_text(ui.call("서윤 씨는 어디 있어요?", "美緒さんはどこですか？"))
	await wait(0.4)
	await snap("keyboard")
	await until("reply typed", func() -> bool: return phone.cards["messages"].view._send.visible)
	await wait(0.2)
	await tap_node(phone.cards["messages"].view._send)
	await wait(1.6)
	await snap("typing")
	await until("answered", func() -> bool: return phone.run.thread_by_id("yunjae")["messages"].back()["from"] == "them")
	await wait(0.8)
	await snap("answered")
	await edge_back()
	await wait(0.6)
	await snap("thread_list")
	await tap_text(ui.call("알 수 없음", "非通知"))
	await wait(0.8)
	await snap("received_photos")
	await tap(Vector2(100, 330))
	await wait(0.8)
	await snap("viewer")
	if not phone.run.saw_entrance:
		await swipe(Vector2(60, 400), Vector2(320, 400), 0.15)
		await wait(0.9)
	await snap("viewer_entrance")
	check("door photo seen", phone.run.saw_entrance)
	check("a message under the open photo is not marked read", not phone.is_reading("unknown"))
	await until("final message", banner_up)
	await wait(0.8)
	await tap(Vector2(195, 90))
	await wait(1.0)
	check("final thread open", phone.is_reading("unknown"))
	await snap("final")
	await edge_back()
	await until("night card", func() -> bool: return phone.ending.visible)
	await wait(6.0)
	await snap("night_card")
	await tap_text("계속 보기")
	await wait(1.2)
	await go_home()
	await tap_text(GamePreferences.ui("apps.names.map"))
	await wait(0.8)
	await snap("map")
	await check_drawn("map", Rect2(20, 120, 350, 300))
	await swipe(Vector2(250, 300), Vector2(120, 200), 0.2)
	await tap_text(ui.call("성미산로 12, 3층", "高円寺南 2-12、3階"))
	await wait(0.8)
	await snap("map_place")
	await tap_text("×")
	await go_home()
	await tap_text(GamePreferences.ui("apps.names.notes"))
	await wait(0.8)
	await tap_text(ui.call("주소 폴더", "住所のフォルダ"))
	await wait(0.6)
	await snap("folder_note")
	await go_home()
	await tap(Vector2(27 + 184 + 30, 773))
	await wait(0.8)
	await snap("mail")
	await until("he says he can see them reading", func() -> bool: return phone.run.thread_by_id("yunjae")["messages"].any(func(entry: Dictionary) -> bool: return entry["text"] == case.japanese_flow.get("watched", ["", AddresseeCase.WATCHED[1][1]])[1]))
	await until("she sees the window", func() -> bool: return phone.run.thread_by_id("unknown")["messages"].any(func(entry: Dictionary) -> bool: return entry["text"] == case.japanese_flow.get("watched", ["", "", AddresseeCase.WATCHED[2][1]])[2]))
	await wait(4.0)
	await tap_text(ui.call("Re: 성미산로 자재비 정산 건", "Re: 高円寺南の材料費"))
	await wait(0.6)
	await until("the banner is gone", func() -> bool: return not banner_up())
	await wait(1.0)
	await snap("refund_mail")
	await tap_text(ui.call("편지함", "手紙"))
	await wait(0.6)
	phone.cards["mail"].view._list.jump_to(phone.cards["mail"].view._list.limit())
	await wait(0.3)
	await tap_text(ui.call("배송 완료", "配達完了"))
	await wait(0.6)
	await tap_text(ui.call("편지함", "手紙"))
	await wait(0.6)
	phone.cards["mail"].view._list.jump_to(0.0)
	await wait(0.3)
	await tap_text(ui.call("보상 판매 취소 안내", "下取り申込の取消"))
	await wait(0.6)
	await tap_text(ui.call("편지함", "手紙"))
	await wait(0.6)
	await tap_text(ui.call("이 주소의 거주자에게", "この住所にお住まいの方へ"))
	await wait(0.7)
	await snap("mail_locked")
	await digits("0109")
	await wait(1.0)
	check("letter open", phone.run.mail_opened)
	await snap("mail_open")
	await go_home()
	await guess_wrong(ui.call("맞은편 건물이요.", "向かいの建物です。"))
	check("no question before the inquiry is over", not phone.run.can_offer_choice())
	await go_home()
	phone.open_menu()
	await wait(0.4)
	await tap_text(GamePreferences.ui("controlCenter.openHints"))
	await watch_hint_ad()
	check("the first hint only points the way", find_label(phone.alert, phone.run.current_step()["nudge"]) != null)
	await snap("hint_first")
	await tap_text(GamePreferences.ui("controlCenter.hintRevealTier2"))
	await wait(0.4)
	check("the second hint names the record", find_label(phone.alert, phone.run.current_step()["nudge"]) == null and phone.alert.visible)
	await snap("hint_second")
	await tap_text(GamePreferences.ui("common.confirm"))
	await wait(0.4)
	await shoot_room(false)
	await deduce(ui.call("제 방이요. 302호.", "私の部屋。302号室です。"), ui.call("지금 이 방", "今いる部屋"), "deduce_1")
	await until("the second question", func() -> bool: return phone.run.inquiry_step == 1 and phone.run.inquiry_open)
	await go_home()
	await shoot_room(true)
	await until("he notices the dark", func() -> bool: return phone.run.dark_seen)
	await wait(0.6)
	await snap("he_notices")
	await deduce(ui.call("벽의 검은 어댑터요.", "壁の黒いアダプターです。"), ui.call("불 끈 방", "明かりを消した部屋"), "deduce_2")
	check("the room is still dark", phone.run.room_dark)
	await until("three digits at the door", func() -> bool: return phone.run.at_the_door, 40)
	await until("the corridor light", func() -> bool: return phone.run.thread_by_id("unknown")["messages"].any(func(entry: Dictionary) -> bool: return entry["text"] == case.japanese_flow.get("dark_beats", ["", "", "", "", AddresseeCase.DARK_BEATS[4][1]])[4]))
	await snap("at_the_door")
	check("no last question while it is dark", not phone.run.can_offer_choice())
	await go_home()
	phone.open_app("camera")
	await wait(0.8)
	await tap_text("방 불 켜기")
	await until("he sees the light come back", func() -> bool: return phone.run.thread_by_id("yunjae")["messages"].any(func(entry: Dictionary) -> bool: return entry["text"] == case.pilot_text("lit_again", AddresseeCase.LIT_AGAIN)))
	await deduce(ui.call("윤재 씨요.", "黒田さんです。"), ui.call("배송 완료", "配達完了"), "deduce_3")
	await until("he tells on her", func() -> bool: return phone.run.accused)
	await deduce(ui.call("안 들어갔다는 줄이요.", "部屋に入っていないという行です。"), ui.call("성미산로 12, 3층", "高円寺南 2-12、3階"), "deduce_4")
	await go_home()
	await until("choice", func() -> bool: return phone.run.choice_offered and banner_up())
	await reply_unknown(ui.call("불은 켜 둘게요.", "明かりはつけておきます。"), "choice")
	await live_through("light")
	await wait(6.0)
	await snap("light_ending")
	await tap_text("다음 날 아침")
	await wait(3.4)
	await snap("morning_lock")
	check("locked again", phone.locked)
	await swipe(Vector2(195, 740), Vector2(195, 300), 0.2)
	await wait(0.5)
	await digits("0308")
	await wait(1.0)
	await tap_text(GamePreferences.ui("apps.names.photos"))
	await wait(0.8)
	await phone_open_last_photo()
	await wait(0.8)
	await snap("morning_photo")
	check("morning photo seen", phone.run.morning_photo_seen)
	await go_home()
	await tap(Vector2(27 + 184 + 30, 773))
	await wait(0.8)
	await tap_text(ui.call("아침에", "朝になったら"))
	await wait(0.6)
	await go_home()
	await tap_text(GamePreferences.ui("apps.names.cloud"))
	await wait(0.8)
	await snap("cloud")
	await tap_text(ui.call("삭제된 사진", "削除した写真"))
	await wait(0.6)
	await digits("1225")
	await wait(1.0)
	await snap("cloud_open")
	check("vault open", phone.run.cloud_opened)
	await go_home()
	phone.open_app("mail")
	await wait(0.8)
	await tap_text(ui.call("편지함", "手紙"))
	await wait(0.6)
	await tap_text(ui.call("접수 확인", "当日配送の受付"))
	await wait(0.6)
	await tap_text(ui.call("편지함", "手紙"))
	await wait(0.6)
	await tap_text(ui.call("Re: 어댑터 1개만 살 수 있나요", "Re: アダプター1個だけ買えますか"))
	await wait(0.6)
	await snap("fifth")
	await go_home()
	await deduce(ui.call("한서윤 씨죠.", "林 美緒さんですね。"), ui.call("보상 판매 취소 안내", "下取り申込の取消"), "deduce_morning")
	await snap("morning_denied_then_named")
	await deduce(ui.call("다른 집으로 보냈어요.", "別の家に送っています。"), ui.call("접수 확인", "当日配送の受付"), "deduce_fifth")
	await go_home()
	await until("morning question", func() -> bool: return phone.run.morning_asked and banner_up())
	await reply_unknown(ui.call("같이 경찰서로 가요.", "一緒に警察署へ行きましょう。"), "morning_choice")
	var player_name: String = ui.call("하늘", "山田 葵")
	await live_through("truth", player_name)
	await wait(5.0)
	await snap("next_day")
	await tap_text("작은 문패 보기")
	await wait(0.6)
	await snap("plate_named")
	check("the name is on the plate and stays on this device", EndingRecord.plate_name(case.edition_id) == player_name and find_label(phone.ending, ui.call("302호, 하늘.", "302号、山田 葵。")) != null)
	await tap_text("기록 하나가 더 있습니다")
	await wait(6.5)
	await snap("epilogue")
	check("the fifth address leads to the next case", find_label(phone.ending, ui.call("다음 사건 보기", "次の事件を見る")) != null)
	if japanese:
		var next_case := LostCase.new("jp")
		CaseFile.current = next_case
		var beats := next_case.scene("lost_witness")
		var statement: Array = beats.filter(func(beat: Array) -> bool: return beat[1] == "paper" and beat[2].has("field")).front()
		phone.paper.lay(statement[2])
		var field := phone.paper.find_children("*", "LineEdit", true, false).front() as LineEdit
		check("the Japanese name from case 1 is on the Japanese statement in case 2",
			field.text == player_name and find_label(phone.paper, "供述調書") != null)
		CaseFile.current = case
		phone.paper.hide()
		check("the first ending alone does not unlock the Japanese epilogue", not AfterScreen.ready_for(case))
		EndingRecord.add("lost_witness", "jp")
		check("the Japanese epilogue waits for the second true ending and opens once it is recorded",
			AfterScreen.ready_for(case) and not AfterScreen.ready_for(AddresseeCase.new()))
		finished = EndingRecord.seen("jp").has("truth")
		return
	await load_game(tap_text.bind("다음 사건 보기"))
	check("and opens the case list", phone == null)
	await wait(0.5)
	await snap("rack")
	check("the list puts the next case forward", get_tree().current_scene._shelf._rack_id == "lost" and find_label(get_tree().current_scene, "콩이 나이를 물어보세요") != null)
	await tap_scene("사건 목록")
	await wait(0.3)
	check("the whole list is one tap away", get_tree().current_scene._shelf._veil == null)
	check_events("analytics follows the whole night once", [
		"prologue_skip:addressee:1", "unlock_fail:addressee:1", "unlock_ok:addressee:", "call_done:addressee:accepted",
		"reply_sent:addressee:yunjae", "hint_open:addressee:",
		"evidence_sent:addressee:cam:room", "deduction:addressee:night_1",
		"evidence_sent:addressee:cam:room_dark", "deduction:addressee:night_2",
		"evidence_sent:addressee:mail:parcel", "deduction:addressee:night_3",
		"evidence_sent:addressee:place:night", "deduction:addressee:night_4",
		"night_question:addressee:", "ending_chosen:addressee:light", "morning_start:addressee:",
		"evidence_sent:addressee:mail:trade", "deduction:addressee:morning_1",
		"evidence_sent:addressee:mail:quick", "deduction:addressee:morning_2",
		"case_complete:addressee:truth",
	])
	finished = true


## Paths the main story skips.
func edges() -> void:
	await until("first contact arrives", func() -> bool: return not phone.lock.asleep)
	await wait(0.6)
	await tap_text("서윤아 전화 좀 받아. 지금 어디야?")
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	check("notification opens its thread after unlocking", phone.is_reading("yunjae"))
	phone.side_button()
	check("locked", phone.locked)
	await until("call rings while locked", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("decline follow-up", func() -> bool: return phone.run.thread_by_id("yunjae")["preview"]== CaseFile.current.followup["declined"])
	check("missed call logged", phone.run.calls[0]["kind"] == "missed")
	await swipe(Vector2(195, 740), Vector2(195, 300), 0.2)
	await wait(0.5)
	await digits("0308")
	await wait(1.0)
	check("returns to the open app", phone.front == "messages")
	await tap_text("서윤 씨는 어디 있어요?")
	await wait(0.2)
	await go_home()
	check("unsent draft is not a reply", phone.run.replied.is_empty())
	phone.open_app("messages")
	await wait(0.6)
	await until("draft kept", func() -> bool: return phone.cards["messages"].view._send.visible)
	await tap_node(phone.cards["messages"].view._send)
	await wait(0.4)
	await go_home()
	await until("answer arrives as a banner", banner_up)
	await tap_text(GamePreferences.ui("apps.names.notes"))
	await wait(0.7)
	await tap_text("잠긴 메모")
	await wait(0.6)
	await digits("0308")
	await wait(0.6)
	check("note opened", phone.run.note_opened)
	await until("final message", func() -> bool: return phone.run.final_sent)
	await wait(0.8)
	await tap(Vector2(195, 90))
	await wait(0.8)
	await go_home()
	check("night card after leaving by the home gesture", phone.ending.visible)
	await wait(5.0)
	await tap_text("계속 보기")
	await wait(0.8)
	phone.open_app("photos")
	await wait(0.6)
	await tap_text(GamePreferences.ui("apps.photos.tabDeleted"))
	await wait(0.6)
	await digits("0308")
	await wait(0.6)
	await tap(Vector2(65, 220))
	await wait(0.8)
	check("deleted photo seen", phone.run.deleted_seen)
	await snap("deleted_photo")
	await tap(Vector2(195, 400))
	await wait(0.5)
	await tap(Vector2(195, 380))
	await tap(Vector2(195, 380))
	await wait(0.6)
	await snap("zoomed")
	await go_home()
	phone.open_app("mail")
	await wait(0.6)
	await tap_text("이 주소의 거주자에게")
	await wait(0.5)
	skip_inquiry()
	await digits("0109")
	await until("choice", banner_up)
	await reply_unknown("경찰에 알릴게요.", "police")
	await live_through("police")
	await wait(6.0)
	await snap("police_ending")
	check("clock moved", StoryClock.minute != 17 or StoryClock.hour != 23)
	finished = true
	StoryClock.reset()
	check("restart rewinds the clock", StoryClock.hour == 23 and StoryClock.minute == 17 and StoryClock.battery == 46)


func tour() -> void:
	phone.director._call_armed = true
	phone.lock.wake()
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	for id in ["settings", "notes", "camera", "weather", "calculator", "map", "photos"]:
		phone.open_app(id)
		await wait(0.9)
		await snap("app_" + id)
		phone.go_home()
		await wait(0.2)
		await snap("closing_" + id)
		await wait(0.5)
	phone.open_app("notes")
	await wait(0.7)
	await swipe(Vector2(195, 838), Vector2(205, 560), 0.4, false)
	await snap("home_drag")
	await wait(0.3)
	release(Vector2(205, 560))
	await wait(0.8)
	await snap("switcher")
	await swipe(Vector2(195, 400), Vector2(195, 120), 0.12)
	await wait(0.7)
	await snap("switcher_after_close")
	await swipe(Vector2(195, 838), Vector2(195, 640), 0.1)
	await wait(0.6)
	await swipe(Vector2(340, 10), Vector2(340, 130), 0.2, false)
	await snap("control_half")
	await swipe(Vector2(340, 130), Vector2(340, 400), 0.2)
	await wait(0.6)
	await snap("control")
	await swipe(Vector2(195, 700), Vector2(195, 400), 0.15)
	await wait(0.6)
	await swipe(Vector2(80, 10), Vector2(80, 500), 0.2)
	await wait(0.6)
	await snap("notices")
	await swipe(Vector2(195, 835), Vector2(195, 400), 0.15)
	await wait(0.6)
	phone.open_app("notes")
	await wait(0.7)
	await swipe(Vector2(195, 780), Vector2(195, 560), 0.12)
	await wait(0.8)
	check("a swipe from above the bottom edge goes home", phone.front == "")
	phone.side_button()
	await wait(0.6)
	check("side button locks", phone.locked)
	await snap("locked_again")
	finished = true


func banner_up() -> bool:
	return phone._banner != null and is_instance_valid(phone._banner)


func reply_unknown(text: String, name: String, tid := "unknown") -> void:
	await wait(0.8)
	await tap(Vector2(195, 90))
	await wait(1.0)
	check(name + " thread open", phone.is_reading(tid))
	var pan: Pan = phone.cards["messages"].view._thread_pan
	check(name + " question is in view", pan.offset >= pan.limit() - 2.0)
	await snap(name)
	await tap_text(text)
	await send_it()


## Sends what has just been tapped. An answer that leads to an ending is a card, sent by touching it again.
func send_it() -> void:
	var view: MessagesApp = phone.cards["messages"].view
	if view._veil == null:
		await until("typed", func() -> bool: return view._send.visible)
		if closes_notices:
			await decline()
		await tap_node(view._send)
		return
	await wait(0.3)
	check("one touch only picks the card", view._picked != "" and phone.run.replied.get(view.open_thread, "") != view._picked)
	await snap("fork_picked")
	await tap_text(GamePreferences.ui("common.send"))


## Answers one question of the inquiry on screen: picks the choice, then sends the record that proves it.
func deduce(choice: String, record: String, shot := "") -> void:
	await until("a question can be answered", func() -> bool: return phone.run.inquiry_open and not phone.run.inquiry_proving)
	var step: int = phone.run.inquiry_step
	var tid: String = phone.run.inquiry_thread()
	if not phone.is_reading(tid):
		phone.open_app("messages", {"thread": tid})
	await wait(1.4)
	if phone.phone_call.visible:
		await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
		await wait(0.8)
	if shot != "":
		await snap(shot)
	await tap_text(choice)
	await send_it()
	await until("they ask for the record", func() -> bool: return phone.run.inquiry_proving)
	await wait(0.6)
	if shot != "":
		await snap(shot + "_proof")
	await send_record(record)
	if CaseFile.current.edition_id == "jp":
		check("the expected evidence was sent", phone.run.thread_by_id(tid)["messages"].any(func(entry: Dictionary) -> bool:
			return entry.has("evidence") and entry["text"] == record))
	await until("answered with " + record, func() -> bool: return phone.run.inquiry_step > step or phone.run.inquiry_proving == true and phone.run.beats.is_empty())
	check("%s proves '%s'" % [record, choice], phone.run.inquiry_step == step + 1)


## Photographs the player's own room, with the light on or off.
func shoot_room(dark: bool) -> void:
	phone.open_app("camera")
	await wait(0.9)
	if dark:
		await tap_text("방 불 끄기")
		await wait(0.4)
	await snap("camera_dark" if dark else "camera_room")
	var count: int = phone.run.captures.size()
	await tap(Vector2(195, 720))
	await wait(0.4)
	check("the room is photographed", phone.run.captures.size() == count + 1 and phone.run.captures.back()["scene"] == ("room_dark" if dark else "room"))
	await go_home()


## A choice that is wrong keeps the question on screen.
func guess_wrong(choice: String) -> void:
	await until("a question is open", func() -> bool: return phone.run.inquiry_open)
	var step: int = phone.run.inquiry_step
	var misses: int = phone.run.inquiry_misses[phone.run.inquiry_moment]
	phone.open_app("messages", {"thread": phone.run.inquiry_thread()})
	await wait(1.2)
	await tap_text(choice)
	await send_it()
	await until("they correct the answer", func() -> bool: return phone.run.inquiry_misses[phone.run.inquiry_moment] == misses + 1)
	check("the question stays", phone.run.inquiry_step == step and phone.run.thread_by_id(phone.run.inquiry_thread())["replies"].size() == 2)


## For runs that start from a prepared case and only care about what follows.
func skip_inquiry(moment := "night") -> void:
	phone.run.inquiry_solved[moment] = true


func phone_open_last_photo() -> void:
	var library := phone.run.library()
	await phone_open_photo_at(library.size() - 1)


func phone_open_photo(photo_id: String) -> void:
	var library := phone.run.library()
	for index in library.size():
		if library[index]["id"] == photo_id:
			await phone_open_photo_at(index)
			return
	check("photo in library: " + photo_id, false)


func phone_open_photo_at(index: int) -> void:
	var side := (Ui.W - 4.0) / 3.0
	var spot := Vector2((index % 3) * (side + 2.0) + side * 0.5, 154.0 + (index / 3) * (side + 2.0) + side * 0.5)
	var grid: Pan = phone.cards["photos"].view._grid
	if spot.y - grid.offset < 170.0 or spot.y - grid.offset > 780.0:
		grid.jump_to(clampf(spot.y - 400.0, 0.0, grid.limit()))
		await wait(0.1)
	await tap(spot - Vector2(0, grid.offset))


func go_home() -> void:
	await swipe(Vector2(195, 838), Vector2(195, 560), 0.12)
	await wait(0.8)
	check("home", phone.front == "")


func edge_back() -> void:
	await swipe(Vector2(6, 420), Vector2(300, 430), 0.16)


func digits(code: String) -> void:
	for digit in code:
		await tap_text(digit)
		await wait(0.05)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func until(what: String, ready: Callable, limit := 30.0) -> void:
	var left := limit
	while not ready.call() and left > 0.0:
		await wait(0.1)
		left -= 0.1
	check(what, ready.call())


func check(what: String, good: bool) -> void:
	print("  ok  " if good else "  FAIL  ", what)
	if not good:
		failed = true
		if "--stop" in OS.get_cmdline_user_args():
			await snap("stopped")
			get_tree().quit(1)
		await snap("fail_" + what.replace(" ", "_"))


## Waits for a real frame. A quick run draws a few first, so that nothing on it is stale.
func drawn() -> void:
	RenderingServer.render_loop_enabled = true
	for i in 3 if quick else 1:
		await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = not quick


## A picture that failed to draw leaves one flat colour behind.
func check_drawn(what: String, area: Rect2) -> void:
	var scene := get_tree().current_scene
	scene.queue_redraw()
	await drawn()
	var picture := get_viewport().get_texture().get_image()
	var frame := area if phone == null else phone.get_global_transform() * area
	var tones := {}
	for i in 900:
		var spot := frame.position + frame.size * Vector2((i % 30) / 30.0, (i / 30) / 30.0)
		tones[picture.get_pixelv(Vector2i(get_viewport().get_screen_transform() * spot)).to_html()] = true
	check("%s is drawn" % what, tones.size() > 8)


func tap_text(text: String) -> void:
	if closes_notices:
		await close_notice()
		if find_label(phone.phone_call, text) == null:
			await decline()
	var label := find_label(phone, text)
	if label == null:
		check("find '%s'" % text, false)
		return
	await tap_node(label)


func tap_node(node: Control) -> void:
	await tap(phone.get_global_transform().affine_inverse() * (node.get_global_transform() * (node.size * 0.5)))


## Topmost visible label whose centre is really reachable.
func find_label(node: Node, text: String) -> Label:
	for i in range(node.get_child_count() - 1, -1, -1):
		var child := node.get_child(i)
		if child is CanvasItem and not child.visible:
			continue
		var found := find_label(child, text)
		if found:
			return found
	if node is Label and node.text == text and node.is_visible_in_tree():
		return node
	return null


func tap(pos: Vector2) -> void:
	press(pos)
	await wait(0.06)
	release(pos)
	await wait(0.25)


func swipe(from: Vector2, to: Vector2, seconds: float, let_go := true) -> void:
	if phone._mode == PhoneShell.Mode.IDLE:
		press(from)
	var steps := maxi(int(seconds * 60.0), 4)
	for i in steps:
		await get_tree().process_frame
		_motion(from.lerp(to, float(i + 1) / steps))
	if let_go:
		release(to)


func press(pos: Vector2) -> void:
	_button(pos, true)


func release(pos: Vector2) -> void:
	_button(pos, false)


func _button(pos: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = phone.get_global_transform() * pos
	get_viewport().push_input(event, true)


func _motion(pos: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = phone.get_global_transform() * pos
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(event, true)


func snap(name: String) -> void:
	if shots == "":
		return
	get_tree().current_scene.queue_redraw()
	await drawn()
	shot_count += 1
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [shots, shot_count, name])


## Leaving the switcher by its backdrop, and the home gesture held for a moment.
func switcher() -> void:
	phone.director._call_armed = true
	phone.lock.wake()
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	await tap_text(GamePreferences.ui("apps.names.photos"))
	await wait(0.8)
	await phone_open_photo_at(0)
	await wait(0.8)
	await swipe(Vector2(195, 838), Vector2(195, 560), 0.3, false)
	await wait(0.8)
	release(Vector2(195, 560))
	await wait(0.8)
	check("held gesture opens the switcher", phone.switching)
	await tap(Vector2(149, 773))
	await wait(0.8)
	check("backdrop goes home", phone.front == "" and not phone.switching)
	await tap(Vector2(149, 773))
	await wait(0.8)
	check("home icons still answer", phone.front == "messages")
	await swipe(Vector2(195, 838), Vector2(195, 560), 0.25)
	await wait(0.8)
	check("an unhurried swipe goes home, not to the switcher", phone.front == "" and not phone.switching)
	finished = true


## The endings the other runs do not reach, and the real restart button. Starts from a prepared case.
func endings() -> void:
	for want in [["문을 열게요.", "door", false], ["문을 열게요.", "open", true], ["불은 그대로 둘게요.", "stay", true]]:
		phone.director._call_armed = true
		phone.lock.wake()
		phone.lock.ask_passcode({})
		await wait(0.6)
		await digits("0308")
		await wait(1.0)
		phone.run.ended = true
		phone.run.mail_opened = true
		skip_inquiry()
		if want[2]:
			phone.run.choose_ending("light")
			phone.run.offer_morning()
			phone.director.message("unknown", CaseFile.current.moments["morning"]["question"])
		else:
			phone.director.check_choice()
		await until("question", func() -> bool: return banner_up() and phone.run.thread_by_id("unknown")["replies"].size() == 3)
		await reply_unknown(want[0], want[1])
		await live_through(want[1])
		await wait(6.5)
		await snap(want[1] + "_ending")
		var card := CaseFile.current.ending(want[1])
		check(want[1] + " card shown", find_label(phone.ending, card["title"]) != null)
		StoryClock.hour = 1
		await tap_text(GamePreferences.ui("ending.openEndings"))
		await wait(0.4)
		await tap_text("처음부터")
		await wait(0.4)
		await load_game(tap_text.bind("처음부터"))
		check("restart rewinds everything", StoryClock.hour == 23 and phone.locked and not phone.run.ended)
	finished = true


## The small things that make it somebody's phone: a battery that runs down and charges, someone who hesitates,
## words never sent, and the card at the end.
func living() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.2)
	var run := phone.run
	run.call_handled = true
	## A sentence never sent to her mother.
	phone.open_app("messages")
	await wait(0.8)
	await snap("draft_list")
	check("the list shows the draft", find_label(phone, "작성 중: " + str(CaseFile.current.drafts["mom"])) != null)
	phone.open_app("messages", {"thread": "mom"})
	await wait(0.8)
	await snap("draft")
	check("the field keeps the draft", phone.cards["messages"].view._field.text == CaseFile.current.drafts["mom"])
	## He starts, stops, says too much and takes it back.
	check("nobody asks about the table before he mentions it", not run.thread_by_id("yunjae")["replies"].any(func(reply: Dictionary) -> bool: return "탁자" in reply["label"]))
	run.call_followup(true)
	phone.open_app("messages", {"thread": "yunjae"})
	await wait(0.8)
	var talk: Array = run.thread_by_id("yunjae")["messages"]
	await tap_text("탁자에 둔 걸 어떻게 아세요?")
	await send_it()
	await until("a reasonable answer", func() -> bool: return str(talk.back()["text"]) == AddresseeCase.ASK_TABLE["answer"])
	run.suggest("yunjae", AddresseeCase.WATCHED_REPLIES)
	phone.refresh_app("messages")
	await wait(0.8)
	await tap_text("지금 저를 보고 있어요?")
	await send_it()
	await wait(1.7)
	await snap("typing")
	var dots: TypingBubble = phone.cards["messages"].view._dots
	check("the dots are up", dots != null and is_equal_approx(dots.position.x, 16.0))
	await until("the slip", func() -> bool: return talk.back()["text"] == "여기서 다 보")
	await wait(0.6)
	await snap("slip")
	await until("taken back", func() -> bool: return talk.back().has("unsent"))
	await wait(1.6)
	await snap("slip_gone")
	await until("the answer", func() -> bool: return str(talk.back()["text"]).begins_with("…아니요"))
	## An answer that opens with an ellipsis: on, off, on.
	var seen := []
	phone.director._write_back("yunjae", {"answer": "…네."})
	for i in 60:
		await wait(0.1)
		var on: bool = phone.cards["messages"].view._typing.get("yunjae", false)
		if seen.is_empty() or seen.back() != on:
			seen.append(on)
	check("they hesitate before it comes", seen == [false, true, false, true, false])
	## The battery.
	await go_home()
	await wait(0.6)
	StoryClock.battery = 21
	for i in 8:
		StoryClock.advance()
	check("the first warning", phone.alert.visible and find_label(phone.alert, "저전력 모드") != null)
	await wait(0.4)
	await snap("low_20")
	await tap_text("닫기")
	StoryClock.battery = 11
	for i in 8:
		StoryClock.advance()
	await wait(0.4)
	await snap("low_10")
	check("the cable is offered", find_label(phone.alert, "충전선 꽂기") != null)
	await tap_text("충전선 꽂기")
	await wait(0.9)
	await snap("charging")
	check("the phone charges", StoryClock.charging())
	var before := StoryClock.battery
	StoryClock.advance()
	check("one percent a minute", StoryClock.battery == before + 1)
	await until("he saw it", func() -> bool: return talk.back()["text"] == AddresseeCase.PLUGGED, 12)
	check("the cable is saved", StoryClock.state()["cable"])
	StoryClock.cable = false
	StoryClock.battery = 1
	for i in 30:
		StoryClock.advance()
	check("it never goes out", StoryClock.battery == 1)
	phone.alert.visible = false
	## The player's own charger. The first answer is only how things stand.
	Charger.take(0)
	Charger.take(2)
	check("a real charger counts", StoryClock.charging())
	Charger.take(0)
	check("and pulling it out", not StoryClock.charging())
	## The picture says nothing until the info button is pressed.
	phone.open_app("messages", {"thread": "unknown"})
	await wait(0.9)
	await tap(Vector2(100, 330))
	await wait(0.9)
	await snap("viewer")
	check("no model without the button", find_label(phone, "모델 12") == null)
	await tap(Vector2(195, 799))
	await wait(0.6)
	await snap("viewer_info")
	check("the model behind the button", find_label(phone, "모델 12") != null)
	await go_home()
	phone.open_app("notes")
	await wait(0.8)
	await snap("notes")
	await tap_text("고칠 말버릇")
	await wait(0.7)
	await snap("habit")
	check("the habit can be sent", not run.evidence_item("note:habit").is_empty())
	await go_home()
	phone.open_app("messages", {"thread": "unknown"})
	run.inquiry_moment = "night"
	phone.director.inquiry_closed("night")
	run.mail_opened = true
	await until("she almost says it", func() -> bool: return run.thread_by_id("unknown")["messages"].back()["text"] == AddresseeCase.SLIP)
	await until("and falls into her habit", func() -> bool: return run.thread_by_id("unknown")["messages"].back()["text"] == AddresseeCase.SLIP_OVER)
	await wait(0.6)
	await snap("night_slip")
	run.choose_ending("light")
	run.morning = true
	run.choose_morning("truth")
	EndingRecord.add("truth")
	phone.director._show_card("morning")
	await wait(9.0)
	await snap("last_card")
	phone.ending.open_card()
	await wait(0.8)
	await snap("record_card")
	check("found secrets have names", find_label(phone, "그것부터 하고") != null and find_label(phone, "충전선을 본 사람") != null)
	check("missed ones only a nudge", find_label(phone, "엄마의 대답") == null)
	await tap_text("닫기")
	finished = true


## Every photo in the viewer, plus the screens that show the wallpaper or the camera.
func album() -> void:
	phone.director._call_armed = true
	phone.lock.wake()
	await wait(1.0)
	await snap("lock")
	phone.lock.ask_passcode({})
	await wait(0.8)
	await snap("passcode")
	await digits("0308")
	await wait(1.6)
	await snap("home")
	phone.run.morning = true
	phone.open_app("photos")
	await wait(0.9)
	await snap("grid")
	await phone_open_photo_at(0)
	await wait(0.9)
	for photo in phone.run.library():
		check("photo loads: " + photo["scene"], find_label(phone, photo["taken"]) != null)
		check("its caption waits behind the info button: " + photo["scene"], find_label(phone, photo["caption"]) == null)
		await snap("photo_" + photo["scene"])
		await swipe(Vector2(320, 400), Vector2(60, 400), 0.15)
		await wait(0.9)
	await go_home()
	check("received photos are not in the library", not phone.run.library().any(func(photo: Dictionary) -> bool: return photo["scene"] in ["door", "cable"]))
	phone.open_app("camera")
	await wait(1.0)
	await snap("camera")
	phone.toggle_torch()
	await wait(0.6)
	await snap("camera_torch")
	finished = true


## The two photos taken by someone else: view both, ask who took them, and get the longer ending.
func sender() -> void:
	phone.director._call_armed = true
	await until("first contact arrives", func() -> bool: return not phone.lock.asleep)
	await wait(0.8)
	await snap("lock")
	phone.lock.ask_passcode({"app": "messages", "thread": "unknown"})
	await wait(0.6)
	await digits("0308")
	await wait(1.4)
	await snap("thread")
	check("the old question is gone", find_label(phone, "사진은 누가 찍었어요?") == null)
	await send_record("문 앞")
	await until("too soon", func() -> bool: return phone.run.thread_by_id("unknown")["messages"].back()["text"].begins_with("한 장만"))
	check("an early send does not ask", not phone.run.sender_asked)
	phone.cards["messages"].view._thread_pan.jump_to(0.0)
	await wait(0.4)
	await snap("scrolled")
	await tap(Vector2(110, 560))
	await wait(0.8)
	await snap("cable")
	check("cable photo opened first", phone.run.saw_cable and not phone.run.saw_entrance)
	await swipe(Vector2(60, 400), Vector2(320, 400), 0.15)
	await wait(0.9)
	await snap("door")
	await tap_text("뒤로")
	await wait(0.8)
	check("back returns to the thread", phone.is_reading("unknown"))
	await snap("question")
	await send_record("문 앞")
	await until("answered", func() -> bool: return phone.run.thread_by_id("unknown")["messages"].back()["text"].begins_with("폰이 놓이는"))
	check("sending the photo is what asks", phone.run.sender_asked)
	await wait(0.8)
	await snap("answer")
	await tap(Vector2(100, 200))
	await wait(0.8)
	if phone.cards["messages"].view.pages.size() > 2:
		await swipe(Vector2(195, 300), Vector2(195, 640), 0.15)
		await wait(0.6)
		check("pulling the photo down returns to the thread", phone.is_reading("unknown"))
	for id in ["police", "door", "truth"]:
		phone.director._show_ending(id)
		await wait(7.5)
		await snap("ending_" + id)
	finished = true


## Closes and reopens the game at every point where the story is waiting for something.
func saves() -> void:
	var legacy_case := TaxiCase.new()
	var old := AutoSave.snapshot(phone)
	for key in ["edition_id", "locale_id", "case_id", "schema_version"]:
		old.erase(key)
	var old_records := ["voicemail:night", "voicemail:clear", "cam:lost_outside_typing", "cam:lost_outside_look"]
	var current_records := ["c5_ev_voicemail_night", "c5_ev_voicemail_clear", "c2_ev_window_bowed", "c2_ev_window_eye"]
	old["run"]["recent_records"] = old_records
	old["run"]["shown"] = {"detective:voicemail:night": 1, "detective:voicemail:clear": 2}
	old["run"]["calls"] = [{"name": "하린", "kind": "부재중"}]
	old["run"]["heard"] = [legacy_case.call_lines[2]]
	old["run"]["scene_left"] = {"sister": [{"label": "네, 금방 가겠습니다."}]}
	old["run"]["dialed"] = {"엄마지금은 목소리가 안 나올 것 같아요. 문자로 해 주세요.": true}
	old["run"]["checkpoints"] = {"night": {"run": {"pocket_read": {"cam:lost_outside_typing": true}}}}
	AutoSave.store(AutoSave.file_of(legacy_case), var_to_bytes(old))
	var migrated := AutoSave.read(legacy_case)
	check("the Korean slot opens and upgrades saves without edition metadata", migrated.get("schema_version") == 2)
	var upgraded: Dictionary = migrated["run"]
	check("both voice records and both window photos keep distinct IDs", upgraded["recent_records"] == current_records)
	check("sent record counts and nested checkpoints are migrated",
		upgraded["shown"] == {"detective:c5_ev_voicemail_night": 1, "detective:c5_ev_voicemail_clear": 2}
		and upgraded["checkpoints"]["night"]["run"]["pocket_read"] == {"c2_ev_window_bowed": true})
	check("legacy call status and one-time replies use IDs", upgraded["calls"][0]["kind"] == "missed" and upgraded["calls"][0]["person_id"] == "harin"
		and upgraded["dialed"] == {"dial_mom_text_only": true})
	check("listened beats and saved choices are inferred once",
		upgraded["first_call_beats"] == [2]
		and upgraded["scene_left"]["sister"][0]["choice_id"] == TaxiCase.SAFE_REPLY["choice_id"])
	check("loading a migrated save again is idempotent", SaveMigratorV1ToV2.migrate(migrated.duplicate(true)) == migrated)
	var other_edition := TaxiCase.new()
	other_edition.edition_id = "jp"
	check("the same episode has a separate Japanese slot", AutoSave.file_of(other_edition) != AutoSave.file_of(legacy_case) and AutoSave.read(other_edition).is_empty())
	var localized_case := TaxiCase.new()
	localized_case.locale_id = "ja"
	check("changing only the language does not change the slot", AutoSave.file_of(localized_case) == AutoSave.file_of(legacy_case))
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.toggle_silent()
	phone.run.add_capture()
	StoryClock.minute = 31
	await reopen("before the first contact")
	check("still unlocked, at home", not phone.locked and phone.front == "")
	check("clock, silent switch and photo kept", StoryClock.minute == 31 and phone.sound.silent and phone.run.captures.size() == 1)
	await until("first contact still arrives", func() -> bool: return phone.run.thread_by_id("unknown")["preview"] == AddresseeCase.FIRST_CONTACT)
	await until("call rings", func() -> bool: return phone.phone_call.visible)
	await reopen("while ringing")
	check("not ringing right away", not phone.phone_call.visible)
	await until("he calls again", func() -> bool: return phone.phone_call.visible)
	await wait(0.6)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await reopen("before the follow-up")
	await until("follow-up arrives", func() -> bool: return phone.run.thread_by_id("yunjae")["preview"]== CaseFile.current.followup["declined"])
	check("missed call kept", phone.run.calls[0]["kind"] == "missed")
	phone.open_app("messages", {"thread": "yunjae"})
	await wait(0.8)
	await tap_text("서윤 씨는 어디 있어요?")
	await send_it()
	await reopen("before the answer")
	check("sent reply kept", phone.run.thread_by_id("yunjae")["messages"].back()["from"] == "me")
	await until("answer arrives", func() -> bool: return phone.run.thread_by_id("yunjae")["messages"].back()["from"] == "them")
	phone.open_app("notes")
	await wait(0.7)
	await tap_text("잠긴 메모")
	await wait(0.6)
	await digits("0308")
	await wait(0.6)
	await reopen("before the final message")
	phone.open_app("notes")
	await wait(0.7)
	await tap_text("잠긴 메모")
	await wait(0.6)
	check("note stays open", find_label(phone, "윤재에게는 말하지 말 것.\n302호의 불은 내가 켜 두고 나왔다.\n\n그 사람은 불이 켜진 집에는 들어가지 않는다.\n사람이 있다는 뜻이니까.") != null)
	await until("final message arrives", func() -> bool: return phone.run.final_sent)
	phone.side_button()
	await reopen("while locked")
	check("still locked", phone.locked)
	await until("screen lights up", func() -> bool: return not phone.lock.asleep)
	await wait(0.6)
	await snap("resumed_lock")
	phone.lock.ask_passcode({"app": "messages", "thread": "unknown"})
	await wait(0.6)
	await digits("0308")
	await until("final message read", func() -> bool: return phone.run.final_seen)
	await reopen("after reading the final message")
	await until("night card", func() -> bool: return phone.ending.visible)
	await reopen("on the night card")
	check("night card still there", phone.ending.visible)
	await wait(5.0)
	await tap_text("계속 보기")
	await wait(1.0)
	phone.open_app("mail")
	await wait(0.6)
	await tap_text("이 주소의 거주자에게")
	await wait(0.5)
	await digits("0109")
	await wait(0.8)
	await reopen("before the inquiry")
	await until("the inquiry starts", func() -> bool: return phone.run.inquiry_open)
	await reopen("with the inquiry unanswered")
	phone.open_app("messages", {"thread": "unknown"})
	await wait(1.0)
	await tap_text("제 방이요. 302호.")
	await send_it()
	await reopen("before they ask for the record")
	await until("the record is still asked for", func() -> bool: return phone.run.inquiry_proving)
	await reopen("with the record still owed")
	phone.director.place_seen("night")
	phone.open_app("messages", {"thread": "unknown"})
	await wait(1.0)
	await send_record("성미산로 12, 3층")
	await reopen("before the record is judged")
	await until("the next question comes", func() -> bool: return phone.run.inquiry_step == 1 and phone.run.inquiry_open)
	skip_inquiry()
	phone.director.check_choice()
	await reopen("before the question")
	await until("question", func() -> bool: return phone.run.choice_offered)
	await reopen("with the question unanswered")
	phone.open_app("messages", {"thread": "unknown"})
	await wait(0.8)
	await tap_text("불은 켜 둘게요.")
	await send_it()
	await until("ending chosen", func() -> bool: return phone.run.ending_id == "light")
	await reopen("before the light ending")
	await until("somebody is on the stairs", func() -> bool: return phone.run.scene_step >= 3)
	await reopen("with somebody on the stairs")
	check("the night goes on where it was", phone.run.scene == "light" and StoryClock.hour == 2)
	await live_through("")
	check("last line arrived first", phone.run.thread_by_id("unknown")["preview"] == AddresseeCase.LIGHT_TEXT)
	await wait(6.0)
	await tap_text("다음 날 아침")
	await wait(0.2)
	await reopen("in the morning")
	check("morning, locked", StoryClock.day == 28 and phone.locked and phone.run.morning and not phone.ending.visible)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	skip_inquiry("morning")
	phone.director.photo_seen("p7")
	phone.director.cloud_opened()
	phone.director.mail_seen(CaseFile.current.morning_mail())
	await reopen("before the morning question")
	await until("morning question", func() -> bool: return phone.run.morning_asked)
	phone.open_app("messages", {"thread": "unknown"})
	await wait(0.8)
	await tap_text("같이 경찰서로 가요.")
	await send_it()
	await until("morning chosen", func() -> bool: return phone.run.morning_ending == "truth")
	await until("she asks for a name", func() -> bool: return phone.run.name_asked != "", 60)
	await reopen("before a name is given")
	check("she is still asking", phone.run.name_asked == "unknown")
	await live_through("", "", "before the last card")
	await reopen("on the last card")
	check("last card still there", phone.ending.visible and find_label(phone.ending, "수신인") != null)
	await wait(6.0)
	await tap_text("작은 문패 보기")
	await wait(0.4)
	await reopen("on the blank plate")
	await tap_text("이름 없이 두기")
	await wait(0.3)
	await tap_text("기록 하나가 더 있습니다")
	await wait(0.4)
	await reopen("on the epilogue")
	check("the epilogue is still there", find_label(phone.ending, "다섯 번째 주소") != null)
	await wait(6.0)
	await tap_text("기록 다시 보기")
	await wait(1.0)
	await reopen("after the last card")
	check("dismissed card stays away", not phone.ending.visible)
	phone.open_menu()
	await wait(0.4)
	await tap_text("처음부터")
	await wait(0.4)
	await snap("restart_warning")
	await tap_text("취소")
	check("cancel keeps the case", phone.run.morning)
	phone.open_menu()
	await wait(0.4)
	await tap_text("처음부터")
	await wait(0.4)
	await load_game(tap_text.bind("처음부터"))
	check("restart starts over", phone.locked and not phone.run.morning and StoryClock.hour == 23)
	await reopen("after a restart")
	check("restart outlives a reload", phone.locked and not phone.run.morning and phone.run.captures.is_empty())
	get_tree().call_group("autosave", "stop")
	for bad in [PackedByteArray([1, 2, 3]), "this is not a saved case".to_utf8_buffer(), var_to_bytes({"version": -1})]:
		AutoSave.store(AutoSave.file_of(CaseFile.current), bad)
		check("unusable file is ignored", AutoSave.read(CaseFile.current).is_empty())
	finished = true


## What closing the page and opening it again does: only the file survives.
func reopen(when: String) -> void:
	get_tree().call_group("autosave", "save")
	get_tree().call_group("autosave", "stop")
	StoryClock.reset()
	await load_game(get_tree().reload_current_scene)
	print("  --  reopened ", when)
	await wait(0.3)


## The letter when the night that leads on is the last of the six, and nobody has put a name on the plate.
func letter() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	for id: String in ["door", "police", "open", "truth"]:
		EndingRecord.add(id)
	check("five are not enough", not EndingRecord.has_letter(CaseFile.current))
	EndingRecord.add("stay")
	phone.run.ending_id = "light"
	phone.director._show_card("branch")
	await wait(6.0)
	await tap_text("편지 한 통이 도착했습니다")
	await wait(1.4)
	await snap("letter_no_name")
	check("it calls them by the door number", phone.ending.find_children("*", "Label", true, false).any(func(label: Node) -> bool: return (label as Label).text.begins_with("302호에 사는 분께.")))
	await tap_text(CaseFile.current.continue_label)
	await wait(2.5)
	check("the morning still follows", phone.run.morning and phone.locked)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.ending.open_record()
	await wait(0.6)
	await tap_text("끝까지 쓴 편지")
	await wait(0.6)
	await tap_text("다음 사건 보기")
	await wait(1.5)
	check("the letter opens the next phone", get_tree().current_scene != null and find_label(get_tree().current_scene, "콩이 나이를 물어보세요") != null)
	finished = true


## Sees all six endings in one case by going back to each question.
func rewind() -> void:
	phone.director._call_armed = true
	phone.lock.wake()
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.open_menu()
	await wait(0.4)
	check("no record before the first ending", find_label(phone, GamePreferences.ui("ending.caseBoardButton")) == null)
	await tap_text("닫기")
	phone.run.call_handled = true
	phone.run.ended = true
	phone.run.mail_opened = true
	skip_inquiry()
	phone.director.check_choice()
	await until("night question", func() -> bool: return phone.run.checkpoints.has("night"))
	phone.open_app("messages", {"thread": "unknown"})
	await answer("문을 열게요.", "door")
	await tap_text(GamePreferences.ui("ending.openEndings"))
	await wait(0.6)
	await snap("record_first")
	check("the letter has a shut line of its own", find_label(phone, "아직 오지 않은 편지") != null)
	check("morning cannot be reached yet", find_label(phone, "이번 진행에서는 아직 이 물음에 닿지 않았습니다.") != null)
	await tap_text("닫기")
	await wait(0.3)
	check("closing returns to the card", find_label(phone.ending, "열린 문") != null and phone.ending.visible)
	await tap_text(GamePreferences.ui("ending.openEndings"))
	await wait(0.4)
	phone.nudge_volume(-0.35)
	var level := phone.sound.volume
	await back_to("night")
	check("only the question is left to answer", phone.run.ending_id == "" and phone.run.card == "" and phone.run.beats.is_empty())
	check("sound setting stays as it is now", is_equal_approx(phone.sound.volume, level))
	await answer("경찰에 알릴게요.", "police")
	check("the epilogue is not repeated for every ending", find_label(phone.ending, "기록 하나가 더 있습니다") == null)
	await tap_text("기록 다시 보기")
	await wait(1.0)
	await reopen("with a question to go back to")
	phone.open_menu()
	await wait(0.4)
	await snap("menu_with_record")
	await tap_text(GamePreferences.ui("ending.caseBoardButton"))
	await wait(0.5)
	await back_to("night")
	await answer("불은 켜 둘게요.", "light", 6.0)
	await tap_text("다음 날 아침")
	await wait(3.0)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	skip_inquiry("morning")
	phone.director.photo_seen("p7")
	phone.director.cloud_opened()
	phone.director.mail_seen(CaseFile.current.morning_mail())
	await until("morning question", func() -> bool: return phone.run.checkpoints.has("morning"))
	phone.open_app("messages", {"thread": "unknown"})
	await answer("문을 열게요.", "open")
	for next in [["불은 그대로 둘게요.", "stay"], ["같이 경찰서로 가요.", "truth"]]:
		await tap_text(GamePreferences.ui("ending.openEndings"))
		await wait(0.5)
		await back_to("morning")
		check("still morning", phone.run.morning and StoryClock.day == 28 and phone.run.morning_ending == "")
		await answer(next[0], next[1])
	## The sixth ending brings the letter, once, and it begins with the name on the plate.
	check("the letter is not read yet", EndingRecord.letter_waiting(CaseFile.current))
	await tap_text("작은 문패 보기")
	await wait(1.2)
	var name_fields := phone.ending.find_children("*", "LineEdit", true, false)
	check("the nameplate field is available", not name_fields.is_empty())
	if not name_fields.is_empty():
		name_fields[0].text = "하늘"
	await tap_text("새기기")
	await wait(0.4)
	await tap_text("편지 한 통이 도착했습니다")
	await wait(1.4)
	await snap("letter")
	check("it calls the player by name", find_label(phone.ending, "하늘 님께.") != null and not EndingRecord.letter_waiting(CaseFile.current))
	var sheet: Pan = phone.ending.find_children("Letter", "", true, false)[0]
	sheet.jump_to(sheet.limit() * 0.5)
	await wait(0.3)
	await snap("letter_middle")
	sheet.jump_to(sheet.limit())
	await wait(0.3)
	await snap("letter_end")
	check("it leads to the next case", find_label(phone.ending, "다음 사건 보기") != null)
	await reopen("on the letter")
	check("the letter is still there", find_label(phone.ending, "하늘 님께.") != null)
	await tap_text("기록 다시 보기")
	await wait(1.0)
	phone.open_menu()
	await wait(0.4)
	await tap_text(GamePreferences.ui("ending.caseBoardButton"))
	await wait(0.6)
	await snap("record_full")
	await tap_text("끝까지 쓴 편지")
	await wait(0.6)
	check("it can be read again", find_label(phone.ending, "보낸 사람 한서윤") != null)
	await tap_text("닫기")
	await wait(0.6)
	check("all six recorded", EndingRecord.seen_in(CaseFile.current).size() == 6 and find_label(phone, "아직 보지 못한 결말") == null)
	await back_to("night")
	check("back from the morning to the night", not phone.run.morning and StoryClock.day == 27)
	check("the morning question is still kept", phone.run.checkpoints.has("morning"))
	phone.open_menu()
	await wait(0.4)
	await tap_text("처음부터")
	await wait(0.4)
	await load_game(tap_text.bind("처음부터"))
	check("starting over keeps the record but not the questions", EndingRecord.seen().size() == 6 and phone.run.checkpoints.is_empty() and phone.locked)
	finished = true


## 윤재 is believable at first, his excuse can be checked, and the light has to be guarded on the last night.
func trust() -> void:
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	var run: AddresseeRun = phone.run
	var talk: Array = run.thread_by_id("yunjae")["messages"]
	await until("call rings", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("he says who he is", func() -> bool: return talk.back()["text"] == CaseFile.current.followup["declined"])
	run.peeked = true
	phone.director.progressed()
	check("he does not watch out loud before anyone has answered", not run.watched)
	phone.open_app("messages", {"thread": "yunjae"})
	await wait(0.8)
	await snap("worried")
	await tap_text("폰이 여기 있는 걸 어떻게 아세요?")
	await send_it()
	await until("a shared location", func() -> bool: return talk.back()["text"] == AddresseeCase.ASK_PLACE["answer"])
	check("a warm answer first, then the turn", run.watched)
	var lied := func() -> bool: return run.facts().any(func(fact: Array) -> bool: return fact[1].begins_with("그 말은 맞지 않는다"))
	check("the lie is not pointed out yet", not lied.call())
	phone.director.place_seen("last")
	check("the map shows it was a lie", lied.call())
	await until("he turns", func() -> bool: return talk.back()["text"] == AddresseeCase.WATCHED[1][1])
	await snap("the_turn")
	await go_home()
	phone.open_app("settings")
	await wait(0.8)
	await tap_text("위치 서비스")
	await wait(0.8)
	check("the settings agree", find_label(phone, "공유한 적 없음") != null)
	await snap("location")
	## The conversation is proof only once he has given himself away.
	run.inquiry_moment = "night"
	run.inquiry_step = 2
	run.watched = false
	check("a worried man proves nothing", not run.judge("talk:yunjae")["proved"])
	run.watched = true
	check("a watching one does", run.judge("talk:yunjae")["proved"])
	run.ended = true
	run.mail_opened = true
	skip_inquiry()
	await until("the choice", func() -> bool:
		phone.director.check_choice()
		return run.choice_offered, 40)
	phone.open_app("messages", {"thread": "unknown"})
	await wait(1.2)
	await tap_text("불은 켜 둘게요.")
	await send_it()
	await until("the lid", func() -> bool: return run.scene_step >= 5, 60)
	phone.director.room_light(false)
	await until("she shouts", func() -> bool: return run.thread_by_id("unknown")["messages"].back()["text"] == "켜. 지금.", 30)
	await wait(8.0)
	await snap("dark_at_three")
	check("he does not leave a dark room", run.scene_step == 7 and not phone.ending.visible)
	phone.director.room_light(true)
	await live_through("")
	check("the other replies come back", run.thread_by_id("yunjae")["replies"].any(func(reply: Dictionary) -> bool: return reply["label"] == "서윤 씨는 어디 있어요?"))
	finished = true


## Stays with an ending while it happens on the phone, answering when someone waits. Shots are named after it.
func live_through(name: String, who := "", reload := "") -> void:
	var step := -1
	var left := 170.0
	while not phone.ending.visible and left > 0.0:
		await wait(0.2)
		left -= 0.2
		var run := phone.run
		if run.scene != "" and run.scene_step != step:
			step = run.scene_step
			if name != "" and shots != "":
				await wait(1.1)
				left -= 1.1
				await snap("%s_%02d" % [name, step])
		if phone.phone_call.visible and phone.phone_call._incoming:
			await wait(0.6)
			if find_label(phone.phone_call, GamePreferences.ui("apps.phone.actions.accept")) != null:
				await tap_text(GamePreferences.ui("apps.phone.actions.accept"))
		if run is LostRun and find_label(phone.phone_call, LostScenes.HER_CHOICE) != null:
			if name != "":
				await snap(name + "_call")
			await tap_text(LostScenes.HER_CHOICE)
			await wait(0.6)
		if phone.paper.showing and phone.paper.modulate.a > 0.95:
			for button in ["증거 묶음 인계하기", "이름 적기", "署名する"]:
				if find_label(phone.paper, button) == null:
					continue
				await wait(4.0)
				var lines := phone.paper.find_children("*", "LineEdit", true, false)
				if not lines.is_empty() and who != "":
					lines[0].text = who
				if name != "":
					await snap("%s_%s" % [name, "list" if lines.is_empty() else "name"])
				await tap_text(button)
				await wait(0.5)
		if not run.scene_waits():
			continue
		var tid: String = run.name_asked
		if tid == "":
			for thread in run.threads:
				if thread["replies"].any(func(reply: Dictionary) -> bool: return reply.has("goes_on")):
					tid = thread["id"]
		if not phone.is_reading(tid):
			phone.open_app("messages", {"thread": tid})
			await wait(0.9)
		if run.name_asked != "":
			var field: LineEdit = phone.cards["messages"].find_children("*", "LineEdit", true, false)[0]
			field.text = who
			await wait(0.3)
			if name != "":
				await snap(name + "_name")
			await tap_text(GamePreferences.ui("common.send") if who != "" else "나중에 말할게요")
			await wait(0.4)
			check("the name is asked once", run.name_asked == "")
			if reload != "":
				await reopen(reload)
				reload = ""
		else:
			var said: String = run.thread_by_id(tid)["replies"][0]["label"]
			await tap_text(said)
			await wait(0.2)
			await send_it()
			await wait(0.4)
	check("the ending came to its card", phone.ending.visible)


## Long paths close the battery notice wherever it comes up.
var closes_notices := false


## A low battery notice covers whatever is being read, so it is closed first.
func close_notice() -> void:
	if phone.alert.visible and find_label(phone.alert, "배터리 부족") != null:
		await tap_node(find_label(phone.alert, "닫기"))
		await wait(0.5)


## He keeps calling while other people are being answered.
func decline() -> void:
	var label := find_label(phone.phone_call, GamePreferences.ui("apps.phone.actions.decline"))
	if phone.phone_call.visible and phone.phone_call._incoming and label != null:
		await tap_node(label)
		await wait(0.9)


func answer(text: String, ending: String, extra := 5.0) -> void:
	await wait(0.9)
	await close_notice()
	await tap_text(text)
	await send_it()
	await live_through("")
	check(ending + " recorded", EndingRecord.seen().has(ending))
	await wait(extra + 1.0)


func back_to(moment: String) -> void:
	var button: Label = find_buttons("이 물음으로 돌아가기")[0 if moment == "night" else -1]
	await tap_node(button)
	await wait(0.4)
	await snap("rewind_" + moment)
	await load_game(tap_text.bind("돌아가기"))
	var tid: String = CaseFile.current.moments[moment]["thread"]
	await until("back at the %s question" % moment, func() -> bool: return phone.is_reading(tid))
	check("three answers again", phone.run.thread_by_id(tid)["replies"].size() == 3)
	check("question is the last message", phone.run.thread_by_id(tid)["messages"].back()["text"] == phone.run.question(moment))


func find_buttons(text: String) -> Array:
	return phone.ending.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.text == text)


## Case 2 from the lock screen to the ending where the finder testifies.
func lost_jp_playthrough() -> void:
	await _start_lost_jp()
	await lost()


func lost() -> void:
	var japanese := CaseFile.current.edition_id == "jp"
	var ui := func(korean: String, translated: String) -> String: return translated if japanese else korean
	closes_notices = true
	await until("first contact arrives", func() -> bool: return not phone.lock.asleep)
	await wait(1.0)
	await snap("lock")
	await swipe(Vector2(195, 740), Vector2(195, 300), 0.2)
	await wait(0.5)
	await tap_text(GamePreferences.ui("passcode.emergencyButton"))
	await tap_text(GamePreferences.ui("passcode.medicalIdButton"))
	await wait(0.4)
	await snap("medical")
	await tap_text(GamePreferences.ui("common.done"))
	await digits("0926")
	await wait(1.0)
	check("unlocked with the dog's tag", not phone.locked)
	await snap("home")
	await swipe(Vector2(300, 500), Vector2(60, 500), 0.2)
	await wait(0.8)
	await snap("home_page2")
	await until("call rings", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.accept"))
	await wait(3.0)
	await snap("call")
	await until("call ends", func() -> bool: return not phone.phone_call.visible, 40)
	await until("follow-up", banner_up)
	await wait(0.7)
	await tap(Vector2(195, 90))
	await wait(1.0)
	check("follow-up opens his thread", phone.is_reading("jaehyun"))
	await snap("jaehyun")
	await say("jaehyun", "위치를 어떻게 아세요?")
	await edge_back()
	await wait(0.6)
	await snap("thread_list")
	await tap_text("나영 언니")
	await wait(0.8)
	await snap("sister")
	await tap_text("동생분 폰을 보관 중입니다.")
	await send_it()
	await wait(5.0)
	check("the sister does not answer at night", phone.run.thread_by_id("sister")["messages"].back()["from"] == "me")
	check("nothing is asked before Mom knows", phone.run.inquiry_moment == "")
	await edge_back()
	await wait(0.6)
	phone.open_app("messages", {"thread": "mom"})
	await wait(0.8)
	await say("mom", "봉화산역에 따님 폰이 있어요.")
	check("nobody is told about a message still unread", phone.run.open_replies("mom").is_empty())
	phone.open_app("messages", {"thread": "new"})
	await wait(0.8)
	check("her saved number has not been compared yet", find_label(phone, "연락처 번호와 다르네요.") == null)
	phone.open_app("messages", {"thread": "mom"})
	await wait(0.8)
	await say("mom", "남편이라는 서재현 씨가 역으로 온대요. 언니라는 분도 연락했고요.")
	check("not married", phone.run.knows_unmarried)
	await until("Mom asks who he is", func() -> bool: return phone.run.inquiry_open)
	await wait(0.6)
	await snap("mom_asks")
	await go_home()
	phone.open_app("map")
	await wait(0.8)
	await snap("map")
	await check_drawn("map", Rect2(20, 120, 350, 300))
	await swipe(Vector2(195, 740), Vector2(195, 490), 0.2)
	await wait(0.6)
	await tap_text(ui.call("신당동 상가 4층", "神田の雑居ビル 4階"))
	await wait(0.9)
	await snap("map_place")
	await go_home()
	phone.open_app("mail")
	await wait(0.8)
	await snap("mail")
	check("mail is newest first", phone.run.inbox().map(func(mail: Dictionary) -> String: return mail["id"]) == ["door", "bus", "share", "order", "dentist", "ieum"])
	await tap_text(ui.call("결정문 사본", "決定書の写し"))
	await wait(0.6)
	await digits("1202")
	await wait(0.9)
	check("the real dentist's date does not open it", not phone.run.mail_opened)
	check("1202 is named as the dentist record", find_label(phone, CaseFile.current.mail_decoy_hint) != null)
	await digits("1119")
	await wait(1.0)
	check("order open", phone.run.mail_opened)
	await snap("order")
	await go_home()
	await until("he does not like it", func() -> bool: return says("jaehyun", LostCase.ORDER_REACT))
	await until("then a counsellor writes", func() -> bool: return last_from("center") == LostCase.CENTER_FIRST[1])
	await deduce(ui.call("접근금지된 스토커예요.", "接近禁止のストーカーです。"), ui.call("결정문 사본", "決定書の写し"), "step1")
	await until("Mom asks about the sister", func() -> bool: return phone.run.inquiry_open)
	phone.open_app("messages", {"thread": "new"})
	await wait(0.8)
	await send_record("콩이")
	await until("he guesses the wrong age", func() -> bool: return last_from("new") == LostLines.AGE)
	await wait(0.5)
	await snap("age")
	check("the wrong age is kept", phone.run.age_said.has("new"))
	await deduce(ui.call("서재현이 사칭했어요.", "佐藤のなりすましです。"), LostCase.NEW + " 대화", "step2")
	phone.open_app("messages", {"thread": "center"})
	await wait(0.8)
	await snap("center")
	await say("center", ui.call("신원 확인 전엔 못 드려요.", "本人確認が終わるまではお渡しできません。"))
	check("the counsellor shows his writing habit", phone.run.center_slipped and last_from("center").ends_with(ui.call("되요.", "。。")))
	await snap("center_slip")
	await until("Mom has to be told about the counsellor", func() -> bool: return phone.run.inquiry_telling)
	check("the phone says who is waiting", phone.run.quiet_hint()["body"].contains("엄마"))
	phone.open_app("messages", {"thread": "mom"})
	await wait(0.8)
	await say("mom", "상담소라는 번호가 가영 씨가 내린 역을 물어요.")
	await deduce(ui.call("그 번호도 서재현이에요.", "その番号も佐藤です。"), LostCase.CENTER + " 대화", "step3")
	await go_home()
	phone.open_app("notes")
	await wait(0.8)
	await snap("notes")
	await tap_text(ui.call("두고 가는 것", "置いていくもの"))
	await wait(0.6)
	await digits("0926")
	await wait(0.8)
	await snap("leave_note")
	await go_home()
	await deduce(ui.call("약수역에서 내렸어요.", "霞ケ関駅で降りました。"), ui.call("두고 가는 것", "置いていくもの"), "step4")
	check("the night is read", phone.run.solved("night") and not phone.run.can_offer_choice())
	await go_home()
	await arrive_outside()
	await look_out(18.0, "out")
	check("all three wrote while he was watched", phone.run.outside_sent == 3 and phone.run.met_eyes)
	await tap_text(GamePreferences.ui("apps.camera.lookAtCounter"))
	await until("he took one as well", func() -> bool: return says("jaehyun", LostCase.WINDOW_SHOT))
	await until("night question", func() -> bool: return phone.run.choice_offered, 60)
	await wait(1.0)
	phone.open_app("messages", {"thread": "jaehyun"})
	await wait(1.4)
	await snap("night_question")
	await tap_text(ui.call("본인에게만 드립니다.", "ご本人にしかお渡しできません。"))
	await wait(0.4)
	await send_it()
	await live_through("keep")
	await wait(6.0)
	await snap("keep")
	await tap_text("아침 문자 열기")
	await wait(3.4)
	await snap("morning_lock")
	check("morning of the same day", StoryClock.day == 12 and StoryClock.hour == 7 and phone.locked)
	phone.lock.ask_passcode({"app": "messages", "thread": "sister"})
	await wait(0.6)
	await digits("0926")
	await wait(1.2)
	check("the sister's thread", phone.is_reading("sister"))
	await snap("sister_morning")
	check("she has read last night's words at last", find_label(phone, GamePreferences.ui("common.readLabel")) != null)
	var pan: Pan = phone.cards["messages"].view._thread_pan
	await tap(Vector2(100, 106 + pan.size.y - 120))
	await wait(0.9)
	await snap("collar")
	check("collar seen", phone.run.morning_photo_seen)
	await go_home()
	phone.open_app("mail")
	await wait(0.6)
	await tap_text(ui.call("이 폰을 가지고 계신 분께", "このスマホをお持ちの方へ"))
	await wait(0.6)
	await snap("morning_mail")
	await go_home()
	phone.open_app("photos")
	await wait(0.6)
	await phone_open_photo("gift")
	await wait(0.6)
	await tap_text("뒤로")
	await wait(0.6)
	await phone_open_photo("ticket")
	await wait(0.6)
	check("the table photo becomes evidence when opened", not phone.run.evidence_item("ticket").is_empty())
	await go_home()
	await deduce(ui.call("4일에 온 어댑터 때문이에요.", "4日に届いたアダプターのせいです。"), ui.call("식탁 위의 표", "テーブルの上の切符"), "step5")
	await deduce(ui.call("함께 본 사람을 남기려고요.", "一緒に見てくれる人を残すためです。"), ui.call("결정문 사본", "決定書の写し"), "step6")
	check("the question waits for the vault", not phone.run.can_offer_morning())
	await go_home()
	phone.open_app("cloud")
	await wait(0.7)
	await snap("cloud")
	await tap_text(ui.call("표를 둔 이유", "切符を置いた理由"))
	await wait(0.6)
	await digits("1103")
	await wait(0.8)
	await snap("vault")
	await until("morning question", func() -> bool: return phone.run.morning_asked)
	await wait(1.0)
	phone.open_app("messages", {"thread": "sister"})
	await wait(1.4)
	await tap_text(ui.call("경찰에 직접 낼게요.", "警察に直接提出します。"))
	await wait(0.4)
	await send_it()
	await live_through("witness", "새벽")
	var edition := CaseFile.current.edition_id
	check("the witness ending is recorded", phone.run.morning_ending == "lost_witness" and EndingRecord.seen(edition).has("lost_witness"))
	check("the name stays on the statement", EndingRecord.plate_name(edition) == "새벽")
	await wait(7.0)
	await snap("witness")
	await tap_text("기록 하나가 더 있습니다")
	await wait(6.0)
	await snap("hotel")
	check("the next phone is named only here", find_label(phone.ending, "성수 호텔 6층") != null)
	finished = true


func says(tid: String, text: String) -> bool:
	return phone.run.thread_by_id(tid)["messages"].any(func(entry: Dictionary) -> bool: return entry["text"] == text)


## Lets him come all the way to the glass.
func arrive_outside() -> void:
	await pass_time("someone stands outside", func() -> bool:
		if phone.phone_call.visible and phone.phone_call._incoming:
			phone.phone_call.give_up()
		return phone.run.outside_open, 60)


func look_out(seconds: float, name := "") -> void:
	phone.open_app("camera")
	await wait(0.9)
	await tap_text(GamePreferences.ui("apps.camera.lookOutsideWindow"))
	check("the camera turns to the window", phone.run.outside_on)
	await wait(minf(seconds, 6.0))
	if name != "":
		await snap(name + "_typing")
	if seconds > 6.0:
		await wait(5.4)
		await tap(Vector2(195, 720))
		await wait(seconds - 11.4)
		if name != "":
			await snap(name + "_look")


## All six endings of case 2, and its questions landing in the right conversations.
func lost_endings() -> void:
	closes_notices = true
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0926")
	await wait(1.0)
	var run := phone.run
	for flag in ["call_handled", "knows_unmarried", "note_opened", "mail_opened", "trapped", "center_in", "arrived", "saw_outside", "knows_inside", "saw_gift"]:
		run.set(flag, true)
	run.age_said["new"] = true
	phone.director.message("center", LostCase.CENTER_FIRST[0])
	phone.director.message("new", LostLines.AGE)
	skip_inquiry("night")
	phone.director.progressed()
	await until("night question", func() -> bool: return phone.run.checkpoints.has("night"))
	phone.open_app("messages", {"thread": "jaehyun"})
	await lived("네, 열어 드릴게요.", "lost_hand", "hand")
	await tap_text(GamePreferences.ui("ending.openEndings"))
	await wait(0.5)
	await snap("record")
	await back_to("night")
	await lived("경찰을 부르겠습니다.", "lost_police", "police")
	check("he knows where she got off", find_label(phone.ending, "가영이 어디서 내렸는지도, 이제 압니다.") != null)
	await tap_text(GamePreferences.ui("ending.openEndings"))
	await wait(0.5)
	await back_to("night")
	await lived("본인에게만 드립니다.", "lost_keep", "")
	await tap_text("아침 문자 열기")
	await wait(3.0)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0926")
	await wait(1.0)
	skip_inquiry("morning")
	phone.director.photo_seen("collar")
	phone.director.cloud_opened()
	phone.director.mail_seen(CaseFile.current.morning_mail())
	await until("morning question", func() -> bool: return phone.run.checkpoints.has("morning"))
	phone.open_app("messages", {"thread": "sister"})
	await lived("먼저 온 분께 드릴게요.", "lost_first", "first")
	for next in [["언니분께 드릴게요.", "lost_sister"], ["경찰에 직접 낼게요.", "lost_witness"]]:
		await tap_text(GamePreferences.ui("ending.openEndings"))
		await wait(0.5)
		await back_to("morning")
		await lived(next[0], next[1], next[1].trim_prefix("lost_"))
	await tap_text("다른 결말 보기" if find_label(phone.ending, "다른 결말 보기") != null else "닫기")
	await wait(0.6)
	await snap("record_full")
	check("all six recorded", EndingRecord.seen_in(CaseFile.current).size() == 6)
	check("the other case is untouched", EndingRecord.seen_in(AddresseeCase.new()).is_empty())
	await tap_text("인물 정리")
	await wait(0.6)
	await snap("people")
	finished = true


## One ending from its answer to its card, with a picture of every beat.
func lived(text: String, ending: String, name: String) -> void:
	await wait(0.9)
	await tap_text(text)
	await send_it()
	await live_through(name)
	check(ending + " recorded", EndingRecord.seen().has(ending))
	await wait(6.5)
	await snap("card_" + ending)


func open_lost_phone() -> void:
	await until("first contact arrives", func() -> bool: return not phone.lock.asleep)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0926")
	await wait(1.0)
	phone.status.low_power = true


func last_from(tid: String) -> String:
	var thread: Dictionary = phone.run.thread_by_id(tid)
	return "" if thread.is_empty() or thread["messages"].is_empty() else thread["messages"].back()["text"]


## Lets story minutes go by until something happens.
func pass_time(what: String, ready: Callable, minutes := 20) -> void:
	for i in minutes:
		if ready.call():
			break
		if phone.run.beats.is_empty() and phone.can_ring():
			StoryClock.advance()
		await wait(1.0)
	await until(what, ready, 12)


## A player who never answers: he notices, comes anyway, and the night still ends normally.
func lost_silence() -> void:
	await open_lost_phone()
	await until("call rings", func() -> bool: return phone.phone_call.visible)
	await wait(0.6)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("follow-up", func() -> bool: return last_from("jaehyun") == CaseFile.current.followup["declined"])
	await pass_time("the sister pushes", func() -> bool: return last_from("new") == LostCase.SISTER_PUSH)
	await pass_time("he leaves the terminal", func() -> bool: return last_from("jaehyun") == LostCase.TERMINAL)
	await pass_time("he calls again when nothing is read", func() -> bool: return phone.phone_call.visible)
	await reopen("while he calls again")
	await pass_time("the second call survives a reload", func() -> bool: return phone.phone_call.visible)
	await wait(0.6)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("second refusal", func() -> bool: return last_from("jaehyun") == LostCase.SECOND_CALL_DECLINED)
	await pass_time("he arrives under his own name", func() -> bool: return phone.run.arrived)
	await until("with a photo", func() -> bool: return phone.run.thread_by_id("jaehyun")["messages"].back().has("photo"))
	check("nothing gave the sister's number away", not phone.run.saw_unsent and not phone.run.heard_man)
	var count: int = phone.run.thread_by_id("jaehyun")["messages"].size()
	for i in 20:
		StoryClock.advance()
		await wait(0.1)
	check("then he only waits", phone.run.beats.is_empty() and phone.run.thread_by_id("jaehyun")["messages"].size() == count)
	check("the phone points at Mom", phone.run.quiet_hint()["body"].contains("엄마"))
	phone.run.knows_unmarried = true
	phone.run.knows_inside = false
	phone.run.inquiry_moment = "night"
	phone.run.inquiry_step = 2
	await pass_time("the sister's number calls", func() -> bool: return phone.phone_call.visible)
	check("from her number", phone.phone_call.who == LostCase.NEW)
	await wait(0.6)
	await tap_text(GamePreferences.ui("apps.phone.actions.accept"))
	await until("a man speaks", func() -> bool: return find_label(phone.phone_call, "(남자 목소리) …여보세요.") != null)
	await snap("wrong_call")
	await until("the excuse", func() -> bool: return last_from("new") == LostCase.WRONG_CALL_TAKEN)
	check("the voice is a clue", phone.run.heard_man)
	await arrive_outside()
	await reopen("with someone outside")
	phone.lock.visible = phone.locked
	await look_out(5.5)
	check("only her number has written", phone.run.outside_sent == 1)
	await go_home()
	await until("he saw the light", func() -> bool: return says("jaehyun", LostCase.WINDOW_SEEN))
	await until("he mentions the table", func() -> bool: return says("jaehyun", LostCase.TABLE))
	check("the night waits for Mom's answers", not phone.run.choice_offered)
	phone.open_app("messages", {"thread": "jaehyun"})
	await wait(1.0)
	await snap("window_thread")
	skip_inquiry("night")
	phone.director.progressed()
	await until("the question", func() -> bool: return phone.run.choice_offered)
	await wait(1.0)
	check("the answers are offered", phone.run.thread_by_id("jaehyun")["replies"].size() == 3)
	await pass_time("he sees that it was read", func() -> bool: return says("jaehyun", LostCase.NUDGE))
	await answer("본인에게만 드립니다.", "lost_keep", 7.0)
	await tap_text("아침 문자 열기")
	await wait(3.0)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0926")
	await wait(1.0)
	await pass_time("he is still there in the morning", func() -> bool: return last_from("jaehyun") == LostCase.MORNING_PUSH)
	finished = true


## A player who keeps him talking: what he lets slip, the unsent message, and the trap.
func lost_replies() -> void:
	await open_lost_phone()
	await until("call rings", func() -> bool: return phone.phone_call.visible)
	await wait(0.6)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("follow-up", func() -> bool: return last_from("jaehyun") == CaseFile.current.followup["declined"])
	phone.open_app("messages", {"thread": "jaehyun"})
	await wait(0.9)
	await say("jaehyun", "본인 확인이 필요합니다.")
	await pass_time("his dots", func() -> bool: return phone.cards["messages"].view._typing.get("jaehyun", false))
	await until("stop, and the sister writes", func() -> bool: return last_from("new") == LostCase.SISTER_PUSH)
	check("nothing came under his name", not phone.cards["messages"].view._typing.get("jaehyun", false))
	await pass_time("he leaves the terminal", func() -> bool: return last_from("jaehyun") == LostCase.TERMINAL)
	await wait(0.6)
	await say("jaehyun", "터미널은 왜요?")
	check("he has seen the table", phone.run.knows_inside)
	await snap("ticket")
	check("an older question can still be asked", find_label(phone, "위치를 어떻게 아세요?") != null)
	phone.run.knows_unmarried = true
	phone.run.inquiry_moment = "night"
	phone.run.inquiry_step = 2
	phone.run.step = LostStory.Step.ARRIVE
	await pass_time("the wrong number says he is here", func() -> bool: return says("new", LostCase.SLIPPED))
	await until("he takes it back", func() -> bool: return phone.run.saw_unsent)
	await reopen("between the two messages")
	await until("he sends it from his own number", func() -> bool: return says("jaehyun", LostCase.HERE))
	phone.open_app("messages", {"thread": "new"})
	await wait(1.0)
	await say("new", "방금 뭘 지우셨어요?")
	await snap("unsent")
	phone.director._center_comes()
	await until("the counsellor asks", func() -> bool: return last_from("center") == LostCase.CENTER_FIRST[1])
	check("only what is known can be told", phone.run.thread_by_id("center")["replies"].size() == 1)
	phone.open_app("transit")
	await wait(0.8)
	await tap_text(GamePreferences.ui("apps.lifeCommon.tabTickets"))
	await wait(0.5)
	check("the ticket list alone doesn't unlock the reply", phone.run.thread_by_id("center")["replies"].size() == 1)
	await tap_text("서울 → 속초")
	await wait(0.5)
	check("opening just the mobile ticket unlocks the Sokcho reply",
		not phone.run.saw_ticket and not phone.run.read_mail.has("bus")
		and phone.run.thread_by_id("center")["replies"].any(func(reply: Dictionary) -> bool: return reply.get("id") == "socks"))
	phone.director.place_seen("yaksu")
	check("now three answers", phone.run.thread_by_id("center")["replies"].size() == 3)
	phone.open_app("messages", {"thread": "center"})
	await wait(0.9)
	await say("center", "속초로 가신 것 같아요.")
	check("he knows it is not 속초", phone.run.socks and phone.run.center_slipped)
	await say("center", "약수역에서 내렸대요.")
	check("the trap closes", phone.run.trapped)
	check("he watches his spelling now", not last_from("center").contains("께요") and not last_from("center").contains("되요"))
	await snap("trapped")
	phone.open_app("home")
	await wait(0.7)
	phone.open_app("feed")
	await wait(0.7)
	await tap(Vector2(195, 320))
	await wait(0.6)
	for id in ["transit:ticket", "home:log", "post:blanket"]:
		check("the reaction matrix includes " + id, not phone.run.evidence_item(id).is_empty())
	## Every reaction: nobody knows more than they could, and nobody is silent by mistake.
	var run := phone.run
	run.knows_inside = true
	for item: Dictionary in run.evidence():
		for tid: String in ["jaehyun", "new", "center", "mom"]:
			var said: String = CaseFile.current.reaction(tid, item["id"], run, false)["answer"]
			check("%s answers %s" % [tid, item["id"]], said != "")
			if tid in LostLines.HIS and item["id"] != "memorial":
				check("he does not know the dog died", not said.contains("떠난") and not said.contains("열네"))
	finished = true


## Nobody knows what they were not told, nothing unread is presumed, and an unanswered call never blocks an ending.
func lost_calls() -> void:
	closes_notices = true
	## The home screen shows nothing the owner hid or deleted, and a call that was cut off is followed by its own message.
	var before := CaseFile.current
	for case: CaseFile in [AddresseeCase.new(), LostCase.new(), RoomCase.new(), DormCase.new(), TaxiCase.new()]:
		CaseFile.current = case
		check("the widget keeps no secret: " + case.id, not (case.hidden_photos() + case.deleted_photos()).any(func(photo: Dictionary) -> bool: return photo["scene"] == case.memory["scene"]))
		var cut := case.new_run()
		cut.call_cut = true
		check("cut off, not thanked for the call: " + case.id, cut.call_followup(true)["text"] == case.followup["cut"])
	CaseFile.current = before
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0926")
	await wait(1.0)
	var run: LostRun = phone.run
	var labels := func(tid: String) -> Array: return run.open_replies(tid).map(func(reply: Dictionary) -> String: return reply["label"])
	check("a stranger wrote the order, as far as Mom knows", not LostLines._mom("mail:order", run).contains("서재현"))
	run.call_handled = true
	run.inquiry_moment = "night"
	run.open_step()
	check("no three years before he says it", "남편이에요." in labels.call("mom") and "가족이 아닌 것 같아요." in labels.call("mom") and labels.call("mom").size() == 3)
	run.first_call_beats.append(1)
	run.mail_opened = true
	check("and then both are known", "결혼 3년 된 남편이에요." in labels.call("mom") and "접근금지된 스토커예요." in labels.call("mom") and labels.call("mom").size() == 3)
	run.inquiry_step = 3
	run.open_step()
	check("no station before it is read", labels.call("mom") == ["집에 있을 것 같아요.", "그 전에 다른 역에서 내렸어요.", "봉화산역 근처에 있어요."])
	check("Mom has not heard of the ticket", not run.question_of_step().contains("속초"))
	run.mark_shown("mom", "ticket")
	check("until it is sent to her", run.question_of_step().contains("속초"))
	run.knows_gone = true
	check("he does not bring the dog back", LostLines.answer("new", "kongi", run, false)["answer"] == LostLines.AGE_GONE)
	run.trapped = true
	run.center_in = true
	run.fit_center()
	check("nothing left to refuse", labels.call("center").is_empty())
	check("he asks for the exit now", LostLines.answer("center", "ticket", run, false)["answer"].contains("출구 번호"))
	run.inquiry_moment = ""
	run.inquiry_open = false
	run.ending_id = "lost_keep"
	run.morning = true
	run.morning_ending = "lost_witness"
	check("the real sister is awake in the morning", run.dial_answer("sister", "")["result"] == "busy")
	phone.director._live_through("lost_witness", "morning")
	var refused := 0
	for i in 500:
		await wait(0.2)
		if phone.paper.showing and phone.paper.modulate.a > 0.95 and find_label(phone.paper, "증거 묶음 인계하기") != null:
			await wait(4.0)
			await tap_text("증거 묶음 인계하기")
			await wait(0.5)
		if phone.phone_call.visible and phone.phone_call._incoming:
			await wait(0.6)
			await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
			refused += 1
			await wait(0.8)
		if run.her_texted:
			break
	check("she rings twice, then writes", refused == 2 and run.her_texted)
	await reopen("while she waits for the answer")
	run = phone.run
	if phone.locked:
		phone.lock.ask_passcode({})
		await wait(0.6)
		await digits("0926")
		await wait(1.0)
	await live_through("", "새벽")
	check("the ending is reached without the call", EndingRecord.seen().has("lost_witness") or run.card != "")
	finished = true


## Everything on the second phone that the story does not force open.
func _start_lost_jp() -> void:
	var game := get_tree().current_scene
	GamePreferences.set_language("ja")
	game._leave_shelf(LostCase.new("jp"))
	await until("Japanese prologue opens", func() -> bool: return game._prologue != null)
	check("the opening uses the Japanese terminal and owner",
		find_label(game, "終電が去ったあと") != null and CaseFile.current.owner == "森田 佳奈")
	await pass_prologue()
	phone = game._phone


func addressee_jp_playthrough() -> void:
	await _start_addressee_jp()
	await story()


func _start_addressee_jp() -> void:
	var game := get_tree().current_scene
	var jp := AddresseeCase.new("jp")
	GamePreferences.set_language("ja")
	game._leave_shelf(jp)
	await until("Japanese prologue opens", func() -> bool: return game._prologue != null)
	check("Japanese title and address are loaded", jp.title == "明かりを消さないで" and jp.prologue[1]["body"].contains(jp.emergency_detail))
	await pass_prologue()
	phone = game._phone


func _open_japanese_app_pilot(case: CaseFile, banned: Array) -> void:
	var game := get_tree().current_scene
	GamePreferences.set_language("ja")
	game._leave_shelf(case)
	await until("the Japanese prologue opens", func() -> bool: return game._prologue != null)
	await pass_prologue()
	phone = game._phone
	if phone.run is DormRun:
		# The opening call has its own playthrough. Leave the lock unobstructed for the app checks.
		phone.run.call_handled = true
	if phone.locked:
		phone.lock.ask_passcode({})
		await wait(0.6)
		await digits(case.passcode)
		await wait(0.6)
	check("the Japanese pilot opens in its own edition", CaseFile.current.edition_id == "jp" and not phone.locked)
	var root: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lifestyle/jp/%s.json" % case.id))
	var source := JSON.stringify(root["lifestyleApps"])
	check("the lifestyle source omits the case codes", banned.all(func(code: String) -> bool: return not source.contains(code)))
	_check_japanese_app_calendar(root["lifestyleApps"], banned)


func _check_japanese_app_calendar(value: Variant, banned: Array) -> void:
	if value is Array:
		for item in value:
			_check_japanese_app_calendar(item, banned)
	elif value is Dictionary:
		if value.has("date_parts"):
			var date: Dictionary = value["date_parts"]
			var month_day := "%02d%02d" % [date["month"], date["day"]]
			var stamp := Time.get_unix_time_from_datetime_dict(date)
			var weekday: int = Time.get_datetime_dict_from_unix_time(stamp)["weekday"]
			var weekdays := ["sun", "mon", "tue", "wed", "thu", "fri", "sat"]
			check("weekday and safe date " + month_day, date["year"] == 2026 and date["weekday_id"] == weekdays[weekday] and month_day not in banned)
		for key: String in value:
			var child: Variant = value[key]
			if key == "minutes" or key.ends_with("_minutes"):
				var hhmm := "%02d%02d" % [int(child) / 60, int(child) % 60]
				check("integer minute and safe clock " + hhmm, int(child) == child and child >= 0 and child < 1440 and hhmm not in banned)
			_check_japanese_app_calendar(child, banned)


func room_jp_apps() -> void:
	var case := RoomCase.new("jp")
	await _open_japanese_app_pilot(case, ["1802", "0522", "1102", case.passcode, case.mail_passcode, case.cloud_passcode])
	check("ordinary travel and smart lock records preserve the two-day gap",
		case.pockets["transit"]["rides"].all(func(row: Dictionary) -> bool: return row["date_parts"]["day"] not in [16, 17])
		and case.pockets["home"]["logs"].all(func(row: Dictionary) -> bool: return row["date_parts"]["day"] not in [16, 17]))
	check("the Japanese front desk memo preserves the lit-door clue", case.camera["caption"].contains("明かり"))
	phone.open_app("transit")
	await wait(0.6)
	check("the real transit app renders yen and the Asakusa line", find_label(phone, "¥3,120") != null and find_label(phone, "都営浅草線") != null)
	await go_home()
	phone.open_app("delivery")
	await wait(0.6)
	var order := find_label(phone, "蔵前とんかつ まる一")
	var detail := find_label(order.get_parent(), GamePreferences.ui("apps.lifeCommon.deliveryDetail")) if order else null
	check("the hotel order is visible and can be opened", detail != null and phone.run.evidence_item("delivery:kuramae_1215").is_empty())
	if detail:
		await tap_node(detail)
	check("the hotel delivery is shareable only once viewed", not phone.run.evidence_item("delivery:kuramae_1215").is_empty())
	await go_home()
	phone.open_app("home")
	await wait(0.6)
	check("opening the Japanese smart lock history yields its record", not phone.run.evidence_item("home:log_room").is_empty())
	finished = true


func dorm_jp_apps() -> void:
	var case := DormCase.new("jp")
	await _open_japanese_app_pilot(case, ["0815", "0227", "1208", case.passcode, case.note_passcode, case.cloud_passcode])
	phone.open_app("feed")
	await wait(0.6)
	check("the dorm feed shows the account and avoids the later lockout", find_label(phone, "@haruka_ysn") != null
		and not str(case.pockets["feed"]).contains("閉じ込め"))
	await go_home()
	phone.open_app("transit")
	await wait(0.6)
	check("the dorm's travel history has no evening ride after the incident", find_label(phone, "茗荷谷駅") != null
		and case.pockets["transit"]["rides"].all(func(row: Dictionary) -> bool: return row["date_parts"]["day"] < 22))
	await go_home()
	phone.open_app("delivery")
	await wait(0.6)
	check("the dorm receipt lists the Japanese canteen prices", find_label(phone, "¥1,080") != null)
	phone.run.begin_morning("07:20")
	var watch: Dictionary = phone.run.thread_by_id(DormCase.WATCH_THREAD)
	var system: Array = watch["messages"].filter(func(entry: Dictionary) -> bool: return entry.get("line_id") == "c4_line_watch_charged")
	check("the charger notice is distinct from the three watch messages",
		system.size() == 1 and not system[0].has("watch_origin")
		and watch["messages"].filter(func(entry: Dictionary) -> bool: return entry.has("watch_origin")).size() == 3)
	finished = true


func taxi_jp_apps() -> void:
	var case := TaxiCase.new("jp")
	await _open_japanese_app_pilot(case, ["0240", "2240", "0402", "0922", case.cloud_passcode])
	await until("the opening call arrives", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("the opening call leaves", func() -> bool: return not phone.phone_call.visible)
	check("the Tokyo phone uses the same cracked glass", phone._screen_crack.visible and phone._screen_crack.enabled())
	await _check_crack_search()
	await _check_taxi_market()
	phone.go_home()
	await wait(0.8)
	phone.open_app("delivery")
	await wait(0.6)
	var shipment := find_label(phone, "コードレス月型LEDライト（乾電池式）")
	check("the parcel is listed but the record is withheld", shipment != null and phone.run.evidence_item("parcel:moon_lamp").is_empty())
	if shipment:
		await tap_node(shipment)
	check("viewing the parcel exposes its stable evidence ID", not phone.run.evidence_item("parcel:moon_lamp").is_empty())
	check("carrier transit is shown before doorstep delivery", find_label(phone, "中継拠点を通過") != null)
	await go_home()
	phone.open_app("lighting")
	await wait(0.6)
	check("the lighting app renders the Japanese play and the first cue", find_label(phone, "朗読劇「宛先のない手紙」") != null
		and find_label(phone, "01 · 客電アウト・雨音イン") != null)
	await tap_text("12 · 卓上スタンドのみ点灯（手紙朗読）")
	await wait(1.0)
	check("the stage preview responds to a stored cue", find_label(phone, "12 · " + GamePreferences.ui("apps.polish.cuePreview")) != null)
	var step: Dictionary = case.inquiry["morning"]["steps"][1]
	check("only the clear recording proves who was in 402",
		step["proof"] == ["c5_ev_voicemail_clear"] and step["near"].has("c5_ev_voicemail_night"))
	finished = true


func _check_taxi_market() -> void:
	var item_id := "fleamarket:camera"
	var market: Dictionary = CaseFile.current.pockets["market"]
	var camera_listing: Dictionary = market["listings"][0]
	var japanese := CaseFile.current.edition_id == "jp"
	var other: Dictionary = TaxiCase.new("kr" if japanese else "jp").pockets["market"]
	var identity := func(item: Dictionary) -> Array:
		return [item["id"], item.get("date_parts"), item.get("minutes"), item.get("listingId"),
			item.get("messages", []).map(func(line: Dictionary) -> int: return int(line["minutes"]))]
	for group in ["listings", "chats", "wishlist"]:
		check("both markets share stable IDs and a timeline for " + group, market[group].map(identity) == other[group].map(identity))
	for group in ["listings", "wishlist"]:
		check("every market " + group + " photo ships with the game",
			market[group].all(func(item: Dictionary) -> bool: return ResourceLoader.exists("res://assets/photos/%s.jpg" % item["image"], "Texture2D")))
	var banned := ["0240", "2240", "0402", "0922"]
	var source := JSON.stringify(market)
	check("the market source avoids the case codes", banned.all(func(code: String) -> bool: return not source.contains(code)))
	_check_japanese_app_calendar(market, banned)
	check("camera is an optional record in both editions", market["records"].has(item_id) and other["records"].has(item_id)
		and not JSON.stringify(CaseFile.current.inquiry).contains(item_id))
	phone.open_app("market")
	await wait(0.7)
	var view: LifeApp = phone.cards["market"].view
	phone._hide_banner()
	var title: String = camera_listing["title"]
	check("the listing preview keeps the camera record private", find_label(view, title) != null and phone.run.evidence_item(item_id).is_empty())
	await wait(0.35)
	await snap("market_sales")
	await tap_text(GamePreferences.ui("apps.fleamarket.writeButton"))
	check("writing a listing shows the account notice", find_label(view.pages.back(), market["toasts"]["writeDisabled"]) != null)
	var filters: Node = view.pages.back().find_child("MarketFilters", true, false)
	await tap_node(find_label(filters, GamePreferences.ui("apps.fleamarket.filterActive")))
	await wait(0.4)
	check("the active filter hides the sold camera and keeps the coat",
		find_label(view.pages.back(), title) == null and find_label(view.pages.back(), market["listings"][3]["title"]) != null)
	filters = view.pages.back().find_child("MarketFilters", true, false)
	await tap_node(find_label(filters, GamePreferences.ui("apps.fleamarket.filterSold")))
	await wait(0.4)
	check("the sold filter hides the active coat and keeps the camera",
		find_label(view.pages.back(), title) != null and find_label(view.pages.back(), market["listings"][3]["title"]) == null)
	await tap_text(GamePreferences.ui("apps.fleamarket.tabChats"))
	await wait(0.5)
	await tap_text(market["chats"][1]["partnerName"])
	await wait(0.5)
	check("the coat chat shows the buyer's read receipt", find_label(view.pages.back(), GamePreferences.ui("common.readLabel")) != null)
	await tap_text(GamePreferences.ui("apps.fleamarket.chatInputPlaceholder"))
	check("the chat input explains why it cannot send", find_label(view.pages.back(), market["toasts"]["chatDisabled"]) != null)
	await snap("market_coat_chat")
	view.pop()
	await wait(0.6)
	await tap_text(market["chats"][0]["partnerName"])
	await wait(0.5)
	check("the camera chat alone still does not expose the listing as evidence", phone.run.evidence_item(item_id).is_empty())
	await tap_text(title)
	await wait(0.5)
	var price_history := "¥62,000 → ¥54,000 → ¥45,000" if japanese else "620,000원 → 540,000원 → 450,000원"
	check("the camera detail shows all three prices", find_label(view.pages.back(), price_history + "\n" + camera_listing["bumpLabel"]) != null)
	check("the camera detail unlocks a shareable listing record", phone.run.evidence_item(item_id).get("body", "").contains(price_history))
	check("the sister reacts to the sale without changing a deduction flag",
		CaseFile.current.reaction("sister", item_id, phone.run, false) == {"answer": camera_listing["evidence"]["replies"]["sister"]})
	phone._hide_banner()
	await wait(0.35)
	await snap("market_camera_detail")
	await tap_text(GamePreferences.ui("apps.fleamarket.openTradeChat"))
	await wait(0.5)
	check("the listing returns to its open conversation without a duplicate page",
		view.pages.size() == 2 and view.pages.back().get_meta("market_chat", "") == market["chats"][0]["id"])
	view.pop_all()
	await wait(0.4)
	await tap_text(GamePreferences.ui("apps.fleamarket.tabProfile"))
	await wait(0.5)
	check("the profile shows the sold picture books, trust score and a dated review",
		find_label(view.pages.back(), market["wishlist"][0]["title"]) != null
		and find_label(view.pages.back(), market["profile"]["trustBadgeLabel"] + "\n" + market["profile"]["trustSubLabel"]) != null
		and find_label(view.pages.back(), market["profile"]["reviews"][0]["text"]) != null)
	await snap("market_profile")
	var gloves: Dictionary = market["wishlist"][1]
	await tap_node(find_label(view.pages.back(), gloves["title"]))
	await wait(0.5)
	check("a saved item opens its own condition and handover details",
		find_label(view.pages.back(), gloves["condition"]) != null and find_label(view.pages.back(), gloves["deliveryMethod"]) != null)
	if japanese:
		check("the Japanese shipping details show who pays and the dispatch window",
			find_label(view.pages.back(), gloves["shippingCost"]) != null and find_label(view.pages.back(), gloves["dispatchTime"]) != null)
	view.pop_all()


func addressee_jp_content() -> void:
	await _start_addressee_jp()
	var game := get_tree().current_scene
	var jp := CaseFile.current as AddresseeCase
	var kr := AddresseeCase.new()
	for scene: String in jp.photo_assets:
		var preview := PhotoScene.make(self, scene, Rect2(0, 0, 216, 288))
		check("Japanese edition resolves the correct photo for " + scene,
			preview._texture != null and preview._texture.resource_path.ends_with(jp.photo_assets[scene] + ".jpg")
			and preview._texture.get_size() == Vector2(864, 1152))
		preview.queue_free()
	var received := jp.received_photos()
	check("the two doorway photos keep their original evidence IDs and have distinct textures",
		received[0]["id"] == "p2" and received[1]["id"] == "p3"
		and jp.photo_assets[received[0]["scene"]] != jp.photo_assets[received[1]["scene"]]
		and kr.photo_assets.is_empty())
	check("the brass name area fits the maximum Japanese name length",
		Ui.font(600).get_string_size("はやしみおのなま", HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x <= jp.plate["at"].size.x - 28.0)
	check("the exact Japanese workshop label and the memo text are rendered in code",
		jp.photo_ink("jp_c1_mio_workshop") == ["高円寺工房"]
		and jp.photo_ink("paper") == ["電源を切らないこと", "緊急連絡先を", "この住所に変えておいた"])
	var korean := RegEx.create_from_string("[가-힣]")
	for phase in jp.inquiry:
		for index in jp.inquiry[phase]["steps"].size():
			var step: Dictionary = jp.inquiry[phase]["steps"][index]
			var original: Dictionary = kr.inquiry[phase]["steps"][index]
			check("the translated question preserves the evidence IDs of " + step["step_id"],
				step["proof"] == original["proof"] and korean.search(JSON.stringify(step)) == null)
			for reply: Dictionary in step["choices"]:
				var size := Ui.measure(reply["label"], 16, 400, Ui.W - 52.0)
				check("choice fits in two lines " + reply["choice_id"], size.y <= Ui.font().get_height(16) * 2.0 + 1.0)
	for id: String in jp.ending_ids():
		check("Japanese ending and its scene are translated " + id,
			korean.search(JSON.stringify(jp.ending(id)) + JSON.stringify(jp.scene(id))) == null)
	check("the Japanese bank digest is withheld until morning", not str(jp.bank_texts()).contains("喫茶 二十四時")
		and str(jp.morning_messages[0]["text"]).contains("¥520"))
	var public_apps := JSON.stringify([jp.pockets["feed"], jp.pockets["delivery"], jp.pockets["transit"]])
	check("the lifestyle apps do not display the three passcodes",
		[jp.passcode, jp.mail_passcode, jp.cloud_passcode].all(func(code: String) -> bool: return not public_apps.contains(code)))
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1)
	check("Japan uses a separate save with the original codes", not phone.locked
		and AutoSave.file_of(jp) != AutoSave.file_of(kr)
		and jp.mail_passcode == kr.mail_passcode and jp.cloud_passcode == kr.cloud_passcode)

	phone.open_app("feed")
	await wait(0.6)
	check("the public feed shows the workshop account", find_label(phone, "@koenji_hyosatsu") != null)
	check("the feed displays data-driven counts and the activity log",
		find_label(phone, "投稿 3 / フォロワー 142 / フォロー中 38") != null
		and find_label(phone, "アクティビティ") != null and jp.pockets["feed"]["activity"].size() == 4)
	check("the post is withheld until opened", phone.run.evidence_item("post:plate302").is_empty())
	await tap_text("高円寺南302号、仕上げ完了。新しい入居者さんが穏やかに過ごせますように。")
	check("opening the photo preserves its evidence ID", phone.run.pocket_read.has("post:plate302")
		and not phone.run.evidence_item("post:plate302").is_empty())
	await go_home()
	phone.open_app("delivery")
	await wait(0.6)
	check("the order list displays yen", find_label(phone, "¥980") != null)
	var first_order := find_label(phone, "高円寺 定食屋")
	var detail := find_label(first_order.get_parent(), GamePreferences.ui("apps.lifeCommon.deliveryDetail")) if first_order != null else null
	check("the first order has a detail button", detail != null)
	if detail != null:
		await tap_node(detail)
	check("the receipt shows fees and delivery time", find_label(phone, "¥150") != null and find_label(phone, "12:48") != null)
	for day: Dictionary in jp.pockets["delivery"]["days"]:
		for order: Dictionary in day["entries"]:
			var sum := 0
			for item: Array in order["items"]:
				sum += int(item[1])
			check("itemized receipt for " + order["title"], sum == int(order["total"]) and order["delivered_minutes"] > order["time_minutes"])
	await go_home()
	phone.open_app("transit")
	await wait(0.6)
	check("transit starts with the Shinjuku ride", find_label(phone, "新宿駅") != null)
	check("the 25th has no transit record", not jp.pockets["transit"]["rides"].any(func(ride: Dictionary) -> bool: return ride["date_parts"]["day"] == 25))
	await tap_text(tr("자주 가는 역"))
	check("the transit favorites list the workshop stop", find_label(phone, "工房最寄り") != null)

	var buyer: Dictionary = jp.mails().filter(func(mail: Dictionary) -> bool: return mail["id"] == "buyer").front()
	check("the marketplace mail links to the other phone without changing its evidence ID",
		buyer["time"] == "12月4日 11:20" and buyer["body"].contains("すいません") and buyer["body"].contains("。。")
		and buyer["body"].contains("アカウント") and buyer["body"].contains("森田佳奈"))
	check("the Japanese locked backup keeps its original ID and both time clues",
		jp.cloud_files()[2]["id"] == "vault" and jp.cloud_files()[2]["locked"]
		and jp.cloud_files()[2]["body"].contains("管理用初期番号")
		and jp.cloud_files()[2]["body"].contains("12月25日 01:09"))
	var accepted_followup := jp.table_followup(true)
	check("the translated table question preserves the call clue", accepted_followup["choice_id"] == AddresseeCase.ASK_TABLE["choice_id"]
		and accepted_followup["label"].contains("テーブル") and jp.table_followup(false)["choice_id"] == AddresseeCase.ASK_PLACE["choice_id"])
	phone.run.inquiry_moment = "night"
	phone.run.inquiry_step = 2
	var verdict := phone.run.judge("post:plate302")
	check("the 302 post is a near answer", not verdict["proved"] and verdict["answer"].contains("表札"))
	phone.run.inquiry_step = 1
	phone.run.room_dark = true
	check("a dark room gets the light-on instruction", phone.run.judge("cam:room_dark")["answer"].contains("明かり、点けて。"))
	phone.run.room_dark = false
	check("a lit room gets the keep-it-on instruction", phone.run.judge("cam:room_dark")["answer"].contains("そのまま"))

	EndingRecord.add("truth")
	EndingRecord.add("lost_witness")
	EndingRecord.keep_plate("하늘")
	check("Korean endings do not unlock the Japanese messages", AfterScreen.ready_for(kr) and not AfterScreen.ready_for(jp))
	EndingRecord.add("truth", "jp")
	check("one Japanese ending is insufficient", not AfterScreen.ready_for(jp))
	EndingRecord.add("lost_witness", "jp")
	EndingRecord.keep_plate("空", "jp")
	AfterScreen._keep(jp, 2)
	check("Japan has independent epilogue messages, replies and nameplates", AfterScreen.ready_for(jp)
		and jp.after()["person"]["known"] == "森田 佳奈"
		and AfterScreen.answer_to(jp) == 2 and AfterScreen.answer_to(kr) == -1
		and EndingRecord.plate_name("jp") == "空" and EndingRecord.plate_name() == "하늘")
	check("the epilogue builds its timestamps from numeric data", jp.after()["date"] == "12月29日 火曜日"
		and jp.after()["clock"] == "19:22" and jp.after()["office"]["messages"][0][0] == "14:10")
	var paper: Array = jp.letter("空")["paragraphs"]
	check("the last letter preserves the name and uses a structural postscript",
		paper.front()["text"] == "空 様へ。" and paper[9]["kind"] == "ps"
		and paper[9]["text"].contains("三ノ輪"))
	var after_screen := AfterScreen.make(game, jp, Rect2(0, 0, Ui.W, Ui.H), 1.0)
	check("the Japanese epilogue renders its title and the caller", find_label(after_screen, "再び点いた美緒のスマホ") != null
		and find_label(after_screen, "森田 佳奈") != null)
	after_screen.queue_free()
	finished = true


func lost_jp_content() -> void:
	await _start_lost_jp()
	var jp := CaseFile.current as LostCase
	await open_lost_phone()
	check("the pilot opens in its own save slot", AutoSave.file_of(jp) != AutoSave.file_of(LostCase.new()))
	for scene in jp.photo_assets:
		var photo := PhotoScene.make(self, scene, Rect2(0, 0, 0, 0))
		check("correct Japanese texture for " + scene, photo._texture != null
			and photo._texture.resource_path.ends_with(jp.photo_assets[scene] + ".jpg")
			and photo._texture.get_size() == Vector2(864, 1152))
		photo.queue_free()

	var run := phone.run as LostRun
	check("locked documents remain outside the evidence picker",
		run.evidence_item("note:leave").is_empty() and run.evidence_item("mail:order").is_empty()
		and run.evidence_item("cloud:vault").is_empty())
	check("Japanese key documents use the original evidence IDs",
		jp.notes()[0]["id"] == "leave" and jp.notes()[0]["body"].contains("霞ケ関")
		and jp.morning_mail()["id"] == "morning" and jp.morning_mail()["body"].contains("森田奈々"))
	run.center_in = true
	run.pocket_read[LostRun.MOBILE_TICKET] = true
	run.fit_center()
	var reply: Dictionary = run.open_replies("center").filter(func(option: Dictionary) -> bool: return option["id"] == "socks").front()
	check("the first Sendai answer can show the Japanese habit", reply["label"].contains("仙台") and reply["answer"].contains("。。"))
	run.center_slipped = true
	run.fit_center()
	reply = run.open_replies("center").filter(func(option: Dictionary) -> bool: return option["id"] == "socks").front()
	check("the subsequent Sendai answer drops the Japanese habit", not reply["answer"].contains("。。"))
	run.inquiry_moment = "night"
	run.inquiry_step = 3
	check("the exact exit station stays out of the Japanese choices until read",
		not str(jp.inquiry["night"]["steps"][3]["choices"].filter(run.fits).map(func(option: Dictionary) -> String: return option["label"])).contains("霞ケ関"))
	check("the six localized inquiry steps preserve their original proof IDs",
		jp.inquiry["night"]["steps"][0]["proof"].has("mail:order")
		and jp.inquiry["night"]["steps"][1]["proof"].has("talk:new")
		and jp.inquiry["night"]["steps"][2]["proof"].has("c2_ev_window_eye")
		and jp.inquiry["night"]["steps"][3]["proof"].has("note:leave")
		and jp.inquiry["morning"]["steps"][0]["proof"].has("ticket")
		and jp.inquiry["morning"]["steps"][1]["proof"].has("cloud:vault"))
	check("six ending routes keep their IDs", jp.ending_ids() == LostCase.new().ending_ids()
		and jp.ending("lost_police")["title"] == "先に来た警察")
	finished = true


func lost_jp_apps() -> void:
	await open_lost_phone()
	var korean := LostApps.lifestyle_pockets("kr", "ko")
	var japanese := LostApps.lifestyle_pockets("jp", "ja")
	var kr_rides: Array = korean["transit"]["rides"]
	var jp_rides: Array = japanese["transit"]["rides"]
	check("both editions share the same ride timeline", kr_rides.size() == jp_rides.size())
	for i in kr_rides.size():
		check("ride ID, date and timeline match",
			kr_rides[i]["id"] == jp_rides[i]["id"] and kr_rides[i]["date_parts"] == jp_rides[i]["date_parts"]
			and kr_rides[i]["on_minutes"] == jp_rides[i]["on_minutes"]
			and kr_rides[i].get("off_minutes") == jp_rides[i].get("off_minutes"))
	var kr_ticket: Dictionary = korean["transit"]["tickets"][0]
	var jp_ticket: Dictionary = japanese["transit"]["tickets"][0]
	check("both tickets use the same ID and structured timestamps",
		kr_ticket["id"] == jp_ticket["id"] and kr_ticket["departAt"] == jp_ticket["departAt"]
		and kr_ticket["bookedAt"] == jp_ticket["bookedAt"] and kr_ticket["evidence"]["evidenceId"] == jp_ticket["evidence"]["evidenceId"])
	for i in korean["feed"]["posts"].size():
		var kr_post: Dictionary = korean["feed"]["posts"][i]
		var jp_post: Dictionary = japanese["feed"]["posts"][i]
		check("the localized feed preserves dates, scenes and evidence IDs",
			kr_post["id"] == jp_post["id"] and kr_post["when"] == jp_post["when"]
			and kr_post["comments"][0][2] == jp_post["comments"][0][2] and kr_post["scene"] == jp_post["scene"]
			and kr_post.get("evidence", {}).get("evidenceId") == jp_post.get("evidence", {}).get("evidenceId")
			and ResourceLoader.exists("res://assets/photos/%s.jpg" % jp_post["scene"]))
	for i in korean["delivery"]["days"].size():
		var kr_day: Dictionary = korean["delivery"]["days"][i]
		var jp_day: Dictionary = japanese["delivery"]["days"][i]
		check("delivery day and count match", kr_day["date_parts"] == jp_day["date_parts"] and kr_day["entries"].size() == jp_day["entries"].size())
		for j in kr_day["entries"].size():
			for field in ["time_minutes", "delivered_minutes", "cancelled_minutes"]:
				check("delivery time matches", kr_day["entries"][j].get(field) == jp_day["entries"][j].get(field))
	var kr_logs: Array = korean["home"]["logs"]
	var jp_logs: Array = japanese["home"]["logs"]
	check("the same home timeline and evidence ID are loaded", kr_logs.size() == jp_logs.size() and japanese["home"]["records"].has("home:log"))
	for i in kr_logs.size():
		check("home record ID and timeline match", kr_logs[i].get("id") == jp_logs[i].get("id")
			and kr_logs[i]["date_parts"] == jp_logs[i]["date_parts"] and kr_logs[i]["minutes"] == jp_logs[i]["minutes"])
	var jp_warning: Dictionary = jp_logs.filter(func(row: Dictionary) -> bool: return row["id"] == "sh-1209-warn").front()
	check("the wrong-PIN event is a structured warning",
		jp_warning["severity"] == "warning" and jp_warning["minutes"] == 1339 and jp_warning["date_parts"]["year"] == 2026)
	var visible_data := _pilot_text(japanese)
	for word in ["霞ケ関", "霞ヶ関", "霞が関", "千代田線", "神田", "蔵前", "未乗車", "0926", "1119", "1103"]:
		check("the pilot text omits " + word, not visible_data.contains(word))

	CaseFile.current.pockets.merge(japanese, true)
	phone.open_app("transit")
	await wait(0.7)
	check("Japanese transit renders yen and an unsettled fare", find_label(phone, "¥2,480") != null
		and find_label(phone, "未精算") != null and find_label(phone, "¥0") == null)
	await tap_text(GamePreferences.ui("apps.lifeCommon.tabTickets"))
	await wait(0.5)
	await tap_text("東京駅八重洲 → 仙台")
	await wait(0.5)
	var record_text: String = phone.run.evidence_item("transit:ticket").get("body", "")
	check("the Japanese ticket detail and evidence show the same date",
		find_label(phone, "12月12日 土曜日 00:40") != null and record_text.contains("12月12日 土曜日 00:40")
		and find_label(phone, "出発済") != null and find_label(phone, "出発後の払戻不可") != null)
	phone.open_app("delivery")
	await wait(0.6)
	check("Japanese delivery displays the yen total", find_label(phone, "¥950") != null and phone.run.evidence_item("app:delivery").is_empty())
	phone.open_app("feed")
	await wait(0.6)
	check("the Japanese feed profile opens", find_label(phone, "@kana_morita · 비공개 계정") != null)
	await tap(Vector2(310, 320))
	await wait(0.6)
	check("the September post gives no adoption-year inference",
		find_label(phone, "おやつを一つ多めに。散歩から帰ってすぐ寝てしまった。") != null)
	phone.open_app("home")
	await wait(0.6)
	var warning_label := find_label(phone, "暗証番号が複数回間違って入力されました。")
	check("the smart-home warning is visually marked",
		warning_label != null and warning_label.get_theme_color("font_color") == Color("9a4b14"))
	check("Japanese smart home displays the same closing event in the app and record",
		find_label(phone, "12月11日 23:08") != null and str(phone.run.evidence_item("home:log").get("body", "")).contains("12月11日 23:08 玄関ドア閉"))
	finished = true


func _pilot_text(value: Variant) -> String:
	if value is String:
		return value
	if value is Dictionary:
		return _pilot_text(value.values())
	if value is Array:
		return "\n".join(value.map(_pilot_text))
	return ""


func lost_polish() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits(CaseFile.current.passcode)
	await wait(1.0)
	phone.open_app("health")
	await wait(0.7)
	check("the three health charts render", find_label(phone, "자정을 넘긴 걸음 · 12월 11~12일") != null
		and find_label(phone, "최근 7일 수면") != null
		and find_label(phone, "22:15–22:19 · 121 bpm · 같은 시간 걸음 0보") != null)
	await tap_text("00:04 이후")
	check("the zero after the last step is a real sample", find_label(phone, "00:04 이후 · 0보") != null)
	await snap("health_intervals")
	phone.open_app("voice")
	await wait(0.65)
	await tap_text("문밖")
	await wait(0.6)
	check("opening the recording keeps the transcript unshared", phone.run.evidence_item("voice:door").is_empty())
	await tap_text(GamePreferences.ui("apps.polish.play"))
	await wait(0.6)
	var memo: KeptApp = phone.cards["voice"].view
	check("the first caption follows the waveform and the next is hidden", memo._caption_at == 0 and memo._lines[1].modulate.a == 0.0)
	await snap("waveform")
	phone.open_app("settings")
	await wait(0.7)
	var blocked := find_label(phone, GamePreferences.ui("apps.phoneSettings.rows.blocked_numbers"))
	check("blocked numbers have a settings shortcut", blocked != null)
	if blocked:
		var pan := phone.cards["settings"].view.pages[0].find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is Pan)[0] as Pan
		var point := pan.content.get_global_transform().affine_inverse() * blocked.global_position
		pan.jump_to(point.y - 430)
		await tap_node(blocked)
		await wait(0.6)
		check("the blocked list keeps actual dates in order", phone.front == "phone" and
			find_label(phone, "12월 10일 14:40에 차단") != null and find_label(phone, "12월 4일 21:14에 차단") != null)
		await snap("blocked_dates")
	finished = true


func lost_records() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0926")
	await wait(1.0)
	check("the table photo is absent from evidence before it has been viewed", phone.run.evidence_item("ticket").is_empty())
	phone.open_app("photos")
	await wait(0.9)
	phone.cards["photos"].view._grid.jump_to(0.0)
	await wait(0.2)
	await snap("grid")
	await phone_open_photo_at(0)
	await wait(0.9)
	for photo in phone.run.library():
		check("photo loads: " + photo["scene"], find_label(phone, photo["taken"]) != null)
		check("its caption waits behind the info button: " + photo["scene"], find_label(phone, photo["caption"]) == null)
		await snap("photo_" + photo["scene"])
		await swipe(Vector2(320, 400), Vector2(60, 400), 0.15)
		await wait(0.9)
	await tap_text("뒤로")
	await wait(0.6)
	var grid: Pan = phone.cards["photos"].view._grid
	grid.jump_to(grid.limit())
	await wait(0.2)
	await tap_text(GamePreferences.ui("apps.photos.tabDeleted"))
	await wait(0.6)
	await digits("0926")
	await wait(0.7)
	await tap(Vector2(65, 220))
	await wait(0.8)
	await snap("deleted")
	check("deleted photo seen", phone.run.deleted_seen)
	await go_home()
	for id in ["camera", "weather", "settings", "phone", "contacts", "health", "calendar", "music", "clock", "browser", "voice", "feed", "news", "bank", "delivery", "transit", "home"]:
		await until("banner leaves", func() -> bool: return not banner_up())
		phone.open_app(id)
		await wait(0.9)
		await snap(id)
		if id == "feed" and phone.run is LostRun:
			check("the private profile shows three posts", find_label(phone, "게시물 3   팔로워 17   팔로잉 18") != null)
			await tap_text("활동")
			await wait(0.5)
			check("the three follow requests are visible", find_label(phone, "팔로우 요청 3건") != null)
			await tap_text("프로필")
			await wait(0.5)
			await tap(Vector2(195, 320))
			await wait(0.6)
			check("the original comment remains available as evidence",
				not phone.run.evidence_item("post:blanket").is_empty() and find_label(phone, "2026-11-12 23:48") != null)
			await tap_text("저장")
			check("a tap bookmarks the post", phone.run.feed_bookmarks.has("post:blanket"))
			await tap_text(CaseFile.current.pockets["feed"]["title"])
			await wait(0.5)
			var kept: KeptApp = phone.cards["feed"].view
			var tab: Array = (kept.pages.back() as TouchArea).find_children("*", "", true, false).filter(func(node: Node) -> bool:
				return node.get_meta("moment_tab", -1) == 1)
			check("the saved tab can be opened", not tab.is_empty())
			if not tab.is_empty():
				await tap_node(tab.front())
			await wait(0.5)
			var post: Array = (kept.pages.back() as TouchArea).find_children("*", "", true, false).filter(func(node: Node) -> bool:
				return node.get_meta("moment_post", "") == "post:blanket")
			check("the saved post is in the grid", not post.is_empty())
			if not post.is_empty():
				await tap_node(post.front())
			await wait(0.6)
			await tap_text("저장 취소")
			await tap_text(CaseFile.current.pockets["feed"]["title"])
			await wait(0.5)
			check("removing a bookmark updates the saved grid on return", find_label(phone, "저장한 게시물이 없습니다.") != null)
		if id == "delivery":
			check("delivery opens with the saved address and orders", find_label(phone, "중랑구 중화동") != null)
			await tap(Vector2(195, 356))
			await wait(0.6)
			check("the receipt shows separate delivery and payment details",
				find_label(phone, "전달 완료") != null and find_label(phone, "온담은행 체크카드") != null and find_label(phone, "배달 요청") != null)
			await snap("delivery_receipt")
			await tap_text("배달")
			await wait(0.5)
			await tap_text(GamePreferences.ui("apps.lifeCommon.tabFavoriteShops"))
			await wait(0.5)
			check("favorite shops open in their own tab", find_label(phone, "골목떡볶이") != null)
			await tap_text(GamePreferences.ui("apps.lifeCommon.tabAccount"))
			await wait(0.5)
			check("the account keeps the default no-bell request", find_label(phone, "기본 배달 요청") != null)
			await tap_text("등록 배송지")
			await wait(0.5)
			check("the home address is registered as the default", find_label(phone, "기본 배송지") != null)
		if id == "transit":
			check("the last ride shows no exit tag", find_label(phone, "하차 기록 없음") != null)
			check("the bus ticket is unavailable as evidence before opening it", phone.run.evidence_item("transit:ticket").is_empty())
			await tap_text(GamePreferences.ui("apps.lifeCommon.tabTickets"))
			await wait(0.5)
			await tap_text("서울 → 속초")
			await wait(0.5)
			check("the opened ticket preserves its departure and becomes a record",
				find_label(phone, "12월 12일 토요일 00:40") != null
				and find_label(phone, "12월 10일 23:02") != null
				and str(phone.run.evidence_item("transit:ticket").get("body", "")).contains("12월 12일 토요일 00:40"))
			check("a departed ticket shows the refund rule without spoiling the passenger's actions",
				find_label(phone, "출발함") != null and find_label(phone, "출발 후 환불 불가") != null)
			await tap_text(GamePreferences.ui("apps.lifeCommon.tabTickets"))
			await wait(0.5)
			await tap_text("자주 가는 역")
			await wait(0.5)
			check("favorite stations only show the everyday route", find_label(phone, "중화역") != null and find_label(phone, "을지로4가역") != null)
		if id == "settings":
			await tap_text("위치 서비스")
			await wait(0.7)
			await snap("location")
		if id == "phone":
			await tap_text(GamePreferences.ui("apps.phoneSettings.rows.blocked_numbers"))
			await wait(0.6)
			await snap("blocked")
			await tap_text(GamePreferences.ui("apps.phone.tabRecents"))
			await wait(0.6)
			await tap_text("연락처")
			await wait(0.3)
			await tap_text("나영 언니")
			await wait(0.6)
			await snap("contact")
			await tap_text("전화")
			await wait(1.0)
			await until("her phone is off", func() -> bool: return find_label(phone.phone_call, "전원이 꺼져 있습니다") != null, 20)
			await until("call closes", func() -> bool: return not phone.phone_call.visible, 20)
		await go_home()
	check("the door's own record can be shown to someone", phone.run.pocket_read.has("home:log"))
	var home_record: String = phone.run.evidence_item("home:log").get("body", "")
	check("the home record includes the synchronized timeline without a spurious opening",
		home_record.contains("12월 11일 22:02") and home_record.contains("12월 9일 23:18")
		and home_record.contains("12월 11일 23:08 문 닫힘") and not home_record.contains("실내 수동 열림"))
	var inquiry := LostRun.new()
	var ids := {}
	var valid := true
	var pattern := RegEx.create_from_string("^c[1-5]_(night|morning)_s[1-9][0-9]*(_opt_[a-z0-9_]+)?$")
	for case in CaseShelf.cases():
		for phase in case.inquiry:
			for step in case.inquiry[phase]["steps"]:
				var step_id: String = step.get("step_id", "")
				valid = valid and step_id.begins_with(CaseFile.STORY_IDS[case.id] + "_" + phase + "_") and pattern.search(step_id) != null and not ids.has(step_id)
				ids[step_id] = true
				for reply in step["choices"]:
					var key: String = reply.get("choice_id", "")
					valid = valid and key.begins_with(step_id + "_opt_") and pattern.search(key) != null and not ids.has(key)
					ids[key] = true
	check("all five cases have unique language-independent inquiry IDs", valid)
	inquiry.start_inquiry()
	inquiry.open_step()
	var options: Array = inquiry.thread_by_id("mom")["replies"]
	options[0]["label"] = "夫です。"
	options[1]["label"] = "結婚して三年です。"
	options[2]["label"] = "夫です。"
	inquiry.send_reply("mom", options[0]["label"], "01:00", options[0])
	inquiry.hold_choices("mom", options[0])
	check("retry grouping uses IDs even when translated labels differ or coincide",
		inquiry.inquiry_left.any(func(reply: Dictionary) -> bool: return reply["choice_id"] == "c2_night_s1_opt_not_family")
		and not inquiry.inquiry_left.any(func(reply: Dictionary) -> bool: return reply.get("retry_group") == "c2_night_s1_opt_husband"))
	inquiry.inquiry_moment = "night"
	inquiry.inquiry_step = 3
	var ticket_reply := inquiry.judge("mail:bus")
	check("the three ticket sources receive the same near answer",
		not ticket_reply["proved"] and ticket_reply == inquiry.judge("ticket") and ticket_reply == inquiry.judge("transit:ticket"))
	inquiry.inquiry_moment = "morning"
	inquiry.inquiry_step = 0
	var mobile_ticket_reply := inquiry.judge("transit:ticket")
	check("the mobile ticket cannot prove what the table photo shows",
		not mobile_ticket_reply["proved"] and mobile_ticket_reply["answer"] == "그걸로는 모르겠어요. 표 사진에서 표 말고 다른 걸 봐 주세요."
		and inquiry.judge("ticket")["proved"])
	var door_reply := inquiry.judge("mail:door")
	check("the door email and smart-home log receive the same near answer", not door_reply["proved"] and door_reply == inquiry.judge("home:log"))
	var delivery: LifeApp = phone.cards["delivery"].view
	var layout := Control.new()
	add_child(layout)
	var order: Dictionary = CaseFile.current.pockets["delivery"]["days"][0]["entries"][0].duplicate(true)
	var plain_height := delivery._delivery_order_card(layout, 0.0, order, {"month": 12, "day": 10}, Ui.INK)
	order["title"] = "Neighborhood Kitchen and Dining Room"
	order["menu"] = "Pork and kimchi stew with a side of steamed rice and house vegetables"
	order["state"] = "Handed off to the customer"
	var expanded_height := delivery._delivery_order_card(layout, 0.0, order, {"month": 12, "day": 10}, Ui.INK)
	check("the delivery card grows for long labels", expanded_height > plain_height)
	layout.queue_free()
	phone.run.add_capture()
	check("new photo follows the last one", phone.run.library().back()["file"] == "IMG_2253.JPG")
	for word in ["약수", "강윤재"]:
		check("no app names " + word, not str(CaseFile.current.pockets).contains(word))
	finished = true


## The case list: two cases, two saves, and a phone that is still open after a reload.
## Both cases are over, and messages reach 한서윤's own phone.
func after() -> void:
	var list: ShelfScreen = get_tree().current_scene._shelf
	var first := CaseShelf.cases()[0]
	EndingRecord.add("truth")
	list._build()
	await wait(0.3)
	check("one case alone brings nothing", list_button("새 문자") == null)
	EndingRecord.add("lost_witness")
	list._build()
	await wait(0.4)
	check("a new message shows on the first phone", list_button("새 문자") != null and AfterScreen.waiting(first))
	await snap("list")
	await click_list("새 문자")
	await snap("threads")
	var screen: AfterScreen = list._veil.get_child(-1)
	check("she is not in the contacts yet", find_label(screen, "저장되지 않은 번호") != null and find_label(screen, "문가영") == null)
	screen.find_child("office", true, false).pressed.emit()
	await wait(0.4)
	await snap("office")
	await click_list("뒤로")
	screen.find_child("person", true, false).pressed.emit()
	await wait(3.0)
	await snap("arriving")
	await until("three answers", func() -> bool: return list_button("괜찮으셔서 다행이에요.") != null, 40)
	await wait(0.4)
	await snap("answers")
	await click_list("괜찮으셔서 다행이에요.")
	check("one answer only", list_button("봉화산역 분도 잘 계세요?") == null)
	await until("her name", func() -> bool: return screen._name.text == "문가영", 20)
	await until("the fifth address", func() -> bool: return find_label(screen, "다섯 번째 주소: 연결 완료") != null, 10)
	await wait(0.4)
	await snap("sealed")
	await click_list("뒤로")
	check("her name is kept", find_label(screen, "문가영") != null)
	await click_list("사건 목록")
	check("the red dot is gone", list_button("새 문자") == null and list_button("문자") != null and not AfterScreen.waiting(first))
	await snap("list_after")
	await click_list("문자")
	list._veil.get_child(-1).find_child("person", true, false).pressed.emit()
	await wait(0.5)
	await snap("again")
	check("it reads the same later", find_label(list, "네, 이제 밤에 불 끄고 잘 수 있을 것 같아요. 서윤 씨도, 302호 분도 편히 주무세요.") != null)
	finished = true


func list_button(text: String) -> Button:
	for button: Button in get_tree().current_scene.find_children("*", "Button", true, false):
		if button.text == text and button.is_visible_in_tree() and not button.is_queued_for_deletion():
			return button
	return null


## A real click, so a button hidden behind something would fail.
func click_list(text: String) -> void:
	var button := list_button(text)
	if button == null:
		check("find button '%s'" % text, false)
		return
	var at := button.get_global_transform() * (button.size * 0.5)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = at
		event.global_position = at
		get_viewport().push_input(event, true)
		await wait(0.06)
	await wait(0.4)


func series_finale() -> void:
	var cases := CaseShelf.cases()
	for i in [4, 0, 3, 2]:
		EndingRecord.add(cases[i].epilogue["ending"])
	check("four best endings do not unlock the finale", not EndingRecord.series_finale_waiting(cases))
	EndingRecord.add(cases[1].epilogue["ending"])
	await load_game(get_tree().reload_current_scene)
	var shelf_screen: ShelfScreen = get_tree().current_scene._shelf
	check("the finale appears even when episode five was completed first", shelf_screen._finale != null)
	var glasses: Array = shelf_screen._finale.find_children("ScreenCrackOverlay", "", true, false)
	var cracked := glasses.filter(func(node: ScreenCrackOverlay) -> bool: return node.enabled())
	check("only the fifth phone in the finale has cracked glass", glasses.size() == 5 and cracked.size() == 1 and glasses.back() == cracked[0])
	if cracked.size() == 1:
		var glass: ScreenCrackOverlay = cracked[0]
		await until("the fifth screen reflects light when it turns on", func() -> bool: return glass._glint > 0.03, 6)
		await snap("fifth_phone_glint")
	await wait(5.0)
	check("the last message is on the finale", find_label(shelf_screen, "임지안") != null)
	var close := _scene_button("사건 목록")
	check("the finale has a working return button", close != null)
	if close == null:
		return
	close.pressed.emit()
	await wait(0.2)
	check("the finale returns to the list", shelf_screen._finale == null)
	await load_game(get_tree().reload_current_scene)
	check("the finale stays finished after reload", get_tree().current_scene._shelf._finale == null)
	var replay := _scene_button(GamePreferences.ui("lobby.metaReplayButton"))
	check("the completed finale has a replay button", replay != null)
	if replay != null:
		replay.pressed.emit()
		await wait(5.0)
		check("the replay lights the five phones again", find_label(get_tree().current_scene._shelf._finale, "임지안") != null)
	finished = true


func game_settings() -> void:
	var game := get_tree().current_scene
	check("Korean currency supports signed amounts and an explicit debit",
		GamePreferences.format_currency(1550, "KRW", true) == "-1,550원"
		and GamePreferences.format_currency(-1550, "KRW") == "-1,550원"
		and GamePreferences.format_currency(1550, "KRW") == "1,550원")
	var korean: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/locales/ui_ko.json"))
	var japanese: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/locales/ui_ja.json"))
	check("Korean and Japanese catalogues share every key and template field", _ui_catalog_shape(korean) == _ui_catalog_shape(japanese))
	_check_ui_literal_dependencies()
	var korean_font := Ui.font()
	await tap_scene("설정")
	await wait(0.5)
	check("settings opens from the case list and receives focus", game._shelf._settings != null
		and game._shelf._settings.is_ancestor_of(get_viewport().gui_get_focus_owner()))
	await tap_scene("日本語")
	await wait(0.4)
	check("language changes immediately and Korean remains available",
		find_label(game, "表示言語") != null and _scene_button("한국어") != null and GamePreferences.language == "ja")
	check("Japanese UI loads its own font", Ui.font() != korean_font
		and (Ui.font() as FontVariation).base_font.resource_path.ends_with("/NotoSansJP.ttf"))
	check("the root theme changes immediately", game.theme.default_font == Ui.font())
	check("dates and prices format without changing the case data",
		LifeApp.display_date({"month": 12.0, "day": 12.0, "weekday_id": "sat"}) == "12月12日 土曜日"
		and LifeApp.display_time(40) == "00:40" and LifeApp.won(-950, false, "JPY") == "-¥950"
		and GamePreferences.ui("store.buySingle", {"price": "¥500"}).contains("¥500"))
	await snap("settings_japanese")
	var slider := game.find_child("MasterVolume", true, false) as HSlider
	slider.value = 0
	await wait(0.4)
	var master := AudioServer.get_bus_index("Master")
	check("setting zero mutes the master bus", AudioServer.is_bus_mute(master))
	await tap_scene("振動   オン")
	await wait(0.4)
	check("vibration turns off", not GamePreferences.vibration)
	await tap_scene("閉じる")
	await wait(0.5)
	check("closing settings returns to the localized case list", _scene_button("設定") != null
		and find_label(game, "受取人") != null and find_label(game, "明かりを消さないで") != null)
	await load_game(get_tree().reload_current_scene)
	await wait(0.5)
	game = get_tree().current_scene
	check("language, volume and vibration survive reloading the main scene",
		_scene_button("設定") != null and GamePreferences.language == "ja" and GamePreferences.volume == 0
		and not GamePreferences.vibration and AudioServer.is_bus_mute(master))
	await tap_scene("設定")
	await wait(0.4)
	var restore := _scene_button("購入を復元")
	check("purchase restore is available in settings", restore != null)
	if restore:
		restore.grab_focus()
		await wait(0.35)
		await tap_button(restore)
	await wait(0.4)
	check("restore confirmation appears inside settings", find_label(game, "この端末の購入情報を確認しました。") != null)
	var korean_button := _scene_button("한국어")
	if korean_button:
		korean_button.grab_focus()
		await wait(0.35)
	await tap_scene("한국어")
	await wait(0.4)
	slider = game.find_child("MasterVolume", true, false) as HSlider
	slider.value = 65
	await wait(0.4)
	check("positive volume unmutes and adjusts the master bus",
		not AudioServer.is_bus_mute(master) and is_equal_approx(AudioServer.get_bus_volume_db(master), linear_to_db(0.65)))
	await tap_scene("닫기")
	await wait(0.4)
	check("switching back restores the Korean case list", _scene_button("설정") != null and find_label(game, "수신인") != null)
	check("switching back restores the Korean font", Ui.font() == korean_font)
	check("home preferences do not change the Korean edition save file", AutoSave.file_of(LostCase.new()).ends_with(LostCase.new().save_name))
	await tap_scene("설정")
	await wait(0.4)
	await tap_scene(GamePreferences.ui("appSettings.editionOptions.jp"))
	await wait(0.4)
	var jp := CaseShelf.cases()[1]
	check("selecting Tokyo changes the cases while leaving Korean UI active",
		GamePreferences.language == "ko" and jp.edition_id == "jp" and jp.title == "マメの年齢を聞いてください"
		and _scene_button("닫기") != null)
	check("the Tokyo case has a separate save and the same entitlement",
		AutoSave.file_of(jp) != AutoSave.file_of(LostCase.new()) and CaseShelf.product_of(jp) == CaseShelf.product_of(LostCase.new()))
	await tap_scene("닫기")
	await load_game(get_tree().reload_current_scene)
	check("the selected edition survives reloading", GamePreferences.edition == "jp" and CaseShelf.cases()[0].edition_id == "jp")
	finished = true


func _check_ui_literal_dependencies() -> void:
	var paths := ["apps/bank_app", "apps/life_app", "apps/messages_app", "apps/notes_app", "apps/phone_app",
		"case_runtime", "phone_shell", "apps/settings_app", "call_screen", "ending_screen", "keyboard", "photo_scene", "ui"]
	var match_literal := RegEx.create_from_string(r"""(?:==|!=|\bmatch\s+|\.(?:begins_with|contains|replace)\(\s*)\s*["'][^"'\r\n]*[가-힣][^"'\r\n]*["']""")
	var match_arm := RegEx.create_from_string(r"""^\s*["'][^"'\r\n]*[가-힣][^"'\r\n]*["']:\s*$""")
	for path: String in paths:
		var source := FileAccess.get_file_as_string("res://scripts/" + path + ".gd")
		var clear := not source.is_empty()
		for line in source.split("\n"):
			if match_literal.search(line) != null or match_arm.search(line) != null:
				clear = false
				print("       ", path, " ", line.strip_edges())
		check(path + " does not use Korean display text to choose behavior", clear)


func _ui_catalog_shape(catalog: Dictionary) -> Dictionary:
	var fields := RegEx.create_from_string("\\{\\{[a-z_]+\\}\\}")
	var shape := {}
	for key: String in catalog:
		var value: Variant = catalog[key]
		if value is Dictionary:
			shape[key] = _ui_catalog_shape(value)
		elif value is String:
			var tokens: Array = fields.search_all(value).map(func(found: RegExMatch) -> String: return found.get_string())
			tokens.sort()
			shape[key] = [not value.is_empty(), tokens]
		else:
			shape[key] = typeof(value)
	return shape


func ui_locale_apps() -> void:
	var game := get_tree().current_scene
	await tap_scene("설정")
	await tap_scene("日本語")
	await tap_scene("閉じる")
	game._leave_shelf(CaseShelf.cases()[0])
	await until("Korean case opens with Japanese UI selected", func() -> bool: return game._prologue != null)
	await pass_prologue()
	phone = game._phone
	StoryClock.running = false
	check("changing UI language keeps the original Korean world", CaseFile.current.edition_id == "kr"
		and CaseFile.current.title == "불을 끄지 마세요")
	phone.lock.ask_passcode({})
	await wait(0.6)
	_check_localized_label("パスコードを入力")
	await tap_text(GamePreferences.ui("passcode.emergencyButton"))
	_check_localized_label("112 または 119")
	await tap_text(GamePreferences.ui("common.cancel"))
	await wait(0.4)
	await digits(CaseFile.current.passcode)
	await wait(0.8)
	for desk: Array in [["phone", "履歴"], ["notes", "メモ"], ["photos", "ライブラリ"], ["bank", "顔認証でログイン"],
			["transit", "交通IC"], ["settings", "設定"]]:
		phone.open_app(desk[0])
		await wait(0.6)
		_check_localized_label(desk[1])
		if desk[0] == "bank":
			_check_localized_label(AddresseeCase.BANK)
		phone.go_home()
		await wait(0.8)
	phone.open_app("messages", {"thread": "yunjae"})
	await wait(0.6)
	var messages: MessagesApp = phone.cards["messages"].view
	check("the conversation opens before attaching a record", messages.open_thread == "yunjae")
	messages._open_records()
	_check_localized_label("記録を送る")
	_check_localized_label("送信")
	phone.go_home()
	await wait(0.8)
	phone.shades.pull(true, Ui.H)
	phone.shades.pull_end(true, Ui.H, 500.0)
	await wait(0.8)
	_check_localized_label("再生していません")
	phone.shades.close_now()
	phone.ending.open_record()
	_check_localized_label("事件ボード")
	_check_localized_label("閉じる")
	finished = true


func _check_localized_label(expected: String) -> void:
	var label := find_label(phone, expected)
	check("the Japanese UI shows " + expected, label != null)
	if label != null and label.autowrap_mode == TextServer.AUTOWRAP_OFF:
		var font := label.get_theme_font("font")
		var width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
		check("the label fits " + expected, width <= label.size.x + 1.0)


func shelf() -> void:
	var game := get_tree().current_scene
	check("the list comes first", phone == null and game._shelf.visible)
	var glasses: Array = game._shelf.find_children("ScreenCrackOverlay", "", true, false)
	check("only one card in the lobby has cracked glass", glasses.size() == 1 and glasses[0].visible)
	await wait(0.4)
	await snap("list")
	check("a case nobody has opened is new", find_label(get_tree().current_scene, "무료 · 새 사건") != null)
	var half := {"run": {"inquiry_moment": "night", "inquiry_step": 2, "inquiry_solved": {}}}
	var way := CaseShelf.progress(AddresseeCase.new(), half)
	check("the bar follows the night's questions", way["text"] == "밤의 추리 2/4" and way["share"] > 0.5 and way["share"] < 0.6)
	check("the list names the free case genre", find_label(get_tree().current_scene, "모순 추리 · 입문 · 침입 · 정체") != null)
	check("the list warns about the free case", find_label(get_tree().current_scene, "주거 침입과 몰래 설치된 카메라를 다룹니다.") != null)
	await check_drawn("case list", Rect2(20, 140, 350, 300))
	await scroll_list(1)
	var last: Button = find_open_buttons().back()
	check("the last case can be scrolled into view", last.get_global_rect().end.y < get_viewport().get_visible_rect().size.y - 8.0)
	await scroll_list(-1)
	await open_from_list(1)
	check("a fresh case 2 starts with the prologue", get_tree().current_scene._prologue != null and phone == null)
	check("the prologue asks who may take the phone", find_label(get_tree().current_scene, "보관 31번") == null)
	await snap("prologue")
	var action := _scene_button("계속")
	var dots := get_tree().current_scene.find_child("PagerDots", true, false) as Control
	var title := find_label(get_tree().current_scene, "막차가 떠난 뒤")
	check("the prologue keeps its button and dots", action != null and dots != null and title != null)
	var action_at := action.get_global_rect().position
	var dots_at := dots.get_global_rect().position
	var title_at := title.get_global_rect().position
	await prologue_hold(-1)
	check("a swipe moves the prologue page", find_label(get_tree().current_scene, "막차가 떠난 뒤").get_global_rect().position.x < title_at.x - 20.0)
	check("the prologue button stays while the page moves", _scene_button("계속").get_global_rect().position.is_equal_approx(action_at))
	check("the prologue dots stay while the page moves", dots.get_global_rect().position.is_equal_approx(dots_at))
	await snap("prologue_swipe")
	await prologue_drop(-1)
	await prologue_idle()
	check("a swipe opens the second prologue page", find_label(get_tree().current_scene, "먼저 열어 봐 달라는 메모") != null)
	check("the prologue button stays after the page settles", _scene_button("계속").get_global_rect().position.is_equal_approx(action_at))
	check("the prologue dots stay after the page settles", dots.get_global_rect().position.is_equal_approx(dots_at))
	await prologue_swipe(1)
	check("a swipe back returns to the first prologue page", find_label(get_tree().current_scene, "막차가 떠난 뒤") != null)
	for page in 4:
		await tap_scene("계속")
		await prologue_idle()
		await snap("prologue_%d" % (page + 2))
	check("the last page is the choice", find_label(get_tree().current_scene, "보관 31번") != null)
	await snap("prologue_last")
	await tap_scene("폰 열기")
	await until("second phone opens", func() -> bool: return get_tree().current_scene._phone != null)
	phone = get_tree().current_scene._phone
	await wait(0.6)
	check("second phone opens", CaseFile.current.id == "lost" and phone.locked and StoryClock.day == 12)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0926")
	await wait(1.0)
	await snap("home_case2")
	StoryClock.minute = 59
	await load_game(tap_text.bind("사건 목록"))
	check("the home screen returns to the case list", phone == null and get_tree().current_scene._shelf != null)
	await load_from_list(1)
	check("leaving from home keeps the open phone", phone != null and not phone.locked and StoryClock.day == 12)
	phone.open_menu()
	await wait(0.4)
	await snap("menu")
	await tap_text(GamePreferences.ui("controlCenter.openHints"))
	await wait(0.4)
	await tap_text("확인")
	await wait(0.4)
	phone.open_menu()
	await wait(0.4)
	await load_game(tap_text.bind("사건 목록"))
	check("back at the list", phone == null)
	check("time stands still on the list", not StoryClock.running)
	await wait(0.4)
	await snap("list_started")
	check("a started case can be continued", find_open_buttons().map(func(button: Button) -> String: return button.text) == [GamePreferences.ui("lobby.casePlay"), GamePreferences.ui("lobby.caseContinue"), GamePreferences.ui("lobby.casePlay"), GamePreferences.ui("lobby.casePlay"), GamePreferences.ui("lobby.casePlay")])
	await open_from_list(0)
	check("a fresh case 1 starts with the prologue", get_tree().current_scene._prologue != null)
	check("the first case prologue names the address", find_label(get_tree().current_scene, "불을 끄지 마세요") != null)
	await snap("prologue_case1")
	for page in 3:
		await prologue_swipe(-1)
	check("the fourth prologue page is reachable by swiping", find_label(get_tree().current_scene, "켜진 창은 하나") != null)
	await snap("prologue_case1_4")
	await prologue_swipe(-1)
	check("the fifth prologue page is reachable by swiping", find_label(get_tree().current_scene, "밤 11시 17분") != null)
	await snap("prologue_case1_5")
	await load_game(tap_scene.bind("사건 목록"))
	check("the prologue can put the case down", phone == null and get_tree().current_scene._shelf != null)
	await open_from_list(0)
	check("leaving the prologue does not start the phone", get_tree().current_scene._prologue != null)
	for page in 4:
		await tap_scene("계속")
		await prologue_idle()
		await snap("prologue_case1_%d" % (page + 2))
	check("the last page puts the phone on the table", find_label(get_tree().current_scene, "밤 11시 17분") != null)
	await tap_scene("폰 열기")
	await until("first phone opens", func() -> bool: return get_tree().current_scene._phone != null)
	phone = get_tree().current_scene._phone
	await wait(0.6)
	check("first phone opens fresh", CaseFile.current.id == "addressee" and phone.locked and StoryClock.day == 27 and StoryClock.hour == 23)
	await snap("lock_case1")
	await load_game(tap_text.bind("사건 목록"))
	check("the lock screen returns to the case list", phone == null and get_tree().current_scene._shelf != null)
	await load_from_list(0)
	check("the opened case is still locked", phone != null and phone.locked)
	await reopen("with the first phone open")
	check("a reload stays in the open phone", phone != null and CaseFile.current.id == "addressee")
	phone.open_menu()
	await wait(0.4)
	await load_game(tap_text.bind("사건 목록"))
	await reopen("on the list")
	check("a reload stays on the list", phone == null)
	await load_from_list(1)
	check("second phone is as it was left", not phone.locked and StoryClock.day == 12 and StoryClock.minute == 59)
	phone.open_menu()
	await wait(0.4)
	await tap_text("처음부터")
	await wait(0.4)
	await load_game(tap_text.bind("처음부터"))
	check("starting over keeps the phone open", phone != null and CaseFile.current.id == "lost" and phone.locked)
	check("and leaves the other case alone", not AutoSave.read(AddresseeCase.new()).is_empty())
	check_events("analytics follows the list and the prologues", [
		"case_open:lost:fresh", "prologue_done:lost:", "unlock_ok:lost:",
		"case_open:lost:continue", "hint_open:lost:",
		"case_open:addressee:fresh", "case_open:addressee:fresh", "prologue_done:addressee:",
		"case_open:addressee:continue", "case_open:lost:continue", "prologue_skip:lost:1",
	])
	EndingRecord.add("lost_hand")
	Analytics.collecting = true
	phone.put_down()
	await wait(0.6)
	get_window().size = Vector2i(1280, 760)
	await wait(0.6)
	await snap("list_wide")
	check("the list says it collects statistics", find_label(get_tree().current_scene, "Google Analytics로 이용 통계를 수집합니다.") != null)
	finished = true


## Locked cases stay shut until a purchase, and the purchase survives a reload.
func paywall() -> void:
	var game := get_tree().current_scene
	check("the list comes first", phone == null and game._shelf.visible)
	check("only the first case is free", CaseShelf.can_open(AddresseeCase.new()) and not CaseShelf.can_open(LostCase.new()))
	await wait(0.4)
	check("the free case can be opened", find_open_buttons()[0].text == GamePreferences.ui("lobby.casePlay"))
	check("a paid case asks to be unlocked", find_open_buttons()[1].text == GamePreferences.ui("lobby.caseLocked"))
	game._shelf._open_by_id("lost")
	check("a card to a paid case shows the price first", game._shelf._sheet_case != null and game._prologue == null)
	game._shelf._close_sheet()
	game._shelf._open_rack("lost")
	await wait(0.2)
	check("the next-phone screen says it too", find_label(game, ShelfScreen.AD_NOTE) != null)
	await snap("rack_locked")
	game._shelf._close_sheet()
	await wait(0.2)
	await open_from_list(0)
	check("the free case still opens", get_tree().current_scene._prologue != null)
	await load_game(tap_scene.bind("사건 목록"))
	check("back at the list", phone == null and get_tree().current_scene._shelf != null)
	await tap_button(find_open_buttons()[1])
	await wait(0.3)
	check("a locked case does not open", get_tree().current_scene._prologue == null and get_tree().current_scene._phone == null)
	check("the unlock sheet offers this case", _scene_button(GamePreferences.ui("store.buySingle", {"price": "₩5,500"})) != null)
	check("the unlock sheet warns before purchase", find_label(get_tree().current_scene, "스토킹 피해를 다룹니다.") != null)
	check("and says that hints come with an ad", find_label(get_tree().current_scene, ShelfScreen.AD_NOTE) != null)
	await snap("sheet")
	await tap_scene("닫기")
	await wait(0.2)
	check("closing the sheet leaves the case locked", find_open_buttons()[1].text == GamePreferences.ui("lobby.caseLocked"))
	await tap_button(find_open_buttons()[1])
	await wait(0.2)
	await tap_scene(GamePreferences.ui("store.buySingle", {"price": "₩5,500"}))
	await until("the bought case can be opened", func() -> bool: return find_open_buttons()[1].text == GamePreferences.ui("lobby.casePlay"))
	check("buying one case leaves the next one locked", find_open_buttons()[2].text == GamePreferences.ui("lobby.caseLocked"))
	await scroll_list(1)
	await tap_button(find_open_buttons()[2])
	await wait(0.2)
	await tap_scene(GamePreferences.ui("store.buyBundle", {"price": "₩11,000"}))
	await until("the pack opens the rest", func() -> bool:
		return find_open_buttons().all(func(button: Button) -> bool: return button.text == GamePreferences.ui("lobby.casePlay")))
	await reopen("after the pack")
	check("a reload keeps the purchased cases", find_open_buttons().all(func(button: Button) -> bool: return button.text == GamePreferences.ui("lobby.casePlay")))
	await open_from_list(1)
	check("the unlocked case starts", get_tree().current_scene._prologue != null and CaseShelf.can_open(LostCase.new()))
	finished = true


## Stands in for the iOS plugin. It answers on another thread, as StoreKit does.
class FakeStore extends RefCounted:
	signal response(response_name: String, data: Dictionary)
	var asked := PackedStringArray()

	func request(request_name: String, _data: Dictionary) -> int:
		asked.append(request_name)
		return 0

	func answer(response_name: String, data: Dictionary) -> void:
		var thread := Thread.new()
		thread.start(func() -> void: response.emit(response_name, data))
		thread.wait_to_finish()


## The App Store's answers, without the App Store.
func store() -> void:
	var fake := FakeStore.new()
	var notes := PackedStringArray()
	CaseStore.notice.connect(func(text: String) -> void: notes.append(text))
	CaseStore.attach(fake)
	check("the store is asked for prices and past purchases", "products" in fake.asked and "purchasedProducts" in fake.asked)
	fake.answer("purchasedProducts", {"result": "success", "productIDs": []})
	await wait(0.2)
	check("a launch without purchases says nothing", notes.is_empty())
	await tap_button(find_open_buttons()[1])
	await wait(0.2)
	var prices: Array = []
	for id in CaseShelf.product_ids():
		prices.append({"id": id, "displayPrice": "₩7,700" if id == CaseShelf.PACK_ID else "₩3,300"})
	fake.answer("products", {"result": "success", "products": prices})
	await wait(0.3)
	check("the open sheet takes the App Store price", _scene_button(GamePreferences.ui("store.buySingle", {"price": "₩3,300"})) != null and _scene_button(GamePreferences.ui("store.buyBundle", {"price": "₩7,700"})) != null)
	await snap("store_sheet")
	await tap_scene(GamePreferences.ui("store.buySingle", {"price": "₩3,300"}))
	check("a purchase goes to the App Store", fake.asked[-1] == "purchase")
	check("nothing opens before the App Store answers", not CaseShelf.can_open(LostCase.new()))
	fake.answer("purchase", {"result": "userCancelled", "productID": "com.interest.whophone.lost"})
	await wait(0.2)
	check("a cancelled purchase opens nothing", not CaseShelf.can_open(LostCase.new()) and notes[-1] == "결제를 취소했습니다.")
	await tap_scene(GamePreferences.ui("store.buySingle", {"price": "₩3,300"}))
	fake.answer("purchase", {"result": "pending", "productID": "com.interest.whophone.lost"})
	await wait(0.2)
	check("a purchase waiting for approval opens nothing", not CaseShelf.can_open(LostCase.new()) and notes[-1].begins_with("구입 승인"))
	fake.answer("purchase", {"result": "success", "productID": "com.interest.whophone.lost"})
	await wait(0.3)
	check("an approved purchase opens its case only", CaseShelf.can_open(LostCase.new()) and not CaseShelf.can_open(RoomCase.new()))
	check("the sheet closes", _scene_button("닫기") == null and find_open_buttons()[1].text == GamePreferences.ui("lobby.casePlay"))
	fake.answer("purchase", {"result": "revoked", "productID": "com.interest.whophone.lost"})
	await wait(0.3)
	check("a refund locks the case again", not CaseShelf.can_open(LostCase.new()) and find_open_buttons()[1].text == GamePreferences.ui("lobby.caseLocked"))
	CaseStore.restore()
	check("restoring asks the App Store first", fake.asked[-1] == "appStoreSync")
	fake.answer("appStoreSync", {"result": "success"})
	await wait(0.2)
	fake.answer("purchasedProducts", {"result": "success", "productIDs": []})
	await wait(0.2)
	check("an empty restore says so", notes[-1] == GamePreferences.ui("store.restoreEmpty"))
	CaseStore.restore()
	fake.answer("appStoreSync", {"result": "success"})
	await wait(0.2)
	fake.answer("purchasedProducts", {"result": "success", "productIDs": [CaseShelf.PACK_ID]})
	await wait(0.3)
	check("restoring the pack opens every case", notes[-1] == GamePreferences.ui("store.restoreSuccess") and find_open_buttons().all(func(button: Button) -> bool: return button.text == GamePreferences.ui("lobby.casePlay")))
	finished = true


## Sits through the stand-in ad that opens a hint.
func watch_hint_ad() -> void:
	await wait(0.3)
	check("a hint starts with an ad", phone.hint_ad.visible and not phone.alert.visible)
	await until("the ad ends", func() -> bool: return not phone.hint_ad.visible)
	await wait(0.4)


func _ad_mark() -> bool:
	return phone.alert.find_children("*", "TextureRect", true, false).any(func(mark: TextureRect) -> bool: return mark.texture.resource_path.ends_with("ad_play.svg"))


## A player who gets nowhere is shown where the hints are, and a hint costs one ad.
func guide() -> void:
	var guided := func() -> bool: return phone.guide.showing()
	await until("first contact arrives", func() -> bool: return not phone.lock.asleep)
	phone.lock.ask_passcode({})
	await until("a player stuck on the passcode is shown the clock", guided, 90)
	await wait(0.6)
	await snap("guide_lock")
	await digits(CaseFile.current.passcode)
	await wait(1.0)
	check("getting somewhere takes the guide away", not phone.locked and not phone.guide.showing())
	phone.open_menu()
	await wait(0.4)
	check("being told to wait costs no ad", not _ad_mark())
	await tap_text("닫기")
	await until("the first call", func() -> bool: return phone.phone_call.visible)
	await wait(1.0)
	check("no guide during a call", not phone.guide.showing())
	await wait(0.4)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("the call is over", func() -> bool: return phone.run.call_handled and not phone.phone_call.visible)
	await until("every message has come", func() -> bool: return phone.run.beats.is_empty())
	## With his texts answered, the hint no longer changes on its own.
	phone.run.replied["yunjae"] = ""
	await wait(6.0)
	var began := StoryClock.total()
	for i in 30:
		if phone.guide.showing():
			break
		phone.open_app("weather")
		await wait(1.5)
		await go_home()
		await wait(1.5)
	await until("tapping around without finding anything still counts as stuck", guided, 60)
	check("it took a while", StoryClock.total() - began >= 4)
	await wait(0.6)
	await snap("guide_home")
	var at := Vector2(66, 30)
	press(at)
	var held := Time.get_ticks_msec()
	while Time.get_ticks_msec() - held < 700:
		await get_tree().process_frame
	release(at)
	await wait(0.5)
	check("holding the clock opens the menu and ends the guide", phone.alert.visible and not phone.guide.showing())
	check("the hint shows that it takes an ad", _ad_mark())
	await snap("guide_menu")
	await tap_text(GamePreferences.ui("controlCenter.openHints"))
	await wait(0.4)
	var clock := StoryClock.total()
	await snap("guide_ad")
	await tap_text("닫기")
	await wait(0.4)
	check("leaving the ad early shows no hint", not phone.alert.visible and not phone.hint_ad.visible)
	phone.open_menu()
	await wait(0.4)
	await tap_text(GamePreferences.ui("controlCenter.openHints"))
	clock = StoryClock.total()
	await watch_hint_ad()
	check("the story waits for the ad", StoryClock.total() - clock <= 1)
	check("the ad opens the hint", phone.alert.visible and find_label(phone.alert, "힌트") != null)
	await snap("guide_hint")
	await tap_text("확인")
	await wait(0.4)
	phone.open_menu()
	await wait(0.4)
	check("the same hint is free the second time", not _ad_mark())
	await tap_text(GamePreferences.ui("controlCenter.openHints"))
	await wait(0.4)
	check("and opens at once", phone.alert.visible and not phone.hint_ad.visible)
	await tap_text("확인")
	await wait(0.4)
	phone.run.saw_entrance = true
	phone.run.saw_cable = true
	phone.run.sender_asked = false
	phone.open_menu()
	await wait(0.4)
	check("the next hint takes another ad", _ad_mark())
	await tap_text("닫기")
	finished = true


## Stand-ins for the AdMob plugin's four objects. They answer on another thread, as the SDK may.
class FakeAdPart extends RefCounted:
	signal on_tracking_answered(status: int)
	signal on_consent_info_updated_success
	signal on_consent_info_updated_failure(error: Dictionary)
	signal on_consent_form_load_success_listener(form: int)
	signal on_consent_form_load_failure_listener(error: Dictionary)
	signal on_consent_form_dismissed(form: int, error: Dictionary)
	signal on_privacy_options_form_dismissed_listener(error: Dictionary)
	signal on_rewarded_ad_loaded(ad: int)
	signal on_rewarded_ad_failed_to_load(ad: int, error: Dictionary)
	signal on_rewarded_ad_user_earned_reward(ad: int, item: Dictionary)
	signal on_rewarded_ad_dismissed_full_screen_content(ad: int)
	signal on_rewarded_ad_failed_to_show_full_screen_content(ad: int, error: Dictionary)
	var asked := PackedStringArray()
	var made := 0
	var status := 0
	var allowed := false
	var options := 0
	var tracking := 0

	func say(name: String, args := []) -> void:
		var thread := Thread.new()
		thread.start(func() -> void: callv("emit_signal", [name] + args))
		thread.wait_to_finish()

	func update(_what: Dictionary) -> void: asked.append("update")
	func get_consent_status() -> int: return status
	func get_is_consent_form_available() -> bool: return status >= 2
	func can_request_ads() -> bool: return allowed
	func get_privacy_options_requirement_status() -> int: return options
	func load_consent_form() -> void: asked.append("load_form")
	func show_privacy_options_form() -> void: asked.append("options")
	func set_request_configuration(_what: Dictionary, _devices: PackedStringArray) -> void: asked.append("configure")
	func set_ios_app_pause_on_background(_on: bool) -> void: asked.append("pause")
	func get_tracking_status() -> int: return tracking
	func request_tracking() -> void: asked.append("tracking")
	func initialize() -> void: asked.append("initialize")
	func create() -> int:
		made += 1
		return made - 1
	func load(unit: String, _request: Dictionary, _words: PackedStringArray, ad: int) -> void: asked.append("load %d %s" % [ad, unit])
	func show(id: int) -> void: asked.append("show %d" % id)
	func destroy(ad: int) -> void: asked.append("destroy %d" % ad)


## The ad on the passcode pad, without the ad network.
func ads() -> void:
	var mobile := FakeAdPart.new()
	var rewarded := FakeAdPart.new()
	var consent := FakeAdPart.new()
	var forms := FakeAdPart.new()
	Ads.attach(mobile, rewarded, consent, forms)
	var code := CaseFile.current.passcode
	var shown := func() -> bool: return phone.alert.visible and find_label(phone.alert, code) != null
	check("consent is checked at launch", consent.asked == PackedStringArray(["update"]))
	phone.lock.ask_passcode({})
	await wait(1.0)
	check("nothing goes to the ad network before consent is known", mobile.asked.is_empty() and rewarded.asked.is_empty())
	var pad := func() -> void: await tap(Vector2(Ui.W - 34, 80))
	await pad.call()
	await wait(0.4)
	check("the ad screen waits", phone.hint_ad.visible and find_label(phone.hint_ad, "광고를 불러오는 중") != null)
	await snap("ad_waiting")
	consent.status = 2
	consent.options = 2
	consent.say("on_consent_info_updated_success")
	await wait(0.2)
	check("where consent is required, the form comes first", forms.asked == PackedStringArray(["load_form"]) and rewarded.asked.is_empty())
	forms.say("on_consent_form_load_success_listener", [0])
	await wait(0.2)
	check("the consent form opens", forms.asked[-1] == "show 0")
	consent.status = 3
	consent.allowed = true
	forms.say("on_consent_form_dismissed", [0, {}])
	await wait(0.2)
	check("then the system asks about tracking, before the SDK starts", mobile.asked == PackedStringArray(["tracking"]) and rewarded.asked.is_empty())
	mobile.tracking = 2
	mobile.say("on_tracking_answered", [2])
	await wait(0.2)
	check("then the SDK starts and one ad loads", mobile.asked[-1] == "initialize" and rewarded.asked == PackedStringArray(["load 0 " + Ads.TEST_UNIT]))
	rewarded.say("on_rewarded_ad_loaded", [0])
	await wait(0.2)
	check("the loaded ad plays", rewarded.asked[-1] == "show 0")
	rewarded.say("on_rewarded_ad_dismissed_full_screen_content", [0])
	await wait(0.3)
	check("leaving the ad early shows no code", not phone.hint_ad.visible and not phone.alert.visible)
	await pad.call()
	await wait(0.3)
	rewarded.say("on_rewarded_ad_loaded", [1])
	await wait(0.2)
	rewarded.say("on_rewarded_ad_user_earned_reward", [1, {}])
	await wait(0.2)
	check("the code waits until the ad closes", not phone.alert.visible)
	rewarded.say("on_rewarded_ad_dismissed_full_screen_content", [1])
	await wait(0.4)
	check("a watched ad shows the code", shown.call() and not phone.hint_ad.visible)
	await tap_text("확인")
	await wait(0.5)
	await pad.call()
	await wait(0.3)
	rewarded.say("on_rewarded_ad_failed_to_load", [2, {}])
	await wait(0.3)
	check("with no ad to show, the screen says so", find_label(phone.hint_ad, "광고 없이 바로 알려 드립니다.") != null and not phone.alert.visible)
	await snap("ad_none")
	await tap(Vector2(Ui.W * 0.5, 542))
	await wait(0.4)
	check("and the code still comes", shown.call())
	await tap_text("확인")
	await wait(0.5)
	await pad.call()
	await wait(0.3)
	await tap(Vector2(Ui.W * 0.5, 542))
	await wait(0.3)
	check("closing while it loads goes back to the pad", not phone.hint_ad.visible and not phone.alert.visible)
	rewarded.say("on_rewarded_ad_loaded", [3])
	await wait(0.3)
	check("a late ad does not pop up", not rewarded.asked.has("show 3"))
	await pad.call()
	await wait(0.3)
	check("it plays on the next tap", rewarded.asked[-1] == "show 3")
	rewarded.say("on_rewarded_ad_failed_to_show_full_screen_content", [3, {}])
	await wait(0.3)
	check("an ad that cannot open counts as no ad", find_label(phone.hint_ad, "광고 없이 바로 알려 드립니다.") != null)
	await tap(Vector2(Ui.W * 0.5, 542))
	await wait(0.4)
	await tap_text("확인")
	await wait(0.5)
	await pad.call()
	Engine.time_scale = 1.0
	await get_tree().create_timer(Ads.PATIENCE + 1.0, true, false, true).timeout
	Engine.time_scale = fast
	check("a silent network does not hold the player", find_label(phone.hint_ad, "광고 없이 바로 알려 드립니다.") != null)
	check("tracking is asked about once", Array(mobile.asked).count("tracking") == 1)
	check("the reveals are counted once each", Array(events).filter(func(event: String) -> bool: return event.begins_with("passcode_reveal:")).size() == 3)
	await load_game(phone.put_down)
	check("the list offers the ad privacy choices where they are required", _scene_button("광고 개인정보 설정") != null)
	await scroll_list(1)
	await scroll_list(1)
	await snap("ad_privacy")
	await tap_scene("광고 개인정보 설정")
	await wait(0.2)
	check("and opens them", forms.asked[-1] == "options")
	consent.options = 1
	forms.say("on_privacy_options_form_dismissed_listener", [{}])
	await wait(0.2)
	check("elsewhere the button is not there", _scene_button("광고 개인정보 설정") == null)
	finished = true


func tap_button(button: Button) -> void:
	var spot := button.get_global_transform() * (button.size * 0.5)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = spot
		get_viewport().push_input(event, true)
		await wait(0.1)


func scroll_list(direction: int) -> void:
	for _step in 16:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_WHEEL_DOWN if direction > 0 else MOUSE_BUTTON_WHEEL_UP
		event.pressed = true
		event.position = Vector2(240, 520)
		get_viewport().push_input(event, true)
		await wait(0.05)
	await wait(0.4)


func find_open_buttons() -> Array:
	var found: Array = []
	for button in get_tree().current_scene._shelf.find_children("*", "Button", true, false):
		if button.text in [GamePreferences.ui("lobby.casePlay"), GamePreferences.ui("lobby.caseContinue"), GamePreferences.ui("lobby.caseLocked")]:
			found.append(button)
	return found


func open_from_list(index: int) -> void:
	var button: Button = find_open_buttons()[index]
	var spot := button.get_global_transform() * (button.size * 0.5)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = spot
		get_viewport().push_input(event, true)
		await wait(0.1)
	await until("the case opens from the list", func() -> bool:
		var scene := get_tree().current_scene
		return scene._phone != null or scene._prologue != null)
	await wait(0.4)


func load_from_list(index: int) -> void:
	var button: Button = find_open_buttons()[index]
	var spot := button.get_global_transform() * (button.size * 0.5)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = spot
		get_viewport().push_input(event, true)
		await wait(0.1)
	await until("the case opens from the list", func() -> bool:
		var scene := get_tree().current_scene
		return scene._phone != null or scene._prologue != null)
	if get_tree().current_scene._prologue != null:
		await pass_prologue()
	phone = get_tree().current_scene._phone
	await wait(0.8)


## A fresh case 2 starts on its prologue. Tests that need the phone skip it.
func pass_prologue() -> void:
	var scene := get_tree().current_scene
	if scene._prologue == null:
		return
	await tap_scene("건너뛰기")
	await until("prologue ends", func() -> bool: return get_tree().current_scene._phone != null)


## Prologue drags use the window, because the phone is not open yet.
var _prologue_from := Vector2.ZERO
var _prologue_to := Vector2.ZERO


func prologue_swipe(direction: int) -> void:
	await prologue_hold(direction)
	await prologue_drop(direction)
	await prologue_idle()


## Leaves the finger down halfway, so a test can see what stayed still.
func prologue_hold(direction: int) -> void:
	var mid := get_viewport().get_visible_rect().size * 0.5
	_prologue_from = mid - Vector2(80.0 * direction, -20)
	_prologue_to = mid + Vector2(100.0 * direction, 20)
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = _prologue_from
	get_viewport().push_input(event, true)
	var steps := 8
	for i in steps:
		await get_tree().process_frame
		var motion := InputEventMouseMotion.new()
		motion.position = _prologue_from.lerp(_prologue_to, float(i + 1) / steps)
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(motion, true)


func prologue_drop(direction: int) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = false
	event.position = _prologue_to
	get_viewport().push_input(event, true)
	await get_tree().process_frame


func prologue_idle() -> void:
	await until("prologue settles", func() -> bool:
		var prologue = get_tree().current_scene._prologue
		return prologue == null or prologue.is_idle())


func tap_scene(text: String) -> void:
	var button := _scene_button(text)
	if button == null:
		check("find '%s'" % text, false)
		return
	var spot := button.get_global_transform() * (button.size * 0.5)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = spot
		get_viewport().push_input(event, true)
		await wait(0.1)


func _scene_button(text: String) -> Button:
	for button in get_tree().current_scene.find_children("*", "Button", true, false):
		if button.text == text and button.is_visible_in_tree():
			return button
	return null


## Opens the record picker in the conversation already on screen and sends one item.
func send_record(title: String) -> void:
	var left := 6.0
	while banner_up() and left > 0.0:
		await wait(0.2)
		left -= 0.2
	var view: MessagesApp = phone.cards["messages"].view
	for attempt in 3:
		if not view.pages.is_empty() and view.pages.back().has_meta("evidence_drawer"):
			break
		await close_notice()
		await decline()
		await tap_text("＋")
		await wait(0.7)
	if view.pages.is_empty() or not view.pages.back().has_meta("evidence_drawer"):
		check("open the record drawer", false)
		return
	await snap("records")
	left = 6.0
	while banner_up() and left > 0.0:
		await wait(0.2)
		left -= 0.2
	var drawer: TouchArea = view.pages.back()
	var row := find_label(drawer, title)
	var send := find_label(drawer, GamePreferences.ui("common.send"))
	if row == null or send == null:
		check("find '%s'" % title, false)
		return
	## Swipes overshoot a long list, so the row is brought to the middle directly. The tap is real.
	var list: Node = row
	while not list is Pan:
		list = list.get_parent()
	var pan: Pan = list
	var down: float = (pan.content.get_global_transform().affine_inverse() * (row.get_global_transform() * Vector2.ZERO)).y
	pan.jump_to(clampf(down - pan.size.y * 0.5, 0.0, pan.limit()))
	await wait(0.3)
	var button := send.get_parent() as TouchArea
	for attempt in 3:
		if button.tappable:
			break
		if closes_notices:
			await close_notice()
			await decline()
		await tap_node(row.get_parent())
	if not button.tappable:
		check("select '%s' in the record drawer" % title, false)
		return
	if closes_notices:
		await close_notice()
		await decline()
	await tap_node(button)
	await wait(0.6)


## Sending records: only what has been opened, different answers, and no answer from the sister at night.
func records() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0926")
	await wait(1.0)
	await until("first contact arrives", func() -> bool: return phone.run.thread_by_id("new")["messages"].size() > 2)
	await wait(5.2)
	phone.open_app("messages", {"thread": "jaehyun"})
	await wait(0.8)
	await tap_text("＋")
	await wait(0.7)
	await snap("picker")
	check("the locked note is not offered", find_label(phone, "두고 가는 것") == null)
	check("the sealed order is not offered", find_label(phone, "결정문 사본") == null)
	check("a photo already on the phone is offered", find_label(phone, "콩이") != null)
	await tap_text("콩이")
	check("selecting a record does not send it", not phone.run.has_sent_record())
	await tap_text(GamePreferences.ui("common.preview"))
	await wait(0.6)
	check("previewing a record does not send it", not phone.run.has_sent_record())
	await tap_text("기록 보내기")
	await wait(0.6)
	await tap_text(GamePreferences.ui("common.send"))
	await until("wrong age", func() -> bool: return phone.run.age_said.has("jaehyun"))
	await wait(0.8)
	await snap("sent_photo")
	check("he says three", last_from("jaehyun").contains("세 살"))
	phone.open_app("photos")
	await wait(0.8)
	await phone_open_photo("ticket")
	await wait(0.6)
	phone.open_app("messages", {"thread": "jaehyun"})
	await wait(0.6)
	await send_record("식탁 위의 표")
	await until("he admits the table", func() -> bool: return phone.run.knows_inside)
	await send_record("콩이")
	await until("second send", func() -> bool: return last_from("jaehyun").begins_with("그건 아까"))
	phone.open_app("messages", {"thread": "new"})
	await wait(0.8)
	await send_record("앞서 걷는 언니")
	await until("she does not know her own back", func() -> bool: return phone.run.walk_asked)
	await snap("own_back")
	phone.open_app("messages", {"thread": "sister"})
	await wait(0.7)
	await send_record("콩이")
	await wait(4.0)
	check("the sister stays silent at night", phone.run.thread_by_id("sister")["messages"].back()["from"] == "me")
	phone.run.morning = true
	await send_record("앞서 걷는 언니")
	await until("the real one knows herself", func() -> bool: return last_from("sister").begins_with("저예요."))
	await snap("sister_morning")
	check("sent records are tracked by id", events.has("evidence_sent:lost:kongi") and events.has("evidence_sent:lost:me_walk"))
	finished = true


## Ignore 윤재 after the first call. He calls again, and the other number notices the phone is still on.
func pressure() -> void:
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	await until("call rings", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("follow-up", func() -> bool: return phone.run.thread_by_id("yunjae")["preview"]== CaseFile.current.followup["declined"])
	await until("he calls again", func() -> bool: return phone.phone_call.visible, 90)
	await snap("second_call")
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("he says he is still outside", func() -> bool: return phone.run.thread_by_id("yunjae")["preview"] == AddresseeCase.SECOND_DECLINED, 20)
	await until("the other number sees the phone", func() -> bool: return phone.run.thread_by_id("unknown")["preview"] == AddresseeCase.STILL_ON, 80)
	await snap("still_on")
	check("no answer is what brought them back", phone.run.pressure == 2 and phone.run.replied.is_empty())
	finished = true


## Case 1 records: the empty room, and the mother who does not know this address.
func addressee_records() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.open_app("messages", {"thread": "yunjae"})
	await wait(0.8)
	await send_record("빈 방")
	await until("he wants the room photo gone", func() -> bool: return phone.run.thread_by_id("yunjae")["messages"].back()["text"].begins_with("어라, 서윤이가 이런 사진도"))
	await snap("room_to_yunjae")
	await edge_back()
	await wait(0.5)
	phone.open_app("messages", {"thread": "mom"})
	await wait(0.7)
	await say("mom", "따님 폰이 이 주소에 있습니다.")
	await say("mom", "윤재라는 분이 폰을 찾아요.")
	check("mother does not know the handoff", phone.run.mom_told)
	await until("mother says he called", func() -> bool: return phone.run.thread_by_id("mom")["preview"] == AddresseeCase.MOM_CALLED, 50)
	await snap("mom_called")
	phone.run.mail_opened = true
	phone.run.read_mail["draft"] = true
	await send_record("이 주소의 거주자에게")
	await until("mother reads the letter", func() -> bool: return phone.run.thread_by_id("mom")["messages"].back()["text"].begins_with("서윤이가 이런 편지"))
	await snap("letter_to_mom")
	finished = true


## What everyone says about a record depends on what the player has already proved.
func details() -> void:
	phone.director._call_armed = true
	var run := phone.run
	var case := CaseFile.current
	var says := func(tid: String, item: String) -> String: return case.reaction(tid, item, run, false)["answer"]
	check("nobody names the room too early", not says.call("yunjae", "p6").contains("302") and not says.call("unknown", "cam:room").contains("네 방"))
	check("the mother thinks her daughter is writing", says.call("mom", "p1").contains("밖에 있는 거야"))
	check("the mail about the old phone waits for the morning", says.call("unknown", "mail:trade").contains("오늘 밤"))
	run.captures.append({"id": "shot1", "scene": "room_dark", "title": "불 끈 방", "caption": "", "file": "IMG_1.JPG", "taken": "", "place": ""})
	run.mail_opened = true
	run.start_inquiry()
	run.inquiry_step = 1
	run.open_step()
	check("an early dark photo is remembered", run.thread_by_id("unknown")["replies"].any(func(reply: Dictionary) -> bool: return reply["answer"] == AddresseeCase.EARLY_SHOT))
	check("the first answer unlocks plainer replies", says.call("yunjae", "p6").contains("302"))
	run.inquiry_step = 3
	check("the fourth question keeps its own secret", not says.call("mom", "d1").contains("남의 집에"))
	## The unknown number does not own up to anything before it is proved, and speaks as herself afterwards.
	var guilty := ["지운 줄", "예약해 둔", "내가 한서윤", "내 숨소리"]
	run.morning = true
	run.inquiry_moment = "morning"
	run.inquiry_step = 0
	run.inquiry_open = true
	var step: Dictionary = run.current_step()
	for item: String in case._lines("unknown", run):
		check("not a confession: " + item, not guilty.any(func(word: String) -> bool: return word in says.call("unknown", item)))
	var rights := func() -> Array: return run.current_step()["choices"].filter(func(choice: Dictionary) -> bool: return choice.get("right", false) and run.fits(choice))
	var records := [run.cloud_read.duplicate(), run.read_mail.duplicate(), run.pocket_read.duplicate()]
	run.cloud_read.clear()
	run.read_mail.clear()
	run.pocket_read.clear()
	check("her name is not an answer before a record points to her", rights.call().size() == 1 and "한서윤" not in rights.call()[0]["label"])
	run.inquiry_step = 1
	check("nor is another house", rights.call().size() == 1 and "다른 집" not in rights.call()[0]["label"])
	run.read_mail["quick"] = true
	check("until the parcel has been read about", rights.call().size() == 1 and "다른 집" in rights.call()[0]["label"])
	run.inquiry_step = 0
	run.read_mail["trade"] = true
	var right: Dictionary = rights.call()[0]
	run.cloud_read = records[0]
	run.read_mail = records[1]
	run.pocket_read = records[2]
	check("the name alone gets a denial", right["answer"].begins_with("…그 이름이 왜 나와") and "나인지" not in step["weak"])
	check("she brings the photo up herself", step["lead"][0].begins_with("아침 사진 봤지"))
	run.mark_shown("unknown", "p7")
	check("not twice, if it was already shown", run.current_step()["lead"].size() == 2 and run.current_step()["lead"][0] == AddresseeCase.MORNING_SHOWN)
	run.inquiry_step = 1
	run.open_step()
	for item: String in case._lines("unknown", run):
		check("no longer about someone else: " + item, "서윤이" not in says.call("unknown", item))
	run.mark_shown("unknown", "mail:quick")
	check("the fifth adapter is not news twice", run.current_step()["ask"] == AddresseeCase.FIFTH_SHOWN["ask"] and run.thread_by_id("unknown")["replies"].any(func(reply: Dictionary) -> bool: return reply["answer"] == AddresseeCase.FIFTH_SHOWN["answer"]))
	run.inquiry_step = 0
	run.inquiry_open = false
	run.inquiry_moment = ""
	run.morning = false
	check("he counts five until he is shown the one he sold", "다섯 개 다" in says.call("yunjae", "mail:parcel"))
	run.mark_shown("yunjae", "mail:quick")
	check("and then four", "하나 판 것" in says.call("yunjae", "mail:parcel"))
	run.shown.clear()
	run.inquiry_misses.clear()
	run.mail_opened = false
	run.captures.clear()
	run.thread_by_id("unknown")["replies"] = run.inquiry_kept
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0803")
	await wait(0.6)
	check("a swapped birthday gets its own line", find_label(phone.lock, "월을 먼저, 일을 나중에") != null)
	await digits("0308")
	await wait(1.0)
	phone.open_app("messages", {"thread": "yunjae"})
	await wait(0.8)
	await snap("detail_plus")
	check("the empty field explains the plus", find_label(phone, "＋ 를 눌러 본 기록 보내기") != null)
	phone.open_app("cloud")
	await wait(0.8)
	await tap_text("삭제된 사진")
	await wait(0.4)
	await snap("detail_cloud_wait")
	check("the backup stays shut at night", phone.alert.visible and not run.cloud_opened)
	await tap_text("확인")
	await wait(0.4)
	for page: Array in [["news", "빈집 수리하며 카메라 설치… 입주자는 석 달 뒤에 알았다"], ["music", "비 오는 날"], ["calendar", "12월 17일"], ["health", ""]]:
		phone.open_app(page[0])
		await wait(0.8)
		await snap("detail_" + page[0])
		if page[1] != "":
			await tap_text(page[1])
			await wait(0.7)
			await snap("detail_" + page[0] + "_open")
	phone.run.call_handled = true
	phone.open_app("camera")
	await wait(0.8)
	await tap_text("방 불 끄기")
	await wait(1.0)
	await snap("detail_camera_dark")
	await until("the gate is written on screen", func() -> bool: return find_label(phone, AddresseeCase.HEARD["gate"]) != null)
	await wait(0.6)
	await snap("detail_heard")
	StoryClock.day = 28
	StoryClock.hour = 2
	StoryClock.minute = 49
	var before := StoryClock.total()
	StoryClock.advance()
	StoryClock.advance()
	check("the night clock stops but the story goes on", StoryClock.clock_text() == "2:49" and StoryClock.total() == before + 2)
	phone.open_app("mail")
	await wait(0.8)
	await tap_text("이 주소의 거주자에게")
	await wait(0.5)
	await digits("1225")
	await wait(0.6)
	check("a date in place of a time gets a clue", find_label(phone, AddresseeCase.MAIL_CLUE) != null)
	await digits("0109")
	await wait(1.0)
	check("time waits while the letter is open", run.mail_opened and not StoryClock.running)
	await go_home()
	await wait(0.4)
	check("and goes on afterwards", StoryClock.running)
	finished = true


## Every order was paid for once, with the same shop, day and minute, and the refunded ticket came back whole.
func ledger_agrees() -> bool:
	var pockets: Dictionary = CaseFile.current.pockets
	var paid := {}
	for day in pockets["bank"]["days"]:
		for entry in day["entries"]:
			paid["%s %s %s" % [day["day"], entry["time"], entry["title"]]] = entry["amount"]
	for day in pockets["delivery"]["days"]:
		for order in day["entries"]:
			var cost: int = order["items"].reduce(func(sum: int, item: Array) -> int: return sum + int(item[1]), 0)
			if cost != order["total"] or paid.get("%s %s %s" % [day["day"], order["time"], order["title"]], 0) != -cost:
				return false
	return paid["12월 20일 일요일 21:10 고속버스 예매"] == -paid["12월 27일 일요일 18:21 고속버스 예매"]


## Scrolls the front page of an app until the row can be tapped.
func reveal(id: String, row: String) -> void:
	var pan: Pan = phone.cards[id].view.pages[0].find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is Pan)[0]
	for i in 12:
		var label := find_label(phone.cards[id], row)
		if label != null and label.get_global_rect().get_center().y / phone.get_global_transform().get_scale().y < 720.0:
			return
		await swipe(Vector2(195, 600), Vector2(195, 330), 0.2)
		await wait(0.5)


## Two fingers, sent the way a phone sends them: the first one also arrives as the mouse.
func fingers(from: Array, to: Array, seconds: float) -> void:
	var out := get_viewport().get_final_transform() * phone.get_global_transform()
	for i in from.size():
		_touch(i, out * from[i], true)
		await wait(0.05)
	var steps := maxi(int(seconds / 0.03), 4)
	for step in steps:
		for i in from.size():
			var event := InputEventScreenDrag.new()
			event.index = i
			event.position = out * (from[i] as Vector2).lerp(to[i], float(step + 1) / steps)
			Input.parse_input_event(event)
		await wait(seconds / steps)
	await wait(0.15)


func lift_fingers(spots: Array) -> void:
	var out := get_viewport().get_final_transform() * phone.get_global_transform()
	for i in spots.size():
		_touch(i, out * spots[i], false)
		await wait(0.05)


func _touch(index: int, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = down
	Input.parse_input_event(event)


## Two fingers on the album and on a photo, as in a real photo app.
func pinch() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.open_app("photos")
	await wait(0.8)
	var app: PhotosApp = phone.cards["photos"].view
	await fingers([Vector2(80, 300), Vector2(310, 420)], [Vector2(160, 340), Vector2(230, 380)], 0.4)
	await lift_fingers([Vector2(160, 340), Vector2(230, 380)])
	await wait(0.5)
	await snap("pinch_grid")
	check("squeezing the album shows more photos", app._columns == 5 and app.pages.size() == 1)
	await fingers([Vector2(160, 340), Vector2(230, 380)], [Vector2(100, 310), Vector2(300, 410)], 0.4)
	await lift_fingers([Vector2(100, 310), Vector2(300, 410)])
	await wait(0.5)
	check("spreading brings them back", app._columns < 5)
	app._columns = 3
	app.refresh()
	await wait(0.3)
	await phone_open_photo_at(0)
	await wait(0.8)
	var viewer := app.pages.back() as PhotoViewer
	var pan: Pan = viewer.get_children().filter(func(node: Node) -> bool: return node is Pan)[0]
	var slot: PhotoViewer.Slot = pan.content.get_child(0)
	var spots := [Vector2(150, 300), Vector2(240, 400)]
	var wide := [Vector2(60, 200), Vector2(330, 500)]
	var mark := (Vector2(195, 350) - slot.scene.position) / slot.scene.size
	await fingers(spots, wide, 0.5)
	await snap("pinch_photo")
	check("the photo grows with the fingers", absf(slot.zoom - 3.0) < 0.15)
	check("around the point between them", ((Vector2(195, 350) - slot.scene.position) / slot.scene.size).distance_to(mark) < 0.02)
	## One finger stays and carries the photo.
	_touch(1, get_viewport().get_final_transform() * phone.get_global_transform() * (wide[1] as Vector2), false)
	await wait(0.1)
	var before := slot.scene.position
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = get_viewport().get_final_transform() * phone.get_global_transform() * Vector2(90, 240)
	Input.parse_input_event(drag)
	await wait(0.1)
	check("one finger goes on moving it", slot.scene.position.distance_to(before + Vector2(30, 40)) < 1.5)
	await lift_fingers([Vector2(90, 240)])
	await wait(0.5)
	check("it stays zoomed over the whole screen", slot.zoomed and slot.scene.position.x <= 0.0 and slot.scene.position.x + slot.scene.size.x >= Ui.W and phone._mode == PhoneShell.Mode.IDLE)
	await fingers([Vector2(180, 330), Vector2(210, 370)], [Vector2(40, 120), Vector2(350, 700)], 0.5)
	await lift_fingers([Vector2(40, 120), Vector2(350, 700)])
	await wait(0.6)
	check("it stops at four times", absf(slot.zoom - 4.0) < 0.01)
	## At the edge the next push turns the page, and the old photo is whole again.
	for i in 6:
		await swipe(Vector2(340, 400), Vector2(60, 400), 0.15)
		await wait(0.6)
		if pan.page() == 1:
			break
	await wait(0.5)
	check("a push at the edge turns the page", pan.page() == 1 and not slot.zoomed and slot.zoom == 1.0)
	var next: PhotoViewer.Slot = pan.content.get_child(1)
	await fingers([Vector2(120, 260), Vector2(270, 440)], [Vector2(135, 278), Vector2(255, 422)], 0.3)
	await snap("pinch_small")
	await lift_fingers([Vector2(135, 278), Vector2(255, 422)])
	await wait(0.6)
	check("a small squeeze springs back", next.zoom == 1.0 and next.scene.size.is_equal_approx(PhotoViewer.SHOT.size) and app.pages.size() == 2)
	await fingers([Vector2(60, 200), Vector2(330, 500)], [Vector2(170, 320), Vector2(220, 380)], 0.4)
	await lift_fingers([Vector2(170, 320), Vector2(220, 380)])
	await wait(0.6)
	check("a big squeeze goes back to the album", app.pages.size() == 1)
	await go_home()
	await wait(0.5)
	check("the phone answers one finger afterwards", phone.front == "")
	finished = true


## The lock opens, and the home screen lands exactly where it belongs even if a finger is quicker.
func unlocking() -> void:
	phone.director._call_armed = true
	await wait(0.5)
	phone.lock.wake()
	await wait(0.8)
	await snap("unlock_cover")
	var places := {}
	for id: String in phone.home._icons:
		places[id] = phone.home._icons[id].position
	press(Vector2(195, 780))
	for y in [760, 720, 680, 650]:
		_motion(Vector2(195, y))
		await wait(0.04)
	await snap("unlock_lift")
	release(Vector2(195, 560))
	await wait(0.6)
	check("the pad is there", phone.lock.stage == LockScreen.Stage.PASSCODE)
	await digits("0308")
	for i in 8:
		await wait(0.1)
		await snap("unlock_%d" % i)
	await wait(1.0)
	await snap("unlock_done")
	var settled := func() -> bool:
		return phone.home._icons.keys().all(func(id: String) -> bool:
			var icon: Control = phone.home._icons[id]
			return icon.position.is_equal_approx(places[id]) and icon.scale.is_equal_approx(Vector2.ONE) and icon.modulate.a > 0.99)
	check("everything has landed", settled.call())
	phone.lock_device()
	await wait(0.4)
	phone.lock.wake()
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(0.32)
	phone.open_app("weather")
	await wait(1.2)
	await go_home()
	await wait(0.7)
	check("also when an app is opened in the middle of it", settled.call())
	finished = true


## The map fills in step by step, and shows more the closer it is.
func map() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.open_app("map")
	await wait(0.45)
	await snap("map_first")
	var view: MapView = phone.cards["map"].view._map
	check("no pin before the ground", view._pin_age(0) < 0.0)
	await wait(1.2)
	await snap("map_filling")
	await wait(3.0)
	await snap("map_whole")
	check("the ground is there", view._tiles.size() >= 1)
	var kinds := func() -> Dictionary:
		var found := {}
		for index: int in view._goal:
			if view._goal[index] > 0.0:
				var kind: String = view.city.labels[index]["kind"]
				found[kind] = int(found.get(kind, 0)) + 1
		return found
	check("from far away there are districts and stations, no shops", kinds.call().has("area") and kinds.call().has("station") and not kinds.call().has("spot"))
	var ends := [[Vector2(170, 230), Vector2(220, 270)], [Vector2(60, 140), Vector2(330, 360)]]
	for step in 3:
		await fingers(ends[0], ends[1], 0.4)
		await lift_fingers(ends[1])
		await wait(1.8)
		await snap("map_near_%d" % step)
	check("close up there are shops and roads", kinds.call().has("spot") and kinds.call().has("road") and view._level() >= 3)
	check("it stops at the closest view", is_equal_approx(view.zoom, MapView.MOST))
	await swipe(Vector2(195, 470), Vector2(195, 700), 0.3)
	await wait(1.6)
	await snap("map_open")
	check("the sheet goes down", phone.cards["map"].view._paper.position.y == MapApp.LOW)
	for step in 4:
		await fingers(ends[1], ends[0], 0.4)
		await lift_fingers(ends[0])
		await wait(0.6)
	await wait(1.5)
	await snap("map_far")
	check("it stops at the farthest view", is_equal_approx(view.zoom, MapView.LEAST) and view._level() == 0)
	await tap(Vector2(Ui.W - 36, 88))
	await wait(0.4)
	check("the phone may not know where it is", phone.alert.visible)
	await tap_text("확인")
	await wait(0.4)
	await swipe(Vector2(195, 716), Vector2(195, 440), 0.3)
	await wait(0.6)
	await tap_text("성미산로 12")
	await wait(2.4)
	await snap("map_place")
	check("a place is brought close", view.zoom > 3.0 and phone.run.place_read.has("last"))
	await go_home()
	finished = true


## The bank opens on its splash and stops at its login. The payments are in its text messages.
func bank() -> void:
	phone.open_app("bank")
	await wait(0.9)
	await snap("bank_intro")
	await until("the login page", func() -> bool: return find_label(phone.cards["bank"], "보안 프로그램 실행 중") == null and find_label(phone.cards["bank"], "안전하게 연결하는 중") == null and find_label(phone.cards["bank"], "앱 위변조 확인 중") == null)
	await wait(0.4)
	await snap("bank_login")
	check("no payment is shown before the login", find_label(phone.cards["bank"], "강윤재") == null)
	await tap_text("얼굴로 로그인")
	await wait(0.9)
	await snap("bank_face")
	await until("the face is refused", func() -> bool: return find_label(phone, "등록된 얼굴이 아닙니다") != null)
	await wait(0.3)
	await snap("bank_refused")
	await tap_text("간편비밀번호 입력")
	await wait(0.7)
	for attempt in 5:
		for digit in "030811":
			await tap_text(digit)
		await wait(1.3)
		if attempt == 0:
			await snap("bank_code")
			check("a wrong code is counted", phone.run.bank_tries == 1 and not phone.alert.visible)
	check("five wrong codes lock it", phone.run.bank_tries == 5 and phone.alert.visible)
	await tap_text("확인")
	await wait(0.7)
	await snap("bank_locked")
	check("the lock is told on the login page", find_label(phone, "로그인이 잠겼습니다") != null and find_label(phone, "얼굴로 로그인") == null)
	await tap_text("입출금 알림 · 문자로 받는 중")
	await wait(0.9)
	await snap("bank_texts")
	var texts: Array = phone.run.thread_by_id("bank")["messages"]
	check("the bank's texts open", phone.cards["messages"].view.is_showing("bank") and find_label(phone, "이 번호로는 답장할 수 없습니다.") != null)
	check("every daytime payment has its text", texts.any(func(entry: Dictionary) -> bool: return "떡볶이값" in str(entry["text"])) and texts.any(func(entry: Dictionary) -> bool: return "승인 취소" in str(entry["text"]) and entry["time"] == "7:00"))
	check("they are in order", range(1, texts.size()).all(func(i: int) -> bool: return CaseRuntime.stamp(texts[i]) >= CaseRuntime.stamp(texts[i - 1])))
	check("the café is not there at night", not texts.any(func(entry: Dictionary) -> bool: return "카페 스물넷" in str(entry["text"])) and phone.run.evidence_item("bank:cafe").is_empty())
	check("the bank is not a conversation to send", phone.run.evidence_item("talk:bank").is_empty())
	await go_home()
	await wait(0.6)


## The reserved game comes out in a calm minute, once. Its page says what it is and leaves only from its button.
func promo() -> void:
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	phone.run.call_handled = true
	phone.run.replied["yunjae"] = "…"
	phone.run.beats.clear()
	for thread in phone.run.threads:
		thread["unread"] = false
	phone.open_app("messages")
	await wait(0.6)
	for i in 4:
		phone.director.watch_promo()
	check("not over a conversation", not phone.run.promo_told)
	phone.open_app("weather")
	await wait(0.8)
	phone.run.thread_by_id("unknown")["unread"] = true
	for i in 4:
		phone.director.watch_promo()
	check("not over an unread message", not phone.run.promo_told)
	phone.run.thread_by_id("unknown")["unread"] = false
	phone._hide_banner()
	await wait(0.6)
	phone.run.beats.clear()
	var found: int = phone.run.records_found()[0]
	phone.director.watch_promo()
	phone.director.watch_promo()
	check("the notice comes in a calm minute", phone.run.promo_told and banner_up())
	await wait(0.8)
	await snap("promo_banner")
	await tap(Vector2(195, 90))
	await wait(1.0)
	await snap("promo_store")
	var strip: Pan = phone.cards["store"].view.find_children("Shots", "", true, false)[0]
	await swipe(Vector2(330, 600), Vector2(60, 600), 0.25)
	await wait(1.0)
	await snap("promo_shots")
	check("its screens can be swiped", strip.offset > 100.0)
	check("it opens the store page", phone.front == "store" and phone.cards["store"].view.pages.size() == 2)
	check("the page says it is an advert", find_label(phone, "App Store에서 보기") != null and phone.cards["store"].view.find_children("*", "Label", true, false).any(func(label: Node) -> bool: return "사건과는 관계가 없습니다" in (label as Label).text))
	check("the link has no country in it", CaseFile.current.pockets["store"]["game"]["link"] == "https://apps.apple.com/app/id6845007772")
	check("it does not count as a record", phone.run.records_found()[0] == found)
	for tid: String in ["yunjae", "unknown", "mom"]:
		check(tid + " passes it over", str(CaseFile.current.reaction(tid, "store:cctv", phone.run, false)["answer"]) != "")
	await edge_back()
	await wait(0.5)
	await snap("promo_list")
	await go_home()
	await wait(0.6)
	phone.director.watch_promo()
	phone.director.watch_promo()
	phone.director.watch_promo()
	check("only once", not banner_up())
	## The night's two payments come together at seven, and the notice about the game does not come again.
	phone.director._begin_morning()
	await wait(1.5)
	await snap("promo_morning")
	check("the bank writes in the morning", phone.notices.any(func(notice: Dictionary) -> bool: return notice.get("thread", "") == "bank" and notice["time"] == "7:00"))
	check("the game is not announced twice", not phone.notices.any(func(notice: Dictionary) -> bool: return notice.has("product")))
	check("not known before it is read", phone.run.evidence_item("bank:cafe").is_empty())
	phone.locked = false
	phone.open_app("messages", {"thread": "bank"})
	await wait(1.0)
	await snap("promo_bank_morning")
	check("reading it makes it a record", not phone.run.evidence_item("bank:cafe").is_empty() and not phone.run.evidence_item("bank:share").is_empty())
	finished = true


## The owner's everyday apps: home pages, searches, alarms, posts and recordings, and the answers they earn.
func apps() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	await until("banner leaves", func() -> bool: return not banner_up())
	await wait(1.0)
	await snap("apps_home_1")
	await swipe(Vector2(330, 650), Vector2(60, 650), 0.12)
	await wait(0.7)
	await snap("apps_home_2")
	await swipe(Vector2(330, 650), Vector2(60, 650), 0.12)
	await wait(0.7)
	check("third home page", phone.home.pan.page() == 2)
	await snap("apps_home_3")
	## Every kind of record in every case has the icon of its own app.
	var plain := []
	for item in phone.run.evidence():
		if item["kind"] != "메모" and str(item.get("scene", "")) == "" and MessagesApp._app_of(item) == "notes":
			plain.append(item["kind"])
	for id: String in CaseFile.current.pocket_entry_ids():
		var entry := CaseFile.current.pocket_entry(id)
		if MessagesApp._app_of({"id": id, "kind": entry["app"]}) == "notes":
			plain.append(entry["app"])
	for kind: String in ["메일", "지도", "클라우드"]:
		if MessagesApp._app_of({"id": "x", "kind": kind}) == "notes":
			plain.append(kind)
	check("every record has the icon of its app", plain.is_empty())
	check("the ledger agrees with the orders and the bus ticket", ledger_agrees())
	for visit: Array in [
		["delivery", ["전주 하얀제과", "새벽죽집"]],
		["transit", ["서울 → 전주"]], ["market", ["이름 문패 주문 문의", "쓰던 폰 모델 12", "잘못 새긴 문패 나눔"]],
	]:
		var id: String = visit[0]
		await tap(phone.home.icon_frame(id).get_center())
		await wait(0.9)
		await snap("apps_" + id)
		check(id + " opens its own window", phone.front == id and not phone.alert.visible)
		for row: String in visit[1]:
			await reveal(id, row)
			await tap_text(row)
			await wait(0.8)
			check(row + " opens", phone.cards[id].view.pages.size() == 2)
			await snap("apps_%s_%d" % [id, visit[1].find(row)])
			await edge_back()
			await wait(0.5)
		await go_home()
		await wait(0.6)
	## A slow pull into the switcher, stopped while an app is still landing, used to leave a gap where its icon was.
	await tap(phone.home.icon_frame("camera").get_center())
	await wait(0.7)
	phone._home_mode()
	phone._enter_switcher()
	await wait(0.6)
	phone.open_app("transit")
	await wait(0.7)
	await go_home()
	await wait(0.7)
	check("every icon is back on the home screen", phone.home._icons.values().all(func(icon: Control) -> bool: return icon.modulate.a > 0.99))
	await bank()
	for id: String in ["bank:share", "delivery:cake", "market:names"]:
		check(id + " can be sent once opened", not phone.run.evidence_item(id).is_empty())
	phone.open_app("browser")
	await wait(0.8)
	await snap("apps_browser")
	check("a search that was not opened cannot be sent", phone.run.evidence_item("web:trespass").is_empty())
	await tap_text(GamePreferences.ui("apps.polish.tabs", {"count": 3}))
	await wait(0.5)
	check("opening the tab switcher leaves every search unread",
		find_label(phone, "충전기 불빛이 밤에만 보여요") != null
		and phone.run.evidence_item("web:cafe").is_empty())
	await snap("browser_tabs")
	await tap_text(GamePreferences.ui("apps.polish.history"))
	await wait(0.5)
	await tap_text("주거침입 초범 처벌")
	await wait(0.8)
	await snap("apps_search")
	check("an opened search can be sent", not phone.run.evidence_item("web:trespass").is_empty())
	await edge_back()
	await wait(0.5)
	phone.open_app("clock")
	await wait(0.8)
	await snap("apps_clock")
	phone.open_app("feed")
	await wait(0.8)
	await snap("apps_feed")
	await tap_text("성미산로 302호 마감. 새 입주자분 잘 지내시길.")
	await wait(0.8)
	await snap("apps_post")
	phone.open_app("voice")
	await wait(0.8)
	await snap("apps_voice")
	for memo: String in ["새로운 녹음 2", "302 문패 확인", "빗소리"]:
		await tap_text(memo)
		await wait(0.8)
		await tap_text("재생")
		await wait(5.0)
		await snap("apps_memo_" + memo.left(2))
		if memo == "새로운 녹음 2":
			await until("the recording ends by itself", func() -> bool: return phone.cards["voice"].view._playing.is_empty(), 12)
			await snap("apps_memo_end")
		await edge_back()
		await wait(0.6)
		check("leaving stops the recording", not phone.sound._memo.playing)
	phone.open_app("settings")
	await wait(0.6)
	await tap_text("한서윤")
	await wait(0.7)
	await tap_text("연결된 다른 기기")
	await wait(0.4)
	await snap("apps_devices")
	await tap_text("확인")
	await wait(0.4)
	phone.open_app("messages", {"thread": "yunjae"})
	await wait(0.8)
	await send_record("302호 문패 게시물")
	await until("he is proud of the nameplate", func() -> bool: return phone.run.thread_by_id("yunjae")["messages"].back()["text"].begins_with("제가 달아 드린"))
	await snap("apps_post_sent")
	var run := phone.run
	run.cloud_opened = true
	run.cloud_read["vault"] = true
	run.pocket_read.merge({"web:infrared": true, "web:tradein": true, "clock": true, "bank:cafe": true})
	for item: Array in [
		["night", 0, "voice:room", false, "그 숨소리"], ["night", 1, "web:infrared", false, "그 방법 그대로"],
		["night", 2, "post:plate302", false, "문패를 달러"], ["night", 2, "voice:plate", false, "내일 성미산로"],
		["night", 3, "web:trespass", false, "들어간 사람이"], ["night", 3, "voice:room", true, "…그것까지"],
		["night", 3, "app:health", true, "맞아. 서윤이는"],
		["morning", 0, "app:clock", true, "…여섯 시 반"], ["morning", 0, "cloud:vault", true, "…잠긴 백업까지"], ["morning", 0, "web:tradein", true, "…팔려던 폰을"],
		["morning", 0, "bank:cafe", true, "…카드 쓴 것까지"], ["morning", 1, "bank:share", false, "남는 자재"],
	]:
		run.inquiry_moment = item[0]
		run.inquiry_step = item[1]
		check("%s can be sent" % item[2], item[2] == "app:health" or not run.evidence_item(item[2]).is_empty())
		var said := run.judge(item[2])
		check("%s at %s %d" % [item[2], item[0], item[1]], said["proved"] == item[3] and str(said["answer"]).begins_with(item[4]))
	run.inquiry_moment = "night"
	for dark: bool in [true, false]:
		run.inquiry_step = 1
		run.room_dark = dark
		var praise := str(run.judge("cam:room_dark")["answer"])
		check("she answers the light as it is now", praise.ends_with("불, 다시 켜." if dark else "잘했어. 이제 불 끄지 마."))
	run.room_dark = false
	finished = true


## Stands in for the system view: a made-up ad, laid out by the same numbers as NativeCell.mm, above the game.
class FakeCells extends Node:
	signal on_native_cell_loaded(slot: String)
	signal on_native_cell_failed_to_load(slot: String, code: int)
	var asked := PackedStringArray()
	var row := Rect2()
	var window := Rect2()
	var on := ""
	var _layer := CanvasLayer.new()
	var _clip := Control.new()

	func _ready() -> void:
		_layer.layer = 100
		add_child(_layer)
		_clip.clip_contents = true
		_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer.add_child(_clip)

	func load_ad(slot: String, unit: String) -> void: asked.append("load %s %s" % [slot, unit])

	func hide(slot: String) -> void:
		if slot == on:
			on = ""
		_clip.visible = false

	func place(slot: String, at: Rect2, cut: Rect2, style: Dictionary) -> void:
		on = slot
		row = at
		window = cut
		_clip.visible = true
		for child in _clip.get_children():
			child.free()
		var full := get_viewport().get_visible_rect().size
		_clip.position = cut.position * full
		_clip.size = cut.size * full
		var wide: float = style["wide"]
		var inset: float = style["inset"]
		var card := Ui.panel(_clip, Rect2(at.position * full - _clip.position, Vector2(wide, 149)), Color.WHITE, style["radius"])
		card.scale = Vector2.ONE * at.size.x * full.x / wide
		var tint := Color.hex((int(style["tint"]) << 8) | 0xff)
		var words := wide - 24.0 - 130.0 - 12.0 - inset
		Ui.panel(card, Rect2(inset, 13, 24, 24), Color("2f7d5b"), 6)
		Ui.label(card, "예시 광고주", Rect2(inset + 31, 13, 90, 24), 13, Color("3c3c43"), 500)
		var badge := Ui.panel(card, Rect2(inset + 37 + Ui.measure("예시 광고주", 13, 500).x, 16, 32, 18), Color("e4e4e9"), 4)
		Ui.label(badge, style["label"], Rect2(0, 0, 32, 18), 11, Color("55555b"), 600, HORIZONTAL_ALIGNMENT_CENTER)
		Ui.para(card, "광고 제목이 들어가는 자리입니다", Vector2(inset, 44), words, 16, Color.BLACK, 600)
		Ui.label(card, "설치  ›", Rect2(inset, 112, 90, 26), 15, tint, 600)
		var media := Ui.panel(card, Rect2(wide - 154, 10, 130, 130), Color("cfe3d8"), 10)
		Ui.label(media, "광고 그림", Rect2(0, 0, 130, 130), 14, Color("2f7d5b"), 600, HORIZONTAL_ALIGNMENT_CENTER)
		Ui.label(card, "ⓘ", Rect2(wide - 20, 2, 18, 18), 12, Color("8a8a90"))


## The ad between the mails and between the news, without the ad network.
func list_ads() -> void:
	var consent := FakeAdPart.new()
	var mobile := FakeAdPart.new()
	var cells := FakeCells.new()
	add_child(cells)
	consent.allowed = true
	Ads.attach(mobile, FakeAdPart.new(), consent, FakeAdPart.new(), cells)
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	check("no list ad is asked for before consent is known", cells.asked.is_empty())
	consent.say("on_consent_info_updated_success")
	await wait(0.2)
	await digits("0308")
	await until("banner leaves", func() -> bool: return not banner_up())
	check("each list asks for one ad", cells.asked == PackedStringArray(["load mail " + Ads.LIST_TEST_UNIT, "load news " + Ads.LIST_TEST_UNIT]))
	check("the list ad opens no tracking question", not mobile.asked.has("tracking") and mobile.asked.has("initialize"))
	phone.open_app("mail")
	await wait(0.9)
	var mail: MailApp = phone.cards["mail"].view
	var slots := func(view: AppView) -> Array: return view.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is AdSlot and not node.is_queued_for_deletion())
	var plain := mail._list.extent
	check("without an ad there is no gap", slots.call(mail).is_empty() and cells.on == "")
	await snap("mail_no_ad")
	cells.on_native_cell_loaded.emit("mail")
	mail.refresh()
	await wait(0.3)
	check("an ad that arrives late does not move the rows", slots.call(mail).is_empty() and mail._list.extent == plain)
	await go_home()
	phone.open_app("mail")
	await wait(0.1)
	check("the ad waits while the app opens", cells.on == "")
	await wait(1.0)
	await until("no banner", func() -> bool: return not banner_up())
	await wait(0.6)
	check("one ad sits after the third mail", slots.call(mail).size() == 1 and slots.call(mail)[0].position.y == 150.0 + 90.0 * MailApp.AD_AFTER and cells.on == "mail")
	check("it keeps the 120 points a video needs", 130.0 * 375.0 / Ui.W >= 120.0)
	check("the list grows by the ad alone", mail._list.extent >= plain and mail.pages.size() == 1)
	await snap("mail_ad")
	var unit := phone.get_global_transform_with_canvas().get_scale().y / get_viewport().get_visible_rect().size.y
	var before := cells.row.position.y
	var room := mail._list.limit()
	mail._list.jump_to(minf(60.0, room))
	await wait(0.2)
	check("the ad moves with the list", room > 0.0 and absf((before - cells.row.position.y) / unit - minf(60.0, room)) < 1.0)
	check("and is cut at the bar", cells.window.position.y / unit >= AppView.BAR - 0.5)
	mail._list.jump_to(0.0)
	await wait(0.2)
	mail._show(phone.run.inbox()[1])
	await wait(0.12)
	check("a mail that slides in covers the ad", cells.on == "" or cells.window.size.x < 1.0)
	await snap("mail_ad_covered")
	await wait(0.8)
	check("the ad is gone behind an open mail", cells.on == "")
	mail.pop()
	await wait(0.8)
	check("and back with the list", cells.on == "mail" and slots.call(mail).size() == 1)
	for cover: Array in [
		["an alert", func() -> void: phone.alert.visible = true, func() -> void: phone.alert.visible = false],
		["a call", func() -> void: phone.phone_call.visible = true, func() -> void: phone.phone_call.visible = false],
		["the notifications", func() -> void: phone.shades._notice.visible = true, func() -> void: phone.shades._notice.visible = false],
		["a dimmed screen", func() -> void: phone.set_brightness(0.5), func() -> void: phone.set_brightness(1.0)],
		["another pair of hands", func() -> void: phone.hands.mode = "held", func() -> void: phone.hands.mode = ""]]:
		cover[1].call()
		await get_tree().process_frame
		await get_tree().process_frame
		check(cover[0] + " hides the ad", cells.on == "")
		cover[2].call()
		await get_tree().process_frame
		await get_tree().process_frame
		check("and it returns after " + cover[0], cells.on == "mail")
	await go_home()
	check("the ad stays in its app", cells.on == "")
	cells.on_native_cell_failed_to_load.emit("news", 3)
	await wait(0.2)
	phone.open_app("news")
	await wait(0.9)
	var news: NewsApp = phone.cards["news"].view
	check("news without an ad has no gap", slots.call(news).is_empty())
	check("a refused list is not asked for again at once", Array(cells.asked).count("load news " + Ads.LIST_TEST_UNIT) == 1)
	Ads._list_refused["news"] = -Ads.RETRY_MSEC
	await go_home()
	phone.open_app("news")
	await wait(0.4)
	check("but it is later", Array(cells.asked).count("load news " + Ads.LIST_TEST_UNIT) == 2)
	cells.on_native_cell_loaded.emit("news")
	news._front(false)
	check("a live news refresh keeps the ad out while reading", slots.call(news).is_empty())
	await go_home()
	phone.open_app("news")
	await wait(0.9)
	await until("no banner", func() -> bool: return not banner_up())
	var slot: AdSlot = slots.call(news)[0]
	news._pan.jump_to(slot.position.y - 330.0)
	await wait(0.6)
	check("one ad in the news", slots.call(news).size() == 1 and cells.on == "news")
	await snap("news_ad")
	news._pan.jump_to(slot.position.y - 10.0)
	await wait(0.3)
	await snap("news_ad_cut")
	news._turn(1)
	await wait(0.3)
	check("only in the main tab", slots.call(news).is_empty() and cells.on == "")
	news._turn(0)
	await wait(0.3)
	Ads._list_ready["mail"] = Time.get_ticks_msec() - Ads.FRESH_MSEC - 1
	await go_home()
	phone.open_app("mail")
	await wait(0.6)
	check("an ad older than an hour is replaced", Array(cells.asked).count("load mail " + Ads.LIST_TEST_UNIT) == 2 and slots.call(mail).is_empty())
	cells.on_native_cell_loaded.emit("mail")
	await wait(0.2)
	check("the first case may have one", AdSlot.wanted(phone, mail))
	await _music_ad(cells, slots)
	finished = true


## Everything a second case's ending can do to the phone, one after another.
class Devices:
	extends LostCase

	const RECEIPT := {
		"title": "습득물 접수 확인", "office": "봉화산역 역무실",
		"rows": [["품목", "휴대전화 1대"], ["구분", "단순 습득물"], ["현장 확인", "대상자 미발견"]],
		"foot": "누락된 내용: 문 안쪽 식탁의 표를 어떻게 보았는지는 적히지 않았다.", "stamp": "접수 완료",
	}
	const LIST := {
		"title": "인계 증거 목록", "office": "봉화산역 역무실 · 보관 31번",
		"rows": [["접근금지 결정 뒤 세 번호로 보낸 문자", "확보", "stamp"], ["콩이 나이를 세 살이라고 답한 대화", "확보", "stamp"], ["유리창 밖에서 문자를 치는 남자", "미확인", "blank"]],
		"button": "증거 묶음 인계하기",
	}
	const REGISTER := {
		"title": "유실물 보관 대장", "office": "31번 · 휴대전화",
		"rows": [["신분증", "문나영", "check"], ["목걸이", "09.26", "check"]], "sign": "수령 서명", "stamp": "수령 완료",
	}

	func beats_for(_ending_id: String, _run: LostRun) -> Array:
		return [
			[0.5, "say", "new", "역 앞이에요. 문만 열어 주세요."],
			[0.5, "say", "new", "저 언니예요. 저한테 먼저 주세요."],
			[1.0, "unsend", "new"],
			[1.0, "paper", RECEIPT],
			[3.5, "paper_off"],
			[0.6, "dark", "lost_outside_look", [[12, 1, 55], [12, 4, 20], [12, 5, 30], [12, 7, 48]], true],
			[0.6, "paper", LIST],
			[0.8, "paper", REGISTER],
			[4.0, "paper_off"],
			[0.6, "off", "sister", "저 방금 개찰구 앞이에요. 그 사람한테 주신 건 아니죠?", 2.6],
		]


func lost_devices() -> void:
	CaseFile.current = Devices.new()
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits(CaseFile.current.passcode)
	await wait(1.0)
	phone.open_app("messages", {"thread": "new"})
	await wait(1.0)
	var run := phone.run
	var written: int = run.thread_by_id("new")["messages"].size()
	run.choose_ending("lost_police")
	phone.director._live_through("lost_police", "branch")
	await until("everything he sent is taken back", func() -> bool: return run.scene_step == 3)
	var gone: Array = run.thread_by_id("new")["messages"].filter(func(entry: Dictionary) -> bool: return entry.has("unsent"))
	check("all of tonight's words are gone", gone.size() == written + 2)
	await snap("devices_unsent")
	await wait(1.9)
	check("the receipt lies on the phone", phone.paper.showing and find_label(phone.paper, "습득물 접수 확인") != null)
	await snap("devices_receipt")
	phone.paper.take_away()
	phone.director._paper_again()
	check("it is still there after a restart", phone.paper.showing)
	await until("the screen goes dark", func() -> bool: return run.scene_step == 5)
	check("the paper is gone by then", not phone.paper.showing)
	await wait(3.6)
	await snap("devices_dark")
	await wait(5.6)
	await snap("devices_dawn")
	await until("the list", func() -> bool: return run.scene_step == 6)
	check("the morning has come", StoryClock.hour == 7 and StoryClock.minute == 48)
	await wait(3.0)
	await snap("devices_list")
	check("the list waits for the player", run.scene_step == 6)
	await tap_text("증거 묶음 인계하기")
	await until("the register", func() -> bool: return run.scene_step == 7)
	await wait(3.4)
	await snap("devices_register")
	await until("the slider", func() -> bool: return run.scene_step == 9)
	await wait(2.6)
	await snap("devices_slider")
	check("the words arrive while it is being switched off", banner_up() and phone._banner_layer.get_index() > phone.hands.get_index())
	await wait(3.6)
	await snap("devices_off")
	check("the notices are back in their place", phone._banner_layer.get_index() < phone.hands.get_index())
	await until("card", func() -> bool: return phone.ending.visible)
	finished = true


## The people in the album: they load, they can be asked about, and nobody says more than they would.
func faces() -> void:
	var run := phone.run
	var case := CaseFile.current
	var says := func(tid: String, item: String) -> String: return case.reaction(tid, item, run, false)["answer"]
	var people: Array = case.life.filter(func(photo: Dictionary) -> bool: return str(photo["id"]).begins_with("me_")).map(func(photo: Dictionary) -> String: return photo["id"])
	check("five photos of people can be sent", people.size() == 5)
	check("after every clue", run.evidence().slice(-5).map(func(item: Dictionary) -> String: return item["id"]) == people)
	var heard := {}
	for round in 3:
		for id: String in people:
			for tid: String in ["yunjae", "unknown", "mom"]:
				var line: String = says.call(tid, id)
				check("%s about %s, %d" % [tid, id, round], line != case._brush(tid, run) and not line.begins_with("그거 말고"))
				heard[line] = true
				if tid == "unknown" and round == 0:
					check("the sender does not give themselves away", not ["엄마가", "나는", "내가", "해인"].any(func(word: String) -> bool: return word in line))
		if round == 0:
			run.mom_told = true
			run.thread_by_id("mom")["messages"].append({"from": "me", "text": "따님 폰이 문 앞에 있었어요.", "time": "23:20"})
		elif round == 1:
			run.inquiry_solved["morning"] = true
			run.morning = true
			run.inquiry_step = 9
			if not run.proved("morning", 0):
				break
	check("the mother knows who is writing", run.mom_knows())
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await until("banner leaves", func() -> bool: return not banner_up())
	await until("the first message comes", banner_up)
	await until("banner leaves", func() -> bool: return not banner_up())
	phone.open_app("photos")
	await wait(0.9)
	await snap("faces_grid")
	check("the album opens at the newest photos", phone.cards["photos"].view._grid.offset > 0.0 and find_label(phone, "최근 삭제된 항목") != null)
	for id: String in people + ["life_bed"]:
		await until("banner leaves", func() -> bool: return not banner_up())
		await phone_open_photo(id)
		await wait(0.8)
		await snap("faces_" + id)
		var viewer: Node = phone.cards["photos"].view.get_child(-1)
		check(id + " opens", viewer is PhotoViewer)
		await until("banner leaves", func() -> bool: return not banner_up())
		await tap_text("뒤로")
		await wait(0.6)
	finished = true


## The news: what is out at night, what comes in while the player is on the phone, and what waits for the morning.
func news() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await until("banner leaves", func() -> bool: return not banner_up())
	phone.open_app("news")
	await wait(0.8)
	await snap("news_front")
	check("nothing from later is out yet", not NewsApp.out(phone.run).any(func(item: Dictionary) -> bool: return item.has("at") or item.get("morning", false)))
	var view: NewsApp = phone.cards["news"].view
	for item: Dictionary in NewsApp.out(phone.run):
		view._read(item)
		await wait(0.7)
		await snap("news_" + str(item["id"]).trim_prefix("news:"))
		var pan: Pan = view.pages[1].find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is Pan)[0]
		check(item["title"] + " is a whole page", find_label(view.pages[1], item["title"]) != null and pan.extent > 500.0)
		if item["id"] == "news:camera":
			check("the unsent comment stays under the article", find_label(view.pages[1], GamePreferences.ui("apps.polish.draftComment")) != null)
		if item.has("poll"):
			var option := find_label(view.pages[1], "아직 그대로다")
			var point := pan.content.get_global_transform().affine_inverse() * option.global_position
			pan.glide_to(point.y - 400.0)
			await wait(0.8)
			await snap("news_poll")
			await tap_text("아직 그대로다")
			await wait(0.4)
			await snap("news_voted")
			check("the vote shows the numbers", find_label(view, "아직 그대로인 분은 당신까지 5,187명입니다.") != null)
		view.pop()
		await wait(0.5)
	check("the interview can be sent", not phone.run.evidence_item("news:plates").is_empty())
	view._turn(2)
	await wait(0.4)
	await snap("news_saved")
	view._turn(1)
	await wait(0.4)
	await snap("news_near")
	view._turn(0)
	StoryClock.day = 27
	StoryClock.hour = 23
	StoryClock.minute = 36
	await wait(0.4)
	phone.home.refresh()
	check("a bulletin comes in while the page is open", find_label(view, "성산동 일부 정전, 8분 만에 복구") != null and NewsApp.fresh(phone.run) == 1)
	await snap("news_flash")
	await tap_text("성산동 일부 정전, 8분 만에 복구")
	await wait(0.7)
	check("reading it clears the badge", NewsApp.fresh(phone.run) == 0)
	view.pop()
	phone.run.morning = true
	StoryClock.day = 28
	StoryClock.hour = 7
	StoryClock.minute = 12
	view._front()
	await wait(0.5)
	await snap("news_morning")
	view._read(NewsApp.out(phone.run)[0])
	await wait(0.7)
	await snap("news_window")
	check("the morning letter can be sent", not phone.run.evidence_item("news:window").is_empty())
	finished = true


## The owner's songs: one plays on after the app is left, bows to a message, and waits for a call and a recording.
func music() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	## Stands in for a finished song, so this path does not depend on which files are there.
	var wav := phone.sound._looped(phone.sound._render(4.0, func(t: float) -> float: return sin(TAU * 220.0 * t) * 0.2, 11025))
	phone.open_app("music")
	await wait(0.8)
	await snap("music")
	await tap_text("작업실")
	await wait(0.7)
	await snap("music_list")
	phone.cards["music"].view._pocket["songs"]["황동"] = "no_such_file"
	await tap_text("황동")
	await wait(0.4)
	check("a song that is not on the phone says so", phone.alert.visible and phone.sound.song == "")
	await tap_text("확인")
	await wait(0.4)
	var view: MusicApp = phone.cards["music"].view
	if MusicApp.path_of(view._pocket, "사포질 소리") != "":
		await tap_text("사포질 소리")
		await wait(0.8)
		await snap("music_player")
		check("the song page opens and plays", phone.sound.song == "사포질 소리" and phone.sound._song.playing)
	phone.sound.play_song("사포질 소리", wav)
	await wait(0.4)
	await go_home()
	await wait(0.6)
	check("the song goes on after the app is left", phone.sound.song_on() and not phone.sound._song.stream_paused)
	var loud := phone.sound._song.volume_db
	phone.sound.alert("receive")
	await wait(0.4)
	check("a message is heard over the song", phone.sound._song.volume_db < loud - 10.0)
	await wait(2.6)
	check("and the song comes back up", phone.sound._song.volume_db > loud - 1.0)
	phone.sound.play_memo("memo_rain")
	await wait(0.2)
	check("a recording pauses the song", phone.sound._song.stream_paused)
	phone.sound.stop_memo()
	phone.phone_call.dial("엄마", "휴대전화", "no_answer")
	await wait(0.4)
	check("a call pauses the song", phone.sound._song.stream_paused)
	phone.phone_call.hang_up()
	await wait(1.6)
	check("the song waits for the call to end", phone.sound.song_on() and not phone.sound._song.stream_paused)
	phone.open_app("music")
	await wait(0.7)
	## The line under a song: a tap and a drag both move the song, and only when the finger leaves.
	view.pop_all()
	view._deck = {}
	await wait(0.3)
	var mini: MusicApp.Scrubber = view._now["line"]
	var mini_spot := Vector2(MusicApp.Scrubber.REACH + (mini.size.x - MusicApp.Scrubber.REACH * 2) * 0.75, mini.size.y * 0.5)
	await tap(phone.get_global_transform().affine_inverse() * (mini.get_global_transform() * mini_spot))
	await wait(0.3)
	check("a tap on the line moves the song", absf(phone.sound.song_at() - 3.3) < 0.8 and phone.sound.song_on())
	view._player("사포질 소리", "작업실")
	await wait(0.7)
	phone.sound.toggle_song()
	await wait(0.2)
	press(Vector2(60, 554))
	await wait(0.05)
	for x in [80, 110, 150, 195]:
		_motion(Vector2(x, 556))
		await wait(0.05)
	var line: MusicApp.Scrubber = view._deck["line"]
	check("the knob is under the finger", line.held and absf(line.share - 0.5) < 0.03)
	await snap("music_scrub")
	release(Vector2(195, 556))
	await wait(0.4)
	check("the paused song waits at the new place", absf(phone.sound.song_at() - 2.0) < 0.25 and phone.sound._song.stream_paused)
	phone.sound.toggle_song()
	await wait(0.4)
	check("and goes on from there", phone.sound.song_on() and phone.sound.song_at() > 2.0)
	await edge_back()
	await wait(0.5)
	phone.sound.toggle_song()
	await wait(0.2)
	await snap("music_paused")
	check("pause holds the song", phone.sound._song.stream_paused and find_label(phone, "일시 정지") != null)
	phone.sound.stop_song()
	finished = true


## The address book, the list of confirmed facts, and the cards that open only after an ending.
func people() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0308")
	await wait(1.0)
	await until("banner leaves", func() -> bool: return not banner_up())
	await wait(1.0)
	await tap(phone.home.icon_frame("contacts").get_center())
	await wait(0.8)
	await snap("contacts")
	check("five contacts and no unknown number", find_label(phone, "연락처 5개 · 차단된 번호 없음") != null and find_label(phone.cards["contacts"], "알 수 없음") == null)
	await tap_text("내 카드")
	await wait(0.7)
	await snap("contacts_mine")
	await edge_back()
	await wait(0.5)
	await tap_text("작업실 실장님")
	await wait(0.7)
	await tap_text("전화")
	await wait(0.4)
	await snap("contacts_closed")
	check("a late call is refused without ringing", find_label(phone, "늦은 밤이라 연결하지 않았습니다.") != null and not phone.phone_call.visible)
	await tap_text("확인")
	await edge_back()
	await wait(0.5)
	phone.open_menu()
	await wait(0.4)
	check("no cards before an ending", find_label(phone, GamePreferences.ui("ending.caseBoardButton")) == null and not PeopleCards.ready(CaseFile.current))
	await tap_text("확인한 사실")
	await wait(0.5)
	await snap("facts_early")
	check("facts start small", phone.run.facts().size() == 2 and find_label(phone, "이 폰의 주인.") != null)
	await tap_text("닫기")
	await wait(0.8)
	check("back on the phone", not phone.ending.visible)
	await tap_text("윤재")
	await wait(0.7)
	await snap("contacts_yunjae")
	await tap_text(GamePreferences.ui("apps.names.messages"))
	await wait(0.8)
	check("a contact opens the same thread", phone.is_reading("yunjae"))
	check("reading the contact adds a fact", phone.run.facts().any(func(fact: Array) -> bool: return fact[1].begins_with("같은 작업실")))
	check("the unknown number is not named", not str(phone.run.facts()).contains("쓰던 폰을"))
	phone.run.inquiry_solved = {"night": true, "morning": true}
	phone.run.read_mail["parcel"] = true
	phone.run.read_mail["refund"] = true
	phone.run.mail_opened = true
	phone.run.saw_entrance = true
	phone.run.call_accepted = true
	phone.run.mom_told = true
	phone.run.place_read["night"] = true
	phone.director.note_seen("folder")
	phone.open_menu()
	await wait(0.4)
	await tap_text("확인한 사실")
	await wait(0.5)
	await snap("facts_all")
	await tap_text("닫기")
	await wait(0.8)
	EndingRecord.add("police")
	phone.ending.open_record()
	await wait(0.6)
	await tap_text("인물 정리")
	await wait(0.6)
	await snap("people_first")
	check("one night ending does not name the unknown number", find_label(phone, "만 25세 · 문패 작업자") != null and find_label(phone, "문가영") == null)
	await tap_text("닫기")
	await wait(0.5)
	check("closing the cards returns to the endings", find_label(phone, GamePreferences.ui("ending.caseBoardButton")) != null)
	await tap_text("닫기")
	await wait(0.8)
	check("closing the endings returns to the phone", not phone.ending.visible)
	phone.run.inquiry_misses = {"night": 2, "morning": 1}
	phone.director._show_ending("truth")
	phone.ending.open_record()
	await wait(1.5)
	await tap_text("인물 정리")
	await wait(0.6)
	await snap("people_truth")
	check("the true ending adds the player's numbers", EndingRecord.tally(CaseFile.current).begins_with("헛짚은 답 3번 · 결말 2/6"))
	await load_game(phone.put_down)
	await wait(0.6)
	await snap("list_people")
	await tap_scene("인물")
	await wait(0.4)
	await snap("shelf_people")
	await tap_scene("다음 폰 보기")
	await wait(0.8)
	check("an open case starts from the card", get_tree().current_scene._prologue != null and find_label(get_tree().current_scene, "막차가 떠난 뒤") != null)
	finished = true


## Case 3 from the front desk to the morning where the finder gives the phone to the police.
func room() -> void:
	await until("first contact arrives", func() -> bool: return not phone.lock.asleep)
	await wait(0.8)
	await snap("room_lock")
	await swipe(Vector2(195, 740), Vector2(195, 300), 0.2)
	await wait(0.5)
	await tap_text(GamePreferences.ui("passcode.emergencyButton"))
	await tap_text(GamePreferences.ui("passcode.medicalIdButton"))
	await wait(0.4)
	await snap("room_medical")
	await tap_text(GamePreferences.ui("common.done"))
	await digits("1802")
	await wait(1.0)
	check("unlocked with the checkout time", not phone.locked)
	await until("wife calls", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.accept"))
	await until("call ends", func() -> bool: return not phone.phone_call.visible, 40)
	await until("wife follow-up", func() -> bool: return phone.run.thread_by_id("wife")["preview"].begins_with("통화 고마워요"))
	phone.open_app("messages", {"thread": "wife"})
	await wait(0.8)
	check("wife thread opens", phone.is_reading("wife"))
	await say("wife", "폰을 보관 중입니다.")
	await until("the first question arrives before the private records are opened", func() -> bool: return phone.run.inquiry_open)
	check("the first question does not require the draft or hidden photos", not phone.run.mail_opened and not phone.run.hidden_unlocked)
	await go_home()
	phone.open_app("photos")
	await wait(0.8)
	await phone_open_photo("bar")
	await wait(0.8)
	await snap("room_bar")
	check("bar receipt seen", phone.run.saw_bar)
	phone.cards["photos"].view.pop()
	await wait(0.5)
	await phone_open_photo("hall")
	await wait(0.8)
	await snap("room_hall")
	phone.cards["photos"].view.pop()
	await wait(0.5)
	await tap_text("숨긴 항목")
	await wait(0.5)
	await digits("1802")
	await wait(0.6)
	await snap("room_hidden_album")
	await tap(Vector2(65, 220))
	await wait(0.8)
	await snap("room_hidden")
	check("hidden photo seen", phone.run.saw_hidden_photo)
	check("hidden album contains only the four planned photos", CaseFile.current.hidden_photos().size() == 4 and not CaseFile.current.hidden_photos().any(func(photo: Dictionary) -> bool: return str(photo["id"]).begins_with("slip")))
	phone.cards["photos"].view.pop()
	await wait(0.4)
	await tap_text("보관함")
	await wait(0.4)
	await tap_text(GamePreferences.ui("apps.photos.tabDeleted"))
	await wait(0.5)
	await digits("1802")
	await wait(0.6)
	await tap(Vector2(65, 220))
	await wait(0.8)
	await snap("room_612")
	check("612 door seen", phone.run.saw_612)
	await go_home()
	phone.open_app("notes")
	await wait(0.7)
	await tap_text("오늘")
	await wait(0.5)
	await digits("1802")
	await wait(0.6)
	check("note opened", phone.run.note_opened)
	await go_home()
	phone.open_app("mail")
	await wait(0.7)
	await tap_text("소영에게")
	await wait(0.5)
	await digits("1802")
	await wait(0.6)
	check("the phone code does not open the mail", not phone.run.mail_opened)
	await digits("0522")
	await wait(0.8)
	check("sealed mail open", phone.run.mail_opened)
	await snap("room_mail")
	await go_home()
	await deduce("문채원 씨예요.", "바의 두 사람")
	await until("the false answer is available", func() -> bool: return phone.run.inquiry_open and phone.run.inquiry_step == 1)
	await tap_text("스스로 숨은 것 같아요.")
	await send_it()
	await until("the number deflects the true answer", func() -> bool: return not phone.run.open_replies("unknown").is_empty())
	check("the true answer is not counted as a miss", phone.run.inquiry_misses["night"] == 0)
	await deduce("협박당한 것 같아요.", "소영에게")
	await until("three original chat images arrive", func() -> bool: return phone.run.library().any(func(photo: Dictionary) -> bool: return photo["id"] == "room_chat_18"))
	phone.open_app("messages", {"thread": "wife"})
	await until("the three chat images are synchronized away", func() -> bool:
		return phone.run.thread_by_id("wife")["messages"].filter(func(entry: Dictionary) -> bool: return entry.has("photo") and entry.has("synced_deleted")).size() == 3, 75)
	check("the deleted chat images are still in Photos", phone.run.library().filter(func(photo: Dictionary) -> bool: return str(photo["id"]).begins_with("room_chat_")).size() == 3)
	await go_home()
	phone.open_app("photos")
	await wait(0.7)
	phone.cards["photos"].view.pop_all()
	await wait(0.5)
	await phone_open_photo("room_chat_18")
	await wait(0.8)
	await tap_text("이 폰과 비교")
	check("comparison can highlight the missing lines", find_label(phone.cards["photos"], "원본 보기") != null)
	await until("Chaewon calls after the deletions", func() -> bool: return phone.phone_call.visible and find_label(phone.phone_call, GamePreferences.ui("apps.phone.actions.accept")) != null, 75)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("Chaewon retries a declined call", func() -> bool: return phone.phone_call.visible and find_label(phone.phone_call, GamePreferences.ui("apps.phone.actions.accept")) != null, 45)
	await tap_text(GamePreferences.ui("apps.phone.actions.accept"))
	await until("the identity question appears in the call", func() -> bool: return find_label(phone.phone_call, "배정후 씨 본인이에요.") != null)
	await tap_text("배정후 씨 본인이에요.")
	await until("identity proof can be read aloud", func() -> bool: return phone.run.inquiry_proving)
	await tap_text("종료")
	await until("a cut call can be resumed", func() -> bool: return phone.phone_call.visible and find_label(phone.phone_call, GamePreferences.ui("apps.phone.actions.accept")) != null, 45)
	await tap_text(GamePreferences.ui("apps.phone.actions.accept"))
	await until("the call resumes at the proof list", func() -> bool: return phone.run.inquiry_proving and find_label(phone.phone_call, "저장되지 않은 번호 대화") != null)
	var record := find_label(phone.phone_call, "저장되지 않은 번호 대화")
	var panel: Node = record
	while not panel is Pan:
		panel = panel.get_parent()
	var list := panel as Pan
	var y := (list.content.get_global_transform().affine_inverse() * record.global_position).y
	list.jump_to(clampf(y - 70.0, 0.0, list.limit()))
	await wait(0.3)
	await tap_node(record)
	await until("the room question follows in the same call", func() -> bool: return phone.run.inquiry_open and phone.run.inquiry_step == 3 and find_label(phone.phone_call, "아직 방에 계세요.") != null)
	await tap_text("아직 방에 계세요.")
	await until("the finder is needed", func() -> bool: return phone.run.inquiry_proving)
	await tap_text("다른 앱 보기")
	check("the call stays connected in the compact bar", phone.phone_call.active() and not phone.phone_call.visible)
	await tap_text("채원 · 통화로 돌아가기")
	check("the compact bar restores the call", phone.phone_call.visible)
	await tap_text("다른 앱 보기")
	phone.open_app("settings", {"page": "location"})
	await wait(0.7)
	await tap_text("기기 찾기")
	await wait(0.5)
	await tap_text("소리 울리기")
	await until("the linked phone rings and the call concludes", func() -> bool: return phone.run.linked_phone_rung and phone.run.solved("night"), 55)
	check("the door light photo reaches the library", phone.run.library().any(func(photo: Dictionary) -> bool: return photo["id"] == "room_door_light"))
	await until("night question", func() -> bool: return banner_up() and phone.run.choice_offered, 40)
	await reply_unknown("아침까지 제가 보관합니다.", "room_night", "unknown")
	await room_unblock_soyoung()
	await until("keep ending", func() -> bool: return phone.ending.visible, 40)
	await wait(5.0)
	await snap("room_keep")
	await tap_text("아침 문자 열기")
	await wait(3.2)
	var morning_clock := StoryClock.state()
	StoryClock.restore(morning_clock.merged({"hour": 10, "minute": 29}, true), CaseFile.current.morning_until)
	check("a late morning save returns to the readable deadline", StoryClock.hour == 7 and StoryClock.minute == 53)
	StoryClock.restore(morning_clock)
	check("morning of the next day", StoryClock.day == 19 and phone.locked)
	var first_morning: Array = phone.run.thread_by_id("seoha")["messages"]
	check("taxi photo and its visible caption arrive before any morning answer",
		first_morning.size() >= 2 and first_morning[-2].get("photo", -1) == RoomCase.TAXI_WINDOW_PHOTO
		and first_morning[-1]["text"].contains("택시 안이에요") and not first_morning[-1].has("photo"))
	await swipe(Vector2(195, 740), Vector2(195, 300), 0.2)
	await wait(0.5)
	await digits("1802")
	await wait(1.0)
	phone.open_app("photos")
	await wait(0.7)
	await phone_open_photo("morning612")
	await wait(0.8)
	check("morning door seen", phone.run.morning_photo_seen)
	await go_home()
	phone.open_app("mail")
	await wait(0.6)
	await tap_text("야간 키 기록")
	await wait(0.6)
	await go_home()
	phone.open_app("cloud")
	await wait(0.7)
	await tap_text("초안 기록")
	await wait(0.5)
	await digits("1102")
	await wait(0.8)
	check("vault open", phone.run.cloud_opened)
	await tap_text(GamePreferences.ui("apps.names.cloud"))
	await wait(0.4)
	await tap_text("대화 백업")
	await wait(0.7)
	await tap_text(GamePreferences.ui("apps.names.cloud"))
	await wait(0.4)
	await tap_text("은행 문자")
	await wait(0.6)
	await tap_text(GamePreferences.ui("apps.names.cloud"))
	await wait(0.4)
	await tap_text("계약서")
	await wait(0.6)
	phone.open_app("messages", {"thread": "realtor"})
	await wait(0.7)
	phone.open_app("messages", {"thread": "ondam"})
	await wait(0.7)
	await guess_wrong("정후 씨 폰이요.")
	await go_home()
	await reopen("room morning after a wrong answer")
	await deduce("채원 씨 화면이요.", "대화 백업")
	await deduce("이틀 먼저 쓴 거예요.", "초안 기록")
	check("opening the financial records connects the loss, transfer and lease", phone.run.finance_explained and phone.run.lease_explained)
	check("the taxi photo reaches the library", phone.run.library().any(func(photo: Dictionary) -> bool: return photo["id"] == "room_taxi_window"))
	await until("morning question", func() -> bool: return banner_up() and phone.run.morning_asked, 40)
	phone.open_app("messages", {"thread": "seoha"})
	await wait(0.9)
	await tap_text("세 기록을 같이 낼게요.")
	await send_it()
	await until("the submission list opens", func() -> bool: return find_label(phone.paper, "세 기록 함께 제출하기") != null)
	await wait(1.2)
	await tap_node(find_label(phone.paper, "세 기록 함께 제출하기"))
	await until("the front desk can call room 614", func() -> bool: return find_label(phone.paper, "객실 내선") != null, 65)
	await wait(1.2)
	await tap_node(find_label(phone.paper, "614호"))
	await until("the intercom call opens", func() -> bool: return phone.phone_call.visible, 30)
	await until("the intercom call ends", func() -> bool: return not phone.phone_call.visible, 45)
	await until("the last line can be spoken", func() -> bool: return phone.run.open_replies("unknown").any(func(reply: Dictionary) -> bool: return reply["label"] == "아직 방에 계세요."))
	await tap_text("아직 방에 계세요.")
	await send_it()
	check("all twelve lines return", RoomCase.MISSING_LINES.all(func(line: Dictionary) -> bool:
		return phone.run.thread_by_id("wife")["messages"].any(func(entry: Dictionary) -> bool: return entry["text"] == line["text"])))
	await until("morning ending", func() -> bool: return phone.ending.visible, 40)
	await wait(5.0)
	await snap("room_police_morning")
	check("all six endings have a staged scene", CaseFile.current.ending_ids().size() == 6 and Array(CaseFile.current.ending_ids()).all(func(id: String) -> bool: return not phone.run.scene_beats(id).is_empty()))
	events = PackedStringArray(Array(events).filter(func(event: String) -> bool: return event != "stall_hint:room:"))
	check_events("analytics follows case 3 once", [
		"prologue_skip:room:1", "unlock_ok:room:", "call_done:room:accepted", "reply_sent:room:wife",
		"evidence_sent:room:pairbar", "deduction:room:night_1", "evidence_sent:room:mail:sealed", "deduction:room:night_2",
		"evidence_sent:room:talk:unknown", "deduction:room:night_3", "deduction:room:night_4", "night_question:room:",
		"ending_chosen:room:room_keep", "morning_start:room:", "evidence_sent:room:cloud:chat_backup", "deduction:room:morning_1", "evidence_sent:room:cloud:letter_history", "deduction:room:morning_2", "case_complete:room:room_morning_police",
	])
	finished = true


func lost_ads() -> void:
	await _episode_ads()


func room_ads() -> void:
	await _episode_ads()


func dorm_ads() -> void:
	await _episode_ads()


func taxi_ads() -> void:
	await _episode_ads()


func _episode_ads() -> void:
	var consent := FakeAdPart.new()
	var mobile := FakeAdPart.new()
	var cells := FakeCells.new()
	add_child(cells)
	consent.allowed = true
	Ads.attach(mobile, FakeAdPart.new(), consent, FakeAdPart.new(), cells)
	phone.director._call_armed = true
	if CaseFile.current.id in ["dorm", "taxi"]:
		await until("the opening call arrives", func() -> bool: return phone.phone_call.visible)
		await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
		await until("the opening call leaves", func() -> bool: return not phone.phone_call.visible)
	if phone.locked:
		phone.lock.ask_passcode({})
	await wait(0.6)
	check("list ads wait for consent", cells.asked.is_empty())
	consent.say("on_consent_info_updated_success")
	await wait(0.2)
	if phone.locked:
		await digits(CaseFile.current.passcode)
	check("the episode is unlocked", not phone.locked)
	if phone.locked:
		return
	await wait(0.8)
	var slots_in := func(view: AppView) -> Array: return view.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is AdSlot and not node.is_queued_for_deletion())
	for app in ["mail", "news"]:
		phone.open_app(app)
		await wait(1.1)
		var view: AppView = phone.cards[app].view
		check(app + " requests one native ad", Array(cells.asked).count("load " + app + " " + Ads.LIST_TEST_UNIT) == 1)
		check(app + " has no slot before loading", slots_in.call(view).is_empty())
		cells.on_native_cell_loaded.emit(app)
		await wait(0.3)
		check(app + " keeps rows still after loading", slots_in.call(view).is_empty())
		phone.go_home()
		await wait(0.8)
		phone.open_app(app)
		await wait(1.0)
		var slots: Array = slots_in.call(view)
		check(app + " has one native slot", slots.size() == 1)
		if slots.size() == 1:
			var list: Pan = view._list if app == "mail" else (view._pan if view._pan else view._ad_pan)
			list.jump_to(slots[0].position.y - 290.0)
			await wait(0.6)
			check(app + " shows the native placement", cells.on == app)
			phone.alert.visible = true
			await wait(0.2)
			check(app + " hides the placement beneath an alert", cells.on == "")
			phone.alert.visible = false
		phone.go_home()
		await wait(0.8)
	await _music_ad(cells, slots_in)
	finished = true


func _music_ad(cells: FakeCells, slots_in: Callable) -> void:
	var request := "load music " + Ads.LIST_TEST_UNIT
	check("music does not preload before a visit", not cells.asked.has(request))
	phone.open_app("music")
	await wait(1.0)
	var view: MusicApp = phone.cards["music"].view
	var plain := view._ad_pan.extent
	check("music requests once and has no empty ad space", Array(cells.asked).count(request) == 1 and slots_in.call(view).is_empty())
	cells.on_native_cell_loaded.emit("music")
	await wait(0.3)
	check("music does not shift the playlists while open", view._ad_pan.extent == plain and slots_in.call(view).is_empty())
	phone.go_home()
	await wait(0.8)
	phone.open_app("music")
	await wait(1.0)
	var slots: Array = slots_in.call(view)
	check("music adds one ad below the playlists", slots.size() == 1)
	if slots.is_empty():
		return
	view._ad_pan.jump_to(slots[0].position.y - 530.0)
	await wait(0.6)
	check("music shows the placement in its list", cells.on == "music")
	if view._pocket.has("songs"):
		view._playlist(view._pocket["rows"][0])
		await wait(0.7)
		check("music hides the ad in a playlist", cells.on == "")
		view.pop()
		await wait(0.7)
		check("music shows the ad back on the list", cells.on == "music")
	phone.go_home()
	await wait(0.8)
	check("music hides the ad on the phone home", cells.on == "")

func analytics_progress() -> void:
	var locked := analytics_reports.filter(func(row: Array) -> bool:
		return row[0] == "case_access" and row[1].get("access_state") == "locked")
	check("the first session reports the four locked episodes", locked.size() == 4)
	CaseStore._purchase_answered("pending", CaseShelf.PRODUCTS["room"])
	check("pending purchases never unlock a case", CaseShelf.access_for("room") == "locked")
	CaseStore._purchase_answered("success", CaseShelf.PRODUCTS["room"])
	CaseStore._purchase_answered("success", CaseShelf.PRODUCTS["room"])
	var unlocked := analytics_reports.filter(func(row: Array) -> bool: return row[0] == "case_unlocked")
	check("confirmed single purchase reports exactly one access change",
		unlocked.size() == 1 and unlocked[0][1]["case_id"] == "room" and unlocked[0][1]["access_state"] == "single")
	CaseStore._restoring = true
	CaseStore._grant_ids([CaseShelf.PACK_ID])
	unlocked = analytics_reports.filter(func(row: Array) -> bool: return row[0] == "case_unlocked")
	check("pack restore unlocks only the three previously locked cases",
		unlocked.size() == 4 and unlocked[-1][1]["access_source"] == "restore" and unlocked[-1][1]["access_state"] == "pack")
	CaseStore._purchase_answered("revoked", CaseShelf.PACK_ID)
	check("refund preserves the case also owned individually",
		CaseShelf.access_for("room") == "single" and CaseShelf.access_for("lost") == "locked")

	var room := RoomCase.new("jp")
	var data := {"phone": {"locked": false}, "run": {"inquiry_moment": "night", "inquiry_step": 1}}
	Analytics.saved_progress(room, data)
	data["run"]["inquiry_step"] = 0
	Analytics.saved_progress(room, data)
	var progress := analytics_reports.filter(func(row: Array) -> bool:
		return row[0] == "case_progress" and row[1]["case_id"] == "room")
	check("checkpoint rewind cannot lower the recorded high-water mark",
		progress.size() == 1 and progress[0][1]["progress_stage"] == "c3_night_s2" and progress[0][1]["edition"] == "jp")
	data["run"] = {"morning": true, "choice_offered": true}
	Analytics.saved_progress(room, data)
	check("an earlier night choice is not reported as a morning choice", analytics_reports[-1][1]["progress_stage"] == "morning_start")
	var ending: String = room.epilogue["ending"]
	Analytics.ending_seen(room, ending, true)
	Analytics.ending_seen(room, ending, true)
	var ends := analytics_reports.filter(func(row: Array) -> bool: return row[0] == "case_ending_seen")
	check("a true ending is identified once even if the card is shown twice",
		ends.size() == 1 and ends[0][1]["ending_type"] == "true_ending")
	var persisted: Dictionary = bytes_to_var(FileAccess.get_file_as_bytes(AutoSave.folder + Analytics.FILE))
	check("the furthest milestone is durable and edition-specific",
		persisted["jp:room"]["stage"] == "true_ending" and not persisted.has("kr:room"))
	Analytics.track("telemetry_test", "room", "player's free text")
	check("free text does not enter the transport payload", not analytics_reports[-1][1].has("detail"))
	finished = true


func sound_accessibility() -> void:
	var stored_volume := GamePreferences.volume
	GamePreferences.volume = 65
	GamePreferences.set_sound(false)
	GamePreferences.subtitles = true
	GamePreferences.large_subtitles = true
	GamePreferences.reduced_haptics = true
	GamePreferences.reduced_motion = true
	GamePreferences.save()
	GamePreferences.load_from_disk()
	check("sound, subtitle size and motion options survive reload", not GamePreferences.sound_enabled and GamePreferences.large_subtitles
		and GamePreferences.reduced_haptics and GamePreferences.reduced_motion and GamePreferences.volume == 65)
	check("sound switch mutes Master but leaves captions and vibration enabled",
		AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")) and GamePreferences.subtitles and GamePreferences.vibration)
	phone.sound_cue("tap", "", -8.0)
	await wait(0.4)
	var presenter := phone._cue_presenter
	var caption := presenter._caption
	var label := find_label(caption, GamePreferences.ui("soundCue.tap"))
	check("a muted glass tap has a large caption", presenter.presenting() and label != null and label.get_theme_font_size("font_size") == 20)
	check("environmental captions identify the sound direction", find_label(caption, GamePreferences.ui("cueDirection.outside")) != null)
	check("lock caption leaves notifications readable", caption.position.y + caption.size.y < phone.lock._list.position.y)
	await snap("sound_caption")
	await wait(4.1)
	check("the caption holds and fades before freeing its slot", not presenter.presenting())
	phone.sound_cue("siren")
	var distant_label := find_label(presenter._caption, GamePreferences.ui("soundCue.siren"))
	check("a distant sound uses an italic font and a distance label", distant_label != null
		and (distant_label.get_theme_font("font") as FontVariation).variation_transform.y.x < 0.0
		and find_label(presenter._caption, GamePreferences.ui("cueDirection.outside") + " · " + GamePreferences.ui("cueDirection.far")) != null)
	presenter._caption.queue_free()
	await wait(0.1)
	GamePreferences.subtitles = false
	phone.sound_cue("siren")
	check("a disabled environmental subtitle does not take a slot", not presenter.presenting())
	phone.hear("테스트 대사")
	check("spoken story content remains readable", presenter.presenting() and find_label(presenter, "테스트 대사") != null)
	check("the four haptic presets are distinct", SoundCues.PATTERNS.size() == 4
		and SoundCues.PATTERNS["hap_tap_soft"].size() == 1
		and SoundCues.PATTERNS["hap_double_tick"][0][1] == 45
		and SoundCues.PATTERNS["hap_threat_knock"][0][1] == 110
		and SoundCues.PATTERNS["hap_alarm_flutter"].size() == 3)
	GamePreferences.vibration = false
	phone.sound.stop_haptic()
	var previous := phone.sound._haptic_motion
	phone.sound.haptic("hap_alarm_flutter")
	check("the vibration switch blocks a new pulse pattern", phone.sound._haptic_motion == previous)
	var crack := ScreenCrackOverlay.mount(phone, TaxiCase.new().device_visual, Rect2(0, 0, Ui.W, Ui.H))
	crack.pulse_glint()
	await wait(0.31)
	check("reduced motion lowers the reflection peak", crack._glint > 0.015 and crack._glint <= 0.046)
	crack.queue_free()
	GamePreferences.volume = stored_volume
	GamePreferences.set_sound(true)
	finished = true


func room_android_jp() -> void:
	GamePreferences.set_language("ja")
	var game := get_tree().current_scene
	game._leave_shelf(RoomCase.new("jp"))
	await until("the Japanese prologue opens", func() -> bool: return game._prologue != null)
	await pass_prologue()
	phone = game._phone
	await room_android()


func room_android() -> void:
	phone.director._call_armed = true
	check("the room has the Android layout", phone.android_theme and phone.three_button_nav)
	for edition in ["kr", "jp"]:
		for case: CaseFile in [AddresseeCase.new(edition), LostCase.new(edition), RoomCase.new(edition), DormCase.new(edition), TaxiCase.new(edition)]:
			var expected := case is RoomCase
			check(edition + " layout stays isolated to episode three: " + case.id,
				OsThemeManager.android(case.device_visual) == expected and (case.device_visual.get("navStyle") == "three_button") == expected)
	var original_notices := phone.notices.duplicate()
	phone.notices.clear()
	phone.lock.wake()
	phone.lock.refresh()
	await wait(0.65)
	check("idle lock screen has a two-line clock", phone.lock._minutes.visible and not phone.lock._clock.text.contains(":"))
	var date := phone.lock._date
	check("the current day and temperature fit on one line", Ui.measure(date.text, 20, 600).x < date.size.x)
	await snap("android_lock")
	phone.notices = [
		{"app": "phone", "title": "Test 1", "body": "Missed call"},
		{"app": "messages", "title": "Test 2", "body": "Text message"},
		{"app": "mail", "title": "Test 3", "body": "Inbox"},
	]
	phone.lock.refresh()
	check("a stack of notifications makes room for the cards", not phone.lock._minutes.visible and phone.lock._clock.text.contains(":")
		and phone.lock._list.position.y >= phone.lock._clock.position.y + phone.lock._clock.size.y)
	phone.notices = original_notices
	phone.lock.refresh()
	await tap(Vector2(195, 823))
	await wait(0.5)
	check("home on the lock screen opens the tonal PIN pad", phone.lock.pad != null and phone.lock.pad.tonal)
	await tap(Vector2(195, 680))
	check("the fingerprint target shows a localized PIN instruction", phone.lock._pin_hint.visible)
	await snap("android_pin")
	await digits(CaseFile.current.passcode)
	await wait(1.0)
	check("the original PIN still unlocks", not phone.locked)
	phone._hide_banner()
	await wait(0.35)
	await snap("android_home")
	await tap(Vector2(175, 764))
	await wait(0.55)
	check("the home search capsule launches the browser", phone.front == "browser")
	var day: Dictionary = CaseFile.current.pockets["browser"]["days"].filter(func(row: Dictionary) -> bool: return not row["entries"].is_empty())[0]
	await tap_text(day["entries"][0]["title"])
	await wait(0.55)
	check("a browser history item opens an app detail page", phone.cards["browser"].view.pages.size() == 2)
	await tap(Vector2(65, 823))
	await wait(0.4)
	check("back returns from a detail to its list", phone.front == "browser" and phone.cards["browser"].view.pages.size() == 1)
	await tap(Vector2(65, 823))
	await wait(0.5)
	check("back at the app root returns home", phone.front == "" and phone.home.visible)
	await tap(Vector2(325, 823))
	await wait(0.5)
	check("recents opens the existing app switcher", phone.switching and phone.recent.has("browser"))
	await tap(Vector2(195, 823))
	await wait(0.55)
	check("home closes the switcher", not phone.switching and phone.front == "")
	await swipe(Vector2(345, 26), Vector2(345, 370), 0.4)
	await wait(0.5)
	check("the original upper-right swipe opens quick settings", phone.shades.control_open)
	for key in ["controlCenter.tabFacts", "controlCenter.tabHints", "android.sound", "android.vibration", "ending.caseListButton"]:
		var label := find_label(phone.shades, GamePreferences.ui(key))
		check("quick setting fits in its capsule: " + key, label != null and Ui.measure(label.text, 15, 600).x <= label.size.x)
	await snap("android_settings")
	await tap(Vector2(255, 232))
	check("the horizontal volume control reacts to taps", phone.sound.volume > 0.6 and phone.sound.volume < 0.8)
	await tap_node(find_label(phone.shades, GamePreferences.ui("controlCenter.tabFacts")))
	check("the facts capsule opens the existing record or empty-state alert", phone.ending.visible or phone.alert.visible)
	if phone.ending.visible:
		await tap_text(GamePreferences.ui("common.close"))
	else:
		await tap_text(GamePreferences.ui("common.confirm"))
	await swipe(Vector2(345, 26), Vector2(345, 370), 0.4)
	await wait(0.5)
	var silent := phone.sound.silent
	await tap_node(find_label(phone.shades, GamePreferences.ui("android.sound")))
	check("the sound capsule controls in-game sound", phone.sound.silent != silent)
	check("the sound status uses the display language", phone.status._note.text == GamePreferences.ui("controlCenter.silentOn" if phone.sound.silent else "controlCenter.silentOff"))
	await tap(Vector2(195, 823))
	await wait(0.45)
	check("home closes quick settings", not phone.shades.on_screen())
	press(Vector2(60, 30))
	var held := Time.get_ticks_msec()
	while Time.get_ticks_msec() - held < 700:
		await get_tree().process_frame
	release(Vector2(60, 30))
	check("the status clock still opens the shared case menu", phone.alert.visible)
	await tap(Vector2(190, phone.alert.last_button()))
	await wait(0.3)
	phone.open_app("mail")
	await wait(0.6)
	var window := phone.list_window("mail")
	check("a native list ad is clipped above the navigation strip", window.has_area() and window.end.y == OsThemeManager.NAV_TOP)
	await tap(Vector2(195, 823))
	await wait(0.5)
	check("home immediately returns from an app", phone.front == "")
	finished = true


func room_apps() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("1802")
	await wait(1.0)
	check("the room has three pages and 24 app icons", phone.home._pages == 3 and phone.home._icons.size() == 24)
	await snap("home_1")
	var pages := [
		[["map", "성수 호텔"], ["camera", "사진"]],
		[["browser", GamePreferences.ui("apps.polish.noData")], ["music", "아직 켜진 집"], ["clock", "셔터 · 12월 19일"], ["voice", "회의"], ["news", "성동구 밤비"]],
		[["bank", "온담은행"], ["lodging", "성수 호텔"], ["private_chat", "앱 잠금"], ["securities", "최근 접속"], ["navigation", "최근 목적지"], ["delivery", "돈가스 1인분"], ["property", "관심 일정"]],
	]
	for page in pages.size():
		phone.home.pan.jump_to(page * Ui.W)
		await wait(0.4)
		await snap("home_%d" % (page + 1))
		for entry: Array in pages[page]:
			phone.home.pan.jump_to(page * Ui.W)
			await wait(0.2)
			var frame := phone.home.icon_frame(entry[0])
			check(entry[0] + " is on its page", frame.has_area())
			while banner_up():
				await wait(0.2)
			await tap(frame.get_center())
			await until(entry[0] + " opens with case content", func() -> bool: return phone.front == entry[0] and find_label(phone, entry[1]) != null, 15)
			if entry[0] == "camera":
				await snap("front_note")
				await tap(Vector2(195, 720))
				check("the photographed note can be submitted", phone.run.evidence_item("cam:room_front_note").get("body") == RoomCase.FRONT_NOTE)
			if entry[0] == "news":
				await wait(0.8)
				await snap("room_news_feed")
				await tap_text("성동구 밤비")
				await wait(0.65)
				check("the headline opens the article body", find_label(phone, "금요일 밤 서울 동쪽에 예보됐던 눈이 비로 바뀌었다. 해가 진 뒤에도 지상 기온이 영상권에 머물면서 성수와 자양동 일대에는 약한 비가 이어지고 있다.") != null)
				await snap("room_news_article")
			await go_home()
	finished = true

func room_unblock_soyoung() -> void:
	await until("the blocked-contact page opens", func() -> bool: return find_label(phone, "차단 해제") != null)
	await wait(0.8)
	await tap_text("차단된 문자 3개")
	await until("the blocked messages are readable", func() -> bool: return phone.run.blocked_messages_seen)
	await tap_text(GamePreferences.ui("apps.phoneSettings.rows.blocked_numbers"))
	await wait(0.6)
	await tap_text("차단 해제")
	await until("So-young is unblocked", func() -> bool: return not phone.run.thread_blocked("seoha"))


func room_endings() -> void:
	phone.director._call_armed = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("1802")
	await wait(1.0)
	for flag in ["call_handled", "saw_612", "saw_hidden_photo", "mail_opened", "hidden_unlocked", "deleted_unlocked", "arrived"]:
		phone.run.set(flag, true)
	phone.run.step = RoomStory.Step.DONE
	skip_inquiry("night")
	phone.director.progressed()
	await until("night question saved", func() -> bool: return phone.run.checkpoints.has("night"))
	phone.open_app("messages", {"thread": "unknown"})
	await lived("채원 씨에게 드릴게요.", "room_wife", "")
	check("Chaewon clears both albums", phone.run.hidden_library().is_empty() and phone.run.deleted_library().is_empty())
	check("every regular photo survives", phone.run.library().any(func(photo: Dictionary) -> bool: return photo["id"] == "life_first_meeting"))
	await load_game(func() -> void: phone._rewind("night"))
	check("rewinding restores both albums", not phone.run.hidden_library().is_empty() and not phone.run.deleted_library().is_empty())
	phone.open_app("messages", {"thread": "unknown"})
	await wait(0.9)
	await lived("내려오세요. 드릴게요.", "room_hold", "")
	check("Jeong-hoo erases the conversation", phone.run.thread_by_id("wife")["messages"].is_empty())
	check("the draft is sent once", phone.run.inbox().filter(func(mail: Dictionary) -> bool: return mail["id"] == "room_sent_letter").size() == 1 and not phone.run.inbox().any(func(mail: Dictionary) -> bool: return mail["id"] == "sealed"))
	await load_game(func() -> void: phone._rewind("night"))
	check("rewinding restores the conversation and draft", not phone.run.thread_by_id("wife")["messages"].is_empty() and phone.run.letter_sent_at == "")
	phone.open_app("messages", {"thread": "unknown"})
	await wait(0.9)
	await tap_text("아침까지 제가 보관합니다.")
	await send_it()
	await room_unblock_soyoung()
	await live_through("")
	await tap_text("아침 문자 열기")
	await wait(3.0)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("1802")
	await wait(1.0)
	skip_inquiry("morning")
	phone.director.cloud_opened()
	check("handoff waits for So-young to arrive", not phone.run.can_offer_morning())
	StoryClock.skip_to([19, 7, 25])
	check("the arrival update does not need a deduction answer",
		phone.run.thread_by_id("seoha")["messages"].any(func(entry: Dictionary) -> bool: return entry["text"] == RoomCase.MORNING_ARRIVED))
	await until("morning question saved", func() -> bool: return phone.run.checkpoints.has("morning"))
	phone.open_app("messages", {"thread": "seoha"})
	await lived("경찰에 이 폰만 낼게요.", "room_morning_first", "")
	check("handing over the phone leaves the backup intact", not phone.run.backup_erased)
	await load_game(func() -> void: phone._rewind("morning"))
	phone.open_app("messages", {"thread": "seoha"})
	await wait(0.9)
	await lived("소영 씨께 드릴게요.", "room_morning_wife", "")
	check("So-young deletes the 17 December backup", phone.run.backup_erased and not phone.run.cloud_inventory().any(func(entry: Dictionary) -> bool: return entry["locked"]))
	await load_game(func() -> void: phone._rewind("morning"))
	check("rewinding restores the backup files", not phone.run.backup_erased and phone.run.cloud_inventory().any(func(entry: Dictionary) -> bool: return entry["id"] == "chat_backup"))
	finished = true

## Case 4 from the duty desk to the morning where the finder gives the phone to the police.
func dorm_nights() -> void:
	await until("the opening call arrives", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("the mother's text arrives", func() -> bool: return phone.run.call_handled)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0815")
	await wait(1.0)
	skip_inquiry()
	phone.run.watch_linked = true
	phone.run.watch_readings_ready = true
	phone.run.watch_confirmed = true
	phone.director.progressed()
	await until("the rescue choice is saved", func() -> bool: return phone.run.checkpoints.has("night"))
	phone.open_app("messages", {"thread": "mate"})
	await lived("수아 씨가 열어 주세요.", "dorm_mate", "")
	await load_game(func() -> void: phone._rewind("night"))
	await lived("팀장님이 열어 주세요.", "dorm_police", "")
	check("the manager breaks the watch connection and removes the photos", phone.run.manager_took_phone
		and not phone.run.watch_linked and not phone.run.library().any(func(photo: Dictionary) -> bool: return photo["id"] == "roof_button"))
	finished = true


func dorm_fallback() -> void:
	await until("the opening call rings", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.accept"))
	await wait(0.4)
	phone.phone_call.hang_up()
	await until("a cut call leaves the mother's text",
		func() -> bool: return phone.run.thread_by_id("unknown")["messages"].any(
			func(entry: Dictionary) -> bool: return entry["text"] == CaseFile.current.followup["cut"]))
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0815")
	await wait(1.0)
	skip_inquiry()
	phone.run.watch_confirmed = true
	phone.director.progressed()
	await until("the rescue choice opens", func() -> bool: return phone.run.choice_offered)
	phone.open_app("messages", {"thread": "mate"})
	await wait(1.2)
	await tap_text("119 부르고 올라갈게요.")
	await send_it()
	await until("the rescue button is initially offered", func() -> bool: return find_label(phone.paper, "119") != null)
	await reopen("during the rescue prompt")
	await until("Su-a calls instead when the player leaves the prompt alone", func() -> bool: return phone.run.rescue_route == "sua", 30)
	await live_through("")
	check("the fallback reaches the rescue ending without dialing on the player's phone",
		phone.run.roll_call_corrected and EndingRecord.seen().has("dorm_keep") and not phone.run.calls.any(
			func(entry: Dictionary) -> bool: return entry["name"] == "119"))
	finished = true


func dorm_mornings() -> void:
	phone.run.call_handled = true
	phone.run.ending_id = "dorm_keep"
	skip_inquiry()
	phone.run.watch_confirmed = true
	phone.director._begin_morning()
	await wait(2.5)
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0815")
	await wait(1.0)
	skip_inquiry("morning")
	phone.director.progressed()
	await until("the morning choice is saved", func() -> bool: return phone.run.checkpoints.has("morning"))
	phone.open_app("messages", {"thread": DormCase.WATCH_THREAD})
	await wait(0.8)
	await tap_text("팀장님께 드릴게요.")
	await send_it()
	await until("the revised log waits for a signature", func() -> bool: return find_label(phone.paper, "서명하기") != null)
	await wait(1.2)
	await tap_text("서명하기")
	await live_through("")
	check("the manager ending signs the revised log and closes the phone",
		phone.run.revised_log_signed and phone.run.manager_took_phone and EndingRecord.seen().has("dorm_morning_mate"))
	await load_game(func() -> void: phone._rewind("morning"))
	await lived("새봄 씨께 돌려줄게요.", "dorm_morning_first", "")
	check("returning the phone produces a fourth unresolved report",
		phone.run.report_filed_again and not phone.run.duty_log_signed and not phone.run.final_roll_call)
	finished = true


func dorm_apps() -> void:
	phone.run.call_handled = true
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0815")
	await wait(1.0)
	phone.open_app("shared_wallet")
	await wait(0.7)
	await tap_text("12월 22일 01:12")
	await wait(0.7)
	check("the transaction opens a shared-wallet receipt", find_label(phone, "생활관 앞 편의점 · 생수 한 병. 같이 쓰는 지갑으로 결제했습니다.") != null)
	phone.open_app("browser")
	await wait(0.8)
	await tap_text("생활관 퇴사 기준")
	await wait(0.8)
	check("browser searches open a result page", find_label(phone, "생활관 입사생 수칙") != null)
	phone.open_app("clock")
	await wait(0.8)
	check("the paired alarms are present", find_label(phone, "올라가기 · 12월 22일") != null and find_label(phone, "수아 깨우기 · 12월 22일") != null)
	phone.open_app("news")
	await wait(0.8)
	await tap_text("관악구 새벽까지 비")
	await wait(0.7)
	check("the news headline opens a full article", phone.run.pocket_read.has("news:dorm_rain") and phone.cards["news"].view.pages.size() == 2)
	var early := CaseFile.current.reaction("mate", "receipt", phone.run, false)
	phone.run.watch_linked = true
	var late := CaseFile.current.reaction("mate", "receipt", phone.run, false)
	check("Su-a only admits buying the water after the confession",
		early["answer"].begins_with("새봄이가요") and late["answer"].begins_with("제가 샀어요"))
	finished = true


func dorm_records() -> void:
	await until("the first call arrives before unlocking", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("a declined call leaves the mother's text",
		func() -> bool: return phone.run.thread_by_id("unknown")["messages"].any(
			func(entry: Dictionary) -> bool: return entry["text"] == CaseFile.current.followup["declined"]))
	phone.lock.ask_passcode({})
	await wait(0.6)
	await digits("0815")
	await wait(0.8)
	phone.open_app("residence")
	await wait(0.8)
	await snap("dorm_residence")
	await tap_text("시설 신고")
	await wait(0.7)
	check("residence shows both the closed status and earlier reports",
		find_label(phone, "✓ 12월 21일 조치 완료") != null
		and phone.run.evidence_item("residence:reports").get("body", "").contains("12월 18일 접수"))
	await snap("dorm_reports")
	phone.open_app("observatory")
	await wait(0.7)
	check("upcoming temperatures are absent",
		find_label(phone, "이상값") == null and phone.run.evidence_item("observatory:anomaly").is_empty())
	StoryClock.skip_to([22, 1, 40])
	await wait(0.5)
	check("the open observatory adds the reading and unlocks its record",
		find_label(phone, "7.6 °C") != null and not phone.run.evidence_item("observatory:anomaly").is_empty())
	check("later temperatures are absent", find_label(phone, "13.2 °C") == null)
	check("the first anomaly posts a notification marked as an error", phone.run.anomaly_notified
		and phone.notices.any(func(notice: Dictionary) -> bool: return notice["app"] == "observatory" and notice.get("status") == "error"))
	var notice_list := Ui.blank(phone, Rect2(0, 0, Ui.W, 200))
	var lock_notice: Dictionary = CaseFile.current.notices()[0]
	var card := NoticeList.card(notice_list, lock_notice, Rect2(0, 0, Ui.W, 66), Callable())
	check("the normal mark is shown separately from the notice text",
		card.get_children().any(func(node: Node) -> bool: return node.get_meta("notice_status", "") == "normal"))
	notice_list.queue_free()
	await wait(6.0)
	await snap("dorm_observatory")
	phone.open_app("camera")
	await wait(0.8)
	await snap("dorm_duty_log")
	await tap(Vector2(195, 720))
	check("the snapped duty log becomes evidence", phone.run.evidence_item("cam:dorm_duty_log").get("body") == DormCase.DUTY_LOG)
	finished = true


func dorm() -> void:
	await until("the borrowed phone rings while locked", func() -> bool: return phone.phone_call.visible)
	check("the number is unsaved and the phone stays locked", phone.locked)
	await tap_text(GamePreferences.ui("apps.phone.actions.accept"))
	await until("call ends", func() -> bool: return not phone.phone_call.visible, 40)
	await until("mother explains the text after the call", func() -> bool: return phone.run.thread_by_id("unknown")["preview"].contains("우리 애는"))
	await wait(6.0)
	await snap("dorm_lock")
	await swipe(Vector2(195, 740), Vector2(195, 300), 0.2)
	await wait(0.5)
	await tap_text(GamePreferences.ui("passcode.emergencyButton"))
	await tap_text(GamePreferences.ui("passcode.medicalIdButton"))
	await wait(0.4)
	await snap("dorm_medical")
	await tap_text(GamePreferences.ui("common.done"))
	await digits("0815")
	await wait(1.0)
	check("unlocked with the reversed room number", not phone.locked)
	phone.open_app("messages", {"thread": "mate"})
	await wait(0.8)
	check("roommate thread opens", phone.is_reading("mate"))
	check("the state check is unavailable before Su-a says where Saebom is",
		not phone.run.thread_by_id("mate")["replies"].any(func(reply: Dictionary) -> bool: return reply.has("show_bed")))
	await say("mate", "새봄 씨 지금 어디 있어요?")
	await until("Su-a says she can check the room", func() -> bool:
		return phone.run.thread_by_id("mate")["replies"].any(func(reply: Dictionary) -> bool: return reply.has("show_bed")))
	await say("mate", "새봄 씨 상태를 확인해 주실 수 있어요?")
	await until("Su-a sends the bed photo when asked", func() -> bool:
		return phone.run.thread_by_id("mate")["messages"].any(func(entry: Dictionary) -> bool: return entry.get("photo") == DormCase.BED_PHOTO))
	check("the received bed photo can be submitted", not phone.run.evidence_item("room518_bed").is_empty())
	await say("mate", "새봄 씨 폰을 보관 중입니다.")
	await go_home()
	phone.open_app("photos")
	await wait(0.8)
	check("the receipt is a message attachment rather than a camera-roll photo",
		not phone.run.evidence_item("receipt").is_empty()
		and not phone.run.library().any(func(photo: Dictionary) -> bool: return photo["id"] == "receipt"))
	await phone_open_photo("hall")
	await wait(0.8)
	await snap("dorm_hall")
	await go_home()
	phone.open_app("notes")
	await wait(0.7)
	await tap_text("이어폰")
	await wait(0.6)
	await edge_back()
	await wait(0.4)
	await tap_text("수아에게")
	await wait(0.5)
	await digits("0227")
	await wait(0.6)
	check("the roommate anniversary opens the note", phone.run.note_opened)
	await go_home()
	await deduce("수아 씨가 대신 올렸을 수 있어요.", "5층 복도")
	phone.open_app("residence")
	await wait(0.8)
	await tap_text("출입 기록")
	await wait(0.7)
	await deduce("건물 안부터 찾아봐야 해요.", "출입 기록")
	await until("the watch reconnects after the exit records", func() -> bool: return phone.run.watch_connected_at > 0, 65)
	await until("Su-a calls to explain the roll call", func() -> bool: return phone.phone_call.visible, 25)
	await reopen("during Su-a's confession call")
	await until("the pending confession call resumes", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("Su-a leads the roof deduction", func() -> bool: return phone.run.inquiry_open and phone.run.inquiry_thread() == "mate")
	phone.open_app("health")
	await wait(0.7)
	check("health shows the recovered stairs record", not phone.run.evidence_item("health:stairs").is_empty())
	await deduce("옥상부터 확인해 봐요.", "오른 층 3")
	await until("Su-a calls from the roof door", func() -> bool: return phone.phone_call.visible)
	await until("the watch joins Su-a's hotspot after the missed call", func() -> bool: return phone.run.watch_linked, 45)
	check("the missed roof call sends the unheard hotspot instructions",
		phone.run.thread_by_id("mate")["messages"].any(func(entry: Dictionary) -> bool: return entry["text"].contains("핫스팟 켤게요")))
	check("the rescue choice waits for the signal", not phone.run.can_offer_choice())
	phone.open_app("messages", {"thread": DormCase.WATCH_THREAD})
	await wait(0.8)
	await tap_text("괜찮아요?")
	await send_it()
	await until("an ambiguous question adds one step", func() -> bool: return phone.run.watch_steps == 2141)
	await until("can choose a clearer signal", func() -> bool: return not phone.run.open_replies(DormCase.WATCH_THREAD).is_empty())
	await tap_text("들리면 열 걸음 걸어요.")
	await send_it()
	await until("the first counted steps arrive", func() -> bool: return phone.run.watch_steps > 2141)
	await reopen("during the ten-step reply")
	await until("exactly ten steps arrive after reloading", func() -> bool: return phone.run.watch_steps == 2151 and not phone.run.open_replies(DormCase.WATCH_THREAD).is_empty(), 40)
	phone.open_app("messages", {"thread": DormCase.WATCH_THREAD})
	await wait(0.8)
	await tap_text("남겨 두기")
	await send_it()
	await tap_text("다쳤어요?")
	await send_it()
	await until("a negative answer leaves the count unchanged", func() -> bool: return not phone.run.open_replies(DormCase.WATCH_THREAD).is_empty())
	check("no steps were added for injury", phone.run.watch_steps == 2151)
	await tap_text("버튼은 눌러 봤어요?")
	await send_it()
	await until("two five-step replies and three steps to the door", func() -> bool: return phone.run.watch_confirmed)
	check("the final counter preserves both signals", phone.run.watch_steps == 2164)
	await until("night question", func() -> bool: return banner_up() and phone.run.choice_offered, 40)
	await reply_unknown("119 부르고 올라갈게요.", "dorm_night", "mate")
	await until("the rescue call is offered", func() -> bool: return find_label(phone.paper, "119") != null)
	await tap_text("119")
	await until("the rescue call opens", func() -> bool: return phone.phone_call.visible)
	await until("the rescue call closes", func() -> bool: return not phone.phone_call.visible, 40)
	await until("keep ending", func() -> bool: return phone.ending.visible, 40)
	await wait(5.0)
	await snap("dorm_keep")
	await tap_text("아침 문자 열기")
	await wait(3.2)
	check("morning after the rescue", StoryClock.day == 22 and phone.locked)
	await swipe(Vector2(195, 740), Vector2(195, 300), 0.2)
	await wait(0.5)
	await digits("0815")
	await wait(1.0)
	phone.open_app("photos")
	await wait(0.7)
	await phone_open_photo("morningroof")
	await wait(0.8)
	check("morning roof seen", phone.run.morning_photo_seen)
	await snap("dorm_rescue_morning_photos")
	await close_notice()
	await go_home()
	phone.open_app("mail")
	await wait(0.6)
	await tap_text("점호 재확인")
	await wait(0.6)
	await close_notice()
	await go_home()
	phone.open_app("cloud")
	await wait(0.7)
	await tap_text("시설 신고")
	await wait(0.5)
	await digits("1208")
	await wait(0.8)
	check("the matching timestamps are visible beside both report photos",
		phone.run.cloud_read.has("facility_report") and find_label(phone, "운영팀 완료 사진") != null)
	await snap("dorm_report_comparison")
	await deduce("고친 적이 없어요.", "시설 신고")
	phone.open_app("camera")
	await wait(0.7)
	await tap(Vector2(195, 720))
	await wait(0.7)
	await deduce("제가 잠갔어요.", "당직일지")
	await until("morning question", func() -> bool: return phone.run.morning_asked)
	phone.open_app("messages", {"thread": DormCase.WATCH_THREAD})
	await wait(0.9)
	await tap_text("제 일지와 같이 낼게요.")
	await send_it()
	await until("the submission checklist opens", func() -> bool: return find_label(phone.paper, "일지 확인하기") != null)
	await wait(1.2)
	var checklist: Array = phone.run.scene_beats("dorm_morning_police")[0][2]["rows"]
	check("unread records stay unconfirmed while submitted evidence is marked",
		checklist[1][1] == "미확인" and checklist[2][1] == "확보" and checklist[4][1] == "확보")
	await tap_text("일지 확인하기")
	await until("the original log can be corrected", func() -> bool: return find_label(phone.paper, "확인하지 않고 잠갔습니다.") != null)
	await wait(1.2)
	await tap_text("확인하지 않고 잠갔습니다.")
	await until("the finder can answer the final roll call", func() -> bool: return find_label(phone.paper, "여기 있습니다") != null, 40)
	await wait(1.2)
	await tap_text("여기 있습니다")
	await until("morning ending", func() -> bool: return phone.ending.visible, 40)
	check("the original log is signed and everybody is confirmed",
		phone.run.duty_log_signed and phone.run.final_roll_call and phone.run.completion_reopened)
	await wait(5.0)
	await snap("dorm_police_morning")
	events = PackedStringArray(Array(events).filter(func(event: String) -> bool: return event != "stall_hint:dorm:"))
	check_events("analytics follows case 4 once", [
		"prologue_skip:dorm:1", "call_done:dorm:accepted", "unlock_ok:dorm:", "reply_sent:dorm:mate",
		"evidence_sent:dorm:hall", "deduction:dorm:night_1",
		"evidence_sent:dorm:residence:access", "deduction:dorm:night_2",
		"evidence_sent:dorm:health:stairs", "deduction:dorm:night_3", "night_question:dorm:",
		"ending_chosen:dorm:dorm_keep", "morning_start:dorm:",
		"evidence_sent:dorm:cloud:facility_report", "deduction:dorm:morning_1", "evidence_sent:dorm:cam:dorm_duty_log", "deduction:dorm:morning_2",
		"case_complete:dorm:dorm_morning_police",
	])
	finished = true


## Case 5 from the taxi to the morning where the finder keeps the record and calls 112.
func _check_crack_search() -> void:
	var id := "br-1207-screen"
	var entry: Dictionary = CaseFile.current.pockets["browser"]["days"].back()["entries"][0]
	var source := JSON.stringify(entry)
	check("the repair search is dated before the taxi night and has no banned number",
		entry["id"] == id and entry["time"] == "23:18" and ["0240", "2240", "0402", "0922"].all(func(code: String) -> bool: return not source.contains(code)))
	phone.open_app("browser")
	await wait(0.7)
	await tap_text(entry["title"])
	await wait(0.5)
	check("the search opens in the browser without joining the evidence drawer",
		find_label(phone, entry["hits"][0][1]) != null and phone.run.evidence_item(id).is_empty()
		and not phone.run.pocket_read.has(id) and id not in CaseFile.current.pocket_entry_ids())


func taxi_crack() -> void:
	phone.run.call_handled = true
	var crack := phone._screen_crack
	check("only episode five installs visible glass damage", crack.visible and crack.enabled())
	for case: CaseFile in CaseShelf.cases().slice(0, 4):
		var other := ScreenCrackOverlay.mount(phone, case.device_visual, Rect2(0, 0, Ui.W, Ui.H))
		check(case.id + " has intact glass", not other.visible and not other.enabled())
		other.queue_free()
	var safe := Rect2(0.10, 0.08, 0.80, 0.76).grow(0.003)
	var legal := true
	for line: Array in ScreenCrackOverlay.CORNER_LINES:
		var previous: Vector2 = line[0]
		for point: Vector2 in line:
			var reach := Rect2(previous, Vector2.ZERO).expand(point).grow(0.001)
			legal = legal and not safe.intersects(reach) and point.x <= 0.20 and point.y >= 0.80
			previous = point
	var corner := phone.get_global_transform() * Vector2(Ui.W * 0.025, Ui.H * 0.94)
	var with_crack := TouchArea.chain_at(phone, corner)
	crack.hide()
	var without_crack := TouchArea.chain_at(phone, corner)
	crack.show()
	check("all crack segments stay away from reading and touch zones",
		legal and crack.mouse_filter == Control.MOUSE_FILTER_IGNORE and with_crack == without_crack)
	await _check_crack_search()
	check("bright apps keep the scratch subtle", crack.visual_mode == "bright_app" and is_equal_approx(crack._tint.y, 0.06))
	phone._hide_banner()
	await wait(0.3)
	await snap("bright_app")
	phone.lock_device()
	await wait(0.45)
	check("sleeping glass uses the off contrast", crack.visual_mode == "screen_off")
	phone.lock.wake()
	await wait(0.22)
	check("a real screen wake briefly catches the light", crack.visual_mode == "dark_screen" and crack._glint > 0.05)
	await wait(0.52)
	check("the glint settles back to the dark baseline", is_zero_approx(crack._glint) and is_equal_approx(crack._tint.y, 0.28))
	await snap("dark_glass")
	phone.unlock()
	phone.go_home()
	await wait(0.85)
	phone.open_driver()
	phone.driver_seat._log()
	await wait(0.65)
	check("the logbook is in front of the glass", phone.driver_seat.visible and not crack.visible
		and phone.driver_seat.get_index() > phone.hands.get_index())
	await snap("driver_log_no_glass")
	phone.driver_seat._match()
	await wait(0.6)
	var match_glass := phone.driver_seat.find_child("ScreenCrackOverlay", true, false) as ScreenCrackOverlay
	check("light matching owns a glass layer above its controls", match_glass != null and match_glass.visible and not crack.visible)
	var alignment: TaxiLightMatch = phone.driver_seat.find_children("*", "", true, false).filter(
		func(node: Node) -> bool: return node is TaxiLightMatch).back()
	alignment._scrub(3)
	alignment._scrub(4)
	await wait(0.2)
	check("a lit preview sends a brief reflection through the cracks", match_glass != null and match_glass._glint > 0.05)
	phone.driver_seat.hide()
	phone.paper.lay({"title": "기사석", "office": "운행일지"})
	await wait(0.36)
	check("the paper and ending UI are outside the glass layer", not crack.visible
		and phone.paper.get_index() > phone.hands.get_index() and phone.ending.get_index() > phone.hands.get_index())
	finished = true


func taxi_lights() -> void:
	phone.run.call_handled = true
	phone.open_app("voicemail")
	await wait(0.8)
	await tap_text("재생")
	await until("the night playback finishes", func() -> bool: return phone.run.voicemail_heard, 20)
	check("night playback does not expose the clear ending",
		phone.run.evidence_item("c5_ev_voicemail_clear").is_empty() and phone.run.evidence_item("c5_ev_voicemail_night").get("body", "").contains("들리지 않음"))
	phone.run.driver_lines = ["합정", "우산 없음", "임지안", "임도경"]
	phone.run.report_made = true
	phone.run.arrived = true
	phone.director.progressed()
	await until("the night decision is available", func() -> bool: return phone.run.choice_offered)
	phone.open_app("messages", {"thread": "sister"})
	await wait(1.1)
	await tap_text("합정으로 돌아갈게요.")
	await send_it()
	await until("Ji-an returns to the taxi", func() -> bool: return find_label(phone.paper, "아직 덜 내려 드려서요.") != null)
	await wait(1.2)
	await tap_text("아직 덜 내려 드려서요.")
	await until("the ignition switch is offered", func() -> bool: return find_label(phone.paper, "시동 끄기") != null)
	await wait(1.2)
	await tap_text("시동 끄기")
	await until("the night ending reaches its card", func() -> bool: return phone.ending.visible, 50)
	check("the ignition stays off", phone.run.engine_off)
	await wait(4.5)
	await tap_text("아침까지 기다리기")
	await wait(3.0)
	phone.lock.ask_passcode({})
	await wait(0.8)
	phone.open_driver()
	await wait(0.6)
	await tap_text("뒷좌석")
	check("the engine reply waits for the first question", find_label(phone.driver_seat, "시동은 못 켜요.") == null)
	check("the insurance and home questions stay hidden until earned",
		find_label(phone.driver_seat, "9월에는 누가 운전했어요?") == null and find_label(phone.driver_seat, "왜 집까지 안 갔어요?") == null)
	await tap_text("이 열쇠는 뭐예요?")
	await tap_text("춥지 않아요?")
	await tap_text("시동은 못 켜요.")
	check("Jian answers the three questions in the selected order", phone.run.rear_seat_answers == ["key", "cold", "engine"])
	phone.driver_seat.hide()
	phone.open_app("settings", {"page": "screen_wake"})
	await wait(0.8)
	check("the original wake record keeps its source time", find_label(phone, "02:24") != null and phone.run.pocket_read.has("phone:wake"))
	await tap_text("기사석에서 실내 영상 보기")
	await wait(1.0)
	check("the original footage still shows the wrong date", find_label(phone, "2020년 1월 4일 21:05") != null)
	await tap_text("불빛 맞추기")
	await wait(0.8)
	check("an unmatched frame cannot be sent as evidence", phone.run.evidence_item("driver:aligned").is_empty())
	for _attempt in 3:
		await tap_text(GamePreferences.ui("case5Special.lightMatch.confirmButton"))
		await wait(0.2)
	var matcher: TaxiLightMatch = phone.driver_seat.pages.back().get_children().filter(func(node: Node) -> bool: return node is TaxiLightMatch)[0]
	check("three failed comparisons reveal numbered intervals", matcher._track.show_gaps and phone.run.cabin_attempts == 3)
	await tap_text(GamePreferences.ui("case5Special.lightMatch.stepForward1m"))
	check("the timeline moves one minute", phone.run.cabin_shift == -3)
	await reopen("while the taxi timelines are still unmatched")
	check("the rear-seat conversation survives reload", phone.run.rear_seat_answers == ["key", "cold", "engine"])
	check("the offset and hint attempts survive reload", phone.run.cabin_shift == -3 and phone.run.cabin_attempts == 3 and not phone.run.cabin_aligned)
	phone.open_app("settings", {"page": "screen_wake"})
	await wait(0.8)
	await tap_text("기사석에서 실내 영상 보기")
	await wait(0.9)
	await tap_text("불빛 맞추기")
	await wait(0.7)
	await swipe(Vector2(156, 534), Vector2(195, 534), 0.2)
	await wait(0.4)
	check("dragging the timeline moves the offset", phone.run.cabin_shift == 0)
	await tap_text(GamePreferences.ui("case5Special.lightMatch.confirmButton"))
	await wait(0.8)
	check("alignment reveals 02:24 and registers a submit-ready record",
		find_label(phone, "2026년 12월 23일 02:24") != null and not phone.run.evidence_item("driver:aligned").is_empty())
	await snap("taxi_aligned")
	await tap_text("남 형사 대화 열기")
	await wait(0.8)
	await tap_text("＋")
	await wait(0.6)
	var picker: Control = phone.cards["messages"].view.pages.back()
	var filter_pan: Pan = picker.get_children().filter(func(child: Node) -> bool: return child is Pan)[0]
	var chips := filter_pan.content.get_children().filter(func(child: Node) -> bool: return child.get_meta("record_filter", "") == "driver")
	check("the record picker offers a driver-seat filter", not chips.is_empty())
	if not chips.is_empty():
		await tap_node(chips[0])
		await wait(0.6)
		check("the driver-seat filter keeps the aligned clip and hides unrelated photos",
			find_label(phone, "맞춘 화면") != null and find_label(phone, "하린") == null)
	await tap_text(GamePreferences.ui("apps.names.messages"))
	await wait(0.5)
	await deduce("실내 블랙박스요.", "맞춘 화면")
	check("the detective accepts the calibrated clip", phone.run.inquiry_step == 1)
	phone.open_app("voicemail")
	await wait(0.8)
	await tap_text("소리 키워 다시 듣기")
	await until("the quiet replay finishes", func() -> bool: return phone.run.voicemail_clear, 20)
	check("the original time is kept and the quiet ending becomes evidence",
		phone.run.evidence_item("c5_ev_voicemail_clear").get("body", "").contains("하린아, 언니야. 문 열어."))
	await snap("taxi_voicemail")
	await deduce("임도경 씨요.", "하린의 음성 메시지 · 다시 듣기")
	check("the detective accepts the timed voicemail", phone.run.solved("morning"))
	await until("the final destination choice is available", func() -> bool: return phone.run.morning_asked)
	phone.open_app("messages", {"thread": "detective"})
	await wait(1.0)
	await tap_text("가시던 곳까지 갈게요.")
	await send_it()
	await until("the evidence inventory opens", func() -> bool: return find_label(phone.paper, "목록 확인") != null)
	await wait(1.3)
	var rows: Array = phone.run.scene_beats("taxi_morning_dark")[2][2]["rows"]
	check("the inventory distinguishes found from optional unread records", rows[0][1] == "확보" and rows[1][1] == "확보" and rows[3][1] == "미확인")
	await tap_text("목록 확인")
	await until("the scheduled message stops the departure", func() -> bool: return find_label(phone.paper, "출발") != null)
	check("the scheduled message arrives at eight with its original reservation date",
		phone.run.thread_by_id("harin")["messages"].any(func(entry: Dictionary) -> bool:
			return entry.get("scheduled", "").contains("12월 22일 23:10") and entry["time"] == "8:00"))
	await wait(1.3)
	await tap_text("출발")
	await until("Ji-an prepares to leave the phone", func() -> bool: return find_label(phone.paper, "또 두고 내리세요?") != null)
	await wait(1.3)
	await tap_text("또 두고 내리세요?")
	await until("the headlights can be held", func() -> bool: return find_label(phone, "전조등 켜 두기") != null, 35)
	var hold_at := Vector2(195, 742)
	press(hold_at)
	await wait(1.1)
	release(hold_at)
	var first_walk: float = phone.run.headlights_progress
	await wait(1.0)
	check("releasing the headlights pauses Ji-an before the door", first_walk > 0.0 and first_walk < 1.0 and is_equal_approx(first_walk, phone.run.headlights_progress))
	await reopen("after releasing the headlights")
	await until("the paused walk returns on reload", func() -> bool: return find_label(phone, "전조등 켜 두기") != null)
	check("the walking distance is saved", is_equal_approx(first_walk, phone.run.headlights_progress))
	press(hold_at)
	await wait(4.6)
	release(hold_at)
	await until("the detective calls after Ji-an enters", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("the final relationship can be stated", func() -> bool: return find_label(phone.paper, "방금 내린 손님입니다.") != null)
	await wait(1.2)
	await tap_text("방금 내린 손님입니다.")
	await until("the true ending is recorded", func() -> bool: return EndingRecord.seen().has("taxi_morning_dark"))
	check("insurance stays pending after the corrected driver is reported",
		phone.run.correction_received and phone.run.inbox().any(func(mail: Dictionary) -> bool: return mail["id"] == "insurance_correction" and mail["body"].contains("확인 중")))
	await wait(6.3)
	await tap_text("기록 하나가 더 있습니다")
	await until("the epilogue returns to Seongmisan-ro", func() -> bool: return find_label(phone.ending, "성미산로 12") != null)
	await snap("taxi_epilogue")
	finished = true


func taxi_night_endings() -> void:
	phone.run.call_handled = true
	phone.run.report_made = true
	phone.run.driver_lines = ["합정", "우산 없음", "임지안", "임도경"]
	phone.run.arrived = true
	phone.director.progressed()
	await until("the night choices are saved", func() -> bool: return phone.run.checkpoints.has("night"))
	phone.open_app("messages", {"thread": "sister"})
	await wait(0.9)
	await tap_text("언니분께 드릴게요.")
	await send_it()
	await until("the dashcam question is offered", func() -> bool: return find_label(phone.paper, "안 맞아요.") != null, 45)
	await wait(1.2)
	await tap_text("안 맞아요.")
	await until("the deletion ending is recorded", func() -> bool: return EndingRecord.seen().has("taxi_dokyeong"))
	check("the sister deletes the voicemail and recently deleted chat", phone.run.voicemail_erased and phone.run.restored_chat_erased)
	await load_game(func() -> void: phone._rewind("night"))
	await lived("지구대에 맡길게요.", "taxi_police", "")
	check("continuing to drive overwrites the recordings", phone.run.footage_overwritten and not phone.run.engine_off)
	finished = true


func taxi_morning_endings() -> void:
	phone.run.call_handled = true
	phone.run.ending_id = "taxi_keep"
	phone.run.engine_off = true
	phone.run.cabin_aligned = true
	phone.run.voicemail_clear = true
	phone.director._begin_morning()
	await wait(3.0)
	phone.lock.ask_passcode({})
	await wait(0.8)
	skip_inquiry("morning")
	phone.director.progressed()
	await until("the destination choices are saved", func() -> bool: return phone.run.checkpoints.has("morning"))
	phone.open_app("messages", {"thread": "detective"})
	await lived("제가 대신 말할게요.", "taxi_morning_dokyeong", "")
	check("the witness does not receive an insurance correction", not phone.run.correction_received)
	await tap_text(GamePreferences.ui("ending.openEndings"))
	var read_title: String = CaseFile.current.ending("taxi_morning_dokyeong")["title"]
	await tap_text(read_title)
	check("a seen ending can be read again from the board", find_label(phone.ending, GamePreferences.ui("ending.caseBoardButton")) != null
		and find_label(phone.ending, CaseFile.current.ending("taxi_morning_dokyeong")["body"]) != null)
	await tap_text(GamePreferences.ui("ending.caseBoardButton"))
	await tap_text("닫기")
	await tap_text(GamePreferences.ui("ending.rewindMorningCta"))
	await until("the ending shortcut asks before rewinding", func() -> bool: return find_label(phone.alert, "이 물음으로 돌아갈까요?") != null)
	await load_game(func() -> void: await tap_text("돌아가기"))
	await lived("집 앞까지 모실게요.", "taxi_morning_jian", "")
	check("the home branch cancels the transfer",
		phone.run.thread_by_id("ondam")["messages"].back()["text"] == "예약 이체가 취소되었습니다.")
	finished = true


func taxi_driver() -> void:
	check("the recovered phone starts unlocked and silent at 38 percent",
		not phone.locked and phone.sound.silent and StoryClock.battery == 38)
	var game := get_tree().current_scene
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var elapsed := StoryClock._accum
	var beats: int = phone.run.beats.size()
	await wait(2.0)
	check("backgrounding freezes the clock and pending calls", get_tree().paused and StoryClock._accum == elapsed and phone.run.beats.size() == beats)
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check("foregrounding restores normal processing", not get_tree().paused)
	await until("the first caller rings at the unlocked phone", func() -> bool: return phone.phone_call.visible)
	await tap_text(GamePreferences.ui("apps.phone.actions.decline"))
	await until("the follow-up contains the claimed umbrella", func() -> bool:
		return phone.run.thread_by_id("sister")["messages"].any(func(entry: Dictionary) -> bool: return entry["text"].contains("제 우산")))
	await swipe(Vector2(8, 412), Vector2(170, 410), 0.18)
	await wait(0.6)
	check("the edge swipe opens the driver's belongings without an app card", phone.driver_seat.visible and phone.front == "" and not phone.cards.has("driver"))
	await tap_text("블랙박스")
	await wait(0.7)
	check("only front footage and the interior recording status are available at night",
		find_label(phone, "전방 · 내린 손님") != null and find_label(phone, "●  실내 녹화 중") != null)
	await tap_text("기사석")
	await wait(0.5)
	await tap_text("운행일지")
	await wait(0.6)
	check("actual stop and umbrella are available from the driver's journal", not phone.run.evidence_item("driver:log").is_empty() and not phone.run.evidence_item("driver:umbrella").is_empty())
	await swipe(Vector2(208, 747), Vector2(208, 290), 0.28)
	await wait(0.8)
	await tap_text("손님은 어디에서 내렸나")
	await wait(0.6)
	await tap_text("망원동 골목")
	await wait(0.5)
	check("a wrong answer does not write a statement", phone.run.driver_lines.is_empty())
	await tap_text("다시 고르기")
	await tap_text("합정역 뒷길")
	await wait(0.6)
	await until("the evidence list opens", func() -> bool: return find_label(phone, "근거 붙이기") != null)
	await tap_text("기사석")
	await wait(0.4)
	check("the driver's record filter keeps the trip log", find_label(phone.driver_seat, "운행일지 12월 23일") != null)
	await tap_driver_row("운행일지 12월 23일")
	await tap_text("이 근거 붙이기")
	check("the confirmed statement is stored as the driver's own line",
		phone.run.driver_lines == ["손님은 합정역 뒷길에서 내렸다."])
	await reopen("after recording the first driver statement")
	check("the statement survives a save and reload", phone.run.driver_lines.size() == 1)
	phone.open_driver()
	await wait(0.5)
	await tap_text("운행일지")
	await wait(0.6)
	await prove_driver_line("전화한 사람은 내 차에 탔나", "타지 않았다", "우산 없음")
	phone.open_app("notes")
	await wait(0.7)
	await tap_text("내린 뒤에")
	await wait(0.7)
	await digits("0241")
	await wait(0.7)
	check("the phone's completion time doesn't open the note", not phone.run.note_opened)
	await digits("0240")
	await wait(0.7)
	check("the real stop time from the paper journal opens the note", phone.run.note_opened)
	phone.open_driver()
	await wait(0.5)
	await tap_text("운행일지")
	await wait(0.6)
	await prove_driver_line("내가 태운 손님은 누구였나", "임지안", "이 꼴로 가도 돼?")
	phone.open_app("mail")
	await wait(0.7)
	await tap_text("수리 접수증")
	await wait(0.7)
	phone.open_driver()
	await wait(0.6)
	await tap_text("운행일지")
	await wait(0.6)
	await prove_driver_line("나에게 문자하는 사람은 누구인가", "언니 임도경", "수리 접수증")
	check("all four statements are proven and the reply is unlocked",
		phone.run.driver_lines.size() == 4 and phone.run.open_replies("sister").any(func(reply: Dictionary) -> bool: return reply["label"] == "임도경 씨죠."))
	await until("the recorded witness must place the 402 report", func() -> bool: return find_label(phone.paper, "119에 연락하기") != null)
	check("the night choice waits for the player to report", not phone.run.choice_offered)
	await wait(1.2)
	await tap_text("119에 연락하기")
	await until("the story call records the address", func() -> bool: return phone.run.report_made, 45)
	StoryClock.skip_to([23, 3, 55])
	check("the battery reaches 31 percent without charging", StoryClock.battery == 31 and not StoryClock.charging())
	StoryClock.begin_morning()
	check("the morning battery is lower at the planned time", StoryClock.hour == 7 and StoryClock.minute == 10 and StoryClock.battery == 23)
	StoryClock.skip_to([23, 8, 0])
	check("the battery reaches the planned 21 percent", StoryClock.battery == 21)
	var taxi := CaseFile.current
	var records := str([taxi.notices(), taxi.threads(), taxi.calls(), taxi.photos(), taxi.hidden_photos(), taxi.deleted_photos(), taxi.notes(), taxi.places(), taxi.mails(), taxi.cloud_files(), taxi.pockets])
	check("the driver's actual stop time is absent from phone records",
		not ["0240", "02:40", "22:40", "2분 40초"].any(func(code: String) -> bool: return records.contains(code)))
	finished = true


func taxi() -> void:
	await taxi_driver()
	var taxi_case := CaseFile.current as TaxiCase
	check("Ji-an identifies Ha-rin's contact photo as Ha-rin",
		taxi_case.reaction("unknown", "face", phone.run, false)["answer"] == "그 사진은 하린이예요.")
	check("the detective acknowledges a forwarded item in his own voice",
		taxi_case.reaction("detective", "sister_capture", phone.run, false)["answer"] == "정하린 씨가 왜 원본을 안 줬는지는 알겠습니다.")
	for app in [["market", "필름 카메라 (바디+렌즈 일괄)"], ["delivery", "달 모양 전구 (건전지형)"],
			["transit", "연희동 소극장 → 망원역"], ["lighting", "「받는 사람 없음」 리허설"]]:
		phone.open_app(app[0])
		await wait(0.8)
		check("the life app opens its planned record: " + app[0], find_label(phone, app[1]) != null)
		await snap("taxi_life_" + app[0])
	await _check_taxi_market()
	phone.open_app("delivery")
	await wait(0.6)
	await tap_text("달 모양 전구 (건전지형)")
	check("the moon-lamp delivery detail shows its timeline", find_label(phone, "배송 완료 (문 앞 보관)") != null)
	phone.open_app("lighting")
	await wait(0.6)
	await tap_text("리허설 기록")
	check("the lighting timer shows the final rehearsal", find_label(phone, "「받는 사람 없음」 최종 리허설") != null)
	check("the three life apps stay out of the evidence picker",
		not phone.run.evidence().any(func(item: Dictionary) -> bool: return item["id"] in ["app:market", "app:delivery", "app:lighting"]))
	check("the phone log includes the failed 119 attempt",
		phone.run.calls.any(func(entry: Dictionary) -> bool: return entry["name"] == "119" and entry.get("long") == "연결 안 됨 · 0초"))


func prove_driver_line(question: String, choice: String, record: String) -> void:
	await tap_driver_row(question)
	await wait(0.7)
	await tap_text(choice)
	await wait(0.7)
	await tap_driver_row(record)
	await tap_text("이 근거 붙이기")


func tap_driver_row(text: String) -> void:
	var page: Control = phone.driver_seat.pages.back()
	var pan: Pan = page.get_children().filter(func(node: Node) -> bool: return node is Pan)[0]
	var labels: Array = pan.content.find_children("*", "Label", true, false).filter(func(node: Node) -> bool: return node.text == text)
	if labels.is_empty():
		check("driver seat row exists: " + text, false)
		return
	var label: Label = labels[0]
	var centre := phone.get_global_transform().affine_inverse() * label.get_global_transform() * (label.size * 0.5)
	pan.jump_to(pan.offset + centre.y - 390.0)
	await wait(0.45)
	await tap_text(text)


func say(tid: String, text: String) -> void:
	await tap_text(text)
	await send_it()
	await until("answered: " + text, func() -> bool: return phone.run.thread_by_id(tid)["messages"].back()["from"] == "them")
	await wait(0.8)
