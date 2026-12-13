#!/bin/zsh
# Exercise the production installer and checks against a disposable user home.
set -euo pipefail
app=${1:A}
cd "${0:A:h}/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
model=PlayCover/Utils/PlayTools.swift
{
    echo 'import Foundation'
    echo 'enum AppIntegrity { static let isDualSenseBuild = true }'
    sed -n '/^class PlayTools {/,/^    public static var playCoverContainer:/{ /public static var playCoverContainer:/!p; }' "$model"
    sed -n '/^    private static let installationLock/,/^    static func installInIPA/{ /static func installInIPA/!p; }' "$model"
    echo '}'
    sed -n '/^struct DualSenseComponents {/,$p' "$model"
} | sed 's/FileManager.default.homeDirectoryForCurrentUser/URL(fileURLWithPath: CommandLine.arguments[1])/g; s/Bundle.main.bundleURL/URL(fileURLWithPath: CommandLine.arguments[2])/g; s/Log.shared.log(/print(/g' > "$tmp/main.swift"
cat >> "$tmp/main.swift" <<'SWIFT'
let files = FileManager.default
let contents = URL(fileURLWithPath: CommandLine.arguments[2]).appendingPathComponent("Contents")
let installed = URL(fileURLWithPath: CommandLine.arguments[1]).appendingPathComponent("Library/Frameworks/PlayTools.framework")
func inspect() -> DualSenseComponents { .inspect(contents: contents, installed: installed) }
precondition(!inspect().ready)
try PlayTools.installOnSystem()
let checks = PlayTools.components
print("PlayTools", checks.framework, "runtime", checks.runtime, "writer", checks.helper)
precondition(checks.ready)
try files.removeItem(at: installed.appendingPathComponent("Frameworks/libswiftCompatibilitySpan.dylib"))
precondition(!inspect().runtime)
try PlayTools.installOnSystem()
precondition(PlayTools.components.ready)
try files.removeItem(at: installed.appendingPathComponent("PlugIns/AKInterface.bundle"))
precondition(!inspect().framework)
try PlayTools.installOnSystem()
precondition(PlayTools.components.ready)
try files.removeItem(at: contents.appendingPathComponent("Helpers/EndfieldPCM"))
try PlayTools.installOnSystem()
precondition(!PlayTools.components.helper && PlayTools.components.framework && PlayTools.components.runtime)
print("PASS fresh install, runtime and plugin repair, missing helper")
SWIFT
ditto "$app" "$tmp/Test.app"
swiftc "$tmp/main.swift" -o "$tmp/test"
"$tmp/test" "$tmp/home" "$tmp/Test.app"
