import CoreGraphics
import Foundation
import DDalGGakCore

public final class GlobalKeyboardMonitor {
    public typealias Handler = (KeyPressEvent) -> Void

    private let handler: Handler
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var modifierTracker = ModifierFlagTransitionTracker()
    private var heldKeyCodes: Set<UInt16> = []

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
            if heldKeyCodes.contains(keyCode) || osAutoRepeat {
                isRepeat = true
                phase = .repeated
            } else {
                heldKeyCodes.insert(keyCode)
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
