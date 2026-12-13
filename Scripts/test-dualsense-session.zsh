#!/bin/zsh
# Test the packaged helper against two short-lived placeholder processes.
# No game, controller, real settings, or user library required.
set -euo pipefail
app=${1:?pass the path to PlayCover DualSense.app}
codesign --verify --strict --deep "$app"
tmp=$(mktemp -d /tmp/DS.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
session="$app/Contents/Resources/DualSenseSession.zsh"
for round in 1 2; do
    home="$tmp"
    if (( round == 2 )); then home="$tmp/long-account-name-for-socket-testing-终末地"; fi
    socket="$home/Library/Containers/com.gryphline.endfield.ios/Data/Library/Caches/ef-pcm"
    logfile="$home/Library/Application Support/PlayTools/EndfieldPCM/playback.log"
    sleep 4 &
    game=$!
    HOME="$home" /bin/zsh -f "$session" "$game" &
    supervisor=$!
    sleep 1
    [[ -S "$socket" ]]
    if (( round == 2 )); then [[ -S "$socket.link" ]]; fi
    grep -q 'PCM listener ready' "$logfile"
    if (( round == 1 )); then
        print 'first writer' >> "$logfile"
        HOME="$home" /bin/zsh -f "$session" "$game"
        grep -q 'first writer' "$logfile"
    fi
    wait "$game"
    wait "$supervisor"
    [[ ! -e "$socket" && ! -L "$socket.link" ]]
done
echo 'PASS bundled listener, duplicate launch, long path and cleanup'
