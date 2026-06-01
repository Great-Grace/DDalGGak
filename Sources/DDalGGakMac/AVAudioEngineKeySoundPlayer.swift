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
        sampleLibrary: SampleSoundLibrary = SampleSoundLibrary(directoryURL: SampleSoundLibrary.defaultDirectoryURL()),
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
            buffersByProfileID[profile.id] = Self.makeBuffer(for: profile, sampleLibrary: sampleLibrary, format: format)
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

    private static func makeBuffer(
        for profile: SoundProfile,
        sampleLibrary: SampleSoundLibrary,
        format: AVAudioFormat
    ) -> AVAudioPCMBuffer {
        if let sampleURL = sampleLibrary.sampleURL(for: profile.id),
           let sampleBuffer = try? makeBuffer(fileURL: sampleURL, format: format) {
            return sampleBuffer
        }
        if let sampleURL = SampleSoundLibrary.bundledSampleURL(for: profile.id),
           let sampleBuffer = try? makeBuffer(fileURL: sampleURL, format: format) {
            return sampleBuffer
        }

        return makeBuffer(
            waveform: profile.renderWaveform(sampleRate: Int(format.sampleRate)),
            format: format
        )
    }

    private static func makeBuffer(fileURL: URL, format: AVAudioFormat) throws -> AVAudioPCMBuffer {
        let file = try AVAudioFile(forReading: fileURL)
        let sourceFrameCount = AVAudioFrameCount(file.length)
        let sourceBuffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: sourceFrameCount)!
        try file.read(into: sourceBuffer)

        guard file.processingFormat != format else {
            return sourceBuffer
        }

        let sampleRateRatio = format.sampleRate / file.processingFormat.sampleRate
        let targetFrameCapacity = AVAudioFrameCount(Double(sourceBuffer.frameLength) * sampleRateRatio) + 1_024
        let targetBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: targetFrameCapacity)!
        let converter = AVAudioConverter(from: file.processingFormat, to: format)!
        var didProvideSource = false
        var conversionError: NSError?

        let status = converter.convert(to: targetBuffer, error: &conversionError) { _, outputStatus in
            if didProvideSource {
                outputStatus.pointee = .noDataNow
                return nil
            }

            didProvideSource = true
            outputStatus.pointee = .haveData
            return sourceBuffer
        }

        if let conversionError {
            throw conversionError
        }
        guard status != .error, targetBuffer.frameLength > 0 else {
            throw CocoaError(.fileReadCorruptFile)
        }
        return targetBuffer
    }
}
