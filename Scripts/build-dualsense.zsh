#!/bin/zsh
# Build an arm64, locally signed app from sibling PlayCover and PlayTools trees.
set -euo pipefail
root=${0:A:h:h}
tools=${PLAYTOOLS_DIR:-"$root/../PlayTools"}
tools=${tools:A}
output=${1:-"$root/../dist"}
output=${output:A}
mkdir -p "$output"
work=$(mktemp -d /tmp/PlayCoverDS.XXXXXX)
trap 'rm -rf "$work"' EXIT
export FASTLANE=1
flags=(-configuration Release -skipPackageUpdates -disableAutomaticPackageResolution ARCHS=arm64)
cd "$tools"
xcodebuild -project PlayTools.xcodeproj -scheme PlayTools "${flags[@]}" \
    -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO SYMROOT="$work/toolBuild" build
sourceFramework="$work/toolBuild/Release-iphoneos/PlayTools.framework"
[[ -x "$sourceFramework/PlugIns/AKInterface.bundle/Contents/MacOS/AKInterface" ]]
cd "$root"
xcodebuild -project PlayCover.xcodeproj -scheme PlayCover "${flags[@]}" \
    -destination 'platform=macOS,arch=arm64' CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= \
    PLAYTOOLS_SOURCE="$sourceFramework" SYMROOT="$work/coverBuild" build
app="$work/coverBuild/Release/PlayCover.app"
contents="$app/Contents"
framework="$contents/Frameworks/PlayTools.framework"
# Fail the build if a cached Carthage framework was embedded instead.
for binary in "$sourceFramework/PlayTools" "$framework/PlayTools"; do
    xcrun otool -arch arm64 -s __TEXT __text "$binary" | tail -n +3 | shasum -a 256
done > "$work/text-hashes"
[[ $(sort -u "$work/text-hashes" | wc -l) -eq 1 ]]
xcrun vtool -show-build "$framework/PlayTools" | grep 'platform MACCATALYST'
strings "$framework/PlayTools" | grep -x hapticsEndfieldPCM
Scripts/embed-swift-runtime.zsh "$contents/Frameworks"
mkdir -p "$contents/Helpers"
plutil -replace NSAudioCaptureUsageDescription -string 'Dualsense HD uses Endfield audio during selected actions to drive controller vibration.' "$contents/Info.plist"
xcrun clang -arch arm64 -mmacosx-version-min=12.0 -O2 -Wall -Wextra -Werror -DMOTION_AUDIO -fobjc-arc \
    "$tools/Tools/DualSense/sender.c" "$tools/Tools/DualSense/texture.m" -framework AppKit \
    -framework IOKit -framework CoreAudio -framework CoreFoundation \
    -o "$contents/Helpers/EndfieldPCM"
codesign --force --sign - "$contents/Helpers/EndfieldPCM"
cp "$tools/Tools/DualSense/GameMode.awk" Scripts/DualSenseSession.zsh "$contents/Resources/"
plutil -replace PlayCoverDualSense -bool YES "$contents/Info.plist"
plutil -replace CFBundleDisplayName -string 'PlayCover DualSense' "$contents/Info.plist"
# Drop local build paths from debug symbols before signing the release.
plugin="$framework/PlugIns/AKInterface.bundle"
xcrun strip -S "$plugin/Contents/MacOS/AKInterface" "$framework/Versions/A/PlayTools" "$contents/MacOS/PlayCover"
codesign --force --sign - "$plugin"
codesign --force --sign - "$framework"
codesign --force --sign - --entitlements PlayCover/PlayCoverRelease.entitlements "$app"
codesign --verify --deep --strict --verbose "$app"
name="PlayCover DualSense.app"
mv "$app" "$work/$name"
archive="PlayCover-DualSense-arm64.zip"
ditto -c -k --sequesterRsrc --keepParent "$work/$name" "$work/$archive"
mv -f "$work/$archive" "$output/$archive"
cd "$output"
shasum -a 256 "$archive" > "$archive.sha256"
echo "Built $output/$archive"
