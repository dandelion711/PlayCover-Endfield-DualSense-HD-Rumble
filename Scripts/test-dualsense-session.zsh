#!/bin/zsh
# Test the packaged helper against two short-lived placeholder processes.
# No game, controller, real settings, or user library required.
set -euo pipefail
app=${1:?pass the path to PlayCover DualSense.app}
codesign --verify --strict --deep "$app"
tmp=$(mktemp -d /tmp/DS.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
session="$app/Contents/Resources/DualSenseSession.zsh"
socket="$tmp/Library/Containers/com.gryphline.endfield.ios/Data/Library/Caches/ef-pcm"
logfile="$tmp/Library/Application Support/PlayTools/EndfieldPCM/playback.log"
for round in 1 2; do
    sleep 4 &
    game=$!
    HOME="$tmp" /bin/zsh -f "$session" "$game" &
    supervisor=$!
    sleep 1
    [[ -S "$socket" ]]
    grep -q 'PCM listener ready' "$logfile"
    if (( round == 1 )); then
        print 'first writer' >> "$logfile"
        HOME="$tmp" /bin/zsh -f "$session" "$game"
        grep -q 'first writer' "$logfile"
    fi
    wait "$game"
    wait "$supervisor"
    [[ ! -e "$socket" ]]
done
echo 'PASS bundled listener, duplicate launch, cleanup and restart'
