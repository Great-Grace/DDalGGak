import XCTest
import AVFoundation
@testable import DDalGGakCore
@testable import DDalGGakMac

final class AVAudioEngineKeySoundPlayerTests: XCTestCase {
    func testGivenPlayerWhenInitializedWithBuiltInProfilesThenStartsCleanly() throws {
        // Given & When
        let player = try AVAudioEngineKeySoundPlayer(
            profiles: SoundProfileCatalog.builtIn,
            sampleRate: 44_100,
            polyphony: 4,
            variantsPerCategory: 2
        )

        // Then
        let testProfile = SoundProfileCatalog.resolve(id: "thock")
        let spaceEvent = KeyPressEvent(keyCode: 49) // Spacebar
        let enterEvent = KeyPressEvent(keyCode: 36) // Enter
        let modEvent = KeyPressEvent(keyCode: 56)   // Shift
        let standardEvent = KeyPressEvent(keyCode: 0) // 'A'

        player.play(profile: testProfile, event: spaceEvent)
        player.play(profile: testProfile, event: enterEvent)
        player.play(profile: testProfile, event: modEvent)
        player.play(profile: testProfile, event: standardEvent)
        player.play(profile: testProfile)
    }

    func testGivenAllSwitchProfilesWhenTriggeredThenAllPlayWithoutCrash() throws {
        let player = try AVAudioEngineKeySoundPlayer(
            profiles: SoundProfileCatalog.builtIn,
            sampleRate: 44_100,
            polyphony: 8,
            variantsPerCategory: 6
        )

        for profile in SoundProfileCatalog.builtIn {
            for code: UInt16 in [0, 49, 36, 56, 12, 13] {
                let event = KeyPressEvent(keyCode: code)
                player.play(profile: profile, event: event)
            }
        }
    }
}
