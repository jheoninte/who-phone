@tool
extends EditorExportPlugin
## The .gdip in ios/plugins links the AdMob bridge. A .gdip cannot name Swift packages, so they are added here.
## Without that plugin folder the export goes on with no ad SDK.

const GDIP := "res://ios/plugins/admob/admob.gdip"
const APP_ID := "ads/ios/app_id"
const UNIT := "ads/ios/rewarded_unit"
## What the system asks before the app may use the advertising identifier.
const TRACKING := "허용하면 관심사에 더 맞는 광고가 나옵니다. 허용하지 않아도 게임은 똑같이 할 수 있습니다."
## Saving the record card from the share sheet asks this first. Without the key iOS closes the app.
const SAVE_PHOTO := "기록 카드를 사진 앱에 저장합니다."
const TEST_PUBLISHER := "ca-app-pub-3940256099942544"
## The bridge is compiled against these exact versions.
const ADS_VERSION := "13.13.0"
const CONSENT_VERSION := "3.1.0"
## From https://developers.google.com/admob/ios/privacy/strategies (2026-12-28)
const NETWORKS: Array[String] = [
	"cstr6suwn9", "4fzdc2evr5", "2fnua5tdw4", "ydx93a7ass", "p78axxw29g",
	"v72qych5uu", "ludvb6z3bs", "cp8zw746q7", "3sh42y64q3", "c6k4g5qg8m",
	"s39g8k73mm", "wg4vff78zm", "3qy4746246", "f38h382jlk", "hs6bdukanm",
	"mlmmfzh3r3", "v4nxqhlyqp", "wzmmz9fp6w", "su67r6k2v3", "yclnxrl5pm",
	"t38b2kh725", "7ug5zh24hu", "gta9lk7p23", "vutu7akeur", "y5ghdn5j9k",
	"v9wttpbfk9", "n38lu8286q", "47vhws6wlr", "kbd757ywx3", "9t245vhmpl",
	"a2p9lx4jpn", "22mmun2rn5", "44jx6755aq", "k674qkevps", "4468km3ulz",
	"2u9pt9hc89", "8s468mfl3y", "klf5c3l5u5", "ppxm28t8ap", "kbmxgpxpgc",
	"uw77j35x4d", "578prtvx9j", "4dzt52r2t5", "tl55sbb4fm", "c3frkrj4fj",
	"e5fvkxwrpn", "8c4e2ghe7u", "3rd42ekr43", "97r2b46745", "3qcr597p9d",
]


func _get_name() -> String:
	return "WhoPhoneAdMob"


func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformIOS


func _export_begin(features: PackedStringArray, is_debug: bool, _path: String, _flags: int) -> void:
	if not features.has("ios"):
		return
	if not FileAccess.file_exists(GDIP):
		push_warning("AdMob: %s is missing, so this build has no ads." % GDIP)
		return
	var app_id := str(ProjectSettings.get_setting(APP_ID, ""))
	if not is_debug and (app_id.begins_with(TEST_PUBLISHER) or str(ProjectSettings.get_setting(UNIT, "")).begins_with(TEST_PUBLISHER)):
		push_warning("AdMob: this release build uses Google's test ads. Do not submit it to App Review.")
	add_apple_embedded_platform_spm_package("https://github.com/googleads/swift-package-manager-google-mobile-ads.git", ADS_VERSION, PackedStringArray(["GoogleMobileAds"]))
	add_apple_embedded_platform_spm_package("https://github.com/googleads/swift-package-manager-google-user-messaging-platform.git", CONSENT_VERSION, PackedStringArray(["GoogleUserMessagingPlatform"]))
	var plist := "<key>GADApplicationIdentifier</key><string>%s</string>\n<key>NSUserTrackingUsageDescription</key><string>%s</string>\n<key>NSPhotoLibraryAddUsageDescription</key><string>%s</string>\n<key>SKAdNetworkItems</key><array>\n" % [app_id, TRACKING, SAVE_PHOTO]
	for network in NETWORKS:
		plist += "<dict><key>SKAdNetworkIdentifier</key><string>%s.skadnetwork</string></dict>\n" % network
	add_apple_embedded_platform_plist_content(plist + "</array>\n")
