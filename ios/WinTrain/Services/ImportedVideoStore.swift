import Foundation
import os

struct ImportedVideoStore {
    private enum DebugConfig {
        static let keepImportedVideosEnvKey = "WINTRAIN_DEBUG_KEEP_IMPORTED_VIDEOS"
    }

    private let fileManager: FileManager
    private let keepImportedVideos: Bool
    private static let logger = Logger(subsystem: "com.wintrain.app", category: "imported-video-store")

    init(fileManager: FileManager = .default, processInfo: ProcessInfo = .processInfo) {
        self.fileManager = fileManager
        self.keepImportedVideos = Self.loadKeepImportedVideos(from: processInfo)
    }

    func importVideo(from sourceURL: URL) throws -> URL {
        let destinationDirectory = try ensureDirectory(named: "ImportedVideos")
        let fileExtension = sourceURL.pathExtension.isEmpty ? "mp4" : sourceURL.pathExtension
        let destinationURL = destinationDirectory.appending(path: "\(UUID().uuidString).\(fileExtension)")

        let requiresScopedAccess = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if requiresScopedAccess {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        try fileManager.copyItem(at: sourceURL, to: destinationURL)
        if keepImportedVideos {
            Self.logger.info("Imported analysis video retained at path=\(destinationURL.path, privacy: .public)")
        }
        return destinationURL
    }

    func removeImportedVideo(at url: URL?) {
        guard let url else { return }
        if keepImportedVideos {
            Self.logger.info("Skipping imported analysis video cleanup for path=\(url.path, privacy: .public)")
            return
        }
        try? fileManager.removeItem(at: url)
    }

    private func ensureDirectory(named directoryName: String) throws -> URL {
        let baseDirectory = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDirectory = baseDirectory.appending(path: "WinTrain", directoryHint: .isDirectory)
        let destinationDirectory = appDirectory.appending(path: directoryName, directoryHint: .isDirectory)
        try fileManager.createDirectory(at: destinationDirectory, withIntermediateDirectories: true)
        return destinationDirectory
    }

    private static func loadKeepImportedVideos(from processInfo: ProcessInfo) -> Bool {
        let rawValue = processInfo.environment[DebugConfig.keepImportedVideosEnvKey]?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        switch rawValue {
        case "1", "true", "yes", "on":
            return true
        default:
            return false
        }
    }
}
