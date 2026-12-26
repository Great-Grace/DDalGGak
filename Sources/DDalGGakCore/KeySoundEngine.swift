import Foundation

public protocol KeySoundPlaying: AnyObject {
    func play(profile: SoundProfile)
    func play(profile: SoundProfile, event: KeyPressEvent)
}

public extension KeySoundPlaying {
    func play(profile: SoundProfile, event: KeyPressEvent) {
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
    private var lastProfileID: String = SoundProfileCatalog.builtIn[0].id
    private var lastProfile: SoundProfile = SoundProfileCatalog.builtIn[0]

    public init(
        player: KeySoundPlaying,
        policy: KeyPressTriggerPolicy = KeyPressTriggerPolicy(),
        clock: DDalGGakClock = SystemDDalGGakClock()
    ) {
        self.player = player
        self.policy = policy
        self.clock = clock
    }

    public func handle(event: KeyPressEvent, selectedProfileID: String) -> KeySoundScheduleResult? {
        guard policy.shouldPlay(for: event) else {
            return nil
        }

        let profile: SoundProfile
        if selectedProfileID == lastProfileID {
            profile = lastProfile
        } else {
            profile = SoundProfileCatalog.resolve(id: selectedProfileID)
            lastProfileID = selectedProfileID
            lastProfile = profile
        }
        player.play(profile: profile, event: event)
        let latency = max(0, (clock.currentTime() - event.timestamp) * 1_000)
        return KeySoundScheduleResult(
            selectedProfileID: profile.id,
            scheduleLatencyMilliseconds: latency
        )
    }
}
