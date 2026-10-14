import Foundation

public enum KeyCategory: String, Sendable, Equatable, CaseIterable {
    case standard
    case spacebar
    case enterBackspace
    case modifier
}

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

    public init(keyCode: UInt16, phase: Phase = .pressed, timestamp: TimeInterval = 0, isAutoRepeat: Bool = false) {
        self.timestamp = timestamp
        self.keyCode = keyCode
        self.phase = phase
        self.isAutoRepeat = isAutoRepeat
    }

    public var category: KeyCategory {
        if keyCode == 49 {
            return .spacebar
        }
        if keyCode == 36 || keyCode == 76 || keyCode == 51 || keyCode == 117 || keyCode == 48 || keyCode == 53 {
            return .enterBackspace
        }
        if phase == .modifierPressed || (keyCode >= 54 && keyCode <= 63) {
            return .modifier
        }
        return .standard
    }

    public var stereoPan: Float {
        switch keyCode {
        case 0, 12, 6, 18, 50, 53, 48, 56, 59, 58, 55, 57:
            return -0.22
        case 1, 13, 7, 19, 2, 14, 8, 20:
            return -0.11
        case 3, 15, 9, 21, 5, 17, 11, 23, 4, 16, 45, 22, 49:
            return 0.0
        case 38, 32, 46, 26, 40, 34, 43, 28:
            return 0.11
        case 37, 31, 47, 25, 41, 35, 44, 29, 39, 33, 30, 42, 27, 24, 36, 76, 51, 117, 60, 54, 61, 62, 123...126:
            return 0.22
        default:
            return 0.0
        }
    }
}

