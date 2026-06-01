import XCTest
@testable import DDalGGakCore

final class KeyPressRoutingTests: XCTestCase {
    func testGivenPressedEventWhenCheckingShouldPlayThenReturnsTrue() {
        // Given
        let event = KeyPressEvent(timestamp: 1.0, keyCode: 12, phase: .pressed, isAutoRepeat: false)
        let policy = KeyPressTriggerPolicy()

        // When
        let shouldPlay = policy.shouldPlay(for: event)

        // Then
        XCTAssertTrue(shouldPlay)
    }

    func testGivenRepeatedEventWhenCheckingShouldPlayThenReturnsFalse() {
        // Given
        let event = KeyPressEvent(timestamp: 1.0, keyCode: 12, phase: .pressed, isAutoRepeat: true)
        let policy = KeyPressTriggerPolicy()

        // When
        let shouldPlay = policy.shouldPlay(for: event)

        // Then
        XCTAssertFalse(shouldPlay)
    }

    func testGivenReleasedEventWhenCheckingShouldPlayThenReturnsFalse() {
        // Given
        let event = KeyPressEvent(timestamp: 1.0, keyCode: 12, phase: .released, isAutoRepeat: false)
        let policy = KeyPressTriggerPolicy()

        // When
        let shouldPlay = policy.shouldPlay(for: event)

        // Then
        XCTAssertFalse(shouldPlay)
    }

    func testGivenModifierPressedEventWhenCheckingShouldPlayThenReturnsTrue() {
        // Given
        let event = KeyPressEvent(timestamp: 1.0, keyCode: 56, phase: .modifierPressed, isAutoRepeat: false)
        let policy = KeyPressTriggerPolicy()

        // When
        let shouldPlay = policy.shouldPlay(for: event)

        // Then
        XCTAssertTrue(shouldPlay)
    }

    func testGivenEventWhenInspectingThenContainsNoTypedCharacterPayload() {
        // Given
        let event = KeyPressEvent(timestamp: 1.0, keyCode: 0, phase: .pressed, isAutoRepeat: false)

        // When
        let mirrorLabels = Mirror(reflecting: event).children.compactMap(\.label)

        // Then
        XCTAssertFalse(mirrorLabels.contains("character"))
        XCTAssertFalse(mirrorLabels.contains("text"))
    }
}
