import AVFoundation
import DDalGGakCore

public final class AVAudioEngineKeySoundPlayer: KeySoundPlaying {
    private struct PoolKey: Hashable {
        let profileID: String
        let category: KeyCategory
    }

    public static let defaultVariantCount: Int = 6

    private let engine: AVAudioEngine
    private let mixer: AVAudioMixerNode
    private var pools: [PoolKey: [AVAudioPCMBuffer]]
    private var poolIndices: [PoolKey: Int]
    private var nextNodeIndex: Int
    private var playerNodes: [AVAudioPlayerNode]

    public init(
        profiles: [SoundProfile] = SoundProfileCatalog.builtIn,
        sampleRate: Double = 44_100,
        polyphony: Int = 16,
        variantsPerCategory: Int = defaultVariantCount
    ) throws {
        self.engine = AVAudioEngine()
        self.mixer = engine.mainMixerNode
        self.pools = [:]
        self.poolIndices = [:]
        self.nextNodeIndex = 0
        self.playerNodes = []

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let soundsDir = Self.findSoundsDirectory()
        for profile in profiles {
            for category in KeyCategory.allCases {
                let key = PoolKey(profileID: profile.id, category: category)
                let buffers = Self.loadBuffers(
                    for: profile,
                    category: category,
                    format: format,
                    soundsDir: soundsDir,
                    variantsPerCategory: variantsPerCategory
                )
                pools[key] = buffers
                poolIndices[key] = 0
            }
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

    public func play(profile: SoundProfile, event: KeyPressEvent) {
        guard !playerNodes.isEmpty else { return }

        let key = PoolKey(profileID: profile.id, category: event.category)
        if let buffers = pools[key], !buffers.isEmpty {
            let index = poolIndices[key, default: 0] % buffers.count
            poolIndices[key] = (index + 1) % buffers.count
            schedule(buffer: buffers[index], pan: event.stereoPan)
        } else {
            let fallbackKey = PoolKey(profileID: profile.id, category: .standard)
            guard let fallbackBuffers = pools[fallbackKey], !fallbackBuffers.isEmpty else { return }
            let index = poolIndices[fallbackKey, default: 0] % fallbackBuffers.count
            poolIndices[fallbackKey] = (index + 1) % fallbackBuffers.count
            schedule(buffer: fallbackBuffers[index], pan: event.stereoPan)
        }
    }

    public func play(profile: SoundProfile) {
        guard !playerNodes.isEmpty else { return }
        let key = PoolKey(profileID: profile.id, category: .standard)
        guard let buffers = pools[key], !buffers.isEmpty else { return }
        let index = poolIndices[key, default: 0] % buffers.count
        poolIndices[key] = (index + 1) % buffers.count
        schedule(buffer: buffers[index], pan: 0.0)
    }

    private func schedule(buffer: AVAudioPCMBuffer, pan: Float) {
        let node = playerNodes[nextNodeIndex]
        nextNodeIndex = (nextNodeIndex + 1) % playerNodes.count
        node.pan = pan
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

    private static func findSoundsDirectory() -> URL? {
        let fm = FileManager.default

        // 1. Packaged App bundle: Contents/Resources/Sounds
        if let mainSounds = Bundle.main.resourceURL?.appendingPathComponent("Sounds"),
           fm.fileExists(atPath: mainSounds.path) {
            return mainSounds
        }

        // 2. SPM Module bundle: Bundle.module.resourceURL
        #if SWIFT_PACKAGE
        if let moduleSounds = Bundle.module.resourceURL?.appendingPathComponent("Resources/Sounds"),
           fm.fileExists(atPath: moduleSounds.path) {
            return moduleSounds
        }
        if let moduleSoundsDirect = Bundle.module.resourceURL?.appendingPathComponent("Sounds"),
           fm.fileExists(atPath: moduleSoundsDirect.path) {
            return moduleSoundsDirect
        }
        if let bundleModuleURL = Bundle.module.url(forResource: "Sounds", withExtension: nil),
           fm.fileExists(atPath: bundleModuleURL.path) {
            return bundleModuleURL
        }
        #endif

        // 3. Current working directory or parent directories
        let cwd = fm.currentDirectoryPath
        let candidates = [
            "Sources/DDalGGakMac/Resources/Sounds",
            "Assets/Sounds",
            "../Sources/DDalGGakMac/Resources/Sounds",
            "../Assets/Sounds",
            "../../Assets/Sounds"
        ]
        for rel in candidates {
            let candidateURL = URL(fileURLWithPath: cwd).appendingPathComponent(rel)
            if fm.fileExists(atPath: candidateURL.path) {
                return candidateURL
            }
        }

        return nil
    }

    private static func loadAudioFile(at url: URL, targetFormat: AVAudioFormat) -> AVAudioPCMBuffer? {
        guard let audioFile = try? AVAudioFile(forReading: url) else { return nil }
        let frameCount = AVAudioFrameCount(audioFile.length)
        guard frameCount > 0,
              let srcBuffer = AVAudioPCMBuffer(pcmFormat: audioFile.processingFormat, frameCapacity: frameCount) else {
            return nil
        }
        do {
            try audioFile.read(into: srcBuffer)
        } catch {
            return nil
        }

        if srcBuffer.format == targetFormat {
            return srcBuffer
        }

        guard let converter = AVAudioConverter(from: srcBuffer.format, to: targetFormat) else {
            return srcBuffer
        }
        let sampleRateRatio = targetFormat.sampleRate / srcBuffer.format.sampleRate
        let targetFrameCapacity = AVAudioFrameCount(Double(frameCount) * sampleRateRatio + 100)
        guard let convertedBuffer = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: targetFrameCapacity) else {
            return srcBuffer
        }
        var error: NSError?
        var hasProvidedData = false
        let inputBlock: AVAudioConverterInputBlock = { _, outStatus in
            if hasProvidedData {
                outStatus.pointee = .noDataNow
                return nil
            }
            hasProvidedData = true
            outStatus.pointee = .haveData
            return srcBuffer
        }
        converter.convert(to: convertedBuffer, error: &error, withInputFrom: inputBlock)
        return error == nil ? convertedBuffer : srcBuffer
    }

    private static func loadBuffers(
        for profile: SoundProfile,
        category: KeyCategory,
        format: AVAudioFormat,
        soundsDir: URL?,
        variantsPerCategory: Int
    ) -> [AVAudioPCMBuffer] {
        var buffers: [AVAudioPCMBuffer] = []
        if let soundsDir = soundsDir {
            let profileDir = soundsDir.appendingPathComponent(profile.id)
            let fm = FileManager.default
            if fm.fileExists(atPath: profileDir.path) {
                switch category {
                case .standard:
                    for i in 1...max(1, variantsPerCategory) {
                        let filename = String(format: "standard_%02d.wav", i)
                        let fileURL = profileDir.appendingPathComponent(filename)
                        if let buf = loadAudioFile(at: fileURL, targetFormat: format) {
                            buffers.append(buf)
                        }
                    }
                case .spacebar:
                    let fileURL = profileDir.appendingPathComponent("spacebar.wav")
                    if let buf = loadAudioFile(at: fileURL, targetFormat: format) {
                        buffers.append(buf)
                    }
                case .enterBackspace:
                    let fileURL = profileDir.appendingPathComponent("enterBackspace.wav")
                    if let buf = loadAudioFile(at: fileURL, targetFormat: format) {
                        buffers.append(buf)
                    }
                case .modifier:
                    let fileURL = profileDir.appendingPathComponent("modifier.wav")
                    if let buf = loadAudioFile(at: fileURL, targetFormat: format) {
                        buffers.append(buf)
                    }
                }
            }
        }

        if !buffers.isEmpty {
            return buffers
        }

        // Fallback: render procedural waveform
        for variantIndex in 0..<max(1, variantsPerCategory) {
            let seed = UInt64(variantIndex * 7919 + 101)
            let waveform = profile.renderWaveform(
                sampleRate: Int(format.sampleRate),
                category: category,
                seed: seed
            )
            buffers.append(makeBuffer(waveform: waveform, format: format))
        }
        return buffers
    }
}
