import AVFoundation
import DDalGGakCore

public final class AVAudioEngineKeySoundPlayer: KeySoundPlaying {
    private let engine: AVAudioEngine
    private let mixer: AVAudioMixerNode
    private var buffersByProfileID: [String: AVAudioPCMBuffer]
    private var nextNodeIndex: Int
    private var playerNodes: [AVAudioPlayerNode]

    public init(
        profiles: [SoundProfile] = SoundProfileCatalog.builtIn,
        sampleRate: Double = 44_100,
        polyphony: Int = 12
    ) throws {
        self.engine = AVAudioEngine()
        self.mixer = engine.mainMixerNode
        self.buffersByProfileID = [:]
        self.nextNodeIndex = 0
        self.playerNodes = []

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        for profile in profiles {
            buffersByProfileID[profile.id] = Self.makeBuffer(
                waveform: profile.renderWaveform(sampleRate: Int(sampleRate)),
                format: format
            )
        }

        for _ in 0..<max(1, polyphony) {
            let node = AVAudioPlayerNode()
            engine.attach(node)
            engine.connect(node, to: mixer, format: format)
            playerNodes.append(node)
        }

        engine.prepare()
        try engine.start()
        for node in playerNodes where !node.isPlaying {
            node.play()
        }
    }

    public func play(profile: SoundProfile) {
        guard let buffer = buffersByProfileID[profile.id], !playerNodes.isEmpty else {
            return
        }

        let node = playerNodes[nextNodeIndex]
        nextNodeIndex = (nextNodeIndex + 1) % playerNodes.count
        if !node.isPlaying {
            node.play()
        }
        node.scheduleBuffer(buffer, at: nil, options: .interruptsAtLoop)
    }

    private static func makeBuffer(waveform: Waveform, format: AVAudioFormat) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(waveform.samples.count)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        let channel = buffer.floatChannelData![0]
        for (index, sample) in waveform.samples.enumerated() {
            channel[index] = sample
        }
        return buffer
    }
}
