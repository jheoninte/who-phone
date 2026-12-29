extends Node
## Talks to the App Store when the iOS purchase plugin is in the build.
## A release build without that store never unlocks a paid case by itself.

signal changed
signal notice(text: String)

const PLUGIN := "IOSInAppPurchase"

var listed := {}
var _plugin: Object
var _busy := false


func _ready() -> void:
	if not Engine.has_singleton(PLUGIN):
		return
	_plugin = Engine.get_singleton(PLUGIN)
	_plugin.response.connect(_on_response)
	_plugin.request("setAutoFinish", {"autoFinish": true})
	_plugin.request("startUpdateTask", {})
	refresh()


func price_of(product_id: String) -> String:
	if listed.has(product_id):
		return str(listed[product_id])
	if product_id == CaseShelf.PACK_ID:
		return CaseShelf.won(CaseShelf.PACK_WON)
	return CaseShelf.won(CaseShelf.CASE_WON)


func store_ready() -> bool:
	return _plugin != null


func refresh() -> void:
	if _plugin == null:
		return
	_plugin.request("products", {"productIDs": Array(CaseShelf.product_ids())})
	_plugin.request("purchasedProducts", {})


func buy(product_id: String) -> void:
	if _busy or product_id not in CaseShelf.product_ids():
		return
	if _plugin != null:
		_busy = true
		if int(_plugin.request("purchase", {"productID": product_id})) != 0:
			_busy = false
			notice.emit("결제를 시작하지 못했습니다.")
		return
	if OS.is_debug_build():
		CaseShelf.grant(product_id)
		changed.emit()
		notice.emit("테스트 빌드라서 결제 없이 열었습니다.")
		return
	notice.emit("결제는 아이폰 앱에서 할 수 있습니다.")


func restore() -> void:
	if _plugin != null:
		_plugin.request("appStoreSync", {})
		_plugin.request("purchasedProducts", {})
		return
	if CaseShelf.owns_any_paid():
		notice.emit("이 기기에 저장된 구입을 확인했습니다.")
		changed.emit()
		return
	if OS.is_debug_build():
		notice.emit("복원할 구입이 없습니다.")
		return
	notice.emit("결제는 아이폰 앱에서 할 수 있습니다.")


func _on_response(response_name: String, data: Dictionary) -> void:
	match response_name:
		"products":
			if str(data.get("result", "")) == "success":
				_read_prices(data.get("products", []))
			else:
				get_tree().create_timer(5.0).timeout.connect(refresh, CONNECT_ONE_SHOT)
		"purchase":
			_busy = false
			if str(data.get("result", "")) == "success" and str(data.get("revocationDate", "")) == "":
				CaseShelf.grant(str(data.get("productID", "")))
				changed.emit()
			else:
				notice.emit("결제가 끝나지 않았습니다.")
		"purchasedProducts":
			_grant_ids(data.get("productIDs", []))
		"transactionCurrentEntitlements", "transactionAll":
			var ids: Array = []
			for row in data.get("transactions", []):
				if row is Dictionary and str(row.get("revocationDate", "")) == "":
					ids.append(str(row.get("productID", "")))
			_grant_ids(ids)
		"appStoreSync":
			if str(data.get("result", "")) == "success":
				_plugin.request("purchasedProducts", {})
			else:
				notice.emit("구입 항목을 복원하지 못했습니다.")


func _read_prices(products: Variant) -> void:
	if products is not Array:
		return
	for product in products:
		if product is Dictionary and product.has("id") and product.has("displayPrice"):
			listed[str(product["id"])] = str(product["displayPrice"])
	changed.emit()


func _grant_ids(ids: Variant) -> void:
	if ids is not Array and ids is not PackedStringArray:
		return
	var gained := false
	for id in ids:
		var product_id := str(id)
		if product_id in CaseShelf.product_ids():
			CaseShelf.grant(product_id)
			gained = true
	if gained:
		changed.emit()
	elif not CaseShelf.owns_any_paid():
		notice.emit("복원할 구입이 없습니다.")
