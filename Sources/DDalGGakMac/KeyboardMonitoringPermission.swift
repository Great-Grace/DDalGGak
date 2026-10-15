/// What macOS currently allows this process to do with global key events.
public struct KeyboardPermissionStatus: Sendable, Equatable {
    /// Privacy & Security → Input Monitoring. Required: a listen-only event tap needs it.
    public var inputMonitoring: Bool
    /// Privacy & Security → Accessibility. Only requested if the tap still cannot be created.
    public var accessibility: Bool

    public init(inputMonitoring: Bool, accessibility: Bool) {
        self.inputMonitoring = inputMonitoring
        self.accessibility = accessibility
    }

    public static let unknown = KeyboardPermissionStatus(inputMonitoring: false, accessibility: false)
}

/// The single thing the user has to do next, if anything.
public enum KeyboardPermissionStep: Sendable, Equatable {
    case ready
    case needsInputMonitoring
    case needsAccessibility
    /// Permissions look granted but macOS still refuses the tap; it applies them after a relaunch.
    case needsRelaunch
}

public struct KeyboardMonitoringPermissionPolicy: Sendable, Equatable {
    public init() {}

    /// - Parameter tapFailed: whether creating the event tap failed with the current permissions.
    public func nextStep(for status: KeyboardPermissionStatus, tapFailed: Bool) -> KeyboardPermissionStep {
        guard status.inputMonitoring else {
            return .needsInputMonitoring
        }
        guard tapFailed else {
            return .ready
        }
        return status.accessibility ? .needsRelaunch : .needsAccessibility
    }
}
