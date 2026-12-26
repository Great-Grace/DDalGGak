import Foundation
import DDalGGakCore
import DDalGGakMac

enum SmokeCommand {
    static func runIfRequested(arguments: [String] = CommandLine.arguments) -> Int? {
        guard arguments.contains("--smoke") else {
            return nil
        }

        let profileID = value(after: "--profile", in: arguments) ?? "blue"
        let keyCodeText = value(after: "--simulate-key", in: arguments) ?? "12"
        let keyCountText = value(after: "--simulate-key-count", in: arguments) ?? "1"
        let latencyPath = value(after: "--latency-log", in: arguments)
        let startupPath = value(after: "--startup-log", in: arguments)
        let keyCode = UInt16(keyCodeText) ?? 12
        guard let keyCount = Int(keyCountText), keyCount > 0 else {
            fputs("invalid --simulate-key-count: expected a positive integer\n", stderr)
            return 2
        }

        let startupStart = DispatchTime.now()
        let player = SmokePlayer()
        let clock = FixedClock(now: 100.010)
        let engine = KeySoundEngine(player: player, clock: clock)
        let warmEnd = DispatchTime.now()

        var measurements: [Double] = []
        measurements.reserveCapacity(keyCount)
        var selectedProfile = SoundProfileCatalog.resolve(id: profileID).id
        for _ in 0..<keyCount {
            let event = KeyPressEvent(timestamp: 100.0, keyCode: keyCode, phase: .pressed, isAutoRepeat: false)
            guard let result = engine.handle(event: event, selectedProfileID: profileID) else {
                return 2
            }
            selectedProfile = result.selectedProfileID
            measurements.append(result.scheduleLatencyMilliseconds)
        }
        let startupEnd = DispatchTime.now()

        let summary = LatencySummary.summarize(
            selectedProfile: selectedProfile,
            measurements: measurements
        )

        if let latencyPath {
            do {
                let data = try JSONEncoder().encode(summary)
                try data.write(to: URL(fileURLWithPath: latencyPath), options: .atomic)
            } catch {
                fputs("failed to write latency log: \(error)\n", stderr)
                return 3
            }
        }

        if let startupPath {
            do {
                let startupSummary = SmokeStartupSummary(
                    selectedProfile: summary.selectedProfile,
                    sampleCount: summary.sampleCount,
                    startupMs: milliseconds(from: startupStart, to: startupEnd),
                    warmupMs: milliseconds(from: startupStart, to: warmEnd)
                )
                let data = try JSONEncoder().encode(startupSummary)
                try data.write(to: URL(fileURLWithPath: startupPath), options: .atomic)
            } catch {
                fputs("failed to write startup log: \(error)\n", stderr)
                return 3
            }
        }

        let missingSounds = missingBundledSounds()
        print("DDalGGak smoke selectedProfile=\(summary.selectedProfile) sampleCount=\(summary.sampleCount) p95ScheduleMs=\(summary.p95ScheduleMs) missingSounds=\(missingSounds.count)")
        guard missingSounds.isEmpty else {
            fputs("missing bundled sounds: \(missingSounds.joined(separator: ", "))\n", stderr)
            return 5
        }
        return summary.p95ScheduleMs <= 20 ? 0 : 4
    }

    /// The shipped app must play the studio recordings, never the synthesized fallback.
    private static func missingBundledSounds() -> [String] {
        let required = ["standard_01.wav", "spacebar.wav", "enterBackspace.wav", "modifier.wav"]
        guard let directory = AVAudioEngineKeySoundPlayer.bundledSoundsDirectory() else {
            return ["Sounds/"]
        }
        return SoundProfileCatalog.builtIn.flatMap { profile in
            required
                .map { "\(profile.id)/\($0)" }
                .filter { !FileManager.default.fileExists(atPath: directory.appendingPathComponent($0).path) }
        }
    }

    private static func value(after flag: String, in arguments: [String]) -> String? {
        guard let index = arguments.firstIndex(of: flag) else {
            return nil
        }
        let valueIndex = arguments.index(after: index)
        guard valueIndex < arguments.endIndex else {
            return nil
        }
        return arguments[valueIndex]
    }

    private static func milliseconds(from start: DispatchTime, to end: DispatchTime) -> Double {
        Double(end.uptimeNanoseconds - start.uptimeNanoseconds) / 1_000_000
    }
}

private struct SmokeStartupSummary: Codable {
    let selectedProfile: String
    let sampleCount: Int
    let startupMs: Double
    let warmupMs: Double
}

private final class SmokePlayer: KeySoundPlaying {
    func play(profile: SoundProfile) {}
}

private struct FixedClock: DDalGGakClock {
    let now: TimeInterval

    func currentTime() -> TimeInterval {
        now
    }
}
