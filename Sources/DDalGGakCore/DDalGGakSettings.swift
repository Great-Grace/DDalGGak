import Foundation

public struct DDalGGakSettings: Codable, Sendable, Equatable {
    public let selectedProfileID: String
    public let isEnabled: Bool
    public let variationIntensity: Double
    public let volume: Double

    public static let defaultVariationIntensity = 0.5
    public static let defaultVolume = 0.8
    public static let defaultValue = DDalGGakSettings(selectedProfileID: "blue", isEnabled: true)

    public init(
        selectedProfileID: String,
        isEnabled: Bool,
        variationIntensity: Double = defaultVariationIntensity,
        volume: Double = defaultVolume
    ) {
        self.selectedProfileID = selectedProfileID
        self.isEnabled = isEnabled
        self.variationIntensity = Self.clamp(variationIntensity)
        self.volume = Self.clamp(volume)
    }

    private enum CodingKeys: String, CodingKey {
        case selectedProfileID, isEnabled, variationIntensity, volume
    }

    /// Keys added after the first release are optional so older settings files keep the user's choices.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            selectedProfileID: try container.decode(String.self, forKey: .selectedProfileID),
            isEnabled: try container.decode(Bool.self, forKey: .isEnabled),
            variationIntensity: try container.decodeIfPresent(Double.self, forKey: .variationIntensity)
                ?? Self.defaultVariationIntensity,
            volume: try container.decodeIfPresent(Double.self, forKey: .volume) ?? Self.defaultVolume
        )
    }

    private static func clamp(_ value: Double) -> Double {
        value.isFinite ? max(0, min(1, value)) : 0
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
        let fm = FileManager.default
        let directory = fileURL.deletingLastPathComponent()
        if !fm.fileExists(atPath: directory.path) {
            try fm.createDirectory(at: directory, withIntermediateDirectories: true)
        }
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
