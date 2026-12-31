extends Node

const KOREAN := "[가-힣ㄱ-ㅎㅏ-ㅣ]"
const MIGRATOR := "res://scripts/save_migrator_v1_to_v2.gd"
const LOCALES := ["res://data/locales/ui_ko.json", "res://data/locales/ui_ja.json"]
const EXTRA_PIN_VALUES := {"room": ["1802", "0522", "1102"], "taxi": ["2240", "0922"]}
const VARIANT_SUFFIXES := {
	"center_prompt_after_trap": ["_typo", "_clean"],
	"center_prompt_after_sendai": ["_typo", "_clean"],
	"center_prompt_after_refuse": ["_typo", "_clean"],
	"ending_night2_card_": ["trapped", "clean"],
	"center_reply_default": ["_pre_trap", "_post_trap"],
}
const LOST_JP_TRAVEL_SPOILERS := ["霞ケ関", "千代田線", "神田", "蔵前", "未乗車"]
const TYPO_FIELDS := {
	"addressee": {"mails.mail:buyer.body": ["すいません", "。。"]},
	"lost": {
		"variants.center_prompt_after_sendai_typo": ["。。"],
		"variants.center_prompt_after_refuse_typo": ["。。"],
		"variants.center_prompt_after_trap_typo": ["。。"],
		"variants.center_reply_kongi_pre_trap_typo": ["。。"],
	},
}

var _failures := 0
var _catalogues: Array[Dictionary] = []
var _sources := {}
var _case_sets := {}
var _tokens := RegEx.create_from_string("\\{\\{[a-zA-Z0-9_]+\\}\\}")


func _ready() -> void:
	_stage("[1/6] Runtime Korean dependencies", _scan_code)
	_stage("[2/6] Locale keys and tokens", _locale_keys)
	for edition in ["kr", "jp"]:
		_case_sets[edition] = [AddresseeCase.new(edition), LostCase.new(edition), RoomCase.new(edition), DormCase.new(edition), TaxiCase.new(edition)]
	_stage("[3/6] Flow and cue references; protected spelling", _case_references)
	_stage("[4/6] Imported assets and synthesized sounds", _assets)
	_stage("[5/6] Early clue exposure", _spoilers)
	_stage("[6/6] In-game choice layout", _choices)
	print("RELEASE DATA OK" if _failures == 0 else "RELEASE DATA BLOCKED (%d findings)" % _failures)
	get_tree().quit(int(_failures > 0))


func _stage(title: String, verify: Callable) -> void:
	print(title)
	var before := _failures
	verify.call()
	print("  %d findings" % (_failures - before))


func _fail(path: String, key: String, message: String, line := 0) -> void:
	_failures += 1
	if line == 0 and FileAccess.file_exists(path):
		var field := key.get_slice(".", key.get_slice_count(".") - 1)
		var source := FileAccess.get_file_as_string(path)
		var offset := source.find(JSON.stringify(field))
		line = source.left(offset).count("\n") + 1 if offset >= 0 else 1
	print("FAIL %s:%d [%s] %s" % [path.trim_prefix("res://"), maxi(1, line), key, message])


func _files(root: String, suffix: String) -> PackedStringArray:
	var out := PackedStringArray()
	for file in DirAccess.get_files_at(root):
		if file.ends_with(suffix):
			out.append(root.path_join(file))
	for dir in DirAccess.get_directories_at(root):
		out.append_array(_files(root.path_join(dir), suffix))
	return out


func _scan_code() -> void:
	var literal := ["\"[^\"\\n]*", "'[^'\\n]*"]
	var parts := PackedStringArray()
	for quote in literal:
		parts.append(quote + KOREAN + quote.substr(1) + quote.left(1))
	var text := "(?:" + "|".join(parts) + ")"
	var behavior := RegEx.create_from_string(
		"(?:==|!=|<=|>=|\\bin\\b)\\s*(?:\\[\\s*)?" + text
		+ "|" + text + "\\s*(?:==|!=|<=|>=|\\bin\\b)"
		+ "|\\.(?:replace|replacen|begins_with|ends_with|contains|find|split|trim_prefix|trim_suffix)\\(\\s*" + text
		+ "|^match\\s+" + text + "\\s*:")
	var arm := RegEx.create_from_string("^" + text + "\\s*(?:,|:)")
	if behavior.search('reply == "세 살"') == null or behavior.search('reply.replace("세 살", "4세")') == null or arm.search('"닫힘":') == null:
		_fail("res://tools/release_gate_check.gd", "scanner", "Korean literal test fixtures did not match")
	for path in _files("res://scripts", ".gd"):
		if path == MIGRATOR:
			continue
		var lines := FileAccess.get_file_as_string(path).split("\n")
		var matches_at: Array[int] = []
		for i in lines.size():
			var line := lines[i].strip_edges()
			if line.is_empty() or line.begins_with("#"):
				continue
			var depth := lines[i].length() - lines[i].strip_edges(true, false).length()
			while not matches_at.is_empty() and depth <= matches_at.back():
				matches_at.pop_back()
			var literal_arm: bool = not matches_at.is_empty() and depth == matches_at.back() + 1 and arm.search(line) != null
			if literal_arm or behavior.search(line):
				_fail(path, "runtime", line, i + 1)
			if line.begins_with("match "):
				matches_at.append(depth)


func _json(path: String) -> Dictionary:
	if _sources.has(path):
		return _sources[path]
	var parser := JSON.new()
	if not FileAccess.file_exists(path):
		_fail(path, "file", "required data file is missing")
	elif parser.parse(FileAccess.get_file_as_string(path)) != OK:
		_fail(path, "JSON", parser.get_error_message(), parser.get_error_line() + 1)
	elif parser.data is Dictionary:
		_sources[path] = parser.data
		return parser.data
	else:
		_fail(path, "JSON", "expected an object")
	_sources[path] = {}
	return {}


func _flatten(value: Dictionary, stem := "") -> Dictionary:
	var leaves := {}
	for key: String in value:
		var at := key if stem.is_empty() else stem + "." + key
		if value[key] is Dictionary:
			leaves.merge(_flatten(value[key], at))
		else:
			leaves[at] = value[key]
	return leaves


func _locale_keys() -> void:
	for path in LOCALES:
		var leaves := _flatten(_json(path))
		for key: String in leaves:
			if not leaves[key] is String or leaves[key].strip_edges().is_empty():
				_fail(path, key, "missing or blank translation")
		_catalogues.append(leaves)
	for i in 2:
		for key: String in _catalogues[i]:
			var other: Variant = _catalogues[1 - i].get(key)
			if other == null:
				_fail(LOCALES[1 - i], key, "missing leaf from the other locale")
			elif i == 0 and _token_list(_catalogues[0][key]) != _token_list(other):
				_fail(LOCALES[1], key, "template tokens differ from Korean")


func _token_list(value: Variant) -> Array:
	var tokens := _tokens.search_all(str(value)).map(func(hit: RegExMatch) -> String: return hit.get_string())
	tokens.sort()
	return tokens


func _case_path(case: CaseFile) -> String:
	return "res://scripts/cases/%s_case.gd" % case.id


func _case_references() -> void:
	for id: String in SoundCues.CUES:
		var cue := SoundCues.get_cue(id)
		for i in 2:
			if not _catalogues[i].has("soundCue." + id):
				_fail(LOCALES[i], "soundCue." + id, "cue has no subtitle")
		if cue["source_direction"] not in SoundCues.DIRECTIONS or cue["distance"] not in SoundCues.DISTANCES:
			_fail("res://scripts/audio/sound_cues.gd", id, "invalid direction or distance")
		if cue["hold_ms"] <= 0 or cue["fade_ms"] <= 0 or (cue["haptic"] != "" and not SoundCues.PATTERNS.has(cue["haptic"])):
			_fail("res://scripts/audio/sound_cues.gd", id, "invalid caption timing or haptic ID")
	for i in _case_sets["kr"].size():
		var kr: CaseFile = _case_sets["kr"][i]
		var jp: CaseFile = _case_sets["jp"][i]
		var story := "res://data/story/jp/%s.json" % jp.id
		var root := _json(story)
		var flow_path := "res://data/story/jp/%s_flow.json" % jp.id
		var flow := _json(flow_path) if FileAccess.file_exists(flow_path) else {}
		_check_typo_clues(story, jp.id, root)
		for case in [kr, jp]:
			CaseFile.current = case
			var thread_ids := {}
			for thread: Dictionary in case.threads():
				thread_ids[thread["id"]] = true
			var records := _record_ids(case)
			for phase: String in case.inquiry:
				var cluster: Dictionary = case.inquiry[phase]
				if not thread_ids.has(cluster.get("thread", "")):
					_fail(_case_path(case), phase + ".thread", "inquiry thread ID does not exist (%s)" % case.edition_id)
				for step: Dictionary in cluster.get("steps", []):
					for proof: String in step.get("proof", []):
						if not records.has(proof):
							_fail(_case_path(case), proof, "proof has no declared record (%s)" % case.edition_id)
			for ending: String in case.ending_ids():
				for beat: Array in case.scene(ending):
					if beat.size() >= 3 and beat[1] == "hear" and not SoundCues.CUES.has(beat[2]):
						_fail(_case_path(case), str(beat[2]), "ending sound has no cue")
			if case == jp:
				var variants: Dictionary = root.get("variants", {}).merged(flow.get("variants", {}), true)
				_graph(root, story, "", thread_ids, records, variants)
				_graph(flow, flow_path, "", thread_ids, records, variants)
				_literal_variants(case.id, story, variants)
		if _inquiry_ids(kr) != _inquiry_ids(jp):
			_fail(story, "inquiry", "stable question or choice IDs differ between editions")


func _inquiry_ids(case: CaseFile) -> Dictionary:
	var ids := {}
	for cluster: Dictionary in case.inquiry.values():
		for step: Dictionary in cluster.get("steps", []):
			if step.has("step_id"):
				var choices: Array = step["choices"].map(func(choice: Dictionary) -> String: return choice.get("choice_id", ""))
				choices.sort()
				ids[step["step_id"]] = choices
	return ids


func _record_ids(case: CaseFile) -> Dictionary:
	var ids := {"app:calls": true}
	for photos: Variant in [case.photos(), case.deleted_photos(), case.hidden_photos(), case.received_photos(), case.life, [case.morning_photo()]]:
		for photo: Dictionary in photos:
			if photo.has("id"):
				ids[photo["id"]] = true
	for section: Array in [["note:", case.notes()], ["mail:", case.mails() + [case.morning_mail()]], ["cloud:", case.cloud_files()], ["place:", case.places()], ["talk:", case.threads()]]:
		for item: Dictionary in section[1]:
			if item.has("id"):
				ids[section[0] + str(item["id"])] = true
	for key: String in case.pockets:
		ids["app:" + key] = true
	for key: String in case.pocket_entry_ids():
		ids[key] = true
	for scene_id: String in case.camera.get("records", []):
		ids[case.camera.get("record_ids", {}).get(scene_id, "cam:" + scene_id)] = true
	for id: String in case.camera.get("record_ids", {}).values():
		ids[id] = true
	if case.camera.has("dark"):
		ids["cam:" + str(case.camera.get("scene", ""))] = true
		ids["cam:" + str(case.camera["dark"].get("scene", ""))] = true
	var run := case.new_run()
	if run is RoomRun:
		# For this request the proof is the successful ring action (not a shareable record).
		if case.inquiry.get("night", {}).get("steps", []).any(func(step: Dictionary) -> bool: return RoomRun.LINKED_PHONE_PROOF in step["proof"]):
			ids[RoomRun.LINKED_PHONE_PROOF] = true
		run.blocked_messages_seen = true
		var bank := run.thread_by_id("ondam")
		if not bank.is_empty():
			bank["unread"] = false
		for record: Dictionary in run.evidence():
			ids[record["id"]] = true
	return ids


func _graph(node: Variant, path: String, key: String, chars: Dictionary, records: Dictionary, variants: Dictionary) -> void:
	if node is Array:
		for i in node.size():
			_graph(node[i], path, key + ".%d" % i, chars, records, variants)
	elif node is Dictionary:
		for field: String in node:
			var value: Variant = node[field]
			var at := field if key.is_empty() else key + "." + field
			var reference: Dictionary = {"character_id": chars, "characterId": chars, "evidenceId": records, "variant_key": variants, "variantKey": variants, "cue_id": SoundCues.CUES, "cueId": SoundCues.CUES}
			if field in reference and value is String and not reference[field].has(value):
				_fail(path, at, "unknown reference " + value)
			_graph(value, path, at, chars, records, variants)


func _literal_variants(case_id: String, story: String, variants: Dictionary) -> void:
	if case_id not in ["addressee", "lost"]:
		return
	var calls := RegEx.create_from_string('\\b(?:pilot_text|_text)\\("([a-z_][a-z0-9_]*)"\\s*([,+])')
	for part in ["case", "run", "story", "lines"]:
		var path := "res://scripts/cases/%s_%s.gd" % [case_id, part]
		if not FileAccess.file_exists(path):
			continue
		var lines := FileAccess.get_file_as_string(path).split("\n")
		for i in lines.size():
			for match_result in calls.search_all(lines[i]):
				var key := match_result.get_string(1)
				var suffixes: Array = [""] if match_result.get_string(2) == "," else VARIANT_SUFFIXES.get(key, [])
				if suffixes.is_empty():
					_fail(path, key, "define the possible keys of this dynamic variant", i + 1)
				for suffix: String in suffixes:
					if not variants.has(key + suffix):
						_fail(path, key + suffix, "variant missing from " + story.trim_prefix("res://"), i + 1)


func _check_typo_clues(path: String, case_id: String, root: Dictionary) -> void:
	var declared := {}
	var leaves := _flatten(root)
	for item: Dictionary in root.get("typoClues", []):
		if item.get("allow_typo_clue") == true:
			declared[item["field"]] = item["required"]
	var expected: Dictionary = TYPO_FIELDS.get(case_id, {})
	if declared != expected:
		_fail(path, "typoClues", "intentional typo allowlist differs from the known clue fields")
	for field: String in expected:
		for marker: String in expected[field]:
			if not str(leaves.get(field, "")).contains(marker):
				_fail(path, field, "intentional spelling changed: " + marker)


func _assets() -> void:
	var sound := PhoneSound.new()
	add_child(sound)
	for id: String in SoundCues.CUES:
		if sound._stream(SoundCues.get_cue(id)["sound_id"]).get_length() <= 0.021:
			_fail("res://scripts/phone_sound.gd", id, "cue has no synthesized sound")
	for edition: String in _case_sets:
		for case: CaseFile in _case_sets[edition]:
			CaseFile.current = case
			for id: String in case.air:
				if not id.is_empty() and sound._stream(id).get_length() <= 0.021:
					_fail(_case_path(case), id, "ambient sound is missing")
			var music: Dictionary = case.pockets.get("music", {})
			for title: String in music.get("songs", {}):
				if MusicApp.path_of(music, title).is_empty():
					_fail(_case_path(case), music["songs"][title], "music track is missing: %s (%s)" % [title, edition])
			for id: String in [case.wallpaper, case.home_wallpaper]:
				_check_photo(case, _case_path(case), id, id)
			for id: String in case.photo_assets.values():
				_check_photo(case, _case_path(case), id, id)
			for section: Variant in [case.prologue, case.photos(), case.life, case.people, case.deleted_photos(), case.hidden_photos(), case.received_photos(), case.camera, case.pockets, case.plate, case.morning_photo()]:
				_asset_tree(section, case, _case_path(case))
			for ending: String in case.ending_ids():
				_asset_tree(case.ending(ending), case, _case_path(case))
			for path in ["res://data/story/%s/%s.json", "res://data/story/%s/%s_flow.json", "res://data/lifestyle/%s/%s.json"]:
				var file: String = path % [edition, case.id]
				if FileAccess.file_exists(file):
					_asset_tree(_json(file), case, file)
	for path in _files("res://data", "assets.json"):
		_asset_tree(_json(path), null, path)
	sound.queue_free()


func _asset_tree(node: Variant, case: CaseFile, path: String, key := "") -> void:
	if node is Array:
		for child: Variant in node:
			_asset_tree(child, case, path, key)
	elif node is Dictionary:
		for field: String in node:
			var value: Variant = node[field]
			if value is String and field in ["scene", "image", "photo", "asset", "audio", "stream"] and not value.is_empty():
				if value.begins_with("res://"):
					if not ResourceLoader.exists(value):
						_fail(path, field, "asset missing: " + value)
				elif field in ["scene", "image"] or key == "assets":
					_check_photo(case, path, field, value)
			elif key == "assets" and value is String:
				_check_photo(case, path, field, value)
			_asset_tree(value, case, path, field)


func _check_photo(case: CaseFile, path: String, key: String, id: String) -> void:
	var asset := PhotoScene.asset_path(id, case)
	if not asset.is_empty() and not ResourceLoader.exists(asset, "Texture2D"):
		_fail(path, key, "image missing: " + asset)


func _spoilers() -> void:
	for edition: String in _case_sets:
		for case: CaseFile in _case_sets[edition]:
			CaseFile.current = case
			var pins: Array = [case.passcode, case.mail_passcode, case.album_passcode, case.note_passcode, case.cloud_passcode]
			pins.append_array(EXTRA_PIN_VALUES.get(case.id, []))
			pins = pins.filter(func(pin: String) -> bool: return pin.length() == 4 and pin.is_valid_int())
			var path := _case_path(case)
			for section: Array in [["prologue", case.prologue], ["notices", case.notices()], ["pockets", case.pockets]]:
				_exposure(section[1], path, section[0], pins)
			var folder := "jp/" if edition == "jp" else ""
			var lifestyle := "res://data/lifestyle/%s%s.json" % [folder, case.id]
			if FileAccess.file_exists(lifestyle):
				_exposure(_json(lifestyle), lifestyle, "lifestyle", pins)
			if edition == "jp" and case.id == "lost":
				_exposure(_json(lifestyle)["lifestyleApps"]["transit"], lifestyle, "transit", LOST_JP_TRAVEL_SPOILERS)


func _exposure(node: Variant, path: String, key: String, forbidden: Array) -> void:
	if node is Array:
		for i in node.size():
			_exposure(node[i], path, "%s.%d" % [key, i], forbidden)
	elif node is Dictionary:
		for field: String in node:
			if field in ["id", "scene", "evidenceId", "asset", "image", "time_minutes", "minutes", "on_minutes", "off_minutes", "records"]:
				continue
			_exposure(node[field], path, key + "." + field, forbidden)
	elif node is String:
		for word: String in forbidden:
			var found := RegEx.create_from_string("(?<![0-9])" + word + "(?![0-9])").search(node) if word.is_valid_int() else null
			if found != null or (not word.is_valid_int() and node.contains(word)):
				_fail(path, key, "early clue exposure: " + word)


func _choices() -> void:
	for edition: String in _case_sets:
		GamePreferences.language = "ja" if edition == "jp" else "ko"
		for case: CaseFile in _case_sets[edition]:
			CaseFile.current = case
			for cluster: Dictionary in case.inquiry.values():
				for step: Dictionary in cluster["steps"]:
					for opt: Dictionary in step["choices"]:
						_choice_width(case, opt, Ui.W - 52, 16, 400)
			for cluster: Dictionary in case.moments.values():
				for opt: Variant in cluster.get("replies", []):
					if opt is Dictionary and opt.has("label"):
						_choice_width(case, opt, Ui.W - 156, 18, 600)


func _choice_width(case: CaseFile, opt: Dictionary, width: float, points: int, weight: int) -> void:
	var paragraph := TextParagraph.new()
	paragraph.add_string(opt["label"], Ui.font(weight), points)
	paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	paragraph.width = width
	if paragraph.get_line_count() > 2:
		_fail(_case_path(case), str(opt.get("choice_id", opt["label"])), "choice wraps past two lines (%s)" % case.edition_id)
