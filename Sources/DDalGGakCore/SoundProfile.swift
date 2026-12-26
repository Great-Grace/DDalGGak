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
        var samples = [Float](repeating: 0, count: totalSamples)
        renderInto(&samples, sampleRate: sampleRate, duration: duration, rng: &rng)
        return samples
    }

    func renderInto(_ buffer: inout [Float], sampleRate: Int, duration: Double, rng: inout SeededRandomNumberGenerator) {
        let totalSamples = buffer.count
        guard totalSamples > 0 else { return }
        let sampleRateDouble = Double(sampleRate)
        let delaySamples = min(totalSamples, max(0, Int(delaySeconds * sampleRateDouble)))
        let activeSamples = totalSamples - delaySamples
        guard activeSamples > 0 else { return }

        let invActiveSamples = 1.0 / Double(max(activeSamples - 1, 1))
        let twoPiFreqOverSampleRate = 2.0 * .pi * frequency / sampleRateDouble
        let hasNoise = noiseAmount > 0

        for i in delaySamples..<totalSamples {
            let localIndex = i - delaySamples
            let progress = Double(localIndex) * invActiveSamples
            let phase = twoPiFreqOverSampleRate * Double(localIndex)

            let envelope = pow(max(0.0, 1.0 - progress), decayExponent)

            let wave: Double
            switch waveType {
            case .sine:
                wave = sin(phase)
            case .noise:
                wave = pseudoNoise(at: localIndex, rng: &rng)
            case .clickTransient:
                wave = sin(phase) * exp(-progress * 35.0)
            }

            let noise = hasNoise ? noiseAmount * pseudoNoise(at: localIndex + 1000, rng: &rng) : 0
            let sample = (wave + noise) * envelope * amplitude
            buffer[i] += Float(max(-1.0, min(1.0, sample)))
        }
    }

    private func pseudoNoise(at index: Int, rng: inout SeededRandomNumberGenerator) -> Double {
        let mixed = sin(Double(index) * 12.9898 + 78.233) * 43_758.5453
        return (mixed - floor(mixed)) * 2.0 - 1.0
    }
}

// MARK: - SoundVariation

public struct SoundVariation: Sendable, Equatable {
    public let frequencyJitter: Double
    public let amplitudeJitter: Double
    public let decayJitter: Double
    public let clickJitter: Double

    public static let none = SoundVariation(frequencyJitter: 0, amplitudeJitter: 0, decayJitter: 0, clickJitter: 0)

    public init(frequencyJitter: Double = 0, amplitudeJitter: Double = 0, decayJitter: Double = 0, clickJitter: Double = 0) {
        self.frequencyJitter = frequencyJitter
        self.amplitudeJitter = amplitudeJitter
        self.decayJitter = decayJitter
        self.clickJitter = clickJitter
    }
}

// MARK: - SoundRecipe

public struct SoundRecipe: Sendable, Equatable {
    public let layers: [SoundLayer]
    public let duration: Double
    public let variation: SoundVariation

    public init(layers: [SoundLayer], duration: Double, variation: SoundVariation = .none) {
        self.layers = layers
        self.duration = duration
        self.variation = variation
    }

    public func adapted(for category: KeyCategory) -> SoundRecipe {
        switch category {
        case .standard:
            return self
        case .spacebar:
            let adaptedLayers = layers.map { layer -> SoundLayer in
                switch layer.waveType {
                case .sine:
                    return SoundLayer(
                        frequency: max(45, layer.frequency * 0.62),
                        amplitude: min(1.0, layer.amplitude * 1.15),
                        decayExponent: max(0.8, layer.decayExponent * 0.75),
                        delaySeconds: layer.delaySeconds,
                        noiseAmount: layer.noiseAmount * 1.2,
                        waveType: .sine
                    )
                case .clickTransient:
                    return SoundLayer(
                        frequency: layer.frequency * 0.78,
                        amplitude: layer.amplitude * 0.75,
                        decayExponent: layer.decayExponent,
                        delaySeconds: layer.delaySeconds,
                        noiseAmount: layer.noiseAmount,
                        waveType: .clickTransient
                    )
                case .noise:
                    return SoundLayer(
                        frequency: layer.frequency * 0.85,
                        amplitude: layer.amplitude * 1.3,
                        decayExponent: layer.decayExponent * 0.85,
                        delaySeconds: layer.delaySeconds,
                        noiseAmount: layer.noiseAmount * 1.4,
                        waveType: .noise
                    )
                }
            }
            return SoundRecipe(layers: adaptedLayers, duration: duration * 1.35, variation: variation)

        case .enterBackspace:
            let adaptedLayers = layers.map { layer -> SoundLayer in
                switch layer.waveType {
                case .sine:
                    return SoundLayer(
                        frequency: max(60, layer.frequency * 0.80),
                        amplitude: min(1.0, layer.amplitude * 1.1),
                        decayExponent: max(1.0, layer.decayExponent * 0.85),
                        delaySeconds: layer.delaySeconds,
                        noiseAmount: layer.noiseAmount,
                        waveType: .sine
                    )
                case .clickTransient:
                    return SoundLayer(
                        frequency: layer.frequency * 0.88,
                        amplitude: layer.amplitude * 0.88,
                        decayExponent: layer.decayExponent,
                        delaySeconds: layer.delaySeconds,
                        noiseAmount: layer.noiseAmount,
                        waveType: .clickTransient
                    )
                case .noise:
                    return SoundLayer(
                        frequency: layer.frequency,
                        amplitude: layer.amplitude * 1.15,
                        decayExponent: layer.decayExponent,
                        delaySeconds: layer.delaySeconds,
                        noiseAmount: layer.noiseAmount * 1.15,
                        waveType: .noise
                    )
                }
            }
            return SoundRecipe(layers: adaptedLayers, duration: duration * 1.18, variation: variation)

        case .modifier:
            let adaptedLayers = layers.map { layer -> SoundLayer in
                switch layer.waveType {
                case .sine:
                    return SoundLayer(
                        frequency: layer.frequency * 0.90,
                        amplitude: layer.amplitude * 0.95,
                        decayExponent: layer.decayExponent * 1.1,
                        delaySeconds: layer.delaySeconds,
                        noiseAmount: layer.noiseAmount,
                        waveType: .sine
                    )
                case .clickTransient:
                    return SoundLayer(
                        frequency: layer.frequency * 0.92,
                        amplitude: layer.amplitude * 0.70,
                        decayExponent: layer.decayExponent * 1.1,
                        delaySeconds: layer.delaySeconds,
                        noiseAmount: layer.noiseAmount,
                        waveType: .clickTransient
                    )
                case .noise:
                    return SoundLayer(
                        frequency: layer.frequency,
                        amplitude: layer.amplitude * 0.85,
                        decayExponent: layer.decayExponent,
                        delaySeconds: layer.delaySeconds,
                        noiseAmount: layer.noiseAmount * 0.85,
                        waveType: .noise
                    )
                }
            }
            return SoundRecipe(layers: adaptedLayers, duration: duration * 0.95, variation: variation)
        }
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
            let clickJitterVal = variation.clickJitter > 0
                ? 1.0 + Double.random(in: -variation.clickJitter...variation.clickJitter, using: &rng)
                : 1.0

            let jitteredAmplitude = layer.waveType == .clickTransient
                ? min(1.0, layer.amplitude * ampJitter * clickJitterVal)
                : min(1.0, layer.amplitude * ampJitter)

            return SoundLayer(
                frequency: layer.frequency * freqJitter,
                amplitude: jitteredAmplitude,
                decayExponent: layer.decayExponent * decayJitter,
                delaySeconds: layer.delaySeconds,
                noiseAmount: layer.noiseAmount,
                waveType: layer.waveType
            )
        }

        // Render and mix all layers directly into a single buffer
        let totalSamples = max(1, Int((duration * Double(sampleRate)).rounded()))
        var mixed = [Float](repeating: 0, count: totalSamples)

        for layer in jitteredLayers {
            layer.renderInto(&mixed, sampleRate: sampleRate, duration: duration, rng: &rng)
        }

        // Zero-allocation peak scan and in-place normalization
        var peak: Float = 0.0
        for sample in mixed {
            let magnitude = abs(sample)
            if magnitude > peak {
                peak = magnitude
            }
        }
        if peak > 1.0 {
            let invPeak = 1.0 / peak
            for i in 0..<mixed.count {
                mixed[i] *= invPeak
            }
        }

        return Waveform(sampleRate: sampleRate, samples: mixed)
    }
}

// MARK: - SoundProfile

public struct SoundProfile: Identifiable, Sendable, Equatable {
    public let id: String
    public let displayName: String
    public let summary: String
    private let recipe: SoundRecipe

    public init(id: String, displayName: String, summary: String, recipe: SoundRecipe) {
        self.id = id
        self.displayName = displayName
        self.summary = summary
        self.recipe = recipe
    }

    public func renderWaveform(sampleRate: Int, category: KeyCategory = .standard, seed: UInt64 = 0) -> Waveform {
        recipe.adapted(for: category).renderWaveform(sampleRate: sampleRate, seed: seed)
    }
}
