//
//  AppIntegrity.swift
//  PlayCover
//

import Foundation

class AppIntegrity: ObservableObject {

    @Published var integrityOff: Bool = !AppIntegrity.insideAppsFolder

    func verifyAppIntegrity() {
        integrityOff = !AppIntegrity.insideAppsFolder
    }

    func moveToApps() {
        do {
            if let url = AppIntegrity.appUrl {
                if Self.isDualSenseBuild {
                    // Preserve any existing release. copyItem fails safely on a conflict.
                    try FileManager.default.createDirectory(
                        at: Self.expectedUrl.deletingLastPathComponent(), withIntermediateDirectories: true)
                } else {
                    FileManager.default.delete(at: Self.expectedUrl)
                }
                try FileManager.default.copyItem(at: url, to: AppIntegrity.expectedUrl)
                URL(fileURLWithPath: AppIntegrity.expectedUrl.path).openInFinder()
                FileManager.default.delete(at: url)
                    exit(0)
                }
            } catch {
                Log.shared.error(error)
        }
    }

    private static var appUrl: URL? {
        Bundle.main.resourceURL?.deletingLastPathComponent().deletingLastPathComponent()
    }

    static let isDualSenseBuild = Bundle.main.object(forInfoDictionaryKey: "PlayCoverDualSense") as? Bool == true ||
        Bundle.main.url(forResource: "DualSenseSession", withExtension: "zsh") != nil

    private static var expectedUrl: URL {
        if isDualSenseBuild {
            return FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Applications/PlayCover DualSense.app")
        }
        return URL(fileURLWithPath: "/Applications/PlayCover.app")
    }

    private static var insideAppsFolder: Bool {
        if let url = appUrl {
            if isDualSenseBuild {
                let directory = url.deletingLastPathComponent().standardizedFileURL.path
                return directory == expectedUrl.deletingLastPathComponent().standardizedFileURL.path ||
                    directory == "/Applications"
            }
            return url.path.contains("Xcode") || url.path.contains(expectedUrl.path)
        }
        return false
    }

}
