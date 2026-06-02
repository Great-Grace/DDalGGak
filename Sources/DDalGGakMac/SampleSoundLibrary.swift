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
        sampleURLs(for: profileID).first
    }

    public func sampleURLs(for profileID: String) -> [URL] {
        Self.sampleURLs(for: profileID, in: directoryURL)
    }

    public static func bundledSampleURL(for profileID: String) -> URL? {
        bundledSampleURLs(for: profileID).first
    }

    public static func bundledSampleURLs(for profileID: String) -> [URL] {
        if let packagedSampleURL = packagedSampleURL(for: profileID) {
            return packagedSampleURL
        }
        guard Bundle.main.bundleURL.pathExtension != "app" else {
            return []
        }
        var urls: [URL] = []
        for fileExtension in supportedExtensions {
            if let url = Bundle.module.url(forResource: profileID, withExtension: fileExtension) {
                urls.append(url)
            }
            if let url = Bundle.module.url(
                forResource: profileID,
                withExtension: fileExtension,
                subdirectory: "BuiltInSamples"
            ) {
                urls.append(url)
            }
        }
        if urls.isEmpty {
            urls.append(contentsOf: sampleURLs(
                for: profileID,
                in: Bundle.module.resourceURL?.appendingPathComponent("BuiltInSamples", isDirectory: true)
            ))
        }
        return urls.removingDuplicates()
    }

    private static func packagedSampleURL(for profileID: String) -> [URL]? {
        let directories = [
            Bundle.main.resourceURL?.appendingPathComponent("BuiltInSamples", isDirectory: true),
            Bundle.main.resourceURL
        ].compactMap { $0 }

        for directory in directories {
            let urls = sampleURLs(for: profileID, in: directory)
            if !urls.isEmpty {
                return urls
            }
        }
        return nil
    }

    private static func sampleURLs(for profileID: String, in directoryURL: URL?) -> [URL] {
        guard let directoryURL else {
            return []
        }
        let contents = (try? FileManager.default.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: nil
        )) ?? []

        return contents
            .filter { isSupportedSampleURL($0, profileID: profileID) }
            .sorted { left, right in
                left.lastPathComponent.localizedStandardCompare(right.lastPathComponent) == .orderedAscending
            }
    }

    private static func isSupportedSampleURL(_ url: URL, profileID: String) -> Bool {
        guard supportedExtensions.contains(url.pathExtension.lowercased()) else {
            return false
        }
        let stem = url.deletingPathExtension().lastPathComponent
        guard stem == profileID || stem.hasPrefix("\(profileID)-") else {
            return false
        }
        if stem == profileID {
            return true
        }
        let suffix = stem.dropFirst(profileID.count + 1)
        return !suffix.isEmpty && suffix.allSatisfy(\.isNumber)
    }
}

private extension Array where Element == URL {
    func removingDuplicates() -> [URL] {
        var seen = Set<String>()
        return filter { seen.insert($0.path).inserted }
    }
}
