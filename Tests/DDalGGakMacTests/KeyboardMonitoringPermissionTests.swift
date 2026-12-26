import CoreGraphics
import XCTest
import DDalGGakCore
@testable import DDalGGakMac

final class KeyboardMonitoringPermissionTests: XCTestCase {
    private let policy = KeyboardMonitoringPermissionPolicy()

    func testGivenNoInputMonitoringWhenDecidingThenAsksForInputMonitoringFirst() {
        let status = KeyboardPermissionStatus(inputMonitoring: false, accessibility: true)

        XCTAssertEqual(policy.nextStep(for: status, tapFailed: false), .needsInputMonitoring)
        XCTAssertEqual(policy.nextStep(for: status, tapFailed: true), .needsInputMonitoring)
    }

    func testGivenInputMonitoringOnlyWhenTapStartsThenReadyWithoutAccessibility() {
        let status = KeyboardPermissionStatus(inputMonitoring: true, accessibility: false)

        XCTAssertEqual(policy.nextStep(for: status, tapFailed: false), .ready)
    }

    func testGivenInputMonitoringOnlyWhenTapFailsThenAsksForAccessibility() {
        let status = KeyboardPermissionStatus(inputMonitoring: true, accessibility: false)

        XCTAssertEqual(policy.nextStep(for: status, tapFailed: true), .needsAccessibility)
    }

    func testGivenBothPermissionsWhenTapStillFailsThenAsksForRelaunch() {
        let status = KeyboardPermissionStatus(inputMonitoring: true, accessibility: true)

        XCTAssertEqual(policy.nextStep(for: status, tapFailed: true), .needsRelaunch)
    }

    func testGivenModifierFlagReleaseWhenTranslatingThenReturnsReleasedPhase() {
        // Given
        var tracker = ModifierFlagTransitionTracker(previousFlags: [.maskShift])

        // When
        let phase = tracker.phase(for: [])

        // Then
        XCTAssertEqual(phase, .released)
    }

    func testGivenModifierFlagPressWhenTranslatingThenReturnsModifierPressedPhase() {
        // Given
        var tracker = ModifierFlagTransitionTracker(previousFlags: [])

        // When
        let phase = tracker.phase(for: [.maskShift])

        // Then
        XCTAssertEqual(phase, .modifierPressed)
    }
}
