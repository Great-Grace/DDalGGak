import XCTest
@testable import DDalGGakCore

final class SoundProfileRenderingTests: XCTestCase {
    func testGivenBlueSwitchProfileWhenRenderingWaveformThenProducesExpectedSampleCount() {
        // Given
        let profile = SoundProfileCatalog.resolve(id: "blue")

        // When
        let waveform = profile.renderWaveform(sampleRate: 44_100)

        // Then
        XCTAssertEqual(waveform.sampleRate, 44_100)
        XCTAssertEqual(waveform.samples.count, 5_292)
    }

    func testGivenGeneratedWaveformWhenInspectingSamplesThenSamplesAreNormalized() {
        // Given
        let profile = SoundProfileCatalog.resolve(id: "thock")

        // When
        let waveform = profile.renderWaveform(sampleRate: 44_100)
        let maxMagnitude = waveform.samples.map { abs($0) }.max() ?? 0

        // Then
        XCTAssertLessThanOrEqual(maxMagnitude, 1.0)
    }

    // MARK: - SoundLayer Tests

    func testSoundLayerRendersSingleSine() {
        let layer = SoundLayer(
            frequency: 440.0,
            amplitude: 0.8,
            decayExponent: 2.0,
            delaySeconds: 0,
            noiseAmount: 0,
            waveType: .sine
        )

        var rng = SeededRandomNumberGenerator(seed: 12345)
        let samples = layer.render(sampleRate: 44100, duration: 0.05, rng: &rng)

        XCTAssertEqual(samples.count, Int(0.05 * 44100))
        XCTAssertTrue(samples.contains { $0 != 0 })
        let peak = samples.map { abs($0) }.max() ?? 0
        XCTAssertTrue(peak > 0.5, "Sine wave with amplitude 0.8 should peak above 0.5")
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

        var rng = SeededRandomNumberGenerator(seed: 12345)
        let samples = layer.render(sampleRate: 44100, duration: 0.03, rng: &rng)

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
        var rng1 = SeededRandomNumberGenerator(seed: 12345)
        var rng2 = SeededRandomNumberGenerator(seed: 12345)
        let samplesA = noDelay.render(sampleRate: rate, duration: duration, rng: &rng1)
        let samplesB = withDelay.render(sampleRate: rate, duration: duration, rng: &rng2)

        let delaySamples = Int(0.02 * Double(rate))
        let leadingZeros = samplesB.prefix(delaySamples)
        XCTAssertTrue(leadingZeros.allSatisfy { $0 == 0 })
        XCTAssertEqual(samplesA.count, samplesB.count)
    }

    // MARK: - SoundRecipe Layered Tests

    func testLayeredRecipeRendersMultiLayerSound() {
        let recipe = SoundRecipe(
            layers: [
                SoundLayer(frequency: 350, amplitude: 0.6, decayExponent: 2.0, waveType: .sine),
                SoundLayer(frequency: 3200, amplitude: 0.3, decayExponent: 4.0, waveType: .clickTransient),
            ],
            duration: 0.08,
            variation: .none
        )

        let wave = recipe.renderWaveform(sampleRate: 44100, seed: 12345)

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

        let wave = recipe.renderWaveform(sampleRate: 44100, seed: 12345)

        let first40ms = Int(0.04 * 44100)
        let earlySamples = Array(wave.samples.prefix(first40ms))
        let lateSamples = Array(wave.samples.suffix(first40ms))

        let earlyRMS = sqrt(earlySamples.map { $0 * $0 }.reduce(0, +) / Float(earlySamples.count))
        let lateRMS = sqrt(lateSamples.map { $0 * $0 }.reduce(0, +) / Float(lateSamples.count))

        XCTAssertTrue(earlyRMS > 0)
        XCTAssertTrue(lateRMS > 0)
    }

    func testLayeredRecipeVariationProducesDifferentSamples() {
        let recipe = SoundRecipe(
            layers: [
                SoundLayer(frequency: 440, amplitude: 0.8, decayExponent: 2.0, waveType: .sine),
            ],
            duration: 0.05,
            variation: SoundVariation(frequencyJitter: 0.1, amplitudeJitter: 0.1)
        )

        let wave1 = recipe.renderWaveform(sampleRate: 44100, seed: 12345)
        let wave2 = recipe.renderWaveform(sampleRate: 44100, seed: 67890)

        XCTAssertNotEqual(wave1.samples, wave2.samples)
        XCTAssertEqual(wave1.samples.count, wave2.samples.count)
    }

    func testGivenSpacebarCategoryWhenRenderingWaveformThenAdaptsDurationAndSamples() {
        let profile = SoundProfileCatalog.resolve(id: "blue")
        let standardWave = profile.renderWaveform(sampleRate: 44100, category: .standard, seed: 100)
        let spacebarWave = profile.renderWaveform(sampleRate: 44100, category: .spacebar, seed: 100)

        // Spacebar should have longer duration due to acoustic cavity resonance
        XCTAssertGreaterThan(spacebarWave.samples.count, standardWave.samples.count)
        XCTAssertNotEqual(spacebarWave.samples.prefix(1000), standardWave.samples.prefix(1000))
    }

    func testGivenAllKeyCategoriesWhenRenderingThenProducesNormalizedWaveforms() {
        let profile = SoundProfileCatalog.resolve(id: "thock")
        for category in KeyCategory.allCases {
            let wave = profile.renderWaveform(sampleRate: 44100, category: category, seed: 42)
            let maxAmp = wave.samples.map { abs($0) }.max() ?? 0
            XCTAssertLessThanOrEqual(maxAmp, 1.0, "Category \(category) peak should not exceed 1.0")
            XCTAssertTrue(wave.samples.contains { $0 != 0 })
        }
    }
}

