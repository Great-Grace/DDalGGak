import Foundation

// MARK: - WaveType

public enum WaveType: Sendable, Equatable {
    case sine
    case noise
    case clickTransient
}

// MARK: - SeededRandomNumberGenerator

public struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64

    public init(seed: UInt64) {
        self.state = seed == 0 ? UInt64(arc4random()) : seed
    }

    public mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

// MARK: - SoundLayer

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

    public func render(sampleRate: Int, duration: Double, rng: inout SeededRandomNumberGenerator) -> [Float] {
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

// MARK: - SoundProfile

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
