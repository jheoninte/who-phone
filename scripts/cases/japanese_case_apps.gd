extends RefCounted


static func load_pilot(case: CaseFile) -> Dictionary:
	var root := "res://data/%s/jp/" + case.id + ".json"
	var story: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(root % "story"))
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(root % "lifestyle"))
	case.edition_id = "jp"
	case.locale_id = "ja"
	case.pilot_story = story
	_localize_kept(case, story)
	for key: String in data["lifestyleApps"]:
		var pocket: Dictionary = data["lifestyleApps"][key]
		pocket["locale_id"] = case.locale_id
		if not pocket.has("title"):
			pocket["title"] = pocket["appName"]
		var app := key
		match key:
			"feed":
				_feed(pocket, case.locale_id)
			"smarthome":
				app = "home"
				LostApps.home_pocket(pocket, case.locale_id)
			"delivery":
				_delivery(pocket, case.locale_id)
			"fleamarket":
				app = "market"
			"parcel":
				app = "delivery"
				_parcels(pocket, case.locale_id)
			"lighting":
				_lighting(pocket, case.locale_id)
		case.pockets[app] = pocket
	return data


static func _localize_kept(case: CaseFile, story: Dictionary) -> void:
	if not story.has("browserPolish"):
		return
	for day: Dictionary in case.pockets["browser"]["days"]:
		day["day"] = LifeApp.display_date(day["date_parts"], false, case.locale_id)
		for item: Dictionary in day["entries"]:
			item.merge(story["browserPolish"][item["id"]], true)
	var alarms: Array = case.pockets["clock"]["alarms"]
	for i in alarms.size():
		alarms[i].merge(story["alarmPolish"][i], true)


static func _feed(pocket: Dictionary, locale: String) -> void:
	for post: Dictionary in pocket["posts"]:
		post["when"] = LifeApp.display_date_time(post, false, locale)
		post["comments"] = post["comments"].map(func(comment: Dictionary) -> Array:
			return [comment["author"], comment["text"], LifeApp.display_date_time(comment, false, locale)])
	for event: Dictionary in pocket["activity"]:
		event["when"] = LifeApp.display_date_time(event, false, locale)


static func _delivery(pocket: Dictionary, locale: String) -> void:
	var records := {}
	for day: Dictionary in pocket["days"]:
		for order: Dictionary in day["entries"]:
			var summary := "%s %s\n%s\n%s\n%s" % [LifeApp.display_date(day["date_parts"], false, locale),
				LifeApp.display_time(order["time_minutes"]), order["to"], order["menu"], order.get("shop_ask", "")]
			_add_record(records, order, summary)
	pocket["records"] = records


static func _parcels(pocket: Dictionary, locale: String) -> void:
	var records := {}
	for shipment: Dictionary in pocket["shipments"]:
		shipment["courier"] = pocket["carrierName"]
		shipment["deliveredAt"] = LifeApp.display_date_time(shipment, false, locale)
		shipment["trackingNumber"] = shipment["trackingNo"]
		shipment["dropLocation"] = shipment["destination"]
		shipment["timeline"] = [{"time": shipment["deliveredAt"], "description": shipment["statusLabel"],
			"location": shipment["destination"]}]
		for event: Dictionary in shipment.get("route", []):
			shipment["timeline"].append(event.merged({"time": LifeApp.display_date_time(event, false, locale)}))
		_add_record(records, shipment, "%s\n%s\n%s" % [shipment["deliveredAt"], shipment["itemName"], shipment["destination"]])
	pocket["records"] = records


static func _lighting(pocket: Dictionary, locale: String) -> void:
	pocket["defaultTab"] = "cues"
	pocket["activeShow"] = {"title": pocket["projectTitle"], "updatedDate": LifeApp.display_date_time(pocket["lastEdited"], false, locale),
		"summaryBadge": "%dキュー・%s" % [pocket["totalCues"], pocket["venue"]], "consoleStatus": "offline", "note": pocket["memo"]}
	for cue: Dictionary in pocket["cues"]:
		cue["cueNumber"] = "%02d" % int(cue["cueNo"])
		cue["detail"] = "所要%d秒" % int(cue["durationSec"])
		cue["fadeSeconds"] = minf(4.0, cue["durationSec"])


static func _add_record(records: Dictionary, item: Dictionary, detail: String) -> void:
	var evidence: Dictionary = item.get("evidence", {})
	if evidence.has("evidenceId"):
		records[evidence["evidenceId"]] = {"title": evidence["shareLabel"], "record": detail}
