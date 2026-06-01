import CoreGraphics
import XCTest
import DDalGGakCore
@testable import DDalGGakMac

final class KeyboardMonitoringPermissionTests: XCTestCase {
    func testGivenUnknownPermissionWhenCheckingApprovalRequirementThenReturnsTrue() {
        // Given
        let policy = KeyboardMonitoringPermissionPolicy()

        // When
        let requiresApproval = policy.requiresUserApproval(for: .unknown)

        // Then
        XCTAssertTrue(requiresApproval)
    }

    func testGivenDeniedPermissionWhenCheckingApprovalRequirementThenReturnsTrue() {
        // Given
        let policy = KeyboardMonitoringPermissionPolicy()

        // When
        let requiresApproval = policy.requiresUserApproval(for: .denied)

        // Then
        XCTAssertTrue(requiresApproval)
    }

    func testGivenTrustedPermissionWhenCheckingApprovalRequirementThenReturnsFalse() {
        // Given
        let policy = KeyboardMonitoringPermissionPolicy()

        // When
        let requiresApproval = policy.requiresUserApproval(for: .trusted)

        // Then
        XCTAssertFalse(requiresApproval)
    }

    func testGivenDeniedPermissionWhenBuildingInstructionThenMentionsLocalSoundOnly() {
        // Given
        let guidance = KeyboardMonitoringPermissionGuidance(permission: .denied)

        // When
        let message = guidance.message

        // Then
        XCTAssertTrue(message.contains("play local keyboard sounds"))
        XCTAssertTrue(message.contains("does not store typed characters"))
        XCTAssertTrue(message.contains("Input Monitoring"))
    }

    func testGivenAccessibilityTrustedButListenEventsDeniedWhenCombiningThenPermissionIsDenied() {
        // Given
        let policy = KeyboardMonitoringPermissionPolicy()

        // When
        let permission = policy.combinedPermission(
            accessibilityTrusted: true,
            listenEventTrusted: false
        )

        // Then
        XCTAssertEqual(permission, .denied)
    }

    func testGivenAccessibilityAndListenEventsTrustedWhenCombiningThenPermissionIsTrusted() {
        // Given
        let policy = KeyboardMonitoringPermissionPolicy()

        // When
        let permission = policy.combinedPermission(
            accessibilityTrusted: true,
            listenEventTrusted: true
        )

        // Then
        XCTAssertEqual(permission, .trusted)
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
