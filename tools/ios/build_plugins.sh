#!/bin/bash
# Builds the two iOS plugins from pinned source and puts them in ios/plugins/. macOS with Xcode and SCons only.
# The built files are in the repository, so this is needed only after changing addons/admob_ios/*.patch,
# the plugin versions, or the Godot version.
#
#   tools/ios/build_plugins.sh          both
#   tools/ios/build_plugins.sh admob    only the ad plugin
#   tools/ios/build_plugins.sh iap      only the purchase plugin
#
# WORK=/folder      where source is downloaded (default build/ios-plugins, about 650 MB)
# OUT=/folder       where the result goes (default ios/plugins)
set -euo pipefail

GODOT_VERSION=4.8
GODOT_SHA256=c2686fa37cee39830d25424722d9d17a2c942e062efab5792cc0faeae43303d4
IAP_URL=https://github.com/hrk4649/godot_ios_plugin_iap
IAP_COMMIT=ce7c83759824a160afd61463c3718e8c138c46c0
ADMOB_URL=https://github.com/poingstudios/godot-admob-plugin
ADMOB_COMMIT=3f02e560213a1adc507d00050d03519c19825962
# Google Mobile Ads 13.13.0 and User Messaging Platform 3.1.0. The versions are ADS_VERSION and CONSENT_VERSION
# in addons/admob_ios/export.gd. Change them together.
ADS_COMMIT=1e305d74a0edcc8d74f7f2cae7a267e36d722ca2
CONSENT_COMMIT=13b248eaa73b7826f0efb1bcf455e251d65ecb1b

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
WORK=${WORK:-$ROOT/build/ios-plugins}
OUT=${OUT:-$ROOT/ios/plugins}
WHAT=${1:-all}
JOBS=$(sysctl -n hw.ncpu)
case $WHAT in all|admob|iap) ;; *) sed -n '2,12p' "$0"; exit 2 ;; esac
for tool in scons xcodebuild swift git; do
	command -v $tool >/dev/null || { echo "$tool is missing (brew install scons, or install Xcode)"; exit 1; }
done
mkdir -p "$WORK" "$OUT"
WORK=$(cd "$WORK" && pwd)
OUT=$(cd "$OUT" && pwd)
# Godot must not import what is downloaded under build/.
mkdir -p "$ROOT/build" && touch "$ROOT/build/.gdignore"

# Godot source with only the generated headers the plugins include. The engine itself is not built.
HEADERS=$WORK/godot
if [ ! -f "$HEADERS/.headers-$GODOT_VERSION" ]; then
	rm -rf "$HEADERS"
	name=godot-$GODOT_VERSION-stable
	url=https://github.com/godotengine/godot/releases/download/$GODOT_VERSION-stable
	(cd "$WORK" && curl -fsSLO "$url/$name.tar.xz" && echo "$GODOT_SHA256  $name.tar.xz" | shasum -a 256 -c -)
	tar -xf "$WORK/$name.tar.xz" -C "$WORK"
	mv "$WORK/$name" "$HEADERS"
	echo $GODOT_VERSION > "$HEADERS/GODOT_VERSION"
	(cd "$HEADERS" && scons platform=ios target=template_release arch=arm64 -j"$JOBS" \
		core/disabled_classes.gen.h core/extension/ext_wrappers.gen.h core/extension/gdextension_interface.gen.h \
		core/object/gdvirtual.gen.h core/profiling/profiling.gen.h core/version_generated.gen.h modules/modules_enabled.gen.h)
	touch "$HEADERS/.headers-$GODOT_VERSION"
fi

# A fresh clone every time, so an old patch never stays behind.
fetch() { # url commit folder
	rm -rf "$3"
	git clone -q "$1" "$3"
	git -C "$3" checkout -q "$2"
}

if [ "$WHAT" != admob ]; then
	src=$WORK/iap
	fetch $IAP_URL $IAP_COMMIT "$src"
	cd "$src/godot_ios_plugin_iap"
	ln -s "$HEADERS" godot
	./generate_static_library.sh
	to=$OUT/ios-in-app-purchase
	rm -rf "$to" && mkdir -p "$to"
	# The script also makes simulator slices. Only the iPhone one is shipped.
	for kind in release debug; do
		xcodebuild -create-xcframework -library "bin/ios_$kind.xcarchive/Products/usr/local/lib/ios-in-app-purchase.a" \
			-output "$to/ios-in-app-purchase.$kind.xcframework"
	done
	cp ios-in-app-purchase.gdip ../LICENSE "$to/"
fi

if [ "$WHAT" != iap ]; then
	src=$WORK/admob
	fetch $ADMOB_URL $ADMOB_COMMIT "$src"
	git -C "$src" apply "$ROOT/addons/admob_ios/tracking.patch"
	git -C "$src" apply "$ROOT/addons/admob_ios/native_cell.patch"
	cd "$src/platforms/ios"
	# Without the mediation sources only Google's own two packages are fetched.
	rm -rf src/mediation Package.resolved
	mkdir -p godot bin && swift package resolve && rmdir godot
	for commit in $ADS_COMMIT $CONSENT_COMMIT; do
		grep -q "$commit" Package.resolved || { echo "Google package commit $commit was not resolved:"; cat Package.resolved; exit 1; }
	done
	ln -s "$HEADERS" godot
	libs=bin/static_libraries/ads
	mkdir -p $libs/release $libs/debug
	scons -j"$JOBS" target=release arch=arm64 plugin=ads
	scons -j"$JOBS" target=release_debug arch=arm64 plugin=ads
	to=$OUT/admob
	rm -rf "$to" && mkdir -p "$to"
	for pair in release:release release_debug:debug; do
		kind=${pair##*:}
		cp "$libs/libpoing-godot-admob-ads.arm64-ios.${pair%%:*}.a" "$libs/$kind/libpoing-godot-admob-ads.a"
		strip -S "$libs/$kind/libpoing-godot-admob-ads.a"
		xcodebuild -create-xcframework -library "$libs/$kind/libpoing-godot-admob-ads.a" \
			-output "$to/poing-godot-admob-ads.$kind.xcframework"
	done
	cp "$ROOT/addons/admob_ios/admob.gdip" "$src/LICENSE" "$to/"
fi

find "$OUT" -name '*.a' -exec ls -l {} \;
echo "PLUGINS OK"
