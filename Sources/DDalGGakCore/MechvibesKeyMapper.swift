import Foundation

public struct MechvibesKeyMapper {
    public static func toScanCode(macOSKeyCode: UInt16) -> Int? {
        return mapping[macOSKeyCode]
    }

    private static let mapping: [UInt16: Int] = [
        // A to Z
        0: 30,   // A
        11: 48,  // B
        8: 46,   // C
        2: 32,   // D
        14: 18,  // E
        3: 33,   // F
        5: 34,   // G
        4: 35,   // H
        34: 23,  // I
        38: 36,  // J
        40: 37,  // K
        37: 38,  // L
        46: 50,  // M
        45: 49,  // N
        31: 24,  // O
        35: 25,  // P
        12: 16,  // Q
        15: 19,  // R
        1: 31,   // S
        17: 20,  // T
        32: 22,  // U
        9: 47,   // V
        13: 17,  // W
        7: 45,   // X
        16: 21,  // Y
        6: 44,   // Z

        // Numbers
        29: 11,  // 0
        18: 2,   // 1
        19: 3,   // 2
        20: 4,   // 3
        21: 5,   // 4
        23: 6,   // 5
        22: 7,   // 6
        26: 8,   // 7
        28: 9,   // 8
        25: 10,  // 9

        // Special keys
        49: 57,  // Spacebar
        36: 28,  // Return (Enter)
        53: 1,   // Escape
        48: 15,  // Tab
        51: 14,  // Delete (Backspace)

        // Symbols
        27: 12,  // Minus
        24: 13,  // Equal
        33: 26,  // Left Bracket
        30: 27,  // Right Bracket
        41: 39,  // Semicolon
        39: 40,  // Quote
        50: 41,  // Grave
        42: 43,  // Backslash
        43: 51,  // Comma
        47: 52,  // Period
        44: 53   // Slash
    ]
}
