import Foundation

public struct KeyPressEvent: Sendable, Equatable {
    public enum Phase: Sendable, Equatable {
        case pressed
        case repeated
        case modifierPressed
        case released
    }

    public let timestamp: TimeInterval
    public let keyCode: UInt16
    public let phase: Phase
    public let isAutoRepeat: Bool

    public init(timestamp: TimeInterval, keyCode: UInt16, phase: Phase, isAutoRepeat: Bool) {
        self.timestamp = timestamp
        self.keyCode = keyCode
        self.phase = phase
        self.isAutoRepeat = isAutoRepeat
    }
}
