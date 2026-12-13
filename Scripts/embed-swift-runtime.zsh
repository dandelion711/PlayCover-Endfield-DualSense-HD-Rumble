#!/bin/zsh
# The game loads the installed copy of PlayTools outside the launcher.
# Place the compatibility library on its existing @loader_path/Frameworks runpath.
set -euo pipefail
frameworks=${1:?path to the launcher Frameworks directory}
fw="$frameworks/PlayTools.framework"
version="$fw/Versions/A"
lib=libswiftCompatibilitySpan.dylib
[[ -f "$frameworks/$lib" && -x "$version/PlayTools" ]]
xcrun lipo -verify_arch arm64 "$frameworks/$lib"
xcrun otool -l "$version/PlayTools" | grep -F 'path @loader_path/Frameworks ('
mkdir -p "$version/Frameworks"
if [[ ! -e "$fw/Frameworks" ]]; then
    ln -s Versions/Current/Frameworks "$fw/Frameworks"
fi
cp "$frameworks/$lib" "$version/Frameworks/$lib"
codesign --force --sign - "$version/Frameworks/$lib"
codesign --force --sign - "$fw"
codesign --verify --strict --deep "$fw"
# Every non-system @rpath dependency must travel with the installed framework.
xcrun otool -L "$version/PlayTools" | awk 'NR>2 && $1 ~ /^@rpath\// {sub(/^@rpath\//,"",$1);print $1}' |
while read -r dep; do
    [[ -f "$version/Frameworks/$dep" ]] || { echo "Missing $dep" >&2; exit 1; }
done
