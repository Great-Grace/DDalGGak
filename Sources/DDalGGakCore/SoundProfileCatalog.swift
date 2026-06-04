import Foundation

public enum SoundProfileCatalog {
    public static let builtIn: [SoundProfile] = [
        SoundProfile(
            id: "blue",
            displayName: "Blue Click",
            summary: "Sharp click with a bright switch accent.",
            recipe: SoundRecipe(
                duration: 0.08,
                baseFrequency: 440.0,
                harmonicMix: 0.65,
                noiseAmount: 0.025,
                decayExponent: 1.8,
                clickAccent: 0.16
            )
        ),
        SoundProfile(
            id: "brown",
            displayName: "Brown Tactile",
            summary: "Rounded tactile bump with a quieter click.",
            recipe: SoundRecipe(
                duration: 0.08,
                baseFrequency: 220.0,
                harmonicMix: 0.35,
                noiseAmount: 0.015,
                decayExponent: 2.0,
                clickAccent: 0.08
            )
        ),
        SoundProfile(
            id: "red",
            displayName: "Red Linear",
            summary: "Short smooth tap with minimal click.",
            recipe: SoundRecipe(
                duration: 0.065,
                baseFrequency: 260.0,
                harmonicMix: 0.2,
                noiseAmount: 0.008,
                decayExponent: 2.3,
                clickAccent: 0.045
            )
        ),
        SoundProfile(
            id: "thock",
            displayName: "Deep Thock",
            summary: "Deeper keycap thock with a longer tail.",
            recipe: SoundRecipe(
                duration: 0.09,
                baseFrequency: 165.0,
                harmonicMix: 0.25,
                noiseAmount: 0.01,
                decayExponent: 2.4,
                clickAccent: 0.12
            )
        )
    ]

    public static func resolve(id: String, in profiles: [SoundProfile] = builtIn) -> SoundProfile {
        profiles.first { $0.id == id } ?? builtIn[0]
    }

    public static func loadCustomProfiles() -> [SoundProfile] {
        let customDir = defaultCustomDirectoryURL()
        var customProfiles: [SoundProfile] = []
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: customDir.path) else {
            return []
        }
        guard let subdirs = try? fileManager.contentsOfDirectory(at: customDir, includingPropertiesForKeys: nil, options: .skipsHiddenFiles) else {
            return []
        }
        for subdir in subdirs {
            let configURL = subdir.appendingPathComponent("config.json")
            if fileManager.fileExists(atPath: configURL.path),
               let pack = try? MechvibesParser.parse(configURL: configURL) {
                let profile = SoundProfile(
                    id: "mechvibes_\(pack.id)",
                    displayName: pack.name,
                    summary: "Custom Soundpack",
                    recipe: SoundRecipe(duration: 0.1, baseFrequency: 0, harmonicMix: 0, noiseAmount: 0, decayExponent: 0, clickAccent: 0)
                )
                customProfiles.append(profile)
            }
        }
        return customProfiles
    }

    public static func defaultCustomDirectoryURL() -> URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
        return baseURL
            .appendingPathComponent("DDalGGak", isDirectory: true)
            .appendingPathComponent("CustomSoundpacks", isDirectory: true)
    }
}
