import XCTest
@testable import DDalGGakCore

final class PlaybackVariationTests: XCTestCase {
    func testGivenZeroIntensityWhenMakingVariationThenPlaybackIsNeutral() {
        let variation = PlaybackVariation.make(intensity: 0, rateUnit: 1, gainUnit: -1)

        XCTAssertEqual(variation, .neutral)
    }

    func testGivenFullIntensityWhenUnitsAreExtremeThenStaysWithinDocumentedSwing() {
        let high = PlaybackVariation.make(intensity: 1, rateUnit: 1, gainUnit: 1)
        let low = PlaybackVariation.make(intensity: 1, rateUnit: -1, gainUnit: -1)

        XCTAssertEqual(high.rate, Float(1 + PlaybackVariation.maxRateDeviation), accuracy: 1e-6)
        XCTAssertEqual(high.gain, Float(1 + PlaybackVariation.maxGainDeviation), accuracy: 1e-6)
        XCTAssertEqual(low.rate, Float(1 - PlaybackVariation.maxRateDeviation), accuracy: 1e-6)
        XCTAssertEqual(low.gain, Float(1 - PlaybackVariation.maxGainDeviation), accuracy: 1e-6)
    }

    func testGivenOutOfRangeInputsWhenMakingVariationThenClampsThem() {
        let variation = PlaybackVariation.make(intensity: 5, rateUnit: -9, gainUnit: .nan)

        XCTAssertEqual(variation.rate, Float(1 - PlaybackVariation.maxRateDeviation), accuracy: 1e-6)
        XCTAssertEqual(variation.gain, 1)
    }

    func testGivenHalfIntensityWhenRandomizingThenProducesVariedButBoundedValues() {
        var generator = SystemRandomNumberGenerator()
        let samples = (0..<200).map { _ in PlaybackVariation.random(intensity: 0.5, using: &generator) }

        XCTAssertGreaterThan(Set(samples.map(\.rate)).count, 1)
        for sample in samples {
            XCTAssertLessThanOrEqual(abs(sample.rate - 1), Float(PlaybackVariation.maxRateDeviation * 0.5) + 1e-6)
            XCTAssertLessThanOrEqual(abs(sample.gain - 1), Float(PlaybackVariation.maxGainDeviation * 0.5) + 1e-6)
        }
    }
}
