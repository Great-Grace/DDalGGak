import AVFoundation
import AudioToolbox
import DDalGGakCore
import DDalGGakRealtime

public final class RealtimeAudioEngineKeySoundPlayer: KeySoundPlaying {
    private let engine: AVAudioEngine
    private let sourceNode: AVAudioSourceNode
    private let realtimeEngine: OpaquePointer
    private let profileIndexByID: [String: UInt32]
    private let latencyOptimizer = HardwareLatencyOptimizer()

    public init(
        profiles: [SoundProfile] = SoundProfileCatalog.builtIn,
        sampleLibrary: SampleSoundLibrary = SampleSoundLibrary(directoryURL: SampleSoundLibrary.defaultDirectoryURL()),
        sampleRate: Double = 44_100,
        maxVoices: Int = 96
    ) throws {
        guard let realtimeEngine = DDGRealtimeAudioCreate(UInt32(profiles.count), UInt32(max(1, maxVoices))) else {
            throw CocoaError(.featureUnsupported)
        }

        var profileIndexByID: [String: UInt32] = [:]
        let loadingFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        for (profileIndex, profile) in profiles.enumerated() {
            let cProfileIndex = UInt32(profileIndex)
            profileIndexByID[profile.id] = cProfileIndex

            let buffers = AVAudioEngineKeySoundPlayer.makeBuffers(
                for: profile,
                sampleLibrary: sampleLibrary,
                format: loadingFormat
            )
            for (sampleIndex, buffer) in buffers.prefix(16).enumerated() {
                guard let samples = buffer.floatChannelData?[0] else {
                    continue
                }
                DDGRealtimeAudioSetSample(
                    realtimeEngine,
                    cProfileIndex,
                    UInt32(sampleIndex),
                    samples,
                    UInt32(buffer.frameLength)
                )
            }
        }

        let outputFormat = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: sampleRate,
            channels: 2,
            interleaved: false
        )!
        self.engine = AVAudioEngine()
        self.realtimeEngine = realtimeEngine
        self.profileIndexByID = profileIndexByID
        self.sourceNode = AVAudioSourceNode(format: outputFormat) { _, _, frameCount, audioBufferList in
            DDGRealtimeAudioRenderAudioBufferList(realtimeEngine, audioBufferList, frameCount)
            return noErr
        }

        engine.attach(sourceNode)
        engine.connect(sourceNode, to: engine.mainMixerNode, format: outputFormat)
        engine.prepare()
        do {
            try engine.start()
            latencyOptimizer.optimize()
        } catch {
            DDGRealtimeAudioDestroy(realtimeEngine)
            throw error
        }
    }

    deinit {
        engine.stop()
        latencyOptimizer.restore()
        DDGRealtimeAudioDestroy(realtimeEngine)
    }

    public func play(profile: SoundProfile) {
        guard let profileIndex = profileIndexByID[profile.id] else {
            return
        }
        DDGRealtimeAudioEnqueue(realtimeEngine, profileIndex)
    }
}

public final class AVAudioEngineKeySoundPlayer: KeySoundPlaying {
    private let engine: AVAudioEngine
    private let mixer: AVAudioMixerNode
    private var sampleSetsByProfileID: [String: ProfileSampleSet]
    private var nextNodeIndex: Int
    private var playerNodes: [AVAudioPlayerNode]
    private let latencyOptimizer = HardwareLatencyOptimizer()

    public init(
        profiles: [SoundProfile] = SoundProfileCatalog.builtIn,
        sampleLibrary: SampleSoundLibrary = SampleSoundLibrary(directoryURL: SampleSoundLibrary.defaultDirectoryURL()),
        sampleRate: Double = 44_100,
        polyphony: Int = 32
    ) throws {
        self.engine = AVAudioEngine()
        self.mixer = engine.mainMixerNode
        self.sampleSetsByProfileID = [:]
        self.nextNodeIndex = 0
        self.playerNodes = []

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        for profile in profiles {
            sampleSetsByProfileID[profile.id] = ProfileSampleSet(
                buffers: Self.makeBuffers(for: profile, sampleLibrary: sampleLibrary, format: format)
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
        latencyOptimizer.optimize()
        for node in playerNodes where !node.isPlaying {
            node.play()
        }
    }

    deinit {
        engine.stop()
        latencyOptimizer.restore()
    }

    public func play(profile: SoundProfile) {
        guard var sampleSet = sampleSetsByProfileID[profile.id],
              let buffer = sampleSet.nextBuffer(),
              !playerNodes.isEmpty else {
            return
        }
        sampleSetsByProfileID[profile.id] = sampleSet

        let node = playerNodes[nextNodeIndex]
        nextNodeIndex = (nextNodeIndex + 1) % playerNodes.count
        if !node.isPlaying {
            node.play()
        }
        node.scheduleBuffer(buffer, at: nil, options: .interrupts)
    }

    fileprivate static func makeBuffer(waveform: Waveform, format: AVAudioFormat) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(waveform.samples.count)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        let channel = buffer.floatChannelData![0]
        for (index, sample) in waveform.samples.enumerated() {
            channel[index] = sample
        }
        return buffer
    }

    fileprivate static func makeBuffers(
        for profile: SoundProfile,
        sampleLibrary: SampleSoundLibrary,
        format: AVAudioFormat
    ) -> [AVAudioPCMBuffer] {
        let localBuffers = sampleLibrary.sampleURLs(for: profile.id).compactMap {
            try? makeBuffer(fileURL: $0, format: format)
        }
        if !localBuffers.isEmpty {
            return localBuffers
        }

        let bundledBuffers = SampleSoundLibrary.bundledSampleURLs(for: profile.id).compactMap {
            try? makeBuffer(fileURL: $0, format: format)
        }
        if !bundledBuffers.isEmpty {
            return bundledBuffers
        }

        return [makeBuffer(
            waveform: profile.renderWaveform(sampleRate: Int(format.sampleRate)),
            format: format
        )]
    }

    fileprivate static func makeBuffer(fileURL: URL, format: AVAudioFormat) throws -> AVAudioPCMBuffer {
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

private struct ProfileSampleSet {
    let buffers: [AVAudioPCMBuffer]
    private var nextIndex = 0

    init(buffers: [AVAudioPCMBuffer]) {
        self.buffers = buffers
    }

    mutating func nextBuffer() -> AVAudioPCMBuffer? {
        guard !buffers.isEmpty else {
            return nil
        }
        let buffer = buffers[nextIndex]
        nextIndex = (nextIndex + 1) % buffers.count
        return buffer
    }
}

private final class HardwareLatencyOptimizer: @unchecked Sendable {
    private var originalBufferFrameSize: UInt32?
    private var optimizedDeviceID: AudioDeviceID?

    func optimize() {
        var defaultOutputDeviceID = AudioDeviceID(0)
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &address,
            0,
            nil,
            &size,
            &defaultOutputDeviceID
        )
        
        guard status == noErr, defaultOutputDeviceID != kAudioObjectUnknown else {
            return
        }
        
        var bufferFrameSizeAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyBufferFrameSize,
            mScope: kAudioObjectPropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        var currentSize: UInt32 = 0
        var sizeOfCurrentSize = UInt32(MemoryLayout<UInt32>.size)
        let getStatus = AudioObjectGetPropertyData(
            defaultOutputDeviceID,
            &bufferFrameSizeAddress,
            0,
            nil,
            &sizeOfCurrentSize,
            &currentSize
        )
        
        let targetSize: UInt32 = 128
        if getStatus == noErr, currentSize > targetSize {
            var newSize = targetSize
            let setStatus = AudioObjectSetPropertyData(
                defaultOutputDeviceID,
                &bufferFrameSizeAddress,
                0,
                nil,
                UInt32(MemoryLayout<UInt32>.size),
                &newSize
            )
            if setStatus == noErr {
                self.originalBufferFrameSize = currentSize
                self.optimizedDeviceID = defaultOutputDeviceID
            }
        }
    }

    func restore() {
        guard let originalSize = originalBufferFrameSize, let deviceID = optimizedDeviceID else {
            return
        }
        
        var bufferFrameSizeAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyBufferFrameSize,
            mScope: kAudioObjectPropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        var sizeToRestore = originalSize
        _ = AudioObjectSetPropertyData(
            deviceID,
            &bufferFrameSizeAddress,
            0,
            nil,
            UInt32(MemoryLayout<UInt32>.size),
            &sizeToRestore
        )
        
        self.originalBufferFrameSize = nil
        self.optimizedDeviceID = nil
    }
}
