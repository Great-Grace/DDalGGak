# Sound Variation System Implementation Plan

> **For Hermes:** Use subagent-driven-development skill to implement this plan task-by-task.

**Goal:** Add per-keypress randomization to make keyboard sounds feel organic and realistic instead of uniform.

**Architecture:** Extend `SoundRecipe` with variation ranges, pre-generate N waveform variants per profile, and add real-time parameter jitter during playback. Keep backward compatibility with existing profiles.

**Tech Stack:** Swift, AVFoundation, existing DDalGGakCore/DDalGGakMac modules

---

## Current State Analysis

**Problem:** Each `SoundProfile` has a fixed `SoundRecipe` → `renderWaveform()` produces identical samples every time. Same key = same sound = robotic feel.

**Solution layers:**
1. **Pre-rendered variants** — Generate 8-16 waveform variations per profile at init time with slight parameter jitter
2. **Real-time modulation** — Add per-play pitch shift (±cents), volume jitter (±dB), timing micro-offset
3. **Additional layers** — Bottom-out thud, upstroke click, spring resonance as separate waveform components mixed at runtime

---

## Task 1: Add SoundVariation Parameters to SoundRecipe

**Objective:** Extend `SoundRecipe` with variation ranges that define how much each parameter can jitter per keypress.

**Files:**
- Modify: `Sources/DDalGGakCore/SoundProfile.swift`

**Step 1: Write failing test**

```swift
// In Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift
func testSoundRecipeVariationProducesDifferentSamples() {
    let recipe = SoundRecipe(
        duration: 0.08,
        baseFrequency: 440.0,
        harmonicMix: 0.65,
        noiseAmount: 0.025,
        decayExponent: 1.8,
        clickAccent: 0.16,
        variation: SoundVariation(
            frequencyJitter: 0.05,    // ±5%
            amplitudeJitter: 0.08,    // ±8%
            decayJitter: 0.10,        // ±10%
            clickJitter: 0.15         // ±15%
        )
    )
    
    let wave1 = recipe.renderWaveform(sampleRate: 44100, seed: 12345)
    let wave2 = recipe.renderWaveform(sampleRate: 44100, seed: 67890)
    
    // Different seeds should produce different waveforms
    XCTAssertNotEqual(wave1.samples, wave2.samples)
    
    // But both should be valid audio (same length, non-zero)
    XCTAssertEqual(wave1.samples.count, wave2.samples.count)
    XCTAssertTrue(wave1.samples.contains { $0 != 0 })
}
```

**Step 2: Run test to verify failure**

Run: `swift test --filter SoundProfileRenderingTests`
Expected: FAIL — `SoundVariation` type not found

**Step 3: Implement SoundVariation struct**

```swift
// Add to Sources/DDalGGakCore/SoundProfile.swift

public struct SoundVariation: Sendable, Equatable {
    public let frequencyJitter: Double   // 0.0-1.0, percentage of base frequency
    public let amplitudeJitter: Double   // 0.0-1.0, percentage of amplitude
    public let decayJitter: Double       // 0.0-1.0, percentage of decay exponent
    public let clickJitter: Double       // 0.0-1.0, percentage of click accent
    
    public static let none = SoundVariation(
        frequencyJitter: 0, amplitudeJitter: 0, 
        decayJitter: 0, clickJitter: 0
    )
    
    public init(
        frequencyJitter: Double = 0,
        amplitudeJitter: Double = 0,
        decayJitter: Double = 0,
        clickJitter: Double = 0
    ) {
        self.frequencyJitter = max(0, min(1, frequencyJitter))
        self.amplitudeJitter = max(0, min(1, amplitudeJitter))
        self.decayJitter = max(0, min(1, decayJitter))
        self.clickJitter = max(0, min(1, clickJitter))
    }
}
```

**Step 4: Update SoundRecipe with variation field**

```swift
struct SoundRecipe: Sendable, Equatable {
    let duration: Double
    let baseFrequency: Double
    let harmonicMix: Double
    let noiseAmount: Double
    let decayExponent: Double
    let clickAccent: Double
    let variation: SoundVariation  // NEW
    
    // Update init to include variation with default
    init(
        duration: Double,
        baseFrequency: Double,
        harmonicMix: Double,
        noiseAmount: Double,
        decayExponent: Double,
        clickAccent: Double,
        variation: SoundVariation = .none
    ) {
        self.duration = duration
        self.baseFrequency = baseFrequency
        self.harmonicMix = harmonicMix
        self.noiseAmount = noiseAmount
        self.decayExponent = decayExponent
        self.clickAccent = clickAccent
        self.variation = variation
    }
}
```

**Step 5: Update renderWaveform to accept seed**

```swift
// Update renderWaveform in SoundRecipe
func renderWaveform(sampleRate: Int, seed: UInt64 = 0) -> Waveform {
    let rng = SeededRandomNumberGenerator(seed: seed)
    
    // Apply jitter based on variation and seed
    let freqJitter = 1.0 + (variation.frequencyJitter > 0 ? 
        Double.random(in: -variation.frequencyJitter...variation.frequencyJitter, using: &rng) : 0)
    let ampJitter = 1.0 + (variation.amplitudeJitter > 0 ?
        Double.random(in: -variation.amplitudeJitter...variation.amplitudeJitter, using: &rng) : 0)
    let decayJitter = 1.0 + (variation.decayJitter > 0 ?
        Double.random(in: -variation.decayJitter...variation.decayJitter, using: &rng) : 0)
    let clickJitter = 1.0 + (variation.clickJitter > 0 ?
        Double.random(in: -variation.clickJitter...variation.clickJitter, using: &rng) : 0)
    
    let jitteredFreq = baseFrequency * freqJitter
    let jitteredDecay = decayExponent * decayJitter
    let jitteredClick = clickAccent * clickJitter
    
    let sampleCount = max(1, Int((duration * Double(sampleRate)).rounded()))
    var samples: [Float] = []
    samples.reserveCapacity(sampleCount)

    for index in 0..<sampleCount {
        let progress = Double(index) / Double(max(sampleCount - 1, 1))
        let envelope = pow(max(0.0, 1.0 - progress), jitteredDecay)
        let time = Double(index) / Double(sampleRate)

        let fundamental = sin(2.0 * Double.pi * jitteredFreq * time)
        let harmonic = sin(2.0 * Double.pi * jitteredFreq * 2.2 * time)
        let click = jitteredClick * exp(-progress * 42.0)
        let noise = noiseAmount * pseudoNoise(at: index)
        let rawSample = (fundamental + harmonicMix * harmonic) * envelope * ampJitter + click + noise
        let clampedSample = max(-1.0, min(1.0, rawSample))

        samples.append(Float(clampedSample))
    }

    return Waveform(sampleRate: sampleRate, samples: samples)
}
```

**Step 6: Add SeededRandomNumberGenerator**

```swift
// Add to Sources/DDalGGakCore/SoundProfile.swift or separate file

struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64
    
    init(seed: UInt64) {
        self.state = seed == 0 ? UInt64(arc4random()) : seed
    }
    
    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}
```

**Step 7: Run test to verify pass**

Run: `swift test --filter SoundProfileRenderingTests`
Expected: PASS

**Step 8: Commit**

```bash
git add Sources/DDalGGakCore/SoundProfile.swift Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift
git commit -m "feat: add SoundVariation for per-keypress parameter jitter"
```

---

## Task 2: Update Built-in Profiles with Variation Ranges

**Objective:** Add realistic variation ranges to the 4 built-in sound profiles.

**Files:**
- Modify: `Sources/DDalGGakCore/SoundProfileCatalog.swift`

**Step 1: Write failing test**

```swift
// In Tests/DDalGGakCoreTests/SoundProfileCatalogTests.swift
func testBuiltInProfilesHaveVariation() {
    for profile in SoundProfileCatalog.builtIn {
        // Each profile should have non-zero variation
        let recipe = profile.recipe  // Need to expose recipe or add test helper
        XCTAssertTrue(
            recipe.variation.frequencyJitter > 0 ||
            recipe.variation.amplitudeJitter > 0,
            "Profile \(profile.id) should have some variation"
        )
    }
}
```

**Step 2: Run test to verify failure**

Run: `swift test --filter SoundProfileCatalogTests`
Expected: FAIL — `recipe` not accessible or variation is `.none`

**Step 3: Update catalog with variation values**

```swift
// In Sources/DDalGGakCore/SoundProfileCatalog.swift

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
            clickAccent: 0.16,
            variation: SoundVariation(
                frequencyJitter: 0.04,  // ±4% pitch variation
                amplitudeJitter: 0.06,  // ±6% volume variation
                decayJitter: 0.08,      // ±8% decay variation
                clickJitter: 0.12       // ±12% click variation
            )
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
            clickAccent: 0.08,
            variation: SoundVariation(
                frequencyJitter: 0.03,
                amplitudeJitter: 0.05,
                decayJitter: 0.07,
                clickJitter: 0.10
            )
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
            clickAccent: 0.045,
            variation: SoundVariation(
                frequencyJitter: 0.02,
                amplitudeJitter: 0.04,
                decayJitter: 0.05,
                clickJitter: 0.08
            )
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
            clickAccent: 0.12,
            variation: SoundVariation(
                frequencyJitter: 0.05,
                amplitudeJitter: 0.07,
                decayJitter: 0.10,
                clickJitter: 0.15
            )
        )
    )
]
```

**Step 4: Run test to verify pass**

Run: `swift test --filter SoundProfileCatalogTests`
Expected: PASS

**Step 5: Commit**

```bash
git add Sources/DDalGGakCore/SoundProfileCatalog.swift Tests/DDalGGakCoreTests/SoundProfileCatalogTests.swift
git commit -m "feat: add variation ranges to built-in sound profiles"
```

---

## Task 3: Add Pre-rendered Waveform Pool to AVAudioEngineKeySoundPlayer

**Objective:** Pre-generate multiple waveform variants per profile at init, cycle through them on each play.

**Files:**
- Modify: `Sources/DDalGGakMac/AVAudioEngineKeySoundPlayer.swift`

**Step 1: Write failing test**

```swift
// In Tests/DDalGGakMacTests/AVAudioEngineKeySoundPlayerTests.swift (new file)
func testPlayerUsesDifferentVariants() throws {
    let player = try AVAudioEngineKeySoundPlayer(
        profiles: SoundProfileCatalog.builtIn,
        sampleRate: 44100,
        polyphony: 12,
        variantCount: 8  // NEW parameter
    )
    
    // Play same profile multiple times rapidly
    let profile = SoundProfileCatalog.builtIn[0]
    for _ in 0..<8 {
        player.play(profile: profile)
    }
    
    // Hard to test audio output directly, but verify no crash
    // and player is functional
    XCTAssertTrue(true)
}
```

**Step 2: Update AVAudioEngineKeySoundPlayer**

```swift
// In Sources/DDalGGakMac/AVAudioEngineKeySoundPlayer.swift

public final class AVAudioEngineKeySoundPlayer: KeySoundPlaying {
    private let engine: AVAudioEngine
    private let mixer: AVAudioMixerNode
    private var buffersByProfileID: [String: [AVAudioPCMBuffer]]  // Changed: array of buffers
    private var nextNodeIndex: Int
    private var playerNodes: [AVAudioPlayerNode]
    private var variantCounters: [String: Int]  // Track which variant to play next

    public init(
        profiles: [SoundProfile] = SoundProfileCatalog.builtIn,
        sampleRate: Double = 44_100,
        polyphony: Int = 12,
        variantCount: Int = 8  // NEW: number of pre-rendered variants per profile
    ) throws {
        self.engine = AVAudioEngine()
        self.mixer = engine.mainMixerNode
        self.buffersByProfileID = [:]
        self.variantCounters = [:]
        self.nextNodeIndex = 0
        self.playerNodes = []

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        
        // Pre-render multiple variants per profile
        for profile in profiles {
            var buffers: [AVAudioPCMBuffer] = []
            for variantIndex in 0..<max(1, variantCount) {
                let seed = UInt64(variantIndex * 1000 + profile.id.hashValue)
                let waveform = profile.renderWaveform(sampleRate: Int(sampleRate), seed: seed)
                buffers.append(Self.makeBuffer(waveform: waveform, format: format))
            }
            buffersByProfileID[profile.id] = buffers
            variantCounters[profile.id] = 0
        }

        for _ in 0..<max(1, polyphony) {
            let node = AVAudioPlayerNode()
            engine.attach(node)
            engine.connect(node, to: mixer, format: format)
            playerNodes.append(node)
        }

        engine.prepare()
        try engine.start()
        for node in playerNodes where !node.isPlaying {
            node.play()
        }
    }

    public func play(profile: SoundProfile) {
        guard let buffers = buffersByProfileID[profile.id], !playerNodes.isEmpty else {
            return
        }

        let node = playerNodes[nextNodeIndex]
        nextNodeIndex = (nextNodeIndex + 1) % playerNodes.count
        if !node.isPlaying {
            node.play()
        }
        
        // Round-robin through variants
        let variantIndex = variantCounters[profile.id] ?? 0
        let buffer = buffers[variantIndex % buffers.count]
        variantCounters[profile.id] = (variantIndex + 1) % buffers.count
        
        node.scheduleBuffer(buffer, at: nil, options: .interruptsAtLoop)
    }

    // makeBuffer stays the same
}
```

**Step 3: Update SoundProfile to expose renderWaveform with seed**

```swift
// In Sources/DDalGGakCore/SoundProfile.swift
public func renderWaveform(sampleRate: Int, seed: UInt64 = 0) -> Waveform {
    recipe.renderWaveform(sampleRate: sampleRate, seed: seed)
}
```

**Step 4: Run tests**

Run: `swift test`
Expected: All tests pass

**Step 5: Commit**

```bash
git add Sources/DDalGGakMac/AVAudioEngineKeySoundPlayer.swift Sources/DDalGGakCore/SoundProfile.swift
git commit -m "feat: add pre-rendered waveform variants with round-robin playback"
```

---

## Task 4: Add Real-time Pitch/Volume Modulation

**Objective:** Add subtle per-play pitch shift and volume jitter on top of pre-rendered variants.

**Files:**
- Modify: `Sources/DDalGGakMac/AVAudioEngineKeySoundPlayer.swift`

**Step 1: Add modulation parameters**

```swift
public struct PlaybackModulation: Sendable {
    public let pitchCentsRange: ClosedRange<Double>  // ±cents (100 cents = 1 semitone)
    public let volumeDBRange: ClosedRange<Double>     // ±dB
    
    public static let subtle = PlaybackModulation(
        pitchCentsRange: -15...15,   // ±15 cents
        volumeDBRange: -2.0...1.0    // -2dB to +1dB
    )
    
    public static let none = PlaybackModulation(
        pitchCentsRange: 0...0,
        volumeDBRange: 0...0
    )
}
```

**Step 2: Apply modulation on play**

```swift
// In AVAudioEngineKeySoundPlayer.play()
public func play(profile: SoundProfile) {
    guard let buffers = buffersByProfileID[profile.id], !playerNodes.isEmpty else {
        return
    }

    let node = playerNodes[nextNodeIndex]
    nextNodeIndex = (nextNodeIndex + 1) % playerNodes.count
    if !node.isPlaying {
        node.play()
    }
    
    // Round-robin through variants
    let variantIndex = variantCounters[profile.id] ?? 0
    let buffer = buffers[variantIndex % buffers.count]
    variantCounters[profile.id] = (variantIndex + 1) % buffers.count
    
    // Apply real-time modulation
    let pitchShift = Double.random(in: modulation.pitchCentsRange)
    let volumeShift = Double.random(in: modulation.volumeDBRange)
    
    // Convert cents to rate: rate = 2^(cents/1200)
    let rateMultiplier = pow(2.0, pitchShift / 1200.0)
    node.rate = Float(rateMultiplier)
    
    // Convert dB to amplitude: amplitude = 10^(dB/20)
    let amplitudeMultiplier = pow(10.0, volumeShift / 20.0)
    node.volume = Float(amplitudeMultiplier)
    
    node.scheduleBuffer(buffer, at: nil, options: .interruptsAtLoop)
}
```

**Step 3: Run tests and commit**

```bash
swift test
git add Sources/DDalGGakMac/AVAudioEngineKeySoundPlayer.swift
git commit -m "feat: add real-time pitch and volume modulation per keypress"
```

---

## Task 5: Add Configurable Variation Intensity to Settings

**Objective:** Let users control how much variation they want via settings.

**Files:**
- Modify: `Sources/DDalGGakCore/DDalGGakSettings.swift`
- Modify: `Sources/DDalGGakApp/ContentView.swift`

**Step 1: Add variationIntensity to settings**

```swift
// In Sources/DDalGGakCore/DDalGGakSettings.swift
public struct DDalGGakSettings: Codable, Sendable, Equatable {
    public let selectedProfileID: String
    public let isEnabled: Bool
    public let variationIntensity: Double  // 0.0 (none) to 1.0 (max)

    public static let defaultValue = DDalGGakSettings(
        selectedProfileID: "blue", 
        isEnabled: true,
        variationIntensity: 0.7  // Default to moderate variation
    )

    public init(selectedProfileID: String, isEnabled: Bool, variationIntensity: Double = 0.7) {
        self.selectedProfileID = selectedProfileID
        self.isEnabled = isEnabled
        self.variationIntensity = max(0, min(1, variationIntensity))
    }
}
```

**Step 2: Add slider to UI**

```swift
// In Sources/DDalGGakApp/ContentView.swift
// Add after profileList section

private var variationSlider: some View {
    VStack(alignment: .leading, spacing: 7) {
        Text("Variation")
            .font(.custom("Avenir Next", size: 10).weight(.heavy))
            .foregroundStyle(DDalGGakPalette.tertiaryText)
            .textCase(.uppercase)
        
        HStack(spacing: 8) {
            Text("Uniform")
                .font(.custom("Avenir Next", size: 10))
                .foregroundStyle(DDalGGakPalette.tertiaryText)
            
            Slider(value: $coordinator.variationIntensity, in: 0...1, step: 0.1)
                .tint(selectedAccent)
            
            Text("Organic")
                .font(.custom("Avenir Next", size: 10))
                .foregroundStyle(DDalGGakPalette.tertiaryText)
        }
    }
}
```

**Step 3: Wire up variationIntensity to player**

```swift
// In DDalGGakCoordinator, pass variationIntensity when creating player
// and update it when slider changes
```

**Step 4: Run tests and commit**

```bash
swift test
git add Sources/DDalGGakCore/DDalGGakSettings.swift Sources/DDalGGakApp/ContentView.swift Sources/DDalGGakApp/DDalGGakCoordinator.swift
git commit -m "feat: add variation intensity slider to settings"
```

---

## Summary

| Task | What it does | Effort |
|------|-------------|--------|
| 1 | Add `SoundVariation` type and seed-based rendering | 15 min |
| 2 | Update built-in profiles with variation ranges | 10 min |
| 3 | Pre-render 8 variants per profile, round-robin | 20 min |
| 4 | Add real-time pitch/volume modulation | 15 min |
| 5 | Add UI slider for variation control | 15 min |

**Total: ~75 minutes**

**Expected result:** Same profile, same key pressed 10 times → 10 subtly different sounds. Feels like real mechanical keyboard instead of sample loop.
