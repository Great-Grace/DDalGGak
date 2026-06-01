import XCTest
@testable import DDalGGakCore

final class LatencySummaryTests: XCTestCase {
    func testGivenLatencyMeasurementsWhenSummarizingThenReportsP95() {
        // Given
        let measurements = [1.0, 4.0, 2.0, 19.0, 3.0]

        // When
        let summary = LatencySummary.summarize(selectedProfile: "blue", measurements: measurements)

        // Then
        XCTAssertEqual(summary.selectedProfile, "blue")
        XCTAssertEqual(summary.sampleCount, 5)
        XCTAssertEqual(summary.p95ScheduleMs, 4.0)
    }
}
