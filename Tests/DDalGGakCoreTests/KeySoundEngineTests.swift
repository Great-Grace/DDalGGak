import XCTest
@testable import DDalGGakCore

final class KeySoundEngineTests: XCTestCase {
    func testGivenAcceptedKeyEventWhenHandlingThenSchedulesSelectedProfile() {
        // Given
        let player = RecordingKeySoundPlayer()
        let clock = ManualClock(now: 10.0)
        let engine = KeySoundEngine(player: player, clock: clock)
        let event = KeyPressEvent(timestamp: 9.99, keyCode: 12, phase: .pressed, isAutoRepeat: false)

        // When
        let result = engine.handle(event: event, selectedProfileID: "brown")

        // Then
        XCTAssertEqual(player.playedProfileIDs, ["brown"])
        XCTAssertEqual(result?.selectedProfileID, "brown")
        XCTAssertLessThanOrEqual(result?.scheduleLatencyMilliseconds ?? 999, 20)
    }

    func testGivenRejectedKeyEventWhenHandlingThenDoesNotScheduleSound() {
        // Given
        let player = RecordingKeySoundPlayer()
        let clock = ManualClock(now: 10.0)
        let engine = KeySoundEngine(player: player, clock: clock)
        let event = KeyPressEvent(timestamp: 9.99, keyCode: 12, phase: .released, isAutoRepeat: false)

        // When
        let result = engine.handle(event: event, selectedProfileID: "brown")

        // Then
        XCTAssertTrue(player.playedProfileIDs.isEmpty)
        XCTAssertNil(result)
    }
}

private final class RecordingKeySoundPlayer: KeySoundPlaying {
    private(set) var playedProfileIDs: [String] = []

    func play(profile: SoundProfile) {
        playedProfileIDs.append(profile.id)
    }
}

private struct ManualClock: DDalGGakClock {
    let now: TimeInterval

    func currentTime() -> TimeInterval {
        now
    }
}
