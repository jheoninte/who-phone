#!/bin/bash
# Makes the iPhone app from the current checkout. macOS with Xcode only.
#
#   tools/ios/build.sh              export, archive and check
#   tools/ios/build.sh --release    run the release gate, then archive locally
#   tools/ios/build.sh --validate   and ask Apple to validate it
#   tools/ios/build.sh --upload     and validate it, then upload it to TestFlight
#
# TEAM_ID=...   the Apple team ID. Not needed when export_presets.cfg already has it on this Mac.
#               Never commit it: this repository is public.
# GODOT=...     the Godot 4.8 binary
# FIREBASE_PLIST=...   private local iOS config, default ios/firebase/GoogleService-Info.plist
#
# Signing is automatic, with the Apple account that is signed in to Xcode. There is no key file.
set -euo pipefail

cd "$(dirname "$0")/../.."
MODE=${1:-}
case $MODE in ""|--release|--validate|--upload) ;; *) sed -n '2,14p' "$0"; exit 2 ;; esac
PRESETS=export_presets.cfg
PLIST=/usr/libexec/PlistBuddy

if [ -z "${GODOT:-}" ]; then
	for path in ~/dev-build/tools/godot-4.8/Godot.app /Applications/Godot.app; do
		[ -x "$path/Contents/MacOS/Godot" ] && GODOT=$path/Contents/MacOS/Godot && break
	done
fi
[ -n "${GODOT:-}" ] || { echo "Set GODOT to the Godot 4.8 binary."; exit 1; }
"$GODOT" --version | grep -q '^4\.8\.' || { echo "$GODOT is not Godot 4.8."; exit 1; }

if [ -n "$MODE" ]; then
	GODOT="$GODOT" bash tools/release_gate.sh
fi

value() { sed -n "s|^$1=\"\(.*\)\"|\1|p" $PRESETS | head -1; }
TEAM_ID=${TEAM_ID:-$(value application/app_store_team_id)}
[ -n "$TEAM_ID" ] || { echo "Set TEAM_ID to the Apple team ID."; exit 1; }
VERSION=$(value application/short_version)
BUILD=$(sed -n '/^name="iOS"/,$ s|^application/version="\(.*\)"|\1|p' $PRESETS | head -1)
BUNDLE=$(value application/bundle_identifier)
FIREBASE_PLIST=${FIREBASE_PLIST:-ios/firebase/GoogleService-Info.plist}
if [ -n "$MODE" ] && [ ! -f "$FIREBASE_PLIST" ]; then
	echo "Firebase config missing. Set FIREBASE_PLIST to this game's GoogleService-Info.plist."
	exit 1
fi
for lib in ios/plugins/admob/poing-godot-admob-ads ios/plugins/ios-in-app-purchase/ios-in-app-purchase; do
	[ -d "$lib.release.xcframework" ] || { echo "$lib is missing. Run tools/ios/build_plugins.sh."; exit 1; }
done

dir=build/ios-$BUILD
archive=build/who-phone-build$BUILD.xcarchive
# An archive made from this same commit is used again, so --upload can follow a run that only checked.
made=build/who-phone-build$BUILD.commit
commit=$(git rev-parse HEAD)
again=
if [ -e "$archive" ]; then
	[ -n "$MODE" ] && [ "$(cat "$made" 2>/dev/null)" = "$commit" ] ||
		{ echo "$archive is already there. Raise application/version, or move that archive away."; exit 1; }
	again=yes
fi
echo "== $BUNDLE $VERSION ($BUILD), $(git rev-parse --short HEAD)"
if [ -z "$again" ]; then
rm -rf "$dir" && mkdir -p "$dir"
# Without this Godot tries to read the icons of earlier builds.
touch build/.gdignore

# The team ID goes into the preset only while Godot exports.
kept=$(mktemp) && cp $PRESETS "$kept"
trap 'cp "$kept" $PRESETS; rm -f "$kept"' EXIT
sed -i '' "s|^application/app_store_team_id=.*|application/app_store_team_id=\"$TEAM_ID\"|" $PRESETS

"$GODOT" --headless --path . --import > "$dir/import.log" 2>&1 || { tail -30 "$dir/import.log"; exit 1; }
"$GODOT" --headless --path . --export-release "iOS" "$dir/who-phone.ipa" > "$dir/export.log" 2>&1 || { tail -30 "$dir/export.log"; exit 1; }
grep -E 'ERROR|WARNING' "$dir/export.log" || true
[ -d "$dir/who-phone.xcodeproj" ] || { echo "Godot made no Xcode project. See $dir/export.log."; exit 1; }

if [ -f "$FIREBASE_PLIST" ]; then
	ruby tools/ios/configure_firebase.rb "$dir/who-phone.xcodeproj" "$FIREBASE_PLIST" "$BUNDLE"
fi

echo "== archive"
xcodebuild archive -project "$dir/who-phone.xcodeproj" -scheme who-phone -configuration Release \
	-destination generic/platform=iOS -archivePath "$archive" -derivedDataPath build/dd-archive \
	-allowProvisioningUpdates CODE_SIGN_STYLE=Automatic DEVELOPMENT_TEAM="$TEAM_ID" "CODE_SIGN_IDENTITY=Apple Development" \
	> "$dir/archive.log" 2>&1 || { grep -E 'error:' "$dir/archive.log" || tail -30 "$dir/archive.log"; exit 1; }
echo "$commit" > "$made"
else
	echo "== using the archive already made from this commit"
fi

echo "== check"
app=$(ls -d "$archive"/Products/Applications/*.app)
info=$app/Info.plist
same() { [ "$2" = "$3" ] && echo "ok   $1: $2" || { echo "FAIL $1: $2, expected $3"; exit 1; }; }
has() { [ "$2" -gt 0 ] && echo "ok   $1" || { echo "FAIL $1"; exit 1; }; }
same bundle "$($PLIST -c 'Print CFBundleIdentifier' "$info")" "$BUNDLE"
same version "$($PLIST -c 'Print CFBundleShortVersionString' "$info")" "$VERSION"
same build "$($PLIST -c 'Print CFBundleVersion' "$info")" "$BUILD"
same "AdMob app" "$($PLIST -c 'Print GADApplicationIdentifier' "$info")" "$(sed -n 's|^ios/app_id="\(.*\)"|\1|p' project.godot)"
has "tracking text" "$($PLIST -c 'Print NSUserTrackingUsageDescription' "$info" | wc -c)"
same SKAdNetwork "$($PLIST -c 'Print SKAdNetworkItems' "$info" | grep -c skadnetwork)" 50
binary=$app/$($PLIST -c 'Print CFBundleExecutable' "$info")
has "purchase plugin" "$(strings - "$binary" | grep -c IOSInAppPurchase || true)"
has "ad plugin" "$(strings - "$binary" | grep -c PoingGodotAdMobNativeCell || true)"
if [ -f "$FIREBASE_PLIST" ]; then
	firebase_config="$app/GoogleService-Info.plist"
	same "Firebase bundle" "$($PLIST -c 'Print BUNDLE_ID' "$firebase_config")" "$BUNDLE"
	archived_id=$("$PLIST" -c 'Print GOOGLE_APP_ID' "$firebase_config")
	local_id=$("$PLIST" -c 'Print GOOGLE_APP_ID' "$FIREBASE_PLIST")
	[ "$archived_id" = "$local_id" ] || { echo "The archive has a different Firebase app configuration."; exit 1; }
	has "Firebase SDK bridge" "$(strings - "$binary" | grep -c SusininFirebaseAnalytics || true)"
	has "Godot Firebase bridge (rebuild AdMob plugin if missing)" "$(strings - "$binary" | grep -c firebase_log_event || true)"
fi
codesign --verify --deep --strict "$app" && echo "ok   signature"
du -sh "$app"

mkdir -p "$dir"
send() { # method folder
	sed -e "s|TEAM_ID|$TEAM_ID|" -e "s|METHOD|$1|" tools/ios/ExportOptions.plist > "$dir/$1.plist"
	xcodebuild -exportArchive -archivePath "$archive" -exportOptionsPlist "$dir/$1.plist" -exportPath "build/$2-$BUILD" -allowProvisioningUpdates
}
if [ "$MODE" = --validate ] || [ "$MODE" = --upload ]; then
	echo "== validate"
	send validation validate
fi
if [ "$MODE" = --upload ]; then
	echo "== upload"
	send app-store-connect upload
	echo "Uploaded $VERSION ($BUILD). Now raise application/version in $PRESETS and commit it."
fi
echo "BUILD OK $archive"
