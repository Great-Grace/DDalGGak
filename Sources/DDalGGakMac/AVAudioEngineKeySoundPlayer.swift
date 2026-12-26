import AVFoundation
import DDalGGakCore
import Darwin
import os

struct SampleSlice: Sendable, Equatable {
    let offset: Int
    let length: Int

    static let empty = SampleSlice(offset: 0, length: 0)
}

/// Real-time-safe stereo mixer operating solely on raw contiguous memory buffers.
/// No heap allocations or Swift ARC operations occur inside `render(left:right:frameCount:)`.
final class RealtimeKeySoundMixer {
    private struct Voice {
        var offset: Int = 0
        var length: Int = 0
        var position: Double = 0
        var rate: Float = 1
        var leftGain: Float = 0
        var rightGain: Float = 0
    }

    private struct PendingTrigger {
        var offset: Int = 0
        var length: Int = 0
        var rate: Float = 1
        var leftGain: Float = 0
        var rightGain: Float = 0
    }

    private static let ringCapacity = 64
    private static let ringMask = ringCapacity - 1
    private static let sqrtTwo: Float = Float(2.0).squareRoot()
    private static let quarterPi: Float = .pi / 4.0

    private let slab: UnsafeMutableBufferPointer<Float>
    private let voices: UnsafeMutableBufferPointer<Voice>
    private let ring: UnsafeMutableBufferPointer<PendingTrigger>
    private let lock: os_unfair_lock_t

    private var ringRead: Int = 0
    private var ringWrite: Int = 0
    private var nextVoiceIndex: Int = 0
    private var activeVoiceCount: Int = 0
    private var clearRequested: Bool = false
    private var _volume: Float = 1.0

    var volume: Float {
        get {
            os_unfair_lock_lock(lock)
            let value = _volume
            os_unfair_lock_unlock(lock)
            return value
        }
        set {
            let clamped = newValue.isFinite ? max(0, min(1, newValue)) : 0
            os_unfair_lock_lock(lock)
            _volume = clamped
            os_unfair_lock_unlock(lock)
        }
    }

    var activeVoices: Int {
        os_unfair_lock_lock(lock)
        let count = activeVoiceCount
        os_unfair_lock_unlock(lock)
        return count
    }

    init(samples: [Float], polyphony: Int) {
        let slabCount = max(1, samples.count)
        let slabPtr = UnsafeMutablePointer<Float>.allocate(capacity: slabCount)
        if !samples.isEmpty {
            samples.withUnsafeBufferPointer { src in
                if let base = src.baseAddress {
                    slabPtr.initialize(from: base, count: samples.count)
                }
            }
        } else {
            slabPtr.initialize(repeating: 0, count: 1)
        }
        slab = UnsafeMutableBufferPointer(start: slabPtr, count: samples.count)

        let voiceCount = max(1, polyphony)
        let voicePtr = UnsafeMutablePointer<Voice>.allocate(capacity: voiceCount)
        voicePtr.initialize(repeating: Voice(), count: voiceCount)
        voices = UnsafeMutableBufferPointer(start: voicePtr, count: voiceCount)

        let ringPtr = UnsafeMutablePointer<PendingTrigger>.allocate(capacity: Self.ringCapacity)
        ringPtr.initialize(repeating: PendingTrigger(), count: Self.ringCapacity)
        ring = UnsafeMutableBufferPointer(start: ringPtr, count: Self.ringCapacity)

        lock = .allocate(capacity: 1)
        lock.initialize(to: os_unfair_lock())
    }

    deinit {
        slab.baseAddress?.deallocate()
        voices.baseAddress?.deallocate()
        ring.baseAddress?.deallocate()
        lock.deinitialize(count: 1)
        lock.deallocate()
    }

    func trigger(slice: SampleSlice, rate: Float, gain: Float, pan: Float) {
        guard slice.length > 0, slice.offset >= 0, slice.offset + slice.length <= slab.count else {
            return
        }
        let clampedPan = max(-1, min(1, pan))
        let angle = (clampedPan + 1) * Self.quarterPi
        let scale = gain * Self.sqrtTwo
        let item = PendingTrigger(
            offset: slice.offset,
            length: slice.length,
            rate: rate > 0 ? rate : 1,
            leftGain: scale * cos(angle),
            rightGain: scale * sin(angle)
        )

        os_unfair_lock_lock(lock)
        if ringWrite &- ringRead >= Self.ringCapacity {
            ringRead &+= 1
        }
        ring[ringWrite & Self.ringMask] = item
        ringWrite &+= 1
        os_unfair_lock_unlock(lock)
    }

    func clearVoices() {
        os_unfair_lock_lock(lock)
        clearRequested = true
        ringRead = 0
        ringWrite = 0
        activeVoiceCount = 0
        os_unfair_lock_unlock(lock)
    }

    func render(left: UnsafeMutablePointer<Float>, right: UnsafeMutablePointer<Float>, frameCount: Int) {
        guard frameCount > 0 else { return }

        // 1. Drain pending triggers under the unfair lock (no allocation, minimal hold time).
        os_unfair_lock_lock(lock)
        if clearRequested {
            for i in 0..<voices.count {
                voices[i].length = 0
            }
            activeVoiceCount = 0
            clearRequested = false
        }
        let masterVolume = _volume
        while ringRead != ringWrite {
            let item = ring[ringRead & Self.ringMask]
            ringRead &+= 1
            let voiceIndex = nextVoiceIndex
            nextVoiceIndex = (voiceIndex + 1) % voices.count
            let wasInactive = voices[voiceIndex].length == 0
            voices[voiceIndex] = Voice(
                offset: item.offset,
                length: item.length,
                position: 0,
                rate: item.rate,
                leftGain: item.leftGain,
                rightGain: item.rightGain
            )
            if wasInactive {
                activeVoiceCount += 1
            }
        }
        let hasActiveVoices = activeVoiceCount > 0
        os_unfair_lock_unlock(lock)

        // 2. Always zero output buffers first.
        let byteCount = frameCount * MemoryLayout<Float>.stride
        memset(left, 0, byteCount)
        memset(right, 0, byteCount)

        // 3. Idle fast path: zero work when no voices are playing.
        guard hasActiveVoices, let slabBase = slab.baseAddress else { return }

        var finishedCount = 0
        var peak: Float = 0

        for i in 0..<voices.count {
            let length = voices[i].length
            if length == 0 { continue }

            let sampleBase = slabBase + voices[i].offset
            var position = voices[i].position
            let rate = Double(voices[i].rate)
            let leftGain = voices[i].leftGain * masterVolume
            let rightGain = voices[i].rightGain * masterVolume
            var finished = false

            for frame in 0..<frameCount {
                let index = Int(position)
                if index >= length {
                    finished = true
                    break
                }
                let s0 = sampleBase[index]
                let s1 = index + 1 < length ? sampleBase[index + 1] : 0
                let frac = Float(position - Double(index))
                let sample = s0 + (s1 - s0) * frac

                let lOut = left[frame] + sample * leftGain
                let rOut = right[frame] + sample * rightGain
                left[frame] = lOut
                right[frame] = rOut

                let lAbs = abs(lOut)
                if lAbs > peak { peak = lAbs }
                let rAbs = abs(rOut)
                if rAbs > peak { peak = rAbs }

                position += rate
            }

            if finished || Int(position) >= length {
                voices[i].length = 0
                finishedCount += 1
            } else {
                voices[i].position = position
            }
        }

        if finishedCount > 0 {
            os_unfair_lock_lock(lock)
            activeVoiceCount = max(0, activeVoiceCount - finishedCount)
            os_unfair_lock_unlock(lock)
        }

        // 4. Clamp only when summed voices actually exceed [-1, 1].
        if peak > 1.0 {
            for frame in 0..<frameCount {
                let l = left[frame]
                if l > 1.0 { left[frame] = 1.0 } else if l < -1.0 { left[frame] = -1.0 }
                let r = right[frame]
                if r > 1.0 { right[frame] = 1.0 } else if r < -1.0 { right[frame] = -1.0 }
            }
        }
    }
}

public final class AVAudioEngineKeySoundPlayer: KeySoundPlaying {
    private struct PoolRange {
        let offset: Int
        let count: Int
    }

    public static let defaultVariantCount: Int = 6
    private static let categoryCount = KeyCategory.allCases.count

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
    private let sourceNode: AVAudioSourceNode
    private let mixer: RealtimeKeySoundMixer
    private let profileIndices: [String: Int]
    private let poolRanges: [PoolRange]
    private let slices: [SampleSlice]
    private var poolCursors: [Int]
    private var lastProfileID: String
    private var lastProfileIndex: Int
    private var randomGenerator = SystemRandomNumberGenerator()
    private var configChangeObserver: NSObjectProtocol?
    private var isActive: Bool = true

    public init(
        profiles: [SoundProfile] = SoundProfileCatalog.builtIn,
        sampleRate: Double = 44_100,
        polyphony: Int = 16,
        variantsPerCategory: Int = defaultVariantCount
    ) throws {
        engine = AVAudioEngine()
        soundsDirectory = Self.findSoundsDirectory()

        let monoFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let stereoFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!

        var slabSamples: [Float] = []
        var allSlices: [SampleSlice] = []
        var ranges: [PoolRange] = []
        var indexMap: [String: Int] = [:]
        ranges.reserveCapacity(profiles.count * Self.categoryCount)

        for (profileIdx, profile) in profiles.enumerated() {
            indexMap[profile.id] = profileIdx
            for category in KeyCategory.allCases {
                let startSlice = allSlices.count
                let buffers = Self.loadBuffers(
                    for: profile,
                    category: category,
                    format: monoFormat,
                    soundsDir: soundsDirectory,
                    variantsPerCategory: variantsPerCategory
                )
                for buffer in buffers {
                    let count = Int(buffer.frameLength)
                    guard count > 0, let channel = buffer.floatChannelData?[0] else { continue }
                    let offset = slabSamples.count
                    slabSamples.append(contentsOf: UnsafeBufferPointer(start: channel, count: count))
                    allSlices.append(SampleSlice(offset: offset, length: count))
                }
                ranges.append(PoolRange(offset: startSlice, count: allSlices.count - startSlice))
            }
        }

        let mixer = RealtimeKeySoundMixer(samples: slabSamples, polyphony: polyphony)
        self.mixer = mixer
        self.profileIndices = indexMap
        self.poolRanges = ranges
        self.slices = allSlices
        self.poolCursors = [Int](repeating: 0, count: ranges.count)
        self.lastProfileID = profiles.first?.id ?? ""
        self.lastProfileIndex = profiles.isEmpty ? -1 : 0

        let node = AVAudioSourceNode(format: stereoFormat) { _, _, frameCount, audioBufferList -> OSStatus in
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
            guard abl.count >= 2,
                  let leftData = abl[0].mData?.assumingMemoryBound(to: Float.self),
                  let rightData = abl[1].mData?.assumingMemoryBound(to: Float.self) else {
                return noErr
            }
            mixer.render(left: leftData, right: rightData, frameCount: Int(frameCount))
            return noErr
        }
        sourceNode = node

        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: stereoFormat)
        engine.prepare()
        try engine.start()

        configChangeObserver = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange,
            object: engine,
            queue: nil
        ) { [weak self] _ in
            guard let self, self.isActive, !self.engine.isRunning else { return }
            try? self.engine.start()
        }
    }

    deinit {
        if let observer = configChangeObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        engine.stop()
    }

    /// Pauses or resumes the underlying audio engine so idle/paused mode uses zero audio-thread CPU.
    public func setActive(_ active: Bool) {
        isActive = active
        if active {
            if !engine.isRunning {
                try? engine.start()
            }
        } else {
            mixer.clearVoices()
            if engine.isRunning {
                engine.pause()
            }
        }
    }

    /// The bundled recordings directory as the packaged app would find it.
    public static func bundledSoundsDirectory() -> URL? {
        findSoundsDirectory()
    }

    public func play(profile: SoundProfile, event: KeyPressEvent) {
        guard let slice = nextSlice(profileID: profile.id, category: event.category)
            ?? nextSlice(profileID: profile.id, category: .standard) else {
            return
        }
        schedule(slice: slice, pan: event.stereoPan)
    }

    public func play(profile: SoundProfile) {
        guard let slice = nextSlice(profileID: profile.id, category: .standard) else { return }
        schedule(slice: slice, pan: 0.0)
    }

    @inline(__always)
    private func profileIndex(for id: String) -> Int? {
        if id == lastProfileID && lastProfileIndex >= 0 {
            return lastProfileIndex
        }
        guard let idx = profileIndices[id] else { return nil }
        lastProfileID = id
        lastProfileIndex = idx
        return idx
    }

    @inline(__always)
    private static func categoryIndex(_ category: KeyCategory) -> Int {
        switch category {
        case .standard: return 0
        case .spacebar: return 1
        case .enterBackspace: return 2
        case .modifier: return 3
        }
    }

    private func nextSlice(profileID: String, category: KeyCategory) -> SampleSlice? {
        guard let pIdx = profileIndex(for: profileID) else { return nil }
        let poolIdx = pIdx * Self.categoryCount + Self.categoryIndex(category)
        let range = poolRanges[poolIdx]
        guard range.count > 0 else { return nil }
        let cursor = poolCursors[poolIdx]
        poolCursors[poolIdx] = (cursor + 1) % range.count
        return slices[range.offset + cursor]
    }

    private func schedule(slice: SampleSlice, pan: Float) {
        let variation = PlaybackVariation.random(intensity: variationIntensity, using: &randomGenerator)
        mixer.trigger(slice: slice, rate: variation.rate, gain: variation.gain, pan: pan)
    }

    private static func makeBuffer(waveform: Waveform, format: AVAudioFormat) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(waveform.samples.count)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        let channel = buffer.floatChannelData![0]
        waveform.samples.withUnsafeBufferPointer { src in
            if let base = src.baseAddress {
                channel.update(from: base, count: waveform.samples.count)
            }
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
