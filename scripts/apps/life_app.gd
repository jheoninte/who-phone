class_name LifeApp
extends ExtraApp
## The owner's delivery, transit, second-hand market and door at home, each with entries that open.
## A pocket without "days" or "items" falls back to the plain list. Rows marked "morning" arrive only after the night.

const GOLD := Color("c79a45")
const MARKET_ACCENT := Color("19634f")
const MARKET_PAPER := Color("f2f5f3")
const MARKET_MUTED := Color("586761")
var _pocket := {}
var _market_filter := "all"


func build() -> void:
	_pocket = CaseFile.current.pockets.get(kind, {})
	if kind == "market" and _pocket.has("wishlist"):
		var tab := ["listings", "chats", "profile"].find(_pocket["defaultTab"])
		push(_market_page(maxi(tab, 0)))
		return
	if _pocket.has("defaultTab") and kind in ["delivery", "lighting"]:
		var second: String = {"delivery": "addresses", "lighting": "logs"}[kind]
		push(_mini_page(1 if _pocket["defaultTab"] == second else 0))
		return
	if kind == "transit" and _pocket.has("rides"):
		var tab := ["history", "tickets", "favorites"].find(_pocket.get("defaultTab", "history"))
		push(_transit_page(maxi(tab, 0)))
		return
	if os.run is TaxiRun and kind in ["market", "delivery", "transit"]:
		os.director.pocket_seen(kind)
		_list(_pocket)
		return
	if not _pocket.has("days") and not _pocket.has("items") and not _pocket.has("log"):
		super.build()
		return
	os.director.pocket_seen(kind)
	match kind:
		"delivery":
			if _pocket.has("account"):
				push(_delivery_page(0))
			else:
				_orders()
		"transit":
			_rides()
		"market":
			_shop()
		"home":
			_house()


## [day, entries] pairs that may be shown now.
func _days() -> Array:
	return _pocket["days"].map(func(day: Dictionary) -> Dictionary:
		return day.merged({"entries": day["entries"].filter(func(entry: Dictionary) -> bool: return not entry.get("morning", false) or os.run.morning)}, true)
	).filter(func(day: Dictionary) -> bool: return not day["entries"].is_empty() or day.has("empty"))


func _opened(entry: Dictionary) -> void:
	var id: String = entry.get("evidence", {}).get("evidenceId", entry.get("id", ""))
	if not id.is_empty():
		os.director.pocket_seen(id)


static func won(amount: int, signed := false, currency_code := "KRW") -> String:
	return GamePreferences.format_currency(amount, currency_code, false, signed)


func _money(amount: int) -> String:
	return won(amount, false, _pocket.get("currencyCode", "KRW"))


func _locale() -> String:
	return _pocket.get("locale_id", "")


static func display_date(date: Dictionary, include_weekday := true, locale_id := "") -> String:
	var style := "dateWithLongWeekday" if include_weekday and date.get("weekday_id", "") in StoryClock.WEEKDAY_IDS else "dateMonthDay"
	return GamePreferences.format_date_parts(date, style, locale_id)


static func display_time(minutes: int) -> String:
	return GamePreferences.format_time_24h(minutes)


static func display_date_time(stamp: Dictionary, include_weekday := true, locale_id := "") -> String:
	return TranslationServer.translate("%s %s", "lifestyle date and time") % [display_date(stamp["date_parts"], include_weekday, locale_id), display_time(stamp["minutes"])]


static func display_dated_time(stamp: Dictionary) -> String:
	var date: Dictionary = stamp["date_parts"]
	return TranslationServer.translate("%04d-%02d-%02d %s", "lifestyle timestamp with year") % [date["year"], date["month"], date["day"], display_time(stamp["minutes"])]


func _finish(made: Dictionary, y: float) -> void:
	made["pan"].set_extent(maxf(y + 44.0, Ui.H + 1.0))
	push(made["page"])


## A white card of tappable rows: tile or none, title, sub, and something on the right.
func _card(content: Control, y: float, rows: Array) -> float:
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, rows.size() * 66.0), Color.WHITE, 14)
	for i in rows.size():
		var row: Dictionary = rows[i]
		var node := Ui.touch(card, Rect2(0, i * 66.0, card.size.x, 66), row.get("action", Callable()), TouchArea.Feedback.SHADE)
		var x := 16.0
		if row.has("tile"):
			_tile(node, Rect2(12, 11, 44, 44), row["tile"])
			x = 68.0
		var side := str(row.get("side", ""))
		var wide := Ui.measure(side, 16, 600).x + 4.0
		Ui.label(node, str(row["title"]), Rect2(x, 11, card.size.x - x - wide - 24, 24), 16, Ui.INK, 600)
		Ui.label(node, str(row["sub"]), Rect2(x, 35, card.size.x - x - 16, 20), 13, Ui.GRAY)
		Ui.label(node, side, Rect2(card.size.x - wide - 14, 11, wide, 24), 16, row.get("tone", Ui.INK), 600, HORIZONTAL_ALIGNMENT_RIGHT)
		if i > 0:
			Ui.panel(card, Rect2(x, i * 66.0, card.size.x - x, 0.7), Ui.LINE)
	return y + card.size.y


func _heading(content: Control, y: float, text: String) -> float:
	Ui.label(content, text, Rect2(24, y, Ui.W - 48, 20), 13, Ui.GRAY, 600)
	return y + 26.0


func _note(content: Control, y: float, text: String) -> float:
	return y + Ui.para(content, text, Vector2(28, y), Ui.W - 56, 13, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER, 2).size.y


## A small brass plate with a word on it, a photo from the case, or a coloured letter.
func _tile(parent: Node, rect: Rect2, tile: Array) -> void:
	match str(tile[0]):
		"plate":
			var plate := Ui.panel(parent, rect, GOLD, rect.size.y * 0.14)
			Ui.panel(plate, Rect2(2, 2, rect.size.x - 4, rect.size.y - 4), Color("d9b266"), rect.size.y * 0.1)
			Ui.label(plate, str(tile[1]), Rect2(0, 0, rect.size.x, rect.size.y), int(minf(rect.size.y * 0.36, rect.size.x * 0.27)), Color("4b3512"), 700, HORIZONTAL_ALIGNMENT_CENTER)
		"scene":
			PhotoScene.make(parent, str(tile[1]), rect).radius = 10.0
		"icon":
			var chip := Ui.panel(parent, rect, Color(str(tile[2])), rect.size.y * 0.2)
			var half := minf(rect.size.y, rect.size.x) * 0.26
			Ui.symbol(chip, str(tile[1]), Rect2(rect.size * 0.5 - Vector2.ONE * half, Vector2.ONE * half * 2.0))
		_:
			var chip := Ui.panel(parent, rect, Color(str(tile[2])), rect.size.y * 0.5)
			Ui.label(chip, str(tile[1]), Rect2(Vector2.ZERO, rect.size), int(rect.size.y * 0.42), Color.WHITE, 700, HORIZONTAL_ALIGNMENT_CENTER)


## Label and value lines inside one white card.
func _facts(content: Control, y: float, lines: Array, head := 96.0) -> float:
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 20), Color.WHITE, 14)
	var top := 14.0
	for line: Array in lines:
		var label := Ui.para(card, tr(str(line[0])), Vector2(16, top), head, 14, Ui.GRAY)
		var value := Ui.para(card, str(line[1]), Vector2(20 + head, top), card.size.x - 36 - head, 15, Ui.INK, 500, HORIZONTAL_ALIGNMENT_RIGHT, 2)
		top += maxf(maxf(label.size.y, value.size.y), 22.0) + 10.0
	card.size.y = top + 4.0
	return y + card.size.y


## Something a person wrote: a memo, a request or a review.
func _words(content: Control, y: float, head: String, text: String, color := Color.WHITE) -> float:
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 20), color, 14)
	Ui.label(card, head, Rect2(16, 12, card.size.x - 32, 20), 13, Ui.GRAY, 600)
	card.size.y = 38.0 + Ui.para(card, text, Vector2(16, 38), card.size.x - 32, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 4).size.y + 16.0
	return y + card.size.y


func _mini_page(tab: int) -> TouchArea:
	var tabs: Array = {"delivery": [GamePreferences.ui("apps.lifeCommon.tabParcel"), GamePreferences.ui("apps.lifeCommon.tabAddresses")],
		"lighting": [GamePreferences.ui("apps.lifeCommon.tabLightingCues"), GamePreferences.ui("apps.lifeCommon.tabLightingLogs")]}[kind]
	var accent := Color("665084")
	var has_stage := kind == "lighting" and tab == 0
	var made: Dictionary
	if has_stage:
		var node := page(Color("f5f2f8"))
		Ui.label(node, _pocket["appName"], Rect2(16, 54, Ui.W - 32, 36), 25, Ui.INK, 700)
		made = {"page": node, "pan": Pan.make(node, Rect2(0, 224, Ui.W, Ui.H - 224))}
	else:
		made = list_page(_pocket["appName"], "", Color("f5f2f8"), accent)
	var pan: Pan = made["pan"]
	pan.size.y -= 72.0
	var content := pan.content
	var y := 9.0 if has_stage else 154.0
	match kind:
		"delivery":
			if tab == 0:
				for parcel in _pocket["shipments"]:
					y = _mini_row(content, y, parcel["itemName"], "%s · %s" % [parcel["statusLabel"], parcel["deliveredAt"]],
						parcel["dropLocation"], _parcel.bind(parcel))
				y = _mini_action(content, y, GamePreferences.ui("apps.lifeCommon.addTracking"), "addTracking")
			else:
				for address in _pocket["addresses"]:
					y = _mini_row(content, y, address["label"], address["detail"])
				y = _mini_action(content, y, GamePreferences.ui("apps.lifeCommon.editAddress"), "editAddress")
		"lighting":
			if tab == 0:
				var show: Dictionary = _pocket["activeShow"]
				y = _mini_row(content, y, show["title"], "%s · %s" % [show["updatedDate"], show["summaryBadge"]],
					GamePreferences.ui("apps.lifeCommon.consoleOn") if show["consoleStatus"] == "connected" else GamePreferences.ui("apps.lifeCommon.consoleOff"))
				y = _mini_action(content, y, GamePreferences.ui("apps.lifeCommon.startConsole"), "startConsole")
				var stage := Ui.panel(made["page"], Rect2(16, 96, Ui.W - 32, 121), Color("25232d"), 14)
				var lamp := ColorRect.new()
				lamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
				stage.add_child(lamp)
				lamp.position = Vector2(14, 35)
				lamp.size = Vector2(stage.size.x - 28, 53)
				lamp.color = Color("161720")
				var live_cue := Ui.label(stage, GamePreferences.ui("apps.polish.cuePreview"), Rect2(14, 6, stage.size.x - 28, 25), 14, Color.WHITE, 700)
				Ui.label(stage, GamePreferences.ui("apps.polish.previewOnly"), Rect2(14, 92, stage.size.x - 28, 22), 12, Color("b9bfcc"))
				for cue in _pocket["cues"]:
					var timing: String = cue["detail"] if cue.has("detail") else (
						GamePreferences.ui("apps.lifeCommon.cueTransition", {"interval": cue["intervalFromPrev"], "seconds": int(cue["fadeSeconds"])}))
					y = _mini_row(content, y, "%s · %s" % [cue["cueNumber"], cue["label"]], timing, "", _preview_cue.bind(lamp, live_cue, cue))
					if cue.has("collapsedNotice"):
						y = _note(content, y, cue["collapsedNotice"]) + 12.0
				y = _words(content, y, GamePreferences.ui("apps.lifeCommon.staffMemo"), show["note"]) + 10.0
				y = _mini_action(content, y, GamePreferences.ui("apps.lifeCommon.editCue"), "editCue")
			else:
				for log in _pocket["rehearsalLogs"]:
					y = _mini_row(content, y, log["title"], log["dateTime"], log["detail"])
	var bar := Ui.panel(made["page"], Rect2(0, Ui.H - 72, Ui.W, 72), Color("fbf8ff"))
	Ui.panel(bar, Rect2(0, 0, Ui.W, 1), Color("e0d6eb"))
	for i in tabs.size():
		var width := Ui.W / 2.0
		_lifestyle_tab(bar, Rect2(i * width, 0, width, 49), tabs[i], accent if i == tab else Ui.GRAY, i == tab,
			func() -> void: replace_top(_mini_page(i)))
		if i == tab:
			Ui.panel(bar, Rect2(i * width + (width - 24) * 0.5, 49, 24, 2), accent, 1)
	pan.set_extent(maxf(y + 20.0, pan.size.y + 1.0))
	return made["page"]


func _mini_row(content: Control, y: float, title: String, caption: String, detail := "", action := Callable()) -> float:
	var row := Ui.touch(content, Rect2(16, y, Ui.W - 32, 0), action, TouchArea.Feedback.SHADE if action.is_valid() else TouchArea.Feedback.NONE)
	var card := Ui.panel(row, Rect2(Vector2.ZERO, row.size), Color.WHITE, 14)
	var width := row.size.x - (52.0 if action.is_valid() else 28.0)
	var line := Ui.para(row, tr(title), Vector2(14, 12), width, 17, Ui.INK, 650)
	var sub := Ui.para(row, tr(caption), Vector2(14, line.position.y + line.size.y + 4), width, 13, Ui.GRAY)
	var bottom := sub.position.y + sub.size.y
	if not detail.is_empty():
		var extra := Ui.para(row, tr(detail), Vector2(14, bottom + 5), width, 14, Color("665084"), 600)
		bottom = extra.position.y + extra.size.y
	row.size.y = bottom + 12.0
	card.size.y = row.size.y
	if action.is_valid():
		Ui.symbol(row, "forward", Rect2(row.size.x - 26, (row.size.y - 15) * 0.5, 15, 15), Color("665084"))
	return y + row.size.y + 10.0


func _mini_action(content: Control, y: float, text: String, key: String) -> float:
	_lifestyle_tab(content, Rect2(16, y, Ui.W - 32, 48), text, Color("665084"), true,
		func() -> void: os.alert.present(tr(text), tr(_pocket["toasts"][key]), [[GamePreferences.ui("common.confirm"), Callable()]]))
	return y + 56.0


func _parcel(parcel: Dictionary) -> void:
	if parcel.has("evidence"):
		_opened(parcel)
	var made := list_page(GamePreferences.ui("apps.lifeCommon.parcelDetails"), GamePreferences.ui("apps.lifeCommon.tabParcel"), Color("f5f2f8"))
	var content: Control = made["pan"].content
	var y := _mini_row(content, 154.0, parcel["itemName"], parcel["deliveredAt"], parcel["statusLabel"])
	y = _facts(content, y, [[GamePreferences.ui("apps.lifeCommon.courier"), parcel["courier"]], [GamePreferences.ui("apps.lifeCommon.tracking"), parcel["trackingNumber"]], [GamePreferences.ui("apps.lifeCommon.dropOff"), parcel["dropLocation"]]])
	if parcel.has("deliveryNote"):
		y = _words(content, y + 10.0, GamePreferences.ui("apps.lifeCommon.parcelNote"), parcel["deliveryNote"])
	if parcel.has("courierNote"):
		y = _words(content, y + 10.0, GamePreferences.ui("apps.lifeCommon.courier"), parcel["courierNote"])
	y = _heading(content, y + 18.0, GamePreferences.ui("apps.lifeCommon.parcelTimeline"))
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 0), Color.WHITE, 14)
	var line := Ui.panel(card, Rect2(25, 23, 2, 0), Color("ddd6ed"))
	var top := 13.0
	var events: Array = parcel["timeline"]
	for i in events.size():
		var event: Dictionary = events[i]
		var marker := Color("665084") if i == 0 else Color("a99bc3")
		Ui.panel(card, Rect2(21, top + 7, 10, 10), marker, 5)
		var head := Ui.para(card, event["description"], Vector2(44, top), card.size.x - 58, 16, Ui.INK, 700 if i == 0 else 500)
		var stamp := Ui.para(card, "%s · %s" % [event["time"], event["location"]], Vector2(44, head.position.y + head.size.y + 3), card.size.x - 58, 13, Ui.GRAY)
		if i + 1 == events.size():
			line.size.y = maxf(0, top + 11 - line.position.y)
		top = stamp.position.y + stamp.size.y + 16.0
	card.size.y = top
	y += card.size.y
	_finish(made, y)


func _preview_cue(lamp: ColorRect, caption: Label, cue: Dictionary) -> void:
	if lamp.has_meta("fade"):
		(lamp.get_meta("fade") as Tween).kill()
	var fade := lamp.create_tween().set_trans(Tween.TRANS_SINE)
	lamp.set_meta("fade", fade)
	lamp.set_meta("cue", cue["cueNumber"])
	caption.text = "%s · %s" % [cue["cueNumber"], GamePreferences.ui("apps.polish.cuePreview")]
	var target := Color(str(cue.get("preview", "161720")))
	fade.tween_property(lamp, "color", target, maxf(0.2, float(cue.get("fadeSeconds", 1.0))))


## ---- 배달

func _delivery_page(tab: int) -> TouchArea:
	var tabs := [GamePreferences.ui("apps.lifeCommon.tabOrders"), GamePreferences.ui("apps.lifeCommon.tabFavoriteShops"),
		GamePreferences.ui("apps.lifeCommon.tabAccount")]
	var accent := Color("a13e25")
	var made := list_page(tabs[tab], "", Color("faf5ed"), accent)
	var pan: Pan = made["pan"]
	pan.size.y -= 72.0
	var content := pan.content
	var account: Dictionary = _pocket["account"]
	var y := 157.0
	match tab:
		0:
			var address := Ui.touch(content, Rect2(16, y, Ui.W - 32, 48), _delivery_address, TouchArea.Feedback.SHADE)
			Ui.panel(address, Rect2(Vector2.ZERO, address.size), Color("f3e3d2"), 12)
			Ui.symbol(address, "pin", Rect2(14, 14, 20, 20), accent)
			Ui.label(address, _pocket["address"], Rect2(44, 0, address.size.x - 76, 48), 16, Ui.INK, 600)
			Ui.symbol(address, "forward", Rect2(address.size.x - 25, 17, 14, 14), accent)
			y += 64.0
			for day in _days():
				y = _heading(content, y, display_date(day["date_parts"], true, _locale()))
				for entry in day["entries"]:
					y = _delivery_order_card(content, y, entry, day["date_parts"], accent)
			y = _note(content, y, _pocket["note"])
		1:
			var rows: Array = []
			for shop in _pocket["favorites"]:
				rows.append({"title": shop, "value": GamePreferences.ui("apps.lifeCommon.shopClosed"), "action": _delivery_shop.bind(shop)})
			y = group(content, y, rows)
		2:
			y = _facts(content, y, [[GamePreferences.ui("apps.lifeCommon.accountName"), account["name"]], [GamePreferences.ui("apps.lifeCommon.payment"), account["payment"]], [GamePreferences.ui("apps.lifeCommon.relayNumber"), account["relay"]]])
			y = _words(content, y + 14.0, GamePreferences.ui("apps.lifeCommon.defaultRequest"), account["ask"])
			y = group(content, y + 14.0, [{"title": GamePreferences.ui("apps.lifeCommon.savedAddress"), "sub": _pocket["address"], "action": _delivery_address}])
	var bar := Ui.panel(made["page"], Rect2(0, Ui.H - 72, Ui.W, 72), Color("fffaf2"))
	Ui.panel(bar, Rect2(0, 0, Ui.W, 1), Color("e7d7c6"))
	for i in tabs.size():
		var width := Ui.W / 3.0
		_lifestyle_tab(bar, Rect2(i * width, 0, width, 49), tabs[i], accent if i == tab else Ui.GRAY, i == tab,
			func() -> void: replace_top(_delivery_page(i)))
		if i == tab:
			Ui.panel(bar, Rect2(i * width + (width - 25) * 0.5, 49, 25, 2), accent, 1)
	pan.set_extent(maxf(y + 24.0, pan.size.y + 1.0))
	return made["page"]


func _delivery_order_card(content: Control, y: float, entry: Dictionary, day: Dictionary, accent: Color) -> float:
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 0), Color.WHITE, 15)
	var cancelled := entry.has("cancelled")
	var state := tr(str(entry["state"]))
	var width := clampf(Ui.measure(state, 12, 600).x + 20.0, 76.0, card.size.x * 0.55)
	var status := Ui.panel(card, Rect2(14, 12, width, 22), Color("f1eeea") if cancelled else Color("f4e6d8"), 8)
	var badge := Ui.para(status, state, Vector2(8, 4), width - 16, 12, Ui.GRAY if cancelled else accent, 600, HORIZONTAL_ALIGNMENT_CENTER)
	status.size.y = maxf(22, badge.size.y + 8)
	Ui.para(card, display_time(entry["time_minutes"]), Vector2(width + 25, 15), card.size.x - width - 39, 13, Ui.GRAY)
	var top := 22.0 + status.size.y
	_tile(card, Rect2(14, top, 42, 42), entry["tile"])
	var price := _money(entry["total"])
	var price_width := clampf(Ui.measure(price, 15, 600).x + 8.0, 94.0, card.size.x * 0.38)
	var name := Ui.para(card, tr(str(entry["title"])), Vector2(66, top), card.size.x - 86 - price_width, 16, Ui.INK, 700)
	var amount := Ui.para(card, price, Vector2(card.size.x - 14 - price_width, top), price_width, 15,
		Ui.GRAY if cancelled else Ui.INK, 600, HORIZONTAL_ALIGNMENT_RIGHT)
	var menu_top := top + maxf(maxf(name.size.y, amount.size.y), 23.0)
	var menu := Ui.para(card, tr(str(entry["menu"])), Vector2(66, menu_top), card.size.x - 80, 13, Ui.GRAY)
	var divider := maxf(top + 42.0, menu_top + menu.size.y) + 8.0
	Ui.panel(card, Rect2(14, divider, card.size.x - 28, 1), Ui.LINE)
	Ui.text_button(card, GamePreferences.ui("apps.lifeCommon.deliveryDetail"), Rect2(14, divider + 1, card.size.x - 28, 39), accent, _order.bind(entry, day), 14, 600)
	card.size.y = divider + 44.0
	return y + card.size.y + 11.0


func _delivery_address() -> void:
	var made := list_page(GamePreferences.ui("apps.lifeCommon.tabAddresses"), GamePreferences.ui("apps.names.delivery"), Color("faf5ed"))
	var addresses: Array = _pocket.get("addresses", [[GamePreferences.ui("apps.lifeCommon.defaultAddress"), _pocket["address"]]])
	var y := _facts(made["pan"].content, 158.0, addresses)
	_finish(made, y)


func _delivery_shop(shop: String) -> void:
	os.alert.present(shop, GamePreferences.ui("apps.lifeCommon.shopClosedNotice"), [[GamePreferences.ui("common.confirm"), Callable()]])


func _orders() -> void:
	var made := list_page(GamePreferences.ui("apps.names.delivery"), "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.gradient(content, Rect2(16, 158, Ui.W - 32, 92), Color("ff9a3c"), Color("f4702a"), 18)
	Ui.symbol(card, "pin", Rect2(16, 18, 20, 20))
	Ui.label(card, str(_pocket["address"]), Rect2(42, 16, 290, 24), 17, Color.WHITE, 700)
	Ui.label(card, str(_pocket["others"]), Rect2(18, 52, 320, 20), 13, Color(1, 1, 1, 0.82))
	var y := 270.0
	for day in _days():
		y = _heading(content, y, display_date(day["date_parts"], true, _locale()))
		y = _card(content, y, day["entries"].map(func(entry: Dictionary) -> Dictionary:
			return {"tile": entry["tile"], "title": entry["title"], "sub": "%s · %s" % [entry["menu"], entry["state"]], "side": _money(entry["total"]),
				"tone": Color("b4b4ba") if entry.has("cancelled") else Ui.INK, "action": _order.bind(entry, day["date_parts"])})) + 20.0
	_finish(made, _note(content, y, str(_pocket["note"])))


func _order(entry: Dictionary, day: Dictionary) -> void:
	_opened(entry)
	var made := list_page(str(entry["title"]), GamePreferences.ui("apps.names.delivery"), Ui.PAPER)
	var content: Control = made["pan"].content
	var heading := Ui.para(content, "%s · %s" % [display_date(day, true, _locale()), tr(str(entry["state"]))], Vector2(20, 148), Ui.W - 40, 14,
		Ui.RED if entry.has("cancelled") else Color("e2641f"), 600)
	var lines: Array = entry["items"].map(func(item: Array) -> Array: return [item[0], _money(item[1]) if item[1] > 0 else GamePreferences.ui("lobby.caseFreeBadge")])
	lines.append([GamePreferences.ui("apps.lifeCommon.total"), _money(entry["total"])])
	lines.append([GamePreferences.ui("apps.lifeCommon.deliveryTo"), entry["to"]])
	lines.append([GamePreferences.ui("apps.lifeCommon.orderedAt"), display_time(entry["time_minutes"])])
	if entry.has("delivered_minutes"):
		lines.append([GamePreferences.ui("apps.lifeCommon.deliveredAt"), display_time(entry["delivered_minutes"])])
	if _pocket.has("account"):
		lines.append([GamePreferences.ui("apps.lifeCommon.payment"), _pocket["account"]["payment"]])
		lines.append([GamePreferences.ui("apps.lifeCommon.relayNumber"), _pocket["account"]["relay"]])
	var y := _facts(content, heading.position.y + heading.size.y + 14.0, lines, 108.0 if _pocket.has("account") else 150.0) + 14.0
	if entry.has("shop_ask"):
		y = _words(content, y, GamePreferences.ui("apps.lifeCommon.shopRequest"), str(entry["shop_ask"])) + 14.0
	if entry.has("ask"):
		y = _words(content, y, GamePreferences.ui("apps.lifeCommon.deliveryRequest") if _pocket.has("account") else GamePreferences.ui("apps.lifeCommon.request"), str(entry["ask"])) + 14.0
	if entry.has("cancelled"):
		var cancellation: String = entry["cancelled"]
		if entry.has("cancelled_minutes"):
			cancellation = tr("%s %s", "delivery cancellation") % [display_time(entry["cancelled_minutes"]), cancellation]
		y = _words(content, y, GamePreferences.ui("common.cancel"), cancellation) + 14.0
	if entry.has("review"):
		y = _words(content, y, GamePreferences.ui("apps.lifeCommon.reviewStars", {"count": int(entry["stars"])}), str(entry["review"]), Color("fff8e2")) + 14.0
	if entry.has("answer"):
		y = _words(content, y, GamePreferences.ui("apps.lifeCommon.shopReply"), str(entry["answer"])) + 14.0
	if _pocket.has("account") and not entry.has("cancelled"):
		Ui.text_button(content, GamePreferences.ui("apps.lifeCommon.reorder"), Rect2(16, y, Ui.W - 32, 44), Color("a13e25"), _delivery_shop.bind(entry["title"]), 15, 600)
		y += 48.0
	_finish(made, y)


## ---- 교통

func _transit_page(tab: int) -> TouchArea:
	var tabs := [GamePreferences.ui("apps.lifeCommon.tabHistory"), GamePreferences.ui("apps.lifeCommon.tabTickets"),
		GamePreferences.ui("apps.lifeCommon.tabFavorites")]
	var tone := Color("263550")
	var made := list_page(tabs[tab], "", Color("f2f5f9"), tone)
	var pan: Pan = made["pan"]
	pan.size.y -= 72.0
	var content := pan.content
	var y := 158.0
	match tab:
		0:
			var data: Dictionary = _pocket["card"]
			var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 124), Color(data["themeColor"]), 18)
			Ui.label(card, data["cardName"], Rect2(18, 16, card.size.x - 36, 24), 15, Color("d9e2f2"), 600)
			Ui.label(card, _money(data["balance"]), Rect2(18, 49, 202, 52), 29, Color.WHITE, 700)
			Ui.text_button(card, GamePreferences.ui("apps.lifeCommon.reloadAction"), Rect2(card.size.x - 98, 64, 84, 42), Color.WHITE,
				_transit_notice.bind(GamePreferences.ui("apps.lifeCommon.reloadTitle"), "recharge"), 14, 600)
			y += 142.0
			var days := {}
			for date in _pocket.get("emptyDays", []):
				days[_transit_date(date)] = {"date": date, "rides": []}
			for ride in _pocket["rides"]:
				var date: Dictionary = ride["date_parts"]
				var key := _transit_date(date)
				if not days.has(key):
					days[key] = {"date": date, "rides": []}
				days[key]["rides"].append(ride)
			var dates := days.keys()
			dates.sort()
			dates.reverse()
			for key in dates:
				var day: Dictionary = days[key]
				y = _heading(content, y, display_date(day["date"], true, _locale()))
				if day["rides"].is_empty():
					y = group(content, y, [{"title": GamePreferences.ui("apps.lifeCommon.ridesEmpty")}])
				for ride in day["rides"]:
					var destination: String = ride.get("statusBadgeText", GamePreferences.ui("apps.lifeCommon.unrecordedExit")) if ride["status"] == "untagged" else ride["alightStation"]
					y = _ride(content, y, {"from": ride["boardStation"], "to": destination,
						"on_minutes": ride["on_minutes"], "off_minutes": ride.get("off_minutes", -1), "line": ride["lineBadge"],
						"color": ride["lineColor"], "fare": ride["fare"], "status": ride["status"]}) + 10.0
				y += 12.0
			y = _note(content, y, _pocket.get("note", ""))
		1:
			var rows: Array = []
			for ticket in _pocket.get("tickets", []):
				rows.append({"title": "%s → %s" % [ticket["departure"], ticket["arrival"]], "sub": display_date_time(ticket["departAt"], true, _locale()),
					"value": tr(ticket["statusLabel"]), "action": _transit_ticket.bind(ticket)})
			y = group(content, y, rows if not rows.is_empty() else [{"title": GamePreferences.ui("apps.lifeCommon.ticketsEmpty")}])
		2:
			var rows: Array = []
			for station in _pocket.get("favoriteStations", []):
				rows.append({"title": station["name"], "sub": station.get("subtext", ""), "value": station["lineBadge"]})
			y = group(content, y, rows if not rows.is_empty() else [{"title": GamePreferences.ui("apps.lifeCommon.stationsEmpty")}])
	var bar := Ui.panel(made["page"], Rect2(0, Ui.H - 72, Ui.W, 72), Color("f9fbff"))
	Ui.panel(bar, Rect2(0, 0, Ui.W, 1), Color("d7e0ec"))
	for i in tabs.size():
		var width := Ui.W / 3.0
		_lifestyle_tab(bar, Rect2(i * width, 0, width, 49), tabs[i], tone if i == tab else Ui.GRAY, i == tab,
			func() -> void: replace_top(_transit_page(i)))
		if i == tab:
			Ui.panel(bar, Rect2(i * width + (width - 24) * 0.5, 49, 24, 2), tone, 1)
	pan.set_extent(maxf(y + 24.0, pan.size.y + 1.0))
	return made["page"]


func _lifestyle_tab(bar: Control, rect: Rect2, title: String, tone: Color, selected: bool, action: Callable, font_size := 14) -> void:
	var button := Ui.touch(bar, rect, action)
	var label := Ui.label(button, tr(title), Rect2(8, 0, rect.size.x - 16, rect.size.y), font_size, tone, 700 if selected else 400, HORIZONTAL_ALIGNMENT_CENTER)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.max_lines_visible = 2


static func _transit_date(day: Dictionary) -> int:
	return int(day["month"]) * 100 + int(day["day"])


func _transit_notice(title: String, key: String) -> void:
	os.alert.present(title, _pocket["toasts"][key], [[GamePreferences.ui("common.confirm"), Callable()]])


func _transit_ticket(ticket: Dictionary) -> void:
	var evidence: Dictionary = ticket.get("evidence", {})
	if evidence.has("evidenceId"):
		os.director.pocket_seen(evidence["evidenceId"])
	var made := list_page(GamePreferences.ui("apps.lifeCommon.mobileTicket"), GamePreferences.ui("apps.lifeCommon.tabTickets"), Color("f2f5f9"))
	var content: Control = made["pan"].content
	var y := _facts(content, 158.0, [[GamePreferences.ui("apps.lifeCommon.ticketStatus"), tr(ticket["statusLabel"])], [GamePreferences.ui("apps.lifeCommon.ticketRoute"), "%s → %s" % [ticket["departure"], ticket["arrival"]]],
		[GamePreferences.ui("apps.lifeCommon.ticketDepart"), display_date_time(ticket["departAt"], true, _locale())], [GamePreferences.ui("apps.lifeCommon.ticketSeat"), ticket["seat"]], [GamePreferences.ui("apps.lifeCommon.ticketBooked"), display_date_time(ticket["bookedAt"], true, _locale())]])
	var refund: String = _pocket.get("toasts", {}).get("ticketRefund", "")
	if refund != "":
		y = _note(content, y + 14, tr(refund))
	_finish(made, y)


func _rides() -> void:
	var days := _days()
	var left := int(_pocket["charged"])
	for day in days:
		for entry in day["entries"]:
			left -= int(entry["fare"])
	var made := list_page(GamePreferences.ui("apps.names.transit"), "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.gradient(content, Rect2(16, 158, Ui.W - 32, 112), Color("3b7cf5"), Color("1f4fc4"), 18)
	Ui.label(card, GamePreferences.ui("apps.lifeCommon.cardBalance"), Rect2(18, 14, 200, 20), 13, Color(1, 1, 1, 0.75), 600)
	Ui.label(card, won(left), Rect2(18, 38, 310, 36), 28, Color.WHITE, 700)
	Ui.label(card, str(_pocket["last"]), Rect2(18, 80, 320, 20), 13, Color(1, 1, 1, 0.8))
	var ticket: Dictionary = _pocket["ticket"]
	var y := _heading(content, 288, GamePreferences.ui("apps.lifeCommon.busTickets"))
	y = _card(content, y, [{"tile": ["icon", "clock", "#8c8c94"], "title": ticket["title"], "sub": ticket["sub"], "side": ticket["state"], "tone": Ui.RED, "action": _ticket.bind(ticket)}]) + 20.0
	for day in days:
		y = _heading(content, y, display_date(day["date_parts"], true, _locale()))
		if day["entries"].is_empty():
			var none := Ui.panel(content, Rect2(16, y, Ui.W - 32, 48), Color.WHITE, 14)
			Ui.label(none, str(day["empty"]), Rect2(16, 0, 320, 48), 15, Ui.GRAY)
			y += 68.0
			continue
		for entry in day["entries"]:
			y = _ride(content, y, entry) + 10.0
		y += 10.0
	_finish(made, _note(content, y, str(_pocket["note"])))


## One trip drawn as a line between two stops.
func _ride(content: Control, y: float, entry: Dictionary) -> float:
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32, 0), Color.WHITE, 14)
	var tone := Color(str(entry["color"]))
	var top := 12.0
	var dots: Array[Vector2] = []
	for i in 2:
		var stop_name := Ui.para(card, tr(str(entry["from"] if i == 0 else entry["to"])), Vector2(42, top), card.size.x - 160, 16, Ui.INK, 600)
		var clock: int = entry.get("on_minutes" if i == 0 else "off_minutes", -1)
		var stamp := "" if clock < 0 else tr("%s %s", "transit stop time") % [display_time(clock), tr(GamePreferences.ui("apps.lifeCommon.transitBoard") if i == 0 else GamePreferences.ui("apps.lifeCommon.transitAlight"))]
		var time := Ui.para(card, stamp, Vector2(card.size.x - 112, top), 98, 14, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
		dots.append(Vector2(17, top + 4))
		top += maxf(31.0, maxf(stop_name.size.y, time.size.y) + 8.0)
	Ui.panel(card, Rect2(22, dots[0].y + 6, 3, dots[1].y - dots[0].y), tone, 1.5)
	for point in dots:
		var stop := Ui.panel(card, Rect2(point, Vector2(13, 13)), tone, 6.5)
		Ui.panel(stop, Rect2(3.5, 3.5, 6, 6), Color.WHITE, 3)
	var line := Ui.para(card, tr(str(entry["line"])), Vector2(42, top), card.size.x - 160, 12, tone, 600)
	var charge := _money(entry["fare"])
	if entry.get("status", "") == "untagged" and entry["fare"] == 0:
		charge = GamePreferences.ui("apps.lifeCommon.unsettledFare", {}, "", _locale()) if _pocket.get("currencyCode", "") == "JPY" else str(_pocket.get("unsettledFareLabel", ""))
	var fare := Ui.para(card, charge, Vector2(card.size.x - 112, top), 98, 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	card.size.y = top + maxf(line.size.y, fare.size.y) + 12.0
	return y + card.size.y


func _ticket(ticket: Dictionary) -> void:
	var made := list_page(GamePreferences.ui("apps.lifeCommon.tabTickets"), GamePreferences.ui("apps.names.transit"), Ui.PAPER)
	_finish(made, _facts(made["pan"].content, 160, ticket["lines"]))


## ---- 스마트홈

func _house() -> void:
	var made := list_page(_pocket.get("title", GamePreferences.ui("apps.names.smarthome")), "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.gradient(content, Rect2(16, 158, Ui.W - 32, 112), Color("2f8f83"), Color("1d5f63"), 18)
	var home := Ui.para(card, "%s · %s" % [_pocket["home"], _pocket["place"]], Vector2(18, 14), card.size.x - 36, 13, Color(1, 1, 1, 0.78), 600)
	var mode := Ui.para(card, tr(str(_pocket["mode"])), Vector2(18, 22 + home.size.y), card.size.x - 86, 28, Color.WHITE, 700)
	var since := Ui.para(card, tr(str(_pocket["since"])), Vector2(18, mode.position.y + mode.size.y + 8), card.size.x - 36, 13, Color(1, 1, 1, 0.8))
	card.size.y = maxf(card.size.y, since.position.y + since.size.y + 16.0)
	Ui.symbol(card, "lock", Rect2(card.size.x - 62, 36, 40, 40), Color(1, 1, 1, 0.9))
	Ui.touch(card, Rect2(Vector2.ZERO, card.size), _say_of.bind("mode"))
	var y := card.position.y + card.size.y + 16.0
	for thing in _pocket["things"]:
		var row := Ui.touch(content, Rect2(16, y, Ui.W - 32, 60), _say_of.bind(thing[2]), TouchArea.Feedback.SHADE)
		var background := Ui.panel(row, Rect2(Vector2.ZERO, row.size), Color.WHITE, 12)
		var name := Ui.para(row, tr(str(thing[0])), Vector2(14, 12), row.size.x - 28, 15, Ui.INK, 600)
		var state := Ui.para(row, tr(str(thing[1])), Vector2(14, name.position.y + name.size.y + 4), row.size.x - 28, 13, Ui.GRAY)
		row.size.y = state.position.y + state.size.y + 12.0
		background.size.y = row.size.y
		y += row.size.y + 8.0
	y = _heading(content, y, GamePreferences.ui("apps.lifeCommon.frontDoorLog"))
	var log := Ui.panel(content, Rect2(16, y, Ui.W - 32, 20), Color.WHITE, 14)
	var top := 0.0
	for i in _pocket["log"].size():
		var line: Array = _pocket["log"][i]
		var warning: bool = line.size() > 2 and line[2] == "warning"
		var accent := Color("9a4b14") if warning else Color("2f8f83")
		Ui.panel(log, Rect2(18, top + 18, 9, 9), accent, 4.5)
		if i > 0:
			Ui.panel(log, Rect2(42, top, log.size.x - 42, 0.7), Ui.LINE)
		var event := Ui.para(log, tr(str(line[1])), Vector2(42, top + 10), log.size.x - 56, 16, accent if warning else Ui.INK, 600)
		var time := Ui.para(log, tr(str(line[0])), Vector2(42, event.position.y + event.size.y + 4), log.size.x - 56, 13, Ui.GRAY)
		top = time.position.y + time.size.y + 12.0
	log.size.y = top
	_opened({"id": _pocket.get("logsEvidence", {}).get("evidenceId", "home:log")})
	_finish(made, _note(content, y + log.size.y + 14.0, str(_pocket["note"])))


func _say_of(what: String) -> void:
	var told: Array = _pocket["told"][what]
	os.alert.present(told[0], told[1], [[GamePreferences.ui("common.confirm"), Callable()]])


## ---- 중고마켓

func _market_text(key: String, fields := {}) -> String:
	return GamePreferences.ui("apps.fleamarket." + key, fields)


func _market_page(tab: int) -> TouchArea:
	var tabs := ["tabListings", "tabChats", "tabProfile"]
	var heading: String = _pocket["appName"] if tab == 0 else _market_text(tabs[tab])
	var made := list_page(heading, "", MARKET_PAPER, MARKET_ACCENT)
	var pan: Pan = made["pan"]
	pan.size.y -= 72.0
	var profile: Dictionary = _pocket["profile"]
	var y := 154.0
	if tab == 0:
		Ui.symbol(pan.content, "pin", Rect2(17, y, 17, 17), MARKET_ACCENT)
		Ui.label(pan.content, profile["regionLabel"], Rect2(40, y - 2, Ui.W - 56, 21), 14, MARKET_MUTED, 600)
		y += 28.0
	match tab:
		0:
			pan.size.y -= 56.0
			y = _market_sales(pan.content, y)
			var write := _market_text("writeButton")
			var button_width := maxf(102.0, Ui.measure(write, 15, 600).x + 34.0)
			_market_action(made["page"], Rect2(Ui.W - button_width - 16, Ui.H - 123, button_width, 44), write, "writeDisabled")
		1:
			var chats: Array = _pocket["chats"].duplicate()
			chats.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				return Time.get_unix_time_from_datetime_dict(a["date_parts"]) > Time.get_unix_time_from_datetime_dict(b["date_parts"]))
			for chat: Dictionary in chats:
				var listing: Dictionary = _pocket["listings"].filter(func(item: Dictionary) -> bool: return item["id"] == chat["listingId"])[0]
				y = _market_chat_row(pan.content, y, chat, listing)
		2:
			y = _market_profile(pan.content, y, profile)
	var bar := Ui.panel(made["page"], Rect2(0, Ui.H - 72, Ui.W, 72), Color.WHITE)
	Ui.panel(bar, Rect2(0, 0, Ui.W, 1), Ui.LINE)
	var width := Ui.W / tabs.size()
	for i in tabs.size():
		var label := _market_text(tabs[i])
		var font_size := 12 if Ui.measure(label, 14, 700).x > width - 16.0 else 14
		_lifestyle_tab(bar, Rect2(i * width, 0, width, 50), label, MARKET_ACCENT if i == tab else MARKET_MUTED, i == tab,
			func() -> void: replace_top(_market_page(i)), font_size)
		if i == tab:
			Ui.panel(bar, Rect2(i * width + (width - 24) * 0.5, 50, 24, 3), MARKET_ACCENT, 1)
	pan.set_extent(maxf(y + 12.0, pan.span()))
	return made["page"]


func _market_sales(content: Control, y: float) -> float:
	var filters := ["all", "active", "sold"]
	var labels := ["filterAll", "filterActive", "filterSold"]
	var bar := Ui.blank(content, Rect2(16, y, Ui.W - 32, 44))
	bar.name = "MarketFilters"
	var x := 0.0
	for i in filters.size():
		var id: String = filters[i]
		var selected := _market_filter == id
		var text := _market_text(labels[i])
		var wide := Ui.measure(text, 14, 600).x + 28.0
		var chip := Ui.touch(bar, Rect2(x, 0, wide, 44), func() -> void:
			_market_filter = id
			replace_top(_market_page(0)))
		Ui.panel(chip, Rect2(0, 4, wide, 36), MARKET_ACCENT if selected else Color.WHITE, 18)
		Ui.label(chip, text, Rect2(0, 0, wide, 44), 14, Color.WHITE if selected else Ui.INK, 600, HORIZONTAL_ALIGNMENT_CENTER)
		x += wide + 6.0
	y += 54.0
	var entries: Array = _pocket["listings"].filter(func(item: Dictionary) -> bool: return _market_filter == "all" or item["status"] == _market_filter)
	if CaseFile.current.edition_id == "jp":
		return _market_grid(content, y, entries, false)
	for entry: Dictionary in entries:
		var date := display_date(entry["date_parts"], false, _locale())
		y = _market_row(content, y, entry, "%s · %s" % [date, entry["deliveryMethod"]], _market_stats(entry), _listing.bind(entry), _market_price(entry))
	return y


func _market_grid(content: Control, y: float, entries: Array, wishlist: bool) -> float:
	var width := (Ui.W - 44.0) * 0.5
	var tall := width + 81.0
	for i in entries.size():
		var entry: Dictionary = entries[i]
		var action := _market_wish.bind(entry) if wishlist else _listing.bind(entry)
		var card := Ui.touch(content, Rect2(16 + (i % 2) * (width + 12), y + (i / 2) * tall, width, tall - 10), action, TouchArea.Feedback.SHADE)
		Ui.panel(card, Rect2(Vector2.ZERO, card.size), Color.WHITE, 10)
		_market_thumbnail(card, Rect2(6, 6, width - 12, width - 12), entry)
		var price := _money(entry["price"])
		var price_tag := Ui.panel(card, Rect2(12, width - 36, Ui.measure(price, 16, 700).x + 18, 25), Color("263a34"), 7)
		Ui.label(price_tag, price, Rect2(9, 0, price_tag.size.x - 18, 25), 16, Color.WHITE, 700)
		var title := Ui.para(card, entry["title"], Vector2(10, width), width - 20, 14, Ui.INK, 600)
		title.max_lines_visible = 2
		var caption: String = entry["region"] if wishlist else display_date(entry["date_parts"], false, _locale())
		if entry["status"] == "sold":
			var status: String = entry["statusLabel"]
			var badge := Ui.panel(card, Rect2(12, 12, Ui.measure(status, 12, 700).x + 14.0, 22), Color("eaece7"), 6)
			Ui.label(badge, status, Rect2(Vector2.ZERO, badge.size), 12, Color("34453f"), 700, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			caption = entry["statusLabel"] + " · " + caption
		Ui.label(card, caption, Rect2(10, width + 45, width - 20, 19), 12, MARKET_MUTED, 600)
		if wishlist:
			var heart := Ui.panel(card, Rect2(width - 39, 12, 27, 27), Color("263a34"), 13)
			Ui.symbol(heart, "heart", Rect2(5, 5, 17, 17), Color("f4e2bf"))
	return y + ceili(entries.size() / 2.0) * tall


func _market_row(content: Control, y: float, entry: Dictionary, caption: String, detail := "", action := Callable(), price := "") -> float:
	var row := Ui.touch(content, Rect2(16, y, Ui.W - 32, 0), action, TouchArea.Feedback.SHADE if action.is_valid() else TouchArea.Feedback.NONE)
	var card := Ui.panel(row, Rect2(), Color.WHITE, 14)
	var sold: bool = entry["status"] == "sold"
	_market_thumbnail(row, Rect2(12, 13, 88, 88), entry)
	var wide := row.size.x - 126.0
	var title := Ui.para(row, entry["title"], Vector2(112, 11), wide, 16, MARKET_MUTED if sold and entry.has("region") else Ui.INK, 700)
	var top := title.position.y + title.size.y + 4.0
	top += Ui.para(row, caption, Vector2(112, top), wide, 12, MARKET_MUTED).size.y + 4.0
	var status: String = entry["statusLabel"]
	var badge_width := Ui.measure(status, 12, 600).x + 16.0
	Ui.panel(row, Rect2(112, top, badge_width, 23), Color("eaeeeb") if sold else Color("ddf1e9"), 6)
	Ui.label(row, status, Rect2(112, top, badge_width, 23), 12, MARKET_MUTED if sold else MARKET_ACCENT, 600, HORIZONTAL_ALIGNMENT_CENTER)
	if not price.is_empty():
		var inline_price := Ui.measure(price, 15, 700).x + badge_width + 8 <= wide
		var x := 120.0 + badge_width if inline_price else 112.0
		if not inline_price:
			top += 26.0
		top += maxf(Ui.para(row, price, Vector2(x, top), row.size.x - x - 14, 15, Ui.INK, 700).size.y, 23.0)
	else:
		top += 23.0
	if not detail.is_empty():
		Ui.label(row, detail, Rect2(112, top + 2, wide, 20), 12, MARKET_MUTED)
		top += 22.0
	row.size.y = maxf(114.0, top + 12.0)
	card.size = row.size
	return y + row.size.y + 8.0


func _market_chat_row(content: Control, y: float, chat: Dictionary, listing: Dictionary) -> float:
	var row := Ui.touch(content, Rect2(16, y, Ui.W - 32, 87), _trade_chat.bind(chat, listing), TouchArea.Feedback.SHADE)
	Ui.panel(row, Rect2(Vector2.ZERO, row.size), Color.WHITE, 10)
	_market_thumbnail(row, Rect2(12, 12, 58, 58), listing)
	_tile(row, Rect2(51, 48, 25, 25), ["letter", str(chat["partnerName"]).left(1), "#367561"])
	var date := display_date(chat["date_parts"], false, _locale())
	var date_width := Ui.measure(date, 12).x + 12.0
	Ui.label(row, chat["partnerName"], Rect2(88, 10, row.size.x - 98 - date_width, 22), 16, Ui.INK, 700)
	Ui.label(row, date, Rect2(row.size.x - date_width - 12, 11, date_width, 20), 12, MARKET_MUTED, 400, HORIZONTAL_ALIGNMENT_RIGHT)
	var last: Dictionary = chat["messages"].back()
	Ui.label(row, last["text"], Rect2(88, 34, row.size.x - 100, 22), 14, Ui.INK)
	Ui.label(row, "%s · %s" % [chat["partnerRegion"], chat["statusLabel"]], Rect2(88, 58, row.size.x - 100, 18), 12, MARKET_MUTED)
	return y + 95.0


func _market_thumbnail(parent: Control, rect: Rect2, entry: Dictionary) -> void:
	var path := "res://assets/photos/%s.jpg" % entry.get("image", "")
	if entry.has("image") and ResourceLoader.exists(path, "Texture2D"):
		Ui.picture(parent, load(path), rect)
		return
	_tile(parent, rect, entry["tile"])


func _market_stats(entry: Dictionary) -> String:
	var stats: Dictionary = entry["stats"]
	return "%s · %s · %s" % [_market_text("viewsCount", {"count": int(stats["views"])}),
		_market_text("likesCount", {"count": int(stats["likes"])}), _market_text("chatsCount", {"count": int(stats["chats"])})]


func _market_price(entry: Dictionary) -> String:
	var history: Array = entry.get("priceHistory", [])
	return _market_text("reducedPrice", {"before": _money(history[0]), "price": _money(entry["price"])}) if history.size() > 1 else _money(entry["price"])


func _listing(entry: Dictionary) -> void:
	var evidence: Dictionary = entry.get("evidence", {})
	if evidence.get("unlockOnView", false):
		_opened(entry)
	var made := list_page(GamePreferences.ui("apps.lifeCommon.listingDetails"), _pocket["appName"], MARKET_PAPER, MARKET_ACCENT)
	var content: Control = made["pan"].content
	var y := _market_hero(content, 154.0, entry)
	var profile: Dictionary = _pocket["profile"]
	var seller := Ui.panel(content, Rect2(16, y, Ui.W - 32, 65), Color.WHITE, 10)
	_tile(seller, Rect2(12, 12, 38, 38), ["letter", str(profile["nickname"]).left(1), "#367561"])
	Ui.label(seller, profile["nickname"], Rect2(62, 9, 122, 24), 16, Ui.INK, 700)
	Ui.label(seller, profile["regionLabel"], Rect2(62, 34, 142, 20), 12, MARKET_MUTED)
	var trust := Ui.label(seller, profile["trustBadgeLabel"], Rect2(205, 10, seller.size.x - 217, 44), 13, MARKET_ACCENT, 700, HORIZONTAL_ALIGNMENT_RIGHT)
	trust.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var stamp := display_date_time(entry, true, _locale())
	y = _market_item_title(content, y + seller.size.y + 12, entry, stamp)
	if entry.get("priceHistory", []).size() > 1:
		var amounts: Array = entry["priceHistory"].map(func(amount: int) -> String: return _money(amount))
		y = _words(content, y, _market_text("priceHistoryLabel"), " → ".join(amounts) + "\n" + entry["bumpLabel"]) + 8.0
	y = _words(content, y, _market_text("itemDescription"), entry["description"]) + 8.0
	y = _market_item_facts(content, y, entry)
	y = _note(content, y + 13.0, _market_stats(entry))
	var chats: Array = _pocket["chats"].filter(func(chat: Dictionary) -> bool: return chat["listingId"] == entry["id"])
	var footer := Ui.panel(made["page"], Rect2(0, Ui.H - 74, Ui.W, 74), Color.WHITE)
	Ui.panel(footer, Rect2(0, 0, Ui.W, 1), Ui.LINE)
	var edit_width := Ui.W - 32.0 if chats.is_empty() else 88.0
	_market_action(footer, Rect2(16, 8, edit_width, 43), _market_text("editButton"), "editDisabled")
	if not chats.is_empty():
		var chat: Dictionary = chats[0]
		var button := Ui.touch(footer, Rect2(116, 8, Ui.W - 132, 43), func() -> void:
			if pages[-2].get_meta("market_chat", "") == chat["id"]:
				pop()
			else:
				_trade_chat(chat, entry))
		Ui.panel(button, Rect2(Vector2.ZERO, button.size), MARKET_ACCENT, 11)
		Ui.label(button, _market_text("openTradeChat"), Rect2(Vector2.ZERO, button.size), 15, Color.WHITE, 700, HORIZONTAL_ALIGNMENT_CENTER)
	var pan: Pan = made["pan"]
	pan.size.y -= 74.0
	pan.set_extent(maxf(y + 22, pan.span()))
	push(made["page"])


func _market_hero(content: Control, y: float, entry: Dictionary) -> float:
	var box := Ui.panel(content, Rect2(16, y, Ui.W - 32.0, 238), Color("e4ebe7"), 12)
	_market_thumbnail(box, Rect2((box.size.x - 222) * 0.5, 8, 222, 222), entry)
	return y + box.size.y + 10.0


func _market_item_title(content: Control, y: float, entry: Dictionary, caption: String) -> float:
	var card := Ui.panel(content, Rect2(16, y, Ui.W - 32.0, 0), Color.WHITE, 12)
	var wide := card.size.x - 28.0
	var title := Ui.para(card, entry["title"], Vector2(14, 13), wide, 20, Ui.INK, 700)
	var price_y := title.position.y + title.size.y + 4.0
	var price := Ui.para(card, _money(entry["price"]), Vector2(14, price_y), wide, 23, MARKET_ACCENT, 700)
	var status := Ui.para(card, "%s · %s" % [entry["statusLabel"], caption], Vector2(14, price.position.y + price.size.y + 6), wide, 13, MARKET_MUTED)
	card.size.y = status.position.y + status.size.y + 14.0
	return y + card.size.y + 8.0


func _market_item_facts(content: Control, y: float, entry: Dictionary) -> float:
	var lines := []
	for field in ["condition", "deliveryMethod", "shippingCost", "dispatchTime"]:
		if entry.has(field):
			var key: String = "deliveryMethodLabel" if field == "deliveryMethod" else field
			lines.append([_market_text(key), entry[field]])
	return _facts(content, y, lines, 122.0)


func _market_wish(entry: Dictionary) -> void:
	var made := list_page(_market_text("wishlistSection"), _market_text("tabProfile"), MARKET_PAPER, MARKET_ACCENT)
	var content: Control = made["pan"].content
	var y := _market_hero(content, 154.0, entry)
	y = _market_item_title(content, y, entry, entry["region"])
	y = _words(content, y, _market_text("itemDescription"), entry["description"]) + 8.0
	_finish(made, _market_item_facts(content, y, entry))


func _trade_chat(chat: Dictionary, listing: Dictionary) -> void:
	var made := list_page(chat["partnerName"], _market_text("tabChats"), MARKET_PAPER, MARKET_ACCENT)
	made["page"].set_meta("market_chat", chat["id"])
	var pan: Pan = made["pan"]
	pan.size.y -= 74.0
	var y := _market_row(pan.content, 154.0, listing, listing["deliveryMethod"], "", _listing.bind(listing), _money(listing["price"]))
	var date := display_date(chat["date_parts"], true, _locale())
	Ui.label(pan.content, date, Rect2(16, y, Ui.W - 32, 30), 12, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_CENTER)
	y += 36.0
	for line: Dictionary in chat["messages"]:
		var time := display_time(line["minutes"])
		if line["sender"] == "system":
			var notice := Ui.panel(pan.content, Rect2(42, y, Ui.W - 84, 0), Color("e4ebe7"), 15)
			notice.size.y = Ui.para(notice, "%s · %s" % [line["text"], time], Vector2(10, 7), notice.size.x - 20, 12, Ui.GRAY, 500, HORIZONTAL_ALIGNMENT_CENTER).size.y + 14.0
			y += notice.size.y + 8.0
		else:
			var read := GamePreferences.ui("common.readLabel") if line.get("readByPartner", false) else ""
			y = _bubble(pan.content, y, line["sender"] == "me", line["text"], time, read, Color("d9eee3"))
	var bar := Ui.panel(made["page"], Rect2(0, Ui.H - 74, Ui.W, 74), Color.WHITE)
	Ui.panel(bar, Rect2(0, 0, Ui.W, 1), Ui.LINE)
	_market_action(bar, Rect2(16, 8, Ui.W - 32, 43), _market_text("chatInputPlaceholder"), "chatDisabled", true)
	pan.set_extent(maxf(y + 18.0, pan.span()))
	push(made["page"])


func _market_profile(content: Control, y: float, profile: Dictionary) -> float:
	var seller := Ui.panel(content, Rect2(16, y, Ui.W - 32, 0), Color.WHITE, 14)
	_tile(seller, Rect2(14, 16, 44, 44), ["letter", str(profile["nickname"]).left(1), "#367561"])
	Ui.label(seller, profile["nickname"], Rect2(70, 12, seller.size.x - 84, 26), 19, Ui.INK, 700)
	var trust := Ui.para(seller, "%s\n%s" % [profile["trustBadgeLabel"], profile["trustSubLabel"]], Vector2(70, 39),
		seller.size.x - 84, 14, MARKET_MUTED, 500)
	seller.size.y = trust.position.y + trust.size.y + 15.0
	y += seller.size.y + 16.0
	y = _heading(content, y, _market_text("wishlistSection"))
	if CaseFile.current.edition_id == "jp":
		y = _market_grid(content, y, _pocket["wishlist"], true)
	else:
		for entry: Dictionary in _pocket["wishlist"]:
			y = _market_row(content, y, entry, entry["region"], "", _market_wish.bind(entry), _money(entry["price"]))
	y = _heading(content, y + 6.0, _market_text("recentSearchesSection"))
	var flow := HFlowContainer.new()
	content.add_child(flow)
	flow.position = Vector2(16, y)
	flow.size.x = Ui.W - 32.0
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	# Reserve the same row heights the flow uses before stacking the reviews.
	var chip_x := 0.0
	var search_height := 36.0
	for term: String in _pocket["recentSearches"]:
		var width := minf(Ui.measure(term, 14, 500).x + 24.0, flow.size.x)
		if chip_x > 0.0 and chip_x + width > flow.size.x:
			search_height += 44.0
			chip_x = 0.0
		chip_x += width + 8.0
		var chip := Ui.panel(flow, Rect2(0, 0, width, 36), Color.WHITE, 18)
		chip.custom_minimum_size = Vector2(width, 36)
		Ui.label(chip, term, Rect2(8, 0, width - 16, 36), 14, Ui.INK, 500, HORIZONTAL_ALIGNMENT_CENTER)
	y = _heading(content, y + search_height + 18.0, _market_text("reviewsSection"))
	for review: Dictionary in profile["reviews"]:
		y = _words(content, y, display_date(review["date_parts"], false, _locale()), review["text"]) + 8.0
	return y


func _market_action(parent: Control, rect: Rect2, text: String, key: String, read_only := false) -> void:
	var button := Ui.touch(parent, rect, _market_toast.bind(key))
	Ui.panel(button, Rect2(Vector2.ZERO, rect.size), Color("edf0ee") if read_only else Color("ddf1e9"), 12)
	Ui.label(button, text, Rect2(12, 0, rect.size.x - 24, rect.size.y), 15, Ui.GRAY if read_only else MARKET_ACCENT, 600,
		HORIZONTAL_ALIGNMENT_LEFT if read_only else HORIZONTAL_ALIGNMENT_CENTER)


func _market_toast(key: String) -> void:
	var page: TouchArea = pages.back()
	var previous := page.get_node_or_null("MarketToast")
	if previous:
		page.remove_child(previous)
		previous.queue_free()
	var toast := Ui.panel(page, Rect2(24, Ui.H - 181, Ui.W - 48, 0), Color("263a34"), 14)
	toast.name = "MarketToast"
	var label := Ui.para(toast, _pocket["toasts"][key], Vector2(14, 11), toast.size.x - 28, 14, Color.WHITE, 500, HORIZONTAL_ALIGNMENT_CENTER)
	toast.size.y = label.size.y + 22.0
	toast.create_tween().tween_interval(2.3).finished.connect(toast.queue_free)


func _shop() -> void:
	var made := list_page(GamePreferences.ui("apps.names.fleamarket"), "", Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.panel(content, Rect2(16, 158, Ui.W - 32, 78), Color.WHITE, 14)
	_tile(card, Rect2(14, 15, 48, 48), ["plate", "문패"])
	Ui.label(card, str(_pocket["name"]), Rect2(76, 16, 260, 24), 17, Ui.INK, 700)
	Ui.label(card, str(_pocket["about"]), Rect2(76, 42, 270, 20), 13, Ui.GRAY)
	var y := _heading(content, 254, GamePreferences.ui("apps.lifeCommon.tradesAndChats"))
	y = _card(content, y, _pocket["items"].map(func(item: Dictionary) -> Dictionary:
		return {"tile": item["tile"], "title": item["title"], "sub": "%s · %s" % [item["price"], item["chat"].back()[1]], "side": item["state"], "tone": Color("e2641f") if item.get("live", false) else Ui.GRAY, "action": _deal.bind(item)})) + 20.0
	y = _heading(content, y, GamePreferences.ui("apps.lifeCommon.keywordAlerts"))
	var x := 16.0
	for word: String in _pocket["words"]:
		var wide := Ui.measure(word, 14, 500).x + 28.0
		Ui.label(Ui.panel(content, Rect2(x, y, wide, 34), Color.WHITE, 17), word, Rect2(0, 0, wide, 34), 14, Ui.INK, 500, HORIZONTAL_ALIGNMENT_CENTER)
		x += wide + 8.0
	y = _heading(content, y + 54.0, GamePreferences.ui("apps.lifeCommon.account"))
	var other: Array = _pocket["other"]
	y = _card(content, y, [{"tile": ["icon", "lock", "#8c8c94"], "title": other[0], "sub": other[1], "action": func() -> void: os.alert.present(other[0], other[2], [[GamePreferences.ui("common.confirm"), Callable()]])}])
	_finish(made, y)


func _deal(item: Dictionary) -> void:
	_opened(item)
	var made := list_page(GamePreferences.ui("apps.lifeCommon.chat"), GamePreferences.ui("apps.names.fleamarket"), Ui.PAPER)
	var content: Control = made["pan"].content
	var card := Ui.panel(content, Rect2(16, 154, Ui.W - 32, 20), Color.WHITE, 14)
	_tile(card, Rect2(14, 14, 64, 64), item["tile"])
	Ui.label(card, str(item["title"]), Rect2(92, 14, 252, 24), 16, Ui.INK, 700)
	Ui.label(card, "%s · %s" % [item["price"], item["state"]], Rect2(92, 38, 252, 20), 14, Ui.INK, 500)
	Ui.label(card, str(item["when"]), Rect2(92, 60, 252, 18), 12, Ui.GRAY)
	var tall := Ui.para(card, str(item["text"]), Vector2(16, 92), card.size.x - 32, 15, Color("4a4a50"), 400, HORIZONTAL_ALIGNMENT_LEFT, 3).size.y
	card.size.y = tall + 108.0
	var y := 154.0 + card.size.y + 18.0
	Ui.label(content, str(item["with"]), Rect2(24, y, 300, 20), 13, Ui.GRAY, 600)
	y += 26.0
	var day := -1
	for line: Array in item["chat"]:
		var stamp: Dictionary = line[2]
		if stamp["day"] != day:
			day = stamp["day"]
			Ui.label(content, GamePreferences.format_date_parts(stamp), Rect2(0, y, Ui.W, 20), 12, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_CENTER)
			y += 28.0
		y = _bubble(content, y, line[0] == "me", str(line[1]), display_time(stamp["minutes"]))
	_finish(made, y)


func _bubble(content: Control, y: float, mine: bool, text: String, time: String, read := "", tint := Color("ffd9b8")) -> float:
	var wide := minf(Ui.measure(text, 16).x + 2.0, 220.0)
	var node := Ui.panel(content, Rect2(0, y, wide + 28, 20), tint if mine else Color.WHITE, 18)
	node.size.y = Ui.para(node, text, Vector2(14, 9), wide, 16, Ui.INK, 400, HORIZONTAL_ALIGNMENT_LEFT, 2).size.y + 18.0
	node.position.x = Ui.W - 16.0 - node.size.x if mine else 16.0
	var side := node.position.x - 50.0 if mine else node.position.x + node.size.x + 6.0
	if not read.is_empty():
		Ui.label(content, read, Rect2(side, y + node.size.y - 36, 44, 18), 11, MARKET_ACCENT, 500, HORIZONTAL_ALIGNMENT_RIGHT)
	Ui.label(content, time, Rect2(side, y + node.size.y - 20, 44, 18), 11, Ui.GRAY, 400, HORIZONTAL_ALIGNMENT_RIGHT if mine else HORIZONTAL_ALIGNMENT_LEFT)
	return y + node.size.y + 8.0
