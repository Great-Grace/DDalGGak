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
        XCTAssertEqual(waveform.samples.count, 3_528)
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
}
