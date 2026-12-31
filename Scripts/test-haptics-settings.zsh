#!/bin/zsh
set -euo pipefail
cd "${0:A:h}/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Exercise the production model with an isolated settings directory.
sed '/^extension NSScreen {/,$d' PlayCover/Model/AppSettings.swift > "$tmp/main.swift"
cat >> "$tmp/main.swift" <<'SWIFT'
extension NSScreen { static func hasNotch() -> Bool { false } }
enum Shell { static func setMetalHUD(_ id: String, enabled: Bool) throws {} }
struct Log {
    static let shared = Log()
    func error(_ error: Error) { fatalError() }
    func log(_ message: String, isError: Bool = false) { fatalError(message) }
}
struct AppInfo { let bundleIdentifier: String }
enum PlayTools {
    static let playCoverContainer = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
}


let id = "com.gryphline.endfield.ios"
let model = AppSettings(AppInfo(bundleIdentifier: id))
var notifications = 0
let subscription = model.objectWillChange.sink { notifications += 1 }
for level: Float in [0, 0.5, 1, 1.4, 1.5] {
    let before = notifications
    model.settings.hapticsIntensity = level
    precondition(notifications > before)
    precondition(AppSettings(model.info).settings.hapticsIntensity == level)
}
print("Haptics intensity publishes and persists from 0% to 150%")
let encoder = PropertyListEncoder()
let decoder = PropertyListDecoder()
func roundTrip(_ settings: AppSettingsData) throws -> AppSettingsData {
    try decoder.decode(AppSettingsData.self, from: encoder.encode(settings))
}
var settings = try decoder.decode(AppSettingsData.self, from: encoder.encode(["bundleIdentifier": id]))
precondition(settings.hapticsEnabled && !settings.hapticsCoreHapticsProxy && !settings.waveformEnabled)
precondition(!settings.dualsenseHD && !settings.hdAudio && settings.hdStrength == 1 && settings.hdOverrides.isEmpty)
precondition(settings.hdTags == ["attack", "impact", "skill", "explosion"])
settings.dualsenseHD = true
settings.hdAudio = true
settings.hdTags = ["footstep"]
settings.hdOverrides = ["319": "footstep", "25": "ignore"]
settings.hdStrength = 0.65
settings = try roundTrip(settings)
precondition(!settings.shouldStartWriter(for: id))
precondition(settings.dualsenseHD && settings.hdAudio && settings.hdStrength == 0.65 && settings.hdTags == ["footstep"])
precondition(settings.hdOverrides == ["319": "footstep", "25": "ignore"])
let recent = HDRecentEvent.parse("""
123 EF-HD id=1 name=- tag=ignore
124 EF-HD id=0 name=bogus tag=attack
125 EF-HD id=2 name=Play_Hit tag=impact
126 EF-HD id=1 name=- tag=ignore
127 EF-EVENT new=123
""")
precondition(recent.map(\.id) == ["1", "2"] && recent.map(\.name) == ["", "Play_Hit"])
print("Dualsense HD defaults, categories, overrides and recent event picker passed")
settings.waveformEnabled = true
settings = try roundTrip(settings)
precondition(settings.shouldStartWriter(for: id))
precondition(!settings.shouldStartWriter(for: "other"))
settings.hapticsEnabled = false
settings = try roundTrip(settings)
precondition(!settings.shouldStartWriter(for: id))
settings.waveformEnabled = false
precondition(!settings.hapticsEndfieldMotion && !settings.hapticsEndfieldPCM)
if CommandLine.arguments.count == 2 {
    let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
    let existing = try roundTrip(decoder.decode(AppSettingsData.self, from: data))
    precondition(existing.shouldStartWriter(for: id))
}
print("Settings migration, round trip, opt-out and Endfield-only guard passed")
SWIFT
swiftc "$tmp/main.swift" PlayCover/Model/DiscordActivity.swift -o "$tmp/test"
"$tmp/test" "$@"
