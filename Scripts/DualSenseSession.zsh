#!/bin/zsh
# Spawned once NSWorkspace has returned the game's PID. Remain independent
# of PlayCover so closing its last window does not end waveform playback.
set -euo pipefail
unsetopt BG_NICE
umask 077
game=${1:?missing game pid}
[[ $game == <-> && $game -gt 1 ]] && kill -0 "$game" 2>/dev/null || exit 1
resources=${0:A:h}
writer="$resources/../Helpers/EndfieldPCM"
support="$HOME/Library/Application Support/PlayTools/EndfieldPCM"
cache="$HOME/Library/Containers/com.gryphline.endfield.ios/Data/Library/Caches"
mkdir -p "$support" "$cache"
# A second click on a running game must not truncate logs or replace a writer.
zmodload zsh/system
touch "$support/session.lock"
integer lockfd
zsystem flock -t 2 -f lockfd "$support/session.lock" || exit 0
kill -0 "$game" 2>/dev/null || exit 0
[[ -x "$writer" && -r "$resources/GameMode.awk" ]] || exit 1
args=(--serve "$cache/ef-pcm")
if [[ ${2:-} == --audio ]]; then args+=("$game"); fi
"$writer" "${args[@]}" 2>"$support/playback.log" &
child=$!
watcher=0
cleanup() {
    for pid in "$child" "$watcher"; do
        if (( pid > 0 )); then
            kill -TERM "$pid" 2>/dev/null || true
            wait "$pid" 2>/dev/null || true
        fi
    done
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
policy='process == "gamepolicyd" AND subsystem == "com.apple.gamepolicyd" AND (eventMessage BEGINSWITH "Daemon forwarding gameDidBecomeForeground" OR eventMessage BEGINSWITH "Game mode status is now" OR eventMessage BEGINSWITH "Game mode disabled." OR eventMessage BEGINSWITH "Game mode is now unavailable")'
print 'Waiting for macOS to confirm Game Mode.' >"$support/game-mode.log"
/usr/bin/log stream --style compact --predicate "$policy" \
    > >(/usr/bin/awk -v live=1 -v output="$support/game-mode.log" -f "$resources/GameMode.awk" >/dev/null) 2>/dev/null &
watcher=$!
while kill -0 "$game" 2>/dev/null; do
    kill -0 "$child" 2>/dev/null || exit 1
    /bin/sleep 1
done
