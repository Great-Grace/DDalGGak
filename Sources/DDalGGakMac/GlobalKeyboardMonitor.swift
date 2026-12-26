import CoreGraphics
import Foundation
import DDalGGakCore

/// Inline 256-bit key-code bitset to avoid heap allocations on every global keystroke.
private struct KeyCodeBitset {
    private var b0: UInt64 = 0
    private var b1: UInt64 = 0
    private var b2: UInt64 = 0
    private var b3: UInt64 = 0
    private var overflow: Set<UInt16>?

    @inline(__always)
    func contains(_ keyCode: UInt16) -> Bool {
        if keyCode < 64 { return (b0 & (1 << keyCode)) != 0 }
        if keyCode < 128 { return (b1 & (1 << (keyCode &- 64))) != 0 }
        if keyCode < 192 { return (b2 & (1 << (keyCode &- 128))) != 0 }
        if keyCode < 256 { return (b3 & (1 << (keyCode &- 192))) != 0 }
        return overflow?.contains(keyCode) ?? false
    }

    @inline(__always)
    mutating func insert(_ keyCode: UInt16) -> Bool {
        if keyCode < 64 {
            let mask: UInt64 = 1 << keyCode
            let isNew = (b0 & mask) == 0
            b0 |= mask
            return isNew
        }
        if keyCode < 128 {
            let mask: UInt64 = 1 << (keyCode &- 64)
            let isNew = (b1 & mask) == 0
            b1 |= mask
            return isNew
        }
        if keyCode < 192 {
            let mask: UInt64 = 1 << (keyCode &- 128)
            let isNew = (b2 & mask) == 0
            b2 |= mask
            return isNew
        }
        if keyCode < 256 {
            let mask: UInt64 = 1 << (keyCode &- 192)
            let isNew = (b3 & mask) == 0
            b3 |= mask
            return isNew
        }
        if overflow == nil { overflow = [] }
        return overflow!.insert(keyCode).inserted
    }

    @inline(__always)
    mutating func remove(_ keyCode: UInt16) {
        if keyCode < 64 { b0 &= ~(1 << keyCode); return }
        if keyCode < 128 { b1 &= ~(1 << (keyCode &- 64)); return }
        if keyCode < 192 { b2 &= ~(1 << (keyCode &- 128)); return }
        if keyCode < 256 { b3 &= ~(1 << (keyCode &- 192)); return }
        overflow?.remove(keyCode)
    }

    mutating func removeAll() {
        b0 = 0
        b1 = 0
        b2 = 0
        b3 = 0
        overflow?.removeAll(keepingCapacity: false)
    }
}

public final class GlobalKeyboardMonitor {
    public typealias Handler = (KeyPressEvent) -> Void

    private let handler: Handler
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var modifierTracker = ModifierFlagTransitionTracker()
    private var heldKeyCodes = KeyCodeBitset()

    public init(handler: @escaping Handler) {
        self.handler = handler
    }

    deinit {
        stop()
    }

    public func start() throws {
        stop()
        heldKeyCodes.removeAll()

        let mask = (1 << CGEventType.keyDown.rawValue)
            | (1 << CGEventType.keyUp.rawValue)
            | (1 << CGEventType.flagsChanged.rawValue)

        let context = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: CGEventMask(mask),
            callback: Self.callback,
            userInfo: context
        ) else {
            throw GlobalKeyboardMonitorError.eventTapUnavailable
        }

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        if let runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        CGEvent.tapEnable(tap: tap, enable: true)
    }

    public func stop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            CFMachPortInvalidate(tap)
        }
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        runLoopSource = nil
        eventTap = nil
        heldKeyCodes.removeAll()
    }

    private func reenableTap() {
        heldKeyCodes.removeAll()
        if let eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: true)
        }
    }

    private func handle(type: CGEventType, event: CGEvent) {
        let keyCode = UInt16(event.getIntegerValueField(.keyboardEventKeycode))
        let osAutoRepeat = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
        let isRepeat: Bool
        let phase: KeyPressEvent.Phase

        switch type {
        case .keyDown:
            if osAutoRepeat || !heldKeyCodes.insert(keyCode) {
                isRepeat = true
                phase = .repeated
            } else {
                isRepeat = false
                phase = .pressed
            }
        case .keyUp:
            heldKeyCodes.remove(keyCode)
            isRepeat = false
            phase = .released
        case .flagsChanged:
            isRepeat = false
            phase = modifierTracker.phase(for: event.flags)
        default:
            return
        }

        handler(KeyPressEvent(
            timestamp: ProcessInfo.processInfo.systemUptime,
            keyCode: keyCode,
            phase: phase,
            isAutoRepeat: isRepeat
        ))
    }

    private static let callback: CGEventTapCallBack = { _, type, event, userInfo in
        guard let userInfo else {
            return Unmanaged.passUnretained(event)
        }
        let monitor = Unmanaged<GlobalKeyboardMonitor>
            .fromOpaque(userInfo)
            .takeUnretainedValue()
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            // macOS disables a tap that is slow or after secure input; without re-enabling it the
            // app goes silent until relaunch.
            monitor.reenableTap()
        default:
            monitor.handle(type: type, event: event)
        }
        return Unmanaged.passUnretained(event)
    }
}

public enum GlobalKeyboardMonitorError: Error, Sendable, Equatable {
    case eventTapUnavailable
}
