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
}
