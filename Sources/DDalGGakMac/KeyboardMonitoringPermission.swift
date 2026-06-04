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
            return "Real-time keyboard sound playback enabled"
        case .unknown, .denied:
            return "Go to System Settings ➡️ Privacy & Security, then enable 'Accessibility' and 'Input Monitoring' for 'DDalGGak' to play sounds. (Your inputs are 100% private, never saved or transmitted.)"
        }
    }
}
