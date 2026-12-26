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

    func testGivenIdleMixerWhenRenderingThenOutputsExactZeros() {
        let mixer = RealtimeKeySoundMixer(samples: [Float](repeating: 0.5, count: 64), polyphony: 4)
        var left = [Float](repeating: 1, count: 32)
        var right = [Float](repeating: 1, count: 32)

        mixer.render(left: &left, right: &right, frameCount: 32)

        XCTAssertTrue(left.allSatisfy { $0 == 0 })
        XCTAssertTrue(right.allSatisfy { $0 == 0 })
        XCTAssertEqual(mixer.activeVoices, 0)
    }

    func testGivenStereoPanValuesWhenRenderingThenMatchesEqualPowerBalance() {
        let samples = [Float](repeating: 0.5, count: 100)
        let slice = SampleSlice(offset: 0, length: 100)

        let centerMixer = RealtimeKeySoundMixer(samples: samples, polyphony: 4)
        centerMixer.trigger(slice: slice, rate: 1.0, gain: 1.0, pan: 0.0)
        var left = [Float](repeating: 0, count: 16)
        var right = [Float](repeating: 0, count: 16)
        centerMixer.render(left: &left, right: &right, frameCount: 16)
        XCTAssertEqual(left[0], 0.5, accuracy: 0.001)
        XCTAssertEqual(right[0], 0.5, accuracy: 0.001)

        let leftMixer = RealtimeKeySoundMixer(samples: samples, polyphony: 4)
        leftMixer.trigger(slice: slice, rate: 1.0, gain: 1.0, pan: -0.22)
        leftMixer.render(left: &left, right: &right, frameCount: 16)
        XCTAssertGreaterThan(left[0], right[0])

        let rightMixer = RealtimeKeySoundMixer(samples: samples, polyphony: 4)
        rightMixer.trigger(slice: slice, rate: 1.0, gain: 1.0, pan: 0.22)
        rightMixer.render(left: &left, right: &right, frameCount: 16)
        XCTAssertGreaterThan(right[0], left[0])
    }

    func testGivenFasterRateAndVolumeWhenRenderingThenScalesAndFinishesSooner() {
        let mixer = RealtimeKeySoundMixer(samples: [Float](repeating: 0.5, count: 100), polyphony: 4)
        mixer.volume = 0.5
        mixer.trigger(slice: SampleSlice(offset: 0, length: 100), rate: 2.0, gain: 1.0, pan: 0.0)

        var left = [Float](repeating: 0, count: 60)
        var right = [Float](repeating: 0, count: 60)
        mixer.render(left: &left, right: &right, frameCount: 20)
        XCTAssertEqual(left[0], 0.25, accuracy: 0.001)
        XCTAssertEqual(mixer.activeVoices, 1)

        mixer.render(left: &left, right: &right, frameCount: 40)
        XCTAssertEqual(mixer.activeVoices, 0)
    }

    func testGivenOverloadedPolyphonyWhenRenderingThenStealsOldestAndClampsOutput() {
        let mixer = RealtimeKeySoundMixer(samples: [Float](repeating: 0.5, count: 100), polyphony: 2)
        let slice = SampleSlice(offset: 0, length: 100)
        for _ in 0..<3 {
            mixer.trigger(slice: slice, rate: 1.0, gain: 4.0, pan: 0.0)
        }

        var left = [Float](repeating: 0, count: 16)
        var right = [Float](repeating: 0, count: 16)
        mixer.render(left: &left, right: &right, frameCount: 16)

        XCTAssertEqual(mixer.activeVoices, 2)
        XCTAssertTrue(left.allSatisfy { $0 <= 1.0 && $0 >= -1.0 })
        XCTAssertTrue(right.allSatisfy { $0 <= 1.0 && $0 >= -1.0 })
        XCTAssertEqual(left[0], 1.0, accuracy: 0.001)
    }

    func testGivenPlayerLifecycleToggleAndBurstTypingThenMeetsLatencyTarget() throws {
        let player = try AVAudioEngineKeySoundPlayer(
            profiles: SoundProfileCatalog.builtIn,
            sampleRate: 44_100,
            polyphony: 16,
            variantsPerCategory: 6
        )

        player.setActive(false)
        player.setActive(true)

        let profile = SoundProfileCatalog.resolve(id: "thock")
        let keyCodes: [UInt16] = [0, 12, 13, 35, 36, 49, 56]
        var measurements: [Double] = []
        measurements.reserveCapacity(1_000)

        for i in 0..<1_000 {
            let event = KeyPressEvent(keyCode: keyCodes[i % keyCodes.count])
            let start = DispatchTime.now().uptimeNanoseconds
            player.play(profile: profile, event: event)
            let end = DispatchTime.now().uptimeNanoseconds
            measurements.append(Double(end - start) / 1_000_000.0)
        }

        let summary = LatencySummary.summarize(selectedProfile: profile.id, measurements: measurements)
        print("BENCH play() 1000x p95ScheduleMs=\(String(format: "%.4f", summary.p95ScheduleMs))")
        XCTAssertLessThan(summary.p95ScheduleMs, 1.0)
    }
}
