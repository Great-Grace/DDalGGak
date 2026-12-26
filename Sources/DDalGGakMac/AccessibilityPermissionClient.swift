import AppKit
import ApplicationServices
import CoreGraphics

public struct AccessibilityPermissionClient: Sendable {
    public init() {}

    /// Reads both permissions without showing any system prompt.
    public func status() -> KeyboardPermissionStatus {
        KeyboardPermissionStatus(
            inputMonitoring: CGPreflightListenEventAccess(),
            accessibility: AXIsProcessTrusted()
        )
    }

    /// Shows the system Input Monitoring prompt (once per install) and adds the app to the list.
    public func requestInputMonitoring() {
        _ = CGRequestListenEventAccess()
    }

    /// Shows the system Accessibility prompt and adds the app to the list.
    public func requestAccessibility() {
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    @MainActor
    public func openSettings(for step: KeyboardPermissionStep) {
        let anchor: String
        switch step {
        case .needsAccessibility:
            anchor = "Privacy_Accessibility"
        case .needsInputMonitoring, .needsRelaunch, .ready:
            anchor = "Privacy_ListenEvent"
        }
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)") {
            NSWorkspace.shared.open(url)
        }
    }
}
