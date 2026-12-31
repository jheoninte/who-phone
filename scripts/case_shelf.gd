class_name CaseShelf
extends RefCounted
## Which cases exist, which one is open, and whether the player may open it.

const FILE := "shelf.save"
const OWNED := "owned.save"
## The first case stays free. The others open after a purchase, or after the pack.
const FREE_ID := "addressee"
const PACK_ID := "com.interest.whophone.pack"
const CASE_WON := 5500
const PACK_WON := 11000
const PRODUCTS := {
	"lost": "com.interest.whophone.lost",
	"room": "com.interest.whophone.room",
	"dorm": "com.interest.whophone.dorm",
	"taxi": "com.interest.whophone.taxi",
}

## The case the last epilogue pointed at. The list shows it first, once.
static var next_up := ""
static var _folder := ""
static var _owned := PackedStringArray()


static func cases() -> Array[CaseFile]:
	var edition := GamePreferences.edition
	return [AddresseeCase.new(edition), LostCase.new(edition), RoomCase.new(edition), DormCase.new(edition), TaxiCase.new(edition)]


## The case left open last time, or null when the player put the phone down.
static func open_case() -> CaseFile:
	var target := EndingRecord.path(FILE, GamePreferences.edition)
	if FileAccess.file_exists(target):
		var id := FileAccess.get_file_as_string(target)
		for case in cases():
			if case.id == id and can_open(case):
				return case
	return null


static func remember(id: String) -> void:
	AutoSave.store(EndingRecord.path(FILE, GamePreferences.edition), id.to_utf8_buffer())


## The only place that decides whether a case is available.
static func can_open(case: CaseFile) -> bool:
	return access_for(case.id) != "locked"


## Store access is shared by the two story editions.
static func access_for(case_id: String) -> String:
	if case_id == FREE_ID:
		return "free"
	_load()
	if PACK_ID in _owned:
		return "pack"
	return "single" if str(PRODUCTS.get(case_id, "")) in _owned else "locked"


static func product_of(case: CaseFile) -> String:
	return str(PRODUCTS.get(case.id, ""))


static func product_ids() -> PackedStringArray:
	var ids := PackedStringArray([PACK_ID])
	for id in PRODUCTS.values():
		ids.append(str(id))
	return ids


## How far this case has come, as one short line and the filled part of a bar. The bar is the way to the first
## ending, and stays full from then on.
static func progress(case: CaseFile, saved: Dictionary) -> Dictionary:
	var seen := EndingRecord.seen_in(case).size()
	if seen > 0:
		return {"text": GamePreferences.text("결말 %d/%d") % [seen, case.ending_ids().size()], "share": 1.0}
	if saved.is_empty():
		return {"text": GamePreferences.text("새 사건"), "share": 0.0}
	var run: Dictionary = saved.get("run", {})
	if run.get("choice_offered", false):
		return {"text": GamePreferences.text("밤의 마지막 답"), "share": 0.9}
	var steps: Array = case.inquiry.get("night", {}).get("steps", [])
	if not steps.is_empty() and (run.get("inquiry_moment", "") == "night" or run.get("inquiry_solved", {}).has("night")):
		var done: int = steps.size() if run["inquiry_solved"].has("night") else int(run["inquiry_step"])
		return {"text": GamePreferences.text("밤의 추리 %d/%d") % [done, steps.size()], "share": 0.25 + 0.6 * done / steps.size()}
	return {"text": GamePreferences.text("폰을 살펴보는 중"), "share": 0.15 if run.get("call_handled", false) else 0.05}


static func price_label(case: CaseFile) -> String:
	if case.id == FREE_ID:
		return GamePreferences.ui("lobby.caseFreeBadge")
	if can_open(case):
		return GamePreferences.ui("store.purchased")
	return CaseStore.price_of(product_of(case))


static func won(amount: int) -> String:
	var digits := str(amount)
	if digits.length() > 3:
		digits = digits.insert(digits.length() - 3, ",")
	return "₩" + digits


## Records a non-consumable purchase. Starting a case over does not clear it.
## Returns true when the purchase is new to this device.
static func grant(product_id: String) -> bool:
	if product_id == "" or product_id not in product_ids():
		return false
	_load()
	if product_id in _owned:
		return false
	_owned.append(product_id)
	AutoSave.store(AutoSave.folder + OWNED, "\n".join(_owned).to_utf8_buffer())
	return true


## Takes back a purchase the App Store refunded.
static func revoke(product_id: String) -> void:
	_load()
	var at := _owned.find(product_id)
	if at < 0:
		return
	_owned.remove_at(at)
	AutoSave.store(AutoSave.folder + OWNED, "\n".join(_owned).to_utf8_buffer())


static func grant_pack() -> void:
	grant(PACK_ID)


static func owns_any_paid() -> bool:
	_load()
	return not _owned.is_empty()


static func _load() -> void:
	if _folder == AutoSave.folder:
		return
	_folder = AutoSave.folder
	_owned = PackedStringArray()
	var target := AutoSave.folder + OWNED
	if not FileAccess.file_exists(target):
		return
	for line in FileAccess.get_file_as_string(target).split("\n"):
		var id := line.strip_edges()
		if id != "" and id in product_ids() and id not in _owned:
			_owned.append(id)
