import ApplicationServices
import CoreGraphics

public protocol KeyboardPermissionChecking: Sendable {
    func currentPermission(promptIfNeeded: Bool) -> KeyboardMonitoringPermission
}

public struct AccessibilityPermissionClient: KeyboardPermissionChecking, Sendable {
    public init() {}

    public func currentPermission(promptIfNeeded: Bool) -> KeyboardMonitoringPermission {
        let options = [
            "AXTrustedCheckOptionPrompt": promptIfNeeded
        ] as CFDictionary

        let accessibilityTrusted = AXIsProcessTrustedWithOptions(options)
        let listenEventTrusted = promptIfNeeded
            ? CGRequestListenEventAccess()
            : CGPreflightListenEventAccess()
        return KeyboardMonitoringPermissionPolicy().combinedPermission(
            accessibilityTrusted: accessibilityTrusted,
            listenEventTrusted: listenEventTrusted
        )
    }
}
