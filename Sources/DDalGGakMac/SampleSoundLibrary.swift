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

    public static func bundledSampleURL(for profileID: String) -> URL? {
        if let packagedSampleURL = packagedSampleURL(for: profileID) {
            return packagedSampleURL
        }
        guard Bundle.main.bundleURL.pathExtension != "app" else {
            return nil
        }
        for fileExtension in supportedExtensions {
            if let url = Bundle.module.url(forResource: profileID, withExtension: fileExtension) {
                return url
            }
            if let url = Bundle.module.url(
                forResource: profileID,
                withExtension: fileExtension,
                subdirectory: "BuiltInSamples"
            ) {
                return url
            }
        }
        return nil
    }

    private static func packagedSampleURL(for profileID: String) -> URL? {
        let directories = [
            Bundle.main.resourceURL?.appendingPathComponent("BuiltInSamples", isDirectory: true),
            Bundle.main.resourceURL
        ].compactMap { $0 }

        for directory in directories {
            for fileExtension in supportedExtensions {
                let candidate = directory.appendingPathComponent(profileID).appendingPathExtension(fileExtension)
                if FileManager.default.fileExists(atPath: candidate.path) {
                    return candidate
                }
            }
        }
        return nil
    }
}
