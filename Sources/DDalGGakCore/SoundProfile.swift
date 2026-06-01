import Foundation

public struct SoundProfile: Identifiable, Sendable, Equatable {
    public let id: String
    public let displayName: String
    public let summary: String
    private let recipe: SoundRecipe

    init(id: String, displayName: String, summary: String, recipe: SoundRecipe) {
        self.id = id
        self.displayName = displayName
        self.summary = summary
        self.recipe = recipe
    }

    public func renderWaveform(sampleRate: Int) -> Waveform {
        recipe.renderWaveform(sampleRate: sampleRate)
    }
}

struct SoundRecipe: Sendable, Equatable {
    let duration: Double
    let baseFrequency: Double
    let harmonicMix: Double
    let noiseAmount: Double
    let decayExponent: Double
    let clickAccent: Double

    func renderWaveform(sampleRate: Int) -> Waveform {
        let sampleCount = max(1, Int((duration * Double(sampleRate)).rounded()))
        var samples: [Float] = []
        samples.reserveCapacity(sampleCount)

        for index in 0..<sampleCount {
            let progress = Double(index) / Double(max(sampleCount - 1, 1))
            let envelope = pow(max(0.0, 1.0 - progress), decayExponent)
            let time = Double(index) / Double(sampleRate)

            let fundamental = sin(2.0 * Double.pi * baseFrequency * time)
            let harmonic = sin(2.0 * Double.pi * baseFrequency * 2.2 * time)
            let click = clickAccent * exp(-progress * 42.0)
            let noise = noiseAmount * pseudoNoise(at: index)
            let rawSample = (fundamental + harmonicMix * harmonic) * envelope + click + noise
            let clampedSample = max(-1.0, min(1.0, rawSample))

            samples.append(Float(clampedSample))
        }

        return Waveform(sampleRate: sampleRate, samples: samples)
    }

    private func pseudoNoise(at index: Int) -> Double {
        let mixed = sin(Double(index) * 12.9898 + 78.233) * 43_758.5453
        return (mixed - floor(mixed)) * 2.0 - 1.0
    }
}
