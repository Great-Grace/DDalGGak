import Foundation

/// Per-keystroke pitch and level variation applied on top of the recorded switch samples,
/// so repeated presses of the same key do not sound machine-gunned.
public struct PlaybackVariation: Sendable, Equatable {
    /// Playback-rate swing at full intensity (±4% ≈ ±0.7 semitone).
    public static let maxRateDeviation = 0.04
    /// Gain swing at full intensity (±18%).
    public static let maxGainDeviation = 0.18

    public let rate: Float
    public let gain: Float

    public static let neutral = PlaybackVariation(rate: 1, gain: 1)

    public init(rate: Float, gain: Float) {
        self.rate = rate
        self.gain = gain
    }

    /// - Parameters:
    ///   - intensity: 0 (uniform) ... 1 (organic); clamped.
    ///   - rateUnit, gainUnit: uniform random values in -1...1; clamped.
    public static func make(intensity: Double, rateUnit: Double, gainUnit: Double) -> PlaybackVariation {
        let intensity = clampUnit(intensity, lower: 0)
        let rate = 1 + maxRateDeviation * intensity * clampUnit(rateUnit, lower: -1)
        let gain = 1 + maxGainDeviation * intensity * clampUnit(gainUnit, lower: -1)
        return PlaybackVariation(rate: Float(rate), gain: Float(gain))
    }

    public static func random<G: RandomNumberGenerator>(intensity: Double, using generator: inout G) -> PlaybackVariation {
        make(
            intensity: intensity,
            rateUnit: Double.random(in: -1...1, using: &generator),
            gainUnit: Double.random(in: -1...1, using: &generator)
        )
    }

    private static func clampUnit(_ value: Double, lower: Double) -> Double {
        value.isFinite ? max(lower, min(1, value)) : 0
    }
}
