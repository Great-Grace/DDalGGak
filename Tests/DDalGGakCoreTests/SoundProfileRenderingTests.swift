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
}
