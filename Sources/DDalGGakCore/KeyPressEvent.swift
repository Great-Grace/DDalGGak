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

    private static let categoryTable: [KeyCategory] = {
        var table = [KeyCategory](repeating: .standard, count: 128)
        table[49] = .spacebar
        for code in [36, 76, 51, 117, 48, 53] {
            table[code] = .enterBackspace
        }
        for code in 54...63 {
            table[code] = .modifier
        }
        return table
    }()

    private static let panTable: [Float] = {
        var table = [Float](repeating: 0.0, count: 128)
        for code in [0, 12, 6, 18, 50, 53, 48, 56, 59, 58, 55, 57] {
            table[code] = -0.22
        }
        for code in [1, 13, 7, 19, 2, 14, 8, 20] {
            table[code] = -0.11
        }
        for code in [38, 32, 46, 26, 40, 34, 43, 28] {
            table[code] = 0.11
        }
        for code in [37, 31, 47, 25, 41, 35, 44, 29, 39, 33, 30, 42, 27, 24, 36, 76, 51, 117, 60, 54, 61, 62, 123, 124, 125, 126] {
            table[code] = 0.22
        }
        return table
    }()

    @inline(__always)
    public var category: KeyCategory {
        if phase == .modifierPressed {
            return .modifier
        }
        let idx = Int(keyCode)
        return idx < 128 ? Self.categoryTable[idx] : .standard
    }

    @inline(__always)
    public var stereoPan: Float {
        let idx = Int(keyCode)
        return idx < 128 ? Self.panTable[idx] : 0.0
    }
}
