public enum KeyboardMonitoringPermission: Sendable, Equatable {
    case unknown
    case trusted
    case denied
}

public struct KeyboardMonitoringPermissionPolicy: Sendable, Equatable {
    public init() {}

    public func requiresUserApproval(for permission: KeyboardMonitoringPermission) -> Bool {
        switch permission {
        case .unknown, .denied:
            return true
        case .trusted:
            return false
        }
    }

    public func combinedPermission(
        accessibilityTrusted: Bool,
        listenEventTrusted: Bool
    ) -> KeyboardMonitoringPermission {
        accessibilityTrusted && listenEventTrusted ? .trusted : .denied
    }
}

public struct KeyboardMonitoringPermissionGuidance: Sendable, Equatable {
    public let permission: KeyboardMonitoringPermission

    public init(permission: KeyboardMonitoringPermission) {
        self.permission = permission
    }

    public var message: String {
        switch permission {
        case .trusted:
            return "Keyboard monitoring is enabled for local key sounds."
        case .unknown, .denied:
            return "Allow DDalGGak in macOS Privacy settings for Accessibility and Input Monitoring to play local keyboard sounds. DDalGGak does not store typed characters."
        }
    }
}
