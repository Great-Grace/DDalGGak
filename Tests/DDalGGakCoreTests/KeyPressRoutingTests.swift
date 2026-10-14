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

    func testGivenSpacebarKeyCodeWhenClassifyingThenReturnsSpacebarCategory() {
        let event = KeyPressEvent(timestamp: 1.0, keyCode: 49, phase: .pressed, isAutoRepeat: false)
        XCTAssertEqual(event.category, .spacebar)
        XCTAssertEqual(event.stereoPan, 0.0)
    }

    func testGivenEnterAndBackspaceKeyCodesWhenClassifyingThenReturnsEnterBackspaceCategory() {
        let returnEvent = KeyPressEvent(timestamp: 1.0, keyCode: 36, phase: .pressed, isAutoRepeat: false)
        let backspaceEvent = KeyPressEvent(timestamp: 1.0, keyCode: 51, phase: .pressed, isAutoRepeat: false)
        let tabEvent = KeyPressEvent(timestamp: 1.0, keyCode: 48, phase: .pressed, isAutoRepeat: false)

        XCTAssertEqual(returnEvent.category, .enterBackspace)
        XCTAssertEqual(backspaceEvent.category, .enterBackspace)
        XCTAssertEqual(tabEvent.category, .enterBackspace)
    }

    func testGivenModifierKeyCodesWhenClassifyingThenReturnsModifierCategory() {
        let cmdEvent = KeyPressEvent(timestamp: 1.0, keyCode: 55, phase: .pressed, isAutoRepeat: false)
        let shiftModifierEvent = KeyPressEvent(timestamp: 1.0, keyCode: 12, phase: .modifierPressed, isAutoRepeat: false)

        XCTAssertEqual(cmdEvent.category, .modifier)
        XCTAssertEqual(shiftModifierEvent.category, .modifier)
    }

    func testGivenKeyCodesAcrossKeyboardWhenCheckingStereoPanThenPansLeftCenterRight() {
        let qEvent = KeyPressEvent(timestamp: 1.0, keyCode: 12, phase: .pressed, isAutoRepeat: false) // Q (left)
        let gEvent = KeyPressEvent(timestamp: 1.0, keyCode: 5, phase: .pressed, isAutoRepeat: false)  // G (center)
        let pEvent = KeyPressEvent(timestamp: 1.0, keyCode: 35, phase: .pressed, isAutoRepeat: false) // P (right)

        XCTAssertEqual(qEvent.stereoPan, -0.22)
        XCTAssertEqual(gEvent.stereoPan, 0.0)
        XCTAssertEqual(pEvent.stereoPan, 0.22)
    }
}

