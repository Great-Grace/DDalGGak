public enum SoundProfileCatalog {
    public static let builtIn: [SoundProfile] = [
        blueClick,
        brownTactile,
        redLinear,
        deepThock
    ]

    // MARK: - Blue Click (Cherry MX Blue emulation)
    static let blueClick = SoundProfile(
        id: "blue",
        displayName: "Blue Click",
        summary: "Sharp clicky switch with click jacket snap.",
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
                decayJitter: 0.06
            )
        )
    )

    // MARK: - Brown Tactile (Cherry MX Brown emulation)
    static let brownTactile = SoundProfile(
        id: "brown",
        displayName: "Brown Tactile",
        summary: "Subtle tactile bump with soft scratch texture.",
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
                decayJitter: 0.05
            )
        )
    )

    // MARK: - Red Linear (Cherry MX Red emulation)
    static let redLinear = SoundProfile(
        id: "red",
        displayName: "Red Linear",
        summary: "Smooth linear switch with soft bottom-out.",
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
                decayJitter: 0.04
            )
        )
    )

    // MARK: - Deep Thock (Topre / Lubed Holy Panda emulation)
    static let deepThock = SoundProfile(
        id: "thock",
        displayName: "Deep Thock",
        summary: "Deep rounded thock with rubber dome compression.",
        recipe: SoundRecipe(
            layers: [
                // Layer 0: Deep thock body — very low frequency
                SoundLayer(
                    frequency: 120,
                    amplitude: 0.7,
                    decayExponent: 1.4,
                    delaySeconds: 0,
                    noiseAmount: 0.003,
                    waveType: .sine
                ),
                // Layer 1: Sub-bass rumble
                SoundLayer(
                    frequency: 75,
                    amplitude: 0.35,
                    decayExponent: 1.2,
                    delaySeconds: 0,
                    noiseAmount: 0,
                    waveType: .sine
                ),
                // Layer 2: Upper harmonic body
                SoundLayer(
                    frequency: 280,
                    amplitude: 0.3,
                    decayExponent: 2.0,
                    delaySeconds: 0,
                    noiseAmount: 0.005,
                    waveType: .sine
                ),
                // Layer 3: Slider friction texture (very subtle)
                SoundLayer(
                    frequency: 1800,
                    amplitude: 0.06,
                    decayExponent: 2.5,
                    delaySeconds: 0.005,
                    noiseAmount: 0.04,
                    waveType: .noise
                ),
            ],
            duration: 0.14,
            variation: SoundVariation(
                frequencyJitter: 0.04,
                amplitudeJitter: 0.07,
                decayJitter: 0.08
            )
        )
    )

    public static func resolve(id: String, in profiles: [SoundProfile] = builtIn) -> SoundProfile {
        profiles.first { $0.id == id } ?? builtIn[0]
    }
}
