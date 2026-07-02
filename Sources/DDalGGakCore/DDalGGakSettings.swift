import Foundation

public struct DDalGGakSettings: Codable, Sendable, Equatable {
    public let selectedProfileID: String
    public let isEnabled: Bool
    public let variationIntensity: Double

    public static let defaultValue = DDalGGakSettings(selectedProfileID: "blue", isEnabled: true, variationIntensity: 0.7)

    public init(selectedProfileID: String, isEnabled: Bool, variationIntensity: Double = 0.7) {
        self.selectedProfileID = selectedProfileID
        self.isEnabled = isEnabled
        self.variationIntensity = max(0, min(1, variationIntensity))
    }
}

public protocol SettingsStoring: Sendable {
    func load() throws -> DDalGGakSettings
    func save(_ settings: DDalGGakSettings) throws
}

public struct JSONSettingsStore: SettingsStoring {
    private let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load() throws -> DDalGGakSettings {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return .defaultValue
        }

        do {
            let data = try Data(contentsOf: fileURL)
            return try JSONDecoder().decode(DDalGGakSettings.self, from: data)
        } catch {
            return .defaultValue
        }
    }

    public func save(_ settings: DDalGGakSettings) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(settings)
        try data.write(to: fileURL, options: .atomic)
    }
}

public struct MigratingJSONSettingsStore: SettingsStoring {
    private let primaryStore: JSONSettingsStore
    private let legacyStore: JSONSettingsStore
    private let primaryURL: URL
    private let legacyURL: URL

    public init(primaryURL: URL, legacyURL: URL) {
        self.primaryURL = primaryURL
        self.legacyURL = legacyURL
        primaryStore = JSONSettingsStore(fileURL: primaryURL)
        legacyStore = JSONSettingsStore(fileURL: legacyURL)
    }

    public func load() throws -> DDalGGakSettings {
        guard !FileManager.default.fileExists(atPath: primaryURL.path),
              FileManager.default.fileExists(atPath: legacyURL.path) else {
            return try primaryStore.load()
        }

        let migratedSettings = try legacyStore.load()
        try primaryStore.save(migratedSettings)
        return migratedSettings
    }

    public func save(_ settings: DDalGGakSettings) throws {
        try primaryStore.save(settings)
    }
}
