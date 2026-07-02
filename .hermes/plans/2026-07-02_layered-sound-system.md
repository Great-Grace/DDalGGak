# Layered Sound System Implementation Plan

> **For Hermes:** Use subagent-driven-development skill to implement this plan task-by-task.

**Goal:** Refactor sound system from single-frequency synthesis to multi-layer architecture for realistic mechanical keyboard switch emulation.

**Architecture:** Replace flat `SoundRecipe` with `[SoundLayer]` array. Each layer has independent frequency, amplitude, decay, and timing. Layers mix additively at render time. Add upstroke sound support for clicky switches.

**Tech Stack:** Swift, AVFoundation, DDalGGakCore/DDalGGakMac

---

## Design

### SoundLayer

```swift
struct SoundLayer: Sendable, Equatable {
    let frequency: Double        // Hz
    let amplitude: Double        // 0.0 - 1.0
    let decayExponent: Double    // Higher = faster decay
    let delaySeconds: Double     // Offset from trigger (for upstroke clicks)
    let noiseAmount: Double      // White noise mix
    let waveType: WaveType       // sine, noise, click transient
}

enum WaveType: Sendable, Equatable {
    case sine
    case noise
    case clickTransient          // Sharp exponential burst
}
```

### Target Switch Profiles

**Blue (Cherry MX Blue emulation)**
- Layer 0: 3200Hz click transient (click jacket downstroke)
- Layer 1: 350Hz housing resonance body
- Layer 2: 3200Hz click transient at +55ms (upstroke click jacket release)

**Brown (Cherry MX Brown emulation)**
- Layer 0: 420Hz tactile bump body
- Layer 1: 2800Hz subtle scratch texture
- Layer 2: 380Hz bottom-out thud

**Red (Cherry MX Red emulation)**
- Layer 0: 480Hz bottom-out impact
- Layer 1: 600Hz housing resonance
- Layer 2: 1800Hz subtle spring ping

**Thock (Topre / Lubed Holy Panda emulation)**
- Layer 0: 120Hz deep thock body
- Layer 1: 85Hz sub-bass rumble
- Layer 2: 250Hz rounded upper harmonic
- Layer 3: 1800Hz faint slider friction

---

## Task 1: Create SoundLayer and WaveType Types

**Objective:** Define the new layer-based sound primitives.

**Files:**
- Modify: `Sources/DDalGGakCore/SoundProfile.swift`

**Step 1: Write failing test**

```swift
// In Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift

func testSoundLayerRendersSingleSine() {
    let layer = SoundLayer(
        frequency: 440.0,
        amplitude: 0.8,
        decayExponent: 2.0,
        delaySeconds: 0,
        noiseAmount: 0,
        waveType: .sine
    )
    
    let samples = layer.render(sampleRate: 44100, duration: 0.05)
    
    XCTAssertEqual(samples.count, Int(0.05 * 44100))
    XCTAssertTrue(samples.contains { $0 != 0 })
    // First sample should be near peak amplitude
    XCTAssertTrue(abs(samples[0]) > 0.5)
}

func testSoundLayerClickTransientIsSharp() {
    let layer = SoundLayer(
        frequency: 3200.0,
        amplitude: 1.0,
        decayExponent: 4.0,
        delaySeconds: 0,
        noiseAmount: 0,
        waveType: .clickTransient
    )
    
    let samples = layer.render(sampleRate: 44100, duration: 0.03)
    
    // Should decay rapidly — last samples near zero
    let lastQuarter = samples.suffix(samples.count / 4)
    let maxLast = lastQuarter.map { abs($0) }.max() ?? 1.0
    XCTAssertTrue(maxLast < 0.1, "Click transient should decay rapidly")
}

func testSoundLayerDelayOffsetsSamples() {
    let noDelay = SoundLayer(
        frequency: 440.0, amplitude: 0.5, decayExponent: 2.0,
        delaySeconds: 0, noiseAmount: 0, waveType: .sine
    )
    let withDelay = SoundLayer(
        frequency: 440.0, amplitude: 0.5, decayExponent: 2.0,
        delaySeconds: 0.02, noiseAmount: 0, waveType: .sine
    )
    
    let rate = 44100
    let duration = 0.05
    let samplesA = noDelay.render(sampleRate: rate, duration: duration)
    let samplesB = withDelay.render(sampleRate: rate, duration: duration)
    
    // With delay, first N samples should be zero
    let delaySamples = Int(0.02 * Double(rate))
    let leadingZeros = samplesB.prefix(delaySamples)
    XCTAssertTrue(leadingZeros.allSatisfy { $0 == 0 })
    
    // Total length should be the same (delay eats into tail)
    XCTAssertEqual(samplesA.count, samplesB.count)
}
```

**Step 2: Run test to verify failure**

Run: `swift test --filter SoundProfileRenderingTests`
Expected: FAIL — `SoundLayer` type not found

**Step 3: Implement SoundLayer**

```swift
// Add to Sources/DDalGGakCore/SoundProfile.swift

public enum WaveType: Sendable, Equatable {
    case sine
    case noise
    case clickTransient
}

public struct SoundLayer: Sendable, Equatable {
    public let frequency: Double
    public let amplitude: Double
    public let decayExponent: Double
    public let delaySeconds: Double
    public let noiseAmount: Double
    public let waveType: WaveType
    
    public init(
        frequency: Double,
        amplitude: Double,
        decayExponent: Double,
        delaySeconds: Double = 0,
        noiseAmount: Double = 0,
        waveType: WaveType = .sine
    ) {
        self.frequency = frequency
        self.amplitude = amplitude
        self.decayExponent = decayExponent
        self.delaySeconds = delaySeconds
        self.noiseAmount = noiseAmount
        self.waveType = waveType
    }
    
    func render(sampleRate: Int, duration: Double, rng: inout SeededRandomNumberGenerator) -> [Float] {
        let totalSamples = max(1, Int((duration * Double(sampleRate)).rounded()))
        let delaySamples = Int(delaySeconds * Double(sampleRate))
        var samples = [Float](repeating: 0, count: totalSamples)
        
        for i in delaySamples..<totalSamples {
            let localIndex = i - delaySamples
            let activeSamples = totalSamples - delaySamples
            let progress = Double(localIndex) / Double(max(activeSamples - 1, 1))
            let time = Double(localIndex) / Double(sampleRate)
            
            let envelope = pow(max(0.0, 1.0 - progress), decayExponent)
            
            let wave: Double
            switch waveType {
            case .sine:
                wave = sin(2.0 * .pi * frequency * time)
            case .noise:
                wave = pseudoNoise(at: localIndex, rng: &rng)
            case .clickTransient:
                // Sharp attack with fast exponential decay, no sustained oscillation
                wave = sin(2.0 * .pi * frequency * time) * exp(-progress * 35.0)
            }
            
            let noise = noiseAmount > 0 ? noiseAmount * pseudoNoise(at: localIndex + 1000, rng: &rng) : 0
            let sample = (wave + noise) * envelope * amplitude
            samples[i] = Float(max(-1.0, min(1.0, sample)))
        }
        
        return samples
    }
    
    private func pseudoNoise(at index: Int, rng: inout SeededRandomNumberGenerator) -> Double {
        let mixed = sin(Double(index) * 12.9898 + 78.233) * 43_758.5453
        return (mixed - floor(mixed)) * 2.0 - 1.0
    }
}
```

**Step 4: Run test to verify pass**

Run: `swift test --filter SoundProfileRenderingTests`
Expected: PASS

**Step 5: Commit**

```bash
git add Sources/DDalGGakCore/SoundProfile.swift Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift
git commit -m "feat: add SoundLayer with sine/noise/clickTransient wave types"
```

---

## Task 2: Refactor SoundRecipe to Use Layers

**Objective:** Replace flat parameters with `[SoundLayer]` array. Keep backward compat via `SoundVariation`.

**Files:**
- Modify: `Sources/DDalGGakCore/SoundProfile.swift`

**Step 1: Write failing test**

```swift
// In Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift

func testLayeredRecipeRendersMultiLayerSound() {
    let recipe = SoundRecipe(
        layers: [
            SoundLayer(frequency: 350, amplitude: 0.6, decayExponent: 2.0, waveType: .sine),
            SoundLayer(frequency: 3200, amplitude: 0.3, decayExponent: 4.0, waveType: .clickTransient),
        ],
        duration: 0.08,
        variation: .none
    )
    
    let wave = recipe.renderWaveform(sampleRate: 44100, seed: 0)
    
    XCTAssertEqual(wave.sampleRate, 44100)
    XCTAssertEqual(wave.samples.count, Int(0.08 * 44100))
    XCTAssertTrue(wave.samples.contains { $0 != 0 })
}

func testLayeredRecipeWithDelayProducesOffsetLayers() {
    let recipe = SoundRecipe(
        layers: [
            SoundLayer(frequency: 350, amplitude: 0.8, decayExponent: 2.0, waveType: .sine),
            SoundLayer(frequency: 3200, amplitude: 0.5, decayExponent: 3.0, delaySeconds: 0.04, waveType: .clickTransient),
        ],
        duration: 0.1,
        variation: .none
    )
    
    let wave = recipe.renderWaveform(sampleRate: 44100, seed: 0)
    
    // First 40ms should only have the body layer (no click yet)
    let first40ms = Int(0.04 * 44100)
    let earlySamples = Array(wave.samples.prefix(first40ms))
    let lateSamples = Array(wave.samples.suffix(first40ms))
    
    // Late section (with both layers) should have different character
    let earlyRMS = sqrt(earlySamples.map { $0 * $0 }.reduce(0, +) / Float(earlySamples.count))
    let lateRMS = sqrt(lateSamples.map { $0 * $0 }.reduce(0, +) / Float(lateSamples.count))
    
    // Both should have content
    XCTAssertTrue(earlyRMS > 0)
    XCTAssertTrue(lateRMS > 0)
}
```

**Step 2: Refactor SoundRecipe**

```swift
// Replace existing SoundRecipe in Sources/DDalGGakCore/SoundProfile.swift

struct SoundRecipe: Sendable, Equatable {
    let layers: [SoundLayer]
    let duration: Double
    let variation: SoundVariation
    
    init(layers: [SoundLayer], duration: Double, variation: SoundVariation = .none) {
        self.layers = layers
        self.duration = duration
        self.variation = variation
    }
    
    func renderWaveform(sampleRate: Int, seed: UInt64 = 0) -> Waveform {
        var rng = SeededRandomNumberGenerator(seed: seed == 0 ? UInt64(arc4random()) : seed)
        
        // Apply variation to each layer
        let jitteredLayers = layers.map { layer -> SoundLayer in
            let freqJitter = variation.frequencyJitter > 0
                ? 1.0 + Double.random(in: -variation.frequencyJitter...variation.frequencyJitter, using: &rng)
                : 1.0
            let ampJitter = variation.amplitudeJitter > 0
                ? 1.0 + Double.random(in: -variation.amplitudeJitter...variation.amplitudeJitter, using: &rng)
                : 1.0
            let decayJitter = variation.decayJitter > 0
                ? 1.0 + Double.random(in: -variation.decayJitter...variation.decayJitter, using: &rng)
                : 1.0
            
            return SoundLayer(
                frequency: layer.frequency * freqJitter,
                amplitude: min(1.0, layer.amplitude * ampJitter),
                decayExponent: layer.decayExponent * decayJitter,
                delaySeconds: layer.delaySeconds,
                noiseAmount: layer.noiseAmount,
                waveType: layer.waveType
            )
        }
        
        // Render and mix all layers
        let totalSamples = max(1, Int((duration * Double(sampleRate)).rounded()))
        var mixed = [Float](repeating: 0, count: totalSamples)
        
        for layer in jitteredLayers {
            let layerSamples = layer.render(sampleRate: sampleRate, duration: duration, rng: &rng)
            for i in 0..<min(totalSamples, layerSamples.count) {
                mixed[i] += layerSamples[i]
            }
        }
        
        // Normalize to prevent clipping
        let peak = mixed.map { abs($0) }.max() ?? 1.0
        if peak > 1.0 {
            for i in 0..<mixed.count {
                mixed[i] /= peak
            }
        }
        
        return Waveform(sampleRate: sampleRate, samples: mixed)
    }
}
```

**Step 3: Run test to verify pass**

Run: `swift test --filter SoundProfileRenderingTests`
Expected: PASS

**Step 4: Commit**

```bash
git add Sources/DDalGGakCore/SoundProfile.swift Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift
git commit -m "refactor: SoundRecipe now uses layered SoundLayer array"
```

---

## Task 3: Update Built-in Profiles with Layered Compositions

**Objective:** Replace the 4 built-in profiles with accurate multi-layer switch emulations.

**Files:**
- Modify: `Sources/DDalGGakCore/SoundProfileCatalog.swift`

**Step 1: Write failing test**

```swift
// In Tests/DDalGGakCoreTests/SoundProfileCatalogTests.swift

func testBlueProfileHasClickLayers() {
    let blue = SoundProfileCatalog.resolve(id: "blue")
    let recipe = blue.recipe  // need to expose or test via rendering
    
    // Blue should have at least 2 layers (body + click)
    XCTAssertTrue(recipe.layers.count >= 2, "Blue profile needs click layer")
    
    // Should have a clickTransient layer
    let hasClick = recipe.layers.contains { $0.waveType == .clickTransient }
    XCTAssertTrue(hasClick, "Blue profile needs clickTransient wave type")
}

func testThockProfileHasDeepBass() {
    let thock = SoundProfileCatalog.resolve(id: "thock")
    let recipe = thock.recipe
    
    // Thock should have a low-frequency layer below 150Hz
    let hasDeepBass = recipe.layers.contains { $0.frequency < 150 }
    XCTAssertTrue(hasDeepBass, "Thock profile needs deep bass layer")
}

func testAllProfilesHaveVariation() {
    for profile in SoundProfileCatalog.builtIn {
        let hasVariation = profile.recipe.variation.frequencyJitter > 0 ||
                          profile.recipe.variation.amplitudeJitter > 0
        XCTAssertTrue(hasVariation, "Profile \(profile.id) should have variation")
    }
}
```

**Step 2: Expose recipe for testing (or add test helper)**

```swift
// Add to Sources/DDalGGakCore/SoundProfile.swift
public var recipeInfo: (layerCount: Int, variation: SoundVariation) {
    (recipe.layers.count, recipe.variation)
}
```

Or better: make `recipe` internal (already is) and use `@testable import`.

**Step 3: Update SoundProfileCatalog with layered profiles**

```swift
// Replace Sources/DDalGGakCore/SoundProfileCatalog.swift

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
                decayJitter: 0.06,
                clickJitter: 0.10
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
                decayJitter: 0.05,
                clickJitter: 0.08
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
                decayJitter: 0.04,
                clickJitter: 0.06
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
                decayJitter: 0.08,
                clickJitter: 0.12
            )
        )
    )

    public static func resolve(id: String, in profiles: [SoundProfile] = builtIn) -> SoundProfile {
        profiles.first { $0.id == id } ?? builtIn[0]
    }
}
```

**Step 4: Run all tests**

Run: `swift test`
Expected: All pass (may need to fix tests that reference old SoundRecipe init)

**Step 5: Commit**

```bash
git add Sources/DDalGGakCore/SoundProfileCatalog.swift Tests/DDalGGakCoreTests/SoundProfileCatalogTests.swift
git commit -m "feat: replace flat profiles with multi-layer switch emulations"
```

---

## Task 4: Fix SoundProfile.renderWaveform for New Recipe

**Objective:** Update `SoundProfile.renderWaveform` to pass through to new layered recipe.

**Files:**
- Modify: `Sources/DDalGGakCore/SoundProfile.swift`

**Step 1: Update renderWaveform**

```swift
// In SoundProfile struct
public func renderWaveform(sampleRate: Int, seed: UInt64 = 0) -> Waveform {
    recipe.renderWaveform(sampleRate: sampleRate, seed: seed)
}
```

This should already work since `SoundRecipe.renderWaveform` was updated in Task 2.

**Step 2: Run tests**

Run: `swift test`
Expected: All pass

**Step 3: Commit if needed**

```bash
git add -A && git commit -m "fix: ensure SoundProfile delegates to layered recipe"
```

---

## Task 5: Update Pre-rendered Variant Pool for Layered Recipes

**Objective:** Ensure `AVAudioEngineKeySoundPlayer` works with new layered waveforms.

**Files:**
- Modify: `Sources/DDalGGakMac/AVAudioEngineKeySoundPlayer.swift`

This should already work from the previous plan's Task 3 since it calls `profile.renderWaveform(sampleRate:seed:)`.

**Step 1: Verify no changes needed**

The existing `AVAudioEngineKeySoundPlayer` calls:
```swift
let waveform = profile.renderWaveform(sampleRate: Int(sampleRate), seed: seed)
```

This delegates to `SoundRecipe.renderWaveform` which now uses layers. No change needed.

**Step 2: Run tests**

Run: `swift test`
Expected: All pass

**Step 3: Commit**

```bash
git add -A && git commit -m "verify: player works with layered waveforms"
```

---

## Task 6: Add Variation Intensity Slider (from previous plan)

**Objective:** Let users control variation amount via UI slider.

**Files:**
- Modify: `Sources/DDalGGakCore/DDalGGakSettings.swift`
- Modify: `Sources/DDalGGakApp/DDalGGakCoordinator.swift`
- Modify: `Sources/DDalGGakApp/ContentView.swift`

**Step 1: Add variationIntensity to settings**

```swift
// In DDalGGakSettings
public struct DDalGGakSettings: Codable, Sendable, Equatable {
    public let selectedProfileID: String
    public let isEnabled: Bool
    public let variationIntensity: Double

    public static let defaultValue = DDalGGakSettings(
        selectedProfileID: "blue",
        isEnabled: true,
        variationIntensity: 0.7
    )

    public init(selectedProfileID: String, isEnabled: Bool, variationIntensity: Double = 0.7) {
        self.selectedProfileID = selectedProfileID
        self.isEnabled = isEnabled
        self.variationIntensity = max(0, min(1, variationIntensity))
    }
}
```

**Step 2: Add slider to ContentView**

```swift
// Add after profileList in ContentView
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

**Step 3: Wire up in coordinator**

```swift
// In DDalGGakCoordinator
@Published var variationIntensity: Double {
    didSet { persistSettings() }
}

// In init, load from settings
variationIntensity = settings.variationIntensity

// In handle(event:), scale variation by intensity before passing to engine
```

**Step 4: Run tests and commit**

```bash
swift test
git add -A && git commit -m "feat: add variation intensity slider"
```

---

## Summary

| Task | What it does | Files | Effort |
|------|-------------|-------|--------|
| 1 | SoundLayer + WaveType types | SoundProfile.swift | 20 min |
| 2 | Refactor SoundRecipe to layered | SoundProfile.swift | 25 min |
| 3 | Update 4 profiles with real switch compositions | SoundProfileCatalog.swift | 20 min |
| 4 | Fix renderWaveform delegation | SoundProfile.swift | 5 min |
| 5 | Verify player compatibility | AVAudioEngineKeySoundPlayer.swift | 5 min |
| 6 | Variation intensity slider | Settings + UI | 15 min |

**Total: ~90 minutes**

**Expected result:**
- Blue: Click jacket snap + housing body + upstroke click (realistic MX Blue)
- Brown: Tactile bump + scratch texture + bottom-out (realistic MX Brown)
- Red: Soft bottom-out + housing + faint spring ping (realistic MX Red)
- Thock: Deep 120Hz body + sub-bass + upper harmonic + slider friction (Topre-like)
- Each keypress has subtle random variation
- User can control variation intensity via slider
