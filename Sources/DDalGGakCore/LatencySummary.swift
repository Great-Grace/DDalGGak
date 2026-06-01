import Foundation

public struct LatencySummary: Codable, Sendable, Equatable {
    public let selectedProfile: String
    public let sampleCount: Int
    public let p95ScheduleMs: Double

    public init(selectedProfile: String, sampleCount: Int, p95ScheduleMs: Double) {
        self.selectedProfile = selectedProfile
        self.sampleCount = sampleCount
        self.p95ScheduleMs = p95ScheduleMs
    }

    public static func summarize(selectedProfile: String, measurements: [Double]) -> LatencySummary {
        let sorted = measurements.sorted()
        let index = max(0, min(sorted.count - 1, Int(Double(sorted.count - 1) * 0.95)))
        return LatencySummary(
            selectedProfile: selectedProfile,
            sampleCount: sorted.count,
            p95ScheduleMs: sorted.isEmpty ? 0 : sorted[index]
        )
    }
}
