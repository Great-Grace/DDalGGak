import Foundation

public protocol KeySoundPlaying: AnyObject {
    func play(profile: SoundProfile)
    func play(profile: SoundProfile, keyCode: UInt16)
}

public extension KeySoundPlaying {
    func play(profile: SoundProfile, keyCode: UInt16) {
        play(profile: profile)
    }
}

public protocol DDalGGakClock: Sendable {
    func currentTime() -> TimeInterval
}

public struct SystemDDalGGakClock: DDalGGakClock {
    public init() {}

    public func currentTime() -> TimeInterval {
        ProcessInfo.processInfo.systemUptime
    }
}

public struct KeySoundScheduleResult: Sendable, Equatable, Codable {
    public let selectedProfileID: String
    public let scheduleLatencyMilliseconds: Double
}

public final class KeySoundEngine {
    private let player: KeySoundPlaying
    private let policy: KeyPressTriggerPolicy
    private let clock: DDalGGakClock

    public init(
        player: KeySoundPlaying,
        policy: KeyPressTriggerPolicy = KeyPressTriggerPolicy(),
        clock: DDalGGakClock = SystemDDalGGakClock()
    ) {
        self.player = player
        self.policy = policy
        self.clock = clock
    }

    public func handle(
        event: KeyPressEvent,
        selectedProfileID: String,
        customProfiles: [SoundProfile] = []
    ) -> KeySoundScheduleResult? {
        guard policy.shouldPlay(for: event) else {
            return nil
        }

        let all = SoundProfileCatalog.builtIn + customProfiles
        let profile = all.first { $0.id == selectedProfileID } ?? SoundProfileCatalog.builtIn[0]
        player.play(profile: profile, keyCode: event.keyCode)
        
        let latency = max(0, (clock.currentTime() - event.timestamp) * 1_000)
        return KeySoundScheduleResult(
            selectedProfileID: profile.id,
            scheduleLatencyMilliseconds: latency
        )
    }
}
