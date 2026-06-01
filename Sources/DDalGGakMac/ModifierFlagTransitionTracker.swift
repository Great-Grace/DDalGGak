import CoreGraphics
import DDalGGakCore

public struct ModifierFlagTransitionTracker {
    private var previousFlags: CGEventFlags

    public init(previousFlags: CGEventFlags = []) {
        self.previousFlags = Self.modifierOnly(previousFlags)
    }

    public mutating func phase(for currentFlags: CGEventFlags) -> KeyPressEvent.Phase {
        let current = Self.modifierOnly(currentFlags)
        defer {
            previousFlags = current
        }

        let pressed = current.subtracting(previousFlags)
        return pressed.isEmpty ? .released : .modifierPressed
    }

    private static func modifierOnly(_ flags: CGEventFlags) -> CGEventFlags {
        flags.intersection([
            .maskAlphaShift,
            .maskShift,
            .maskControl,
            .maskAlternate,
            .maskCommand,
            .maskSecondaryFn
        ])
    }
}
