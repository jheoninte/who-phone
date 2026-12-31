extends Node
## Talks to the App Store when the iOS purchase plugin is in the build.
## A release build without that store never unlocks a paid case by itself.

signal changed
signal notice(text: String)

const PLUGIN := "IOSInAppPurchase"

var listed := {}
var _plugin: Object
var _busy := false
## Only a restore the player asked for reports its result. The check at launch stays quiet.
var _restoring := false


func _ready() -> void:
	if Engine.has_singleton(PLUGIN):
		attach(Engine.get_singleton(PLUGIN))


## StoreKit answers on its own thread, so every response waits for the main one.
func attach(plugin: Object) -> void:
	_plugin = plugin
	_plugin.response.connect(_on_response, CONNECT_DEFERRED)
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
		if _restoring:
			return
		_restoring = true
		if int(_plugin.request("appStoreSync", {})) != 0:
			_restoring = false
			notice.emit("구입 항목을 복원하지 못했습니다.")
		return
	if CaseShelf.owns_any_paid():
		notice.emit("이 기기에 저장된 구입을 확인했습니다.")
		changed.emit()
		return
	if OS.is_debug_build():
		notice.emit(GamePreferences.ui("store.restoreEmpty"))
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
			_purchase_answered(str(data.get("result", "")), str(data.get("productID", "")))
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
				_restoring = false
				notice.emit("구입 항목을 복원하지 못했습니다.")


func _purchase_answered(result: String, product_id: String) -> void:
	match result:
		"success":
			Analytics.access_changed("snapshot")
			if CaseShelf.grant(product_id):
				Analytics.access_changed("purchase")
			changed.emit()
			notice.emit("")
		"revoked":
			Analytics.access_changed("snapshot")
			CaseShelf.revoke(product_id)
			Analytics.access_changed("refund")
			changed.emit()
		"pending":
			notice.emit("구입 승인을 기다리고 있습니다. 승인되면 열립니다.")
		"userCancelled":
			notice.emit("결제를 취소했습니다.")
		_:
			notice.emit("결제가 끝나지 않았습니다.")


func _read_prices(products: Variant) -> void:
	if products is not Array:
		return
	var fresh := {}
	for product in products:
		if product is Dictionary and product.has("id") and product.has("displayPrice"):
			fresh[str(product["id"])] = str(product["displayPrice"])
	if fresh.is_empty() or fresh == listed:
		return
	listed = fresh
	changed.emit()


func _grant_ids(ids: Variant) -> void:
	if ids is not Array and ids is not PackedStringArray:
		return
	Analytics.access_changed("snapshot")
	var found := false
	var gained := false
	for id in ids:
		var product_id := str(id)
		if product_id in CaseShelf.product_ids():
			found = true
			gained = CaseShelf.grant(product_id) or gained
	if gained:
		Analytics.access_changed("restore" if _restoring else "store_sync")
		changed.emit()
	if _restoring:
		_restoring = false
		notice.emit(GamePreferences.ui("store.restoreSuccess" if found else "store.restoreEmpty"))
