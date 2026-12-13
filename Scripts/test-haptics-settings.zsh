#!/bin/zsh
set -euo pipefail
cd "${0:A:h}/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Test the actual Codable declaration without touching the user's library.
sed '/^class AppSettings {/,$d' PlayCover/Model/AppSettings.swift > "$tmp/main.swift"
cat >> "$tmp/main.swift" <<'SWIFT'
extension NSScreen { static func hasNotch() -> Bool { false } }
enum Shell { static func setMetalHUD(_ id: String, enabled: Bool) throws {} }
struct Log { static let shared = Log(); func error(_ error: Error) { fatalError() } }

let id = "com.gryphline.endfield.ios"
let encoder = PropertyListEncoder()
let decoder = PropertyListDecoder()
func roundTrip(_ settings: AppSettingsData) throws -> AppSettingsData {
    try decoder.decode(AppSettingsData.self, from: encoder.encode(settings))
}
var settings = try decoder.decode(AppSettingsData.self, from: encoder.encode(["bundleIdentifier": id]))
precondition(settings.hapticsEnabled && !settings.hapticsCoreHapticsProxy && !settings.waveformEnabled)
settings.waveformEnabled = true
settings = try roundTrip(settings)
precondition(settings.shouldStartWriter(for: id, version: "1.7.2"))
precondition(!settings.shouldStartWriter(for: id, version: "1.7.3"))
precondition(!settings.shouldStartWriter(for: "other", version: "1.7.2"))
settings.hapticsEnabled = false
settings = try roundTrip(settings)
precondition(!settings.shouldStartWriter(for: id, version: "1.7.2"))
settings.waveformEnabled = false
precondition(!settings.hapticsEndfieldMotion && !settings.hapticsEndfieldPCM)
if CommandLine.arguments.count == 2 {
    let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
    let existing = try roundTrip(decoder.decode(AppSettingsData.self, from: data))
    precondition(existing.shouldStartWriter(for: id, version: "1.7.2"))
}
print("Settings migration, round trip, opt-out and game/version guards passed")
SWIFT
swiftc "$tmp/main.swift" PlayCover/Model/DiscordActivity.swift -o "$tmp/test"
"$tmp/test" "$@"
