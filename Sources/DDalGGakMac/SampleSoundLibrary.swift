import Foundation

public struct SampleSoundLibrary: Sendable, Equatable {
    public static let supportedExtensions = ["wav", "caf", "aiff", "aif", "mp3", "m4a"]

    public let directoryURL: URL

    public init(directoryURL: URL) {
        self.directoryURL = directoryURL
    }

    public static func defaultDirectoryURL() -> URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
        return baseURL
            .appendingPathComponent("DDalGGak", isDirectory: true)
            .appendingPathComponent("Samples", isDirectory: true)
    }

    public func sampleURL(for profileID: String) -> URL? {
        for fileExtension in Self.supportedExtensions {
            let candidate = directoryURL.appendingPathComponent(profileID).appendingPathExtension(fileExtension)
            if FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
        }
        return nil
    }
}
