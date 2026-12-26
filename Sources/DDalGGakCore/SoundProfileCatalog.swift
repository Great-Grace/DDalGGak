public enum SoundProfileCatalog {
    public static let builtIn: [SoundProfile] = [
        blueClick,
        brownTactile,
        redLinear,
        deepThock
    ]

    // MARK: - Kailh Box White (Clicky)
    static let blueClick = SoundProfile(
        id: "blue",
        displayName: "Kailh Box White",
        summary: "Crisp click-bar snap with high-tactility mechanical precision.",
        recipe: SoundRecipe(
            layers: [
                // Layer 0: Click jacket downstroke — sharp high-freq transient
                SoundLayer(
                    frequency: 3200,
                    amplitude: 0.7,
                    decayExponent: 5.0,
                    delaySeconds: 0,
                    noiseAmount: 0.02,
                    waveType: .clickTransient
                ),
                // Layer 1: Housing resonance body
                SoundLayer(
                    frequency: 350,
                    amplitude: 0.5,
                    decayExponent: 2.2,
                    delaySeconds: 0,
                    noiseAmount: 0.03,
                    waveType: .sine
                ),
                // Layer 2: Click jacket upstroke release
                SoundLayer(
                    frequency: 2800,
                    amplitude: 0.4,
                    decayExponent: 4.5,
                    delaySeconds: 0.055,
                    noiseAmount: 0.015,
                    waveType: .clickTransient
                ),
            ],
            duration: 0.12,
            variation: SoundVariation(
                frequencyJitter: 0.04,
                amplitudeJitter: 0.08,
                decayJitter: 0.06,
                clickJitter: 0.08
            )
        )
    )

    // MARK: - Cherry MX Brown (Tactile)
    static let brownTactile = SoundProfile(
        id: "brown",
        displayName: "Cherry MX Brown",
        summary: "Subtle tactile bump with classic PBT housing acoustic resonance.",
        recipe: SoundRecipe(
            layers: [
                // Layer 0: Tactile bump body — mid-frequency thud
                SoundLayer(
                    frequency: 420,
                    amplitude: 0.55,
                    decayExponent: 2.4,
                    delaySeconds: 0,
                    noiseAmount: 0.01,
                    waveType: .sine
                ),
                // Layer 1: Tactile leaf scratch texture
                SoundLayer(
                    frequency: 2800,
                    amplitude: 0.15,
                    decayExponent: 3.5,
                    delaySeconds: 0,
                    noiseAmount: 0.06,
                    waveType: .noise
                ),
                // Layer 2: Bottom-out thud
                SoundLayer(
                    frequency: 280,
                    amplitude: 0.35,
                    decayExponent: 2.8,
                    delaySeconds: 0.008,
                    noiseAmount: 0.005,
                    waveType: .sine
                ),
            ],
            duration: 0.07,
            variation: SoundVariation(
                frequencyJitter: 0.03,
                amplitudeJitter: 0.06,
                decayJitter: 0.05,
                clickJitter: 0.05
            )
        )
    )

    // MARK: - Cherry MX Red (Linear)
    static let redLinear = SoundProfile(
        id: "red",
        displayName: "Cherry MX Red",
        summary: "Smooth linear switch with direct bottom-out clack.",
        recipe: SoundRecipe(
            layers: [
                // Layer 0: Bottom-out impact — the main sound
                SoundLayer(
                    frequency: 480,
                    amplitude: 0.5,
                    decayExponent: 3.2,
                    delaySeconds: 0,
                    noiseAmount: 0.005,
                    waveType: .sine
                ),
                // Layer 1: Housing resonance
                SoundLayer(
                    frequency: 650,
                    amplitude: 0.25,
                    decayExponent: 2.5,
                    delaySeconds: 0,
                    noiseAmount: 0.003,
                    waveType: .sine
                ),
                // Layer 2: Spring ping (very subtle)
                SoundLayer(
                    frequency: 4200,
                    amplitude: 0.08,
                    decayExponent: 1.8,
                    delaySeconds: 0.003,
                    noiseAmount: 0,
                    waveType: .sine
                ),
            ],
            duration: 0.05,
            variation: SoundVariation(
                frequencyJitter: 0.02,
                amplitudeJitter: 0.05,
                decayJitter: 0.04,
                clickJitter: 0.03
            )
        )
    )

    // MARK: - NovelKeys Cream (Creamy Thock)
    static let deepThock = SoundProfile(
        id: "thock",
        displayName: "NovelKeys Cream",
        summary: "Deep marbly creamy thock with lubed mechanical switch acoustics.",
        recipe: SoundRecipe(
            layers: [
                // Layer 0: Keycap collision actuation transient
                SoundLayer(
                    frequency: 1800,
                    amplitude: 0.55,
                    decayExponent: 4.2,
                    delaySeconds: 0,
                    noiseAmount: 0.02,
                    waveType: .clickTransient
                ),
                // Layer 1: Keycap & housing chamber resonance
                SoundLayer(
                    frequency: 620,
                    amplitude: 0.45,
                    decayExponent: 3.2,
                    delaySeconds: 0,
                    noiseAmount: 0.01,
                    waveType: .sine
                ),
                // Layer 2: Solid bottom-out thock impact
                SoundLayer(
                    frequency: 310,
                    amplitude: 0.40,
                    decayExponent: 2.8,
                    delaySeconds: 0.002,
                    noiseAmount: 0.005,
                    waveType: .sine
                ),
                // Layer 3: Stem & rail lubrication friction texture
                SoundLayer(
                    frequency: 2200,
                    amplitude: 0.08,
                    decayExponent: 3.0,
                    delaySeconds: 0.003,
                    noiseAmount: 0.05,
                    waveType: .noise
                ),
            ],
            duration: 0.09,
            variation: SoundVariation(
                frequencyJitter: 0.03,
                amplitudeJitter: 0.06,
                decayJitter: 0.05,
                clickJitter: 0.04
            )
        )
    )

    private static let builtInByID: [String: SoundProfile] = Dictionary(
        uniqueKeysWithValues: builtIn.map { ($0.id, $0) }
    )

    public static func resolve(id: String) -> SoundProfile {
        builtInByID[id] ?? builtIn[0]
    }

    public static func resolve(id: String, in profiles: [SoundProfile]) -> SoundProfile {
        profiles.first { $0.id == id } ?? builtIn[0]
    }
}
