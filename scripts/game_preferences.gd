class_name GamePreferences
extends RefCounted

const FILE := "preferences.cfg"
const LANGUAGES := ["ko", "ja"]
const EDITIONS := ["kr", "jp"]
const JA := {
	"수신인": "受取人",
	"설정": "設定",
	"언어": "言語",
	"소리 및 진동": "サウンドと振動",
	"전체 음량": "全体音量",
	"진동": "振動",
	"켜짐": "オン",
	"꺼짐": "オフ",
	"구매 및 개인정보": "購入とプライバシー",
	"구입 항목 복원": "購入を復元",
	"광고 개인정보 설정": "広告のプライバシー設定",
	"닫기": "閉じる",
	"폰마다 장르와 다루는 내용이 다릅니다.": "端末ごとにジャンルや扱う題材が異なります。",
	"다음 폰은 아직 도착하지 않았습니다.": "次の端末はまだ届いていません。",
	"받는 사람 다시 보기": "「受取人」をもう一度見る",
	"받는 사람": "受取人",
	"사건 목록": "事件一覧",
	"Google Analytics로 이용 통계를 수집합니다.": "Google Analyticsで利用状況を収集します。",
	"무료": "無料",
	"구매함": "購入済み",
	"새 사건": "新しい事件",
	"결말 %d/%d": "結末 %d/%d",
	"밤의 추리 %d/%d": "夜の推理 %d/%d",
	"밤의 마지막 답": "夜の最後の選択",
	"폰을 살펴보는 중": "端末を調査中",
	"읽지 않은 편지 1통": "未読の手紙1通",
	"새 문자": "新着メッセージ",
	"문자": "メッセージ",
	"해금": "ロック解除",
	"이어하기": "続きから",
	"폰 열기": "端末を開く",
	"인물": "人物",
	"인물 정리": "人物一覧",
	"다음 폰": "次の端末",
	"불을 끄지 마세요": "明かりを消さないで",
	"콩이 나이를 물어보세요": "コンイの年齢を聞いてください",
	"아직 방에 계세요": "まだお部屋にいらっしゃいます",
	"점호는 끝났습니다": "点呼は終わりました",
	"방금 내린 손님입니다": "今降りた客です",
	"유실물": "忘れ物",
	"모순 추리": "矛盾を解く推理", "입문": "入門", "침입": "侵入", "정체": "正体",
	"사칭 추리": "なりすまし推理", "보통": "標準", "스토킹": "ストーカー", "가면": "仮面",
	"심리 누아르": "心理ノワール", "불륜": "不倫", "호텔": "ホテル",
	"폐쇄 공간": "閉ざされた空間", "실종": "失踪", "대리 점호": "代理点呼",
	"범죄 드라마": "犯罪ドラマ", "어려움": "上級", "사고": "事故", "은폐": "隠蔽",
	"이사 온 지 열흘째 밤, 문 앞에 남의 폰이 놓여 있습니다. 긴급 연락처에는 당신의 집 주소가 적혀 있습니다.": "引っ越して十日目の夜、玄関前に他人のスマホが置かれていました。緊急連絡先にはあなたの住所が登録されています。",
	"막차 좌석에 켜진 폰 하나가 남았습니다. 남편과 언니와 상담소가 번갈아 이 폰을 달라고 합니다.": "終電の座席に電源の入ったスマホが残っていました。夫、姉、相談所が代わる代わる引き渡しを求めてきます。",
	"당신은 호텔 야간 프런트입니다. 저녁에 퇴실한 손님의 폰이 다시 놓여 있고, 아내라는 사람이 열어 보지 말라고 합니다.": "あなたはホテルの夜間フロント係です。夕方にチェックアウトした客のスマホが置かれ、妻を名乗る人物は開かないよう求めます。",
	"당신은 생활관 야간 당직입니다. 점호가 끝난 뒤 주방에 남은 폰을 두고, 룸메이트와 보호자가 서로 다른 말을 합니다.": "あなたは学生寮の夜間当直です。点呼後に台所で見つかったスマホをめぐり、同室者と保護者は違う話をします。",
	"당신은 야간 택시 기사입니다. 합정에서 내린 손님의 폰이 뒷좌석에 남아 있고, 하린이라는 사람이 그 폰을 가져다 달라고 합니다.": "あなたは夜勤のタクシー運転手です。合井で降りた客のスマホが後部座席に残り、ハリンと名乗る人物が届けてほしいと言います。",
	"주거 침입과 몰래 설치된 카메라를 다룹니다.": "住居侵入や隠しカメラを扱います。",
	"스토킹 피해를 다룹니다.": "ストーカー被害を扱います。",
	"불륜과 사칭을 다룹니다.": "不倫となりすましを扱います。",
	"조난과 구조를 다룹니다.": "遭難と救助を扱います。",
	"사고와 은폐를 다룹니다.": "事故と隠蔽を扱います。",
	"힌트를 볼 때는 광고가 나옵니다.": "ヒントを見る際に広告が表示されます。",
	"이 사건은 한 번 열면 이 기기에서 계속 플레이할 수 있습니다.": "この事件を開くと、この端末で引き続き遊べます。",
	"이 사건 열기 · %s": "この事件を開く · %s",
	"남은 사건 모두 열기 · %s": "残りの事件をすべて開く · %s",
	"네 사건 모두 열기 · %s": "4つの事件をすべて開く · %s",
	"「%s」만 열기 · %s": "「%s」のみ開く · %s",
	"테스트 빌드에서는 결제 없이 열립니다.": "テストビルドでは購入せずに開けます。",
	"구입 항목을 복원하지 못했습니다.": "購入を復元できませんでした。",
	"이 기기에 저장된 구입을 확인했습니다.": "この端末の購入情報を確認しました。",
	"복원할 구입이 없습니다.": "復元できる購入はありません。",
	"결제는 아이폰 앱에서 할 수 있습니다.": "購入はiPhoneアプリで行えます。",
	"구입 항목을 복원했습니다.": "購入を復元しました。",
}

static var language := "ko"
static var edition := "kr"
static var volume := 100
static var vibration := true
static var sound_enabled := true
static var subtitles := true
static var large_subtitles := false
static var reduced_haptics := false
static var reduced_motion := false
static var _ui_catalogs: Dictionary = {}


static func load_from_disk() -> void:
	var config := ConfigFile.new()
	config.load(AutoSave.folder + FILE)
	var selected := str(config.get_value("game", "language", "ko"))
	language = selected if selected in LANGUAGES else "ko"
	var city := str(config.get_value("game", "edition", "kr"))
	edition = city if city in EDITIONS else "kr"
	volume = clampi(int(config.get_value("game", "volume", 100)), 0, 100)
	vibration = bool(config.get_value("game", "vibration", true))
	sound_enabled = bool(config.get_value("game", "sound", true))
	subtitles = bool(config.get_value("game", "subtitles", true))
	large_subtitles = bool(config.get_value("game", "large_subtitles", false))
	reduced_haptics = bool(config.get_value("game", "reduced_haptics", false))
	reduced_motion = bool(config.get_value("game", "reduced_motion", false))
	TranslationServer.set_locale(language)
	_set_audio()


static func save() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "language", language)
	config.set_value("game", "edition", edition)
	config.set_value("game", "volume", volume)
	config.set_value("game", "vibration", vibration)
	config.set_value("game", "sound", sound_enabled)
	config.set_value("game", "subtitles", subtitles)
	config.set_value("game", "large_subtitles", large_subtitles)
	config.set_value("game", "reduced_haptics", reduced_haptics)
	config.set_value("game", "reduced_motion", reduced_motion)
	AutoSave.store(AutoSave.folder + FILE, config.encode_to_text().to_utf8_buffer())


static func set_language(selected: String) -> void:
	if selected not in LANGUAGES or selected == language:
		return
	language = selected
	TranslationServer.set_locale(language)
	save()


static func set_volume(value: int) -> void:
	volume = clampi(value, 0, 100)
	_set_audio()


static func set_edition(selected: String) -> void:
	if selected in EDITIONS and selected != edition:
		edition = selected
		save()


static func set_sound(on: bool) -> void:
	sound_enabled = on
	_set_audio()
	save()


static func _set_audio() -> void:
	var master := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(master, linear_to_db(maxf(volume / 100.0, 0.001)))
	AudioServer.set_bus_mute(master, volume == 0 or not sound_enabled)


static func vibrate(duration: int, strength := 1.0) -> void:
	if vibration:
		Input.vibrate_handheld(maxi(8, roundi(duration * 0.55)) if reduced_haptics else duration,
			strength * (0.55 if reduced_haptics else 1.0))


static func text(korean: String) -> String:
	return JA.get(korean, korean) if language == "ja" else korean


static func ui(key: String, fields := {}, fallback := "", locale := "") -> String:
	var selected := language if locale.is_empty() else locale
	var value := _ui_value(selected, key)
	if value.is_empty() and fallback.is_empty() and OS.is_debug_build():
		push_warning("Missing UI text [%s] %s" % [selected, key])
	if value.is_empty() and selected != "ko":
		value = _ui_value("ko", key)
	if value.is_empty():
		value = fallback
	return value.format(fields, "{{_}}") if not fields.is_empty() else value


static func format_date_parts(parts: Dictionary, style := "dateMonthDay", locale := "") -> String:
	var weekday_id := str(parts.get("weekday_id", ""))
	var fields := {"year": int(parts.get("year", 2026)), "month": int(parts["month"]), "day": int(parts["day"]),
		"weekday_short": "", "weekday_long": ""}
	if weekday_id in StoryClock.WEEKDAY_IDS:
		fields["weekday_short"] = ui("format.weekdaysShort." + weekday_id, {}, "", locale)
		fields["weekday_long"] = ui("format.weekdaysLong." + weekday_id, {}, "", locale)
	return ui("format." + style, fields, "", locale)


static func format_time_24h(minutes: int) -> String:
	return ui("format.time24h", {"hh": "%02d" % (minutes / 60), "mm": "%02d" % (minutes % 60)})


static func format_currency(amount: int, code := "KRW", negative := false, signed := false) -> String:
	var digits := str(absi(amount))
	var grouped := ""
	while digits.length() > 3:
		grouped = "," + digits.right(3) + grouped
		digits = digits.left(-3)
	var unit := "yen" if code == "JPY" else "won"
	var debit := negative or amount < 0
	var sign := "+" if signed and not debit else ""
	return ui("format." + unit + ("Negative" if debit else ""), {"amount": sign + digits + grouped})


static func _ui_value(locale: String, key: String) -> String:
	if locale not in LANGUAGES:
		return ""
	if not _ui_catalogs.has(locale):
		var file := FileAccess.open("res://data/locales/ui_%s.json" % locale, FileAccess.READ)
		var catalog: Variant = JSON.parse_string(file.get_as_text()) if file != null else null
		if not (catalog is Dictionary and catalog.get("localeId") == locale):
			push_error("Could not load the UI catalogue for %s" % locale)
			catalog = {}
		_ui_catalogs[locale] = catalog
	var node: Variant = _ui_catalogs[locale]
	for part in key.split("."):
		if not node is Dictionary:
			return ""
		node = node.get(part)
	return node if node is String else ""
