#!/usr/bin/env swift

import AVFoundation
import Foundation

struct BuiltInSampleSource {
    let profileID: String
    let sourceURL: URL
    let sourceFileName: String
    let onsetRanks: [Int]
    let duration: Double
    let highpassMix: Float
    let lowpassMix: Float
}

let rootURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let cacheURL = rootURL.appendingPathComponent(".build/sample-sources", isDirectory: true)
let outputURL = rootURL.appendingPathComponent("Sources/DDalGGakMac/Resources/BuiltInSamples", isDirectory: true)
let targetFormat = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!

let sources = [
    BuiltInSampleSource(
        profileID: "blue",
        sourceURL: URL(string: "https://bigsoundbank.com/UPLOAD/mp3/1734.mp3")!,
        sourceFileName: "1734.mp3",
        onsetRanks: [1, 4, 7, 10, 13, 16],
        duration: 0.095,
        highpassMix: 0.32,
        lowpassMix: 0.00
    ),
    BuiltInSampleSource(
        profileID: "brown",
        sourceURL: URL(string: "https://bigsoundbank.com/UPLOAD/mp3/0229.mp3")!,
        sourceFileName: "0229.mp3",
        onsetRanks: [3, 6, 9, 12, 15, 18],
        duration: 0.105,
        highpassMix: 0.08,
        lowpassMix: 0.18
    ),
    BuiltInSampleSource(
        profileID: "red",
        sourceURL: URL(string: "https://bigsoundbank.com/UPLOAD/mp3/1731.mp3")!,
        sourceFileName: "1731.mp3",
        onsetRanks: [2, 5, 8, 11, 14, 17],
        duration: 0.078,
        highpassMix: 0.04,
        lowpassMix: 0.12
    ),
    BuiltInSampleSource(
        profileID: "thock",
        sourceURL: URL(string: "https://bigsoundbank.com/UPLOAD/mp3/1733.mp3")!,
        sourceFileName: "1733.mp3",
        onsetRanks: [4, 7, 10, 13, 16, 19],
        duration: 0.135,
        highpassMix: 0.00,
        lowpassMix: 0.56
    )
]

try FileManager.default.createDirectory(at: cacheURL, withIntermediateDirectories: true)
try FileManager.default.createDirectory(at: outputURL, withIntermediateDirectories: true)

for source in sources {
    try removeExistingSamples(for: source.profileID, in: outputURL)
    let sourceFileURL = cacheURL.appendingPathComponent(source.sourceFileName)
    if !FileManager.default.fileExists(atPath: sourceFileURL.path) {
        let data = try Data(contentsOf: source.sourceURL)
        try data.write(to: sourceFileURL, options: .atomic)
    }

    let sourceBuffer = try makePCMBuffer(from: sourceFileURL, format: targetFormat)
    for (index, onsetRank) in source.onsetRanks.enumerated() {
        let sampleBuffer = makeSampleBuffer(
            from: sourceBuffer,
            using: source,
            onsetRank: onsetRank,
            format: targetFormat
        )
        let sampleName = "\(source.profileID)-\(String(format: "%02d", index + 1))"
        let destinationURL = outputURL.appendingPathComponent(sampleName).appendingPathExtension("wav")
        let outputFile = try AVAudioFile(forWriting: destinationURL, settings: targetFormat.settings)
        try outputFile.write(from: sampleBuffer)
        print("generated \(destinationURL.path)")
    }
}

func removeExistingSamples(for profileID: String, in directoryURL: URL) throws {
    let contents = try FileManager.default.contentsOfDirectory(
        at: directoryURL,
        includingPropertiesForKeys: nil
    )
    for url in contents {
        let stem = url.deletingPathExtension().lastPathComponent
        guard stem == profileID || stem.hasPrefix("\(profileID)-") else {
            continue
        }
        guard url.pathExtension.lowercased() == "wav" else {
            continue
        }
        try FileManager.default.removeItem(at: url)
    }
}

func makePCMBuffer(from url: URL, format: AVAudioFormat) throws -> AVAudioPCMBuffer {
    let file = try AVAudioFile(forReading: url)
    let sourceFrameCount = AVAudioFrameCount(file.length)
    let sourceBuffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: sourceFrameCount)!
    try file.read(into: sourceBuffer)

    guard file.processingFormat != format else {
        return sourceBuffer
    }

    let sampleRateRatio = format.sampleRate / file.processingFormat.sampleRate
    let frameCapacity = AVAudioFrameCount(Double(sourceBuffer.frameLength) * sampleRateRatio) + 1_024
    let targetBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCapacity)!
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

func makeSampleBuffer(
    from buffer: AVAudioPCMBuffer,
    using source: BuiltInSampleSource,
    onsetRank: Int,
    format: AVAudioFormat
) -> AVAudioPCMBuffer {
    let sampleRate = Int(format.sampleRate)
    let sourceSamples = Array(UnsafeBufferPointer(start: buffer.floatChannelData![0], count: Int(buffer.frameLength)))
    let onset = onsetIndices(in: sourceSamples, sampleRate: sampleRate)[safe: onsetRank] ?? 0
    let preroll = Int(0.003 * Double(sampleRate))
    let start = max(0, onset - preroll)
    let frameCount = Int(source.duration * Double(sampleRate))
    let outputBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount))!
    outputBuffer.frameLength = AVAudioFrameCount(frameCount)

    var shapedSamples = [Float]()
    shapedSamples.reserveCapacity(frameCount)
    var previous: Float = 0
    var lowpass: Float = 0
    let lowpassAlpha: Float = 0.18

    for index in 0..<frameCount {
        let sourceIndex = start + index
        let raw = sourceIndex < sourceSamples.count ? sourceSamples[sourceIndex] : 0
        let highpass = raw - previous
        previous = raw
        lowpass += lowpassAlpha * (raw - lowpass)
        var shaped = raw + highpass * source.highpassMix
        shaped = shaped * (1 - source.lowpassMix) + lowpass * source.lowpassMix
        shapedSamples.append(shaped)
    }

    let fadeInFrames = max(1, Int(0.0015 * Double(sampleRate)))
    let fadeOutFrames = max(1, Int(0.024 * Double(sampleRate)))
    for index in shapedSamples.indices {
        if index < fadeInFrames {
            shapedSamples[index] *= Float(index) / Float(fadeInFrames)
        }
        let fadeOutStart = max(0, shapedSamples.count - fadeOutFrames)
        if index >= fadeOutStart {
            shapedSamples[index] *= Float(shapedSamples.count - index) / Float(fadeOutFrames)
        }
    }

    let peak = shapedSamples.reduce(Float(0)) { max($0, abs($1)) }
    let gain = peak > 0 ? min(0.94 / peak, 5.0) : 1.0
    let channel = outputBuffer.floatChannelData![0]
    for (index, sample) in shapedSamples.enumerated() {
        channel[index] = max(-0.98, min(0.98, sample * gain))
    }
    return outputBuffer
}

func onsetIndices(in samples: [Float], sampleRate: Int) -> [Int] {
    let peak = samples.reduce(Float(0)) { max($0, abs($1)) }
    let threshold = max(peak * 0.20, 0.030)
    let minDistance = Int(0.11 * Double(sampleRate))
    var indices: [Int] = []
    var index = 0

    while index < samples.count {
        if abs(samples[index]) >= threshold {
            indices.append(index)
            index += minDistance
        } else {
            index += 1
        }
    }

    return indices
}

extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
