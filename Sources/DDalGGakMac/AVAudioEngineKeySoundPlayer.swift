import AVFoundation
import DDalGGakCore

public final class AVAudioEngineKeySoundPlayer: KeySoundPlaying {
    private struct PoolKey: Hashable {
        let profileID: String
        let category: KeyCategory
    }

    /// One voice: a player node feeding a varispeed unit so each keystroke can get its own pitch.
    private struct Voice {
        let player: AVAudioPlayerNode
        let varispeed: AVAudioUnitVarispeed
    }

    public static let defaultVariantCount: Int = 6

    /// Master level, 0...1. Applied to the mixer output.
    public var volume: Float {
        get { engine.mainMixerNode.outputVolume }
        set { engine.mainMixerNode.outputVolume = max(0, min(1, newValue)) }
    }

    /// 0 (uniform) ... 1 (organic): per-keystroke pitch and gain jitter.
    public var variationIntensity: Double = DDalGGakSettings.defaultVariationIntensity

    /// Where the bundled switch recordings were found, or nil when playback falls back to synthesis.
    public let soundsDirectory: URL?

    private let engine: AVAudioEngine
    private var pools: [PoolKey: [AVAudioPCMBuffer]] = [:]
    private var poolIndices: [PoolKey: Int] = [:]
    private var voices: [Voice] = []
    private var nextVoiceIndex = 0
    private var randomGenerator = SystemRandomNumberGenerator()

    public init(
        profiles: [SoundProfile] = SoundProfileCatalog.builtIn,
        sampleRate: Double = 44_100,
        polyphony: Int = 16,
        variantsPerCategory: Int = defaultVariantCount
    ) throws {
        engine = AVAudioEngine()
        soundsDirectory = Self.findSoundsDirectory()

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        for profile in profiles {
            for category in KeyCategory.allCases {
                let key = PoolKey(profileID: profile.id, category: category)
                pools[key] = Self.loadBuffers(
                    for: profile,
                    category: category,
                    format: format,
                    soundsDir: soundsDirectory,
                    variantsPerCategory: variantsPerCategory
                )
                poolIndices[key] = 0
            }
        }

        for _ in 0..<max(1, polyphony) {
            let voice = Voice(player: AVAudioPlayerNode(), varispeed: AVAudioUnitVarispeed())
            engine.attach(voice.player)
            engine.attach(voice.varispeed)
            engine.connect(voice.player, to: voice.varispeed, format: format)
            engine.connect(voice.varispeed, to: engine.mainMixerNode, format: format)
            voices.append(voice)
        }

        engine.prepare()
        try engine.start()
        for voice in voices {
            voice.player.play()
        }
    }

    /// The bundled recordings directory as the packaged app would find it.
    public static func bundledSoundsDirectory() -> URL? {
        findSoundsDirectory()
    }

    public func play(profile: SoundProfile, event: KeyPressEvent) {
        let buffer = nextBuffer(profileID: profile.id, category: event.category)
            ?? nextBuffer(profileID: profile.id, category: .standard)
        guard let buffer else { return }
        schedule(buffer: buffer, pan: event.stereoPan)
    }

    public func play(profile: SoundProfile) {
        guard let buffer = nextBuffer(profileID: profile.id, category: .standard) else { return }
        schedule(buffer: buffer, pan: 0.0)
    }

    private func nextBuffer(profileID: String, category: KeyCategory) -> AVAudioPCMBuffer? {
        let key = PoolKey(profileID: profileID, category: category)
        guard let buffers = pools[key], !buffers.isEmpty else { return nil }
        let index = poolIndices[key, default: 0] % buffers.count
        poolIndices[key] = (index + 1) % buffers.count
        return buffers[index]
    }

    private func schedule(buffer: AVAudioPCMBuffer, pan: Float) {
        guard !voices.isEmpty else { return }
        let voice = voices[nextVoiceIndex]
        nextVoiceIndex = (nextVoiceIndex + 1) % voices.count

        let variation = PlaybackVariation.random(intensity: variationIntensity, using: &randomGenerator)
        voice.varispeed.rate = variation.rate
        voice.player.volume = variation.gain
        voice.player.pan = pan
        if !voice.player.isPlaying {
            voice.player.play()
        }
        // Voices are reused round-robin; cut off the (long silent) tail of the previous keystroke
        // instead of queueing behind it so a new press always starts immediately.
        voice.player.scheduleBuffer(buffer, at: nil, options: .interrupts)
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
