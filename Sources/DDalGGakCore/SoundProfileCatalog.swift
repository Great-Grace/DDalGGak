public enum SoundProfileCatalog {
    public static let builtIn: [SoundProfile] = [
        SoundProfile(
            id: "blue",
            displayName: "Blue Click",
            summary: "Sharp click with a bright switch accent.",
            recipe: SoundRecipe(
                layers: [
                    SoundLayer(frequency: 440.0, amplitude: 1.0, decayExponent: 1.8, waveType: .sine),
                    SoundLayer(frequency: 440.0 * 2.2, amplitude: 0.65, decayExponent: 1.8, waveType: .sine),
                    SoundLayer(frequency: 440.0, amplitude: 0.16, decayExponent: 1.8, waveType: .clickTransient),
                    SoundLayer(frequency: 0, amplitude: 0.025, decayExponent: 1.8, noiseAmount: 1.0, waveType: .noise),
                ],
                duration: 0.08
            )
        ),
        SoundProfile(
            id: "brown",
            displayName: "Brown Tactile",
            summary: "Rounded tactile bump with a quieter click.",
            recipe: SoundRecipe(
                layers: [
                    SoundLayer(frequency: 220.0, amplitude: 1.0, decayExponent: 2.0, waveType: .sine),
                    SoundLayer(frequency: 220.0 * 2.2, amplitude: 0.35, decayExponent: 2.0, waveType: .sine),
                    SoundLayer(frequency: 220.0, amplitude: 0.08, decayExponent: 2.0, waveType: .clickTransient),
                    SoundLayer(frequency: 0, amplitude: 0.015, decayExponent: 2.0, noiseAmount: 1.0, waveType: .noise),
                ],
                duration: 0.08
            )
        ),
        SoundProfile(
            id: "red",
            displayName: "Red Linear",
            summary: "Short smooth tap with minimal click.",
            recipe: SoundRecipe(
                layers: [
                    SoundLayer(frequency: 260.0, amplitude: 1.0, decayExponent: 2.3, waveType: .sine),
                    SoundLayer(frequency: 260.0 * 2.2, amplitude: 0.2, decayExponent: 2.3, waveType: .sine),
                    SoundLayer(frequency: 260.0, amplitude: 0.045, decayExponent: 2.3, waveType: .clickTransient),
                    SoundLayer(frequency: 0, amplitude: 0.008, decayExponent: 2.3, noiseAmount: 1.0, waveType: .noise),
                ],
                duration: 0.065
            )
        ),
        SoundProfile(
            id: "thock",
            displayName: "Deep Thock",
            summary: "Deeper keycap thock with a longer tail.",
            recipe: SoundRecipe(
                layers: [
                    SoundLayer(frequency: 165.0, amplitude: 1.0, decayExponent: 2.4, waveType: .sine),
                    SoundLayer(frequency: 165.0 * 2.2, amplitude: 0.25, decayExponent: 2.4, waveType: .sine),
                    SoundLayer(frequency: 165.0, amplitude: 0.12, decayExponent: 2.4, waveType: .clickTransient),
                    SoundLayer(frequency: 0, amplitude: 0.01, decayExponent: 2.4, noiseAmount: 1.0, waveType: .noise),
                ],
                duration: 0.09
            )
        )
    ]

    public static func resolve(id: String, in profiles: [SoundProfile] = builtIn) -> SoundProfile {
        profiles.first { $0.id == id } ?? builtIn[0]
    }
}
