import ApplicationServices
import CoreGraphics

public struct AccessibilityPermissionClient: Sendable {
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
