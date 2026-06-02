import XCTest
@testable import DDalGGakApp
import DDalGGakCore
import DDalGGakMac

@MainActor
final class DDalGGakCoordinatorSettingsTests: XCTestCase {
    func testGivenPersistedSettingsWhenCoordinatorInitializesThenRestoresThemWithoutStartingMonitor() throws {
        // Given
        let store = RecordingSettingsStore(settings: DDalGGakSettings(selectedProfileID: "brown", isEnabled: false))

        // When
        let coordinator = DDalGGakCoordinator(settingsStore: store, makeAudioEngine: { nil })

        // Then
        XCTAssertEqual(coordinator.selectedProfileID, "brown")
        XCTAssertFalse(coordinator.isEnabled)
        XCTAssertFalse(coordinator.isMonitoring)
    }

    func testGivenProfileAndEnabledChangesWhenCoordinatorSavesThenReloadedCoordinatorRestoresThem() throws {
        // Given
        let store = RecordingSettingsStore(settings: .defaultValue)
        let coordinator = DDalGGakCoordinator(settingsStore: store, makeAudioEngine: { nil })

        // When
        coordinator.selectedProfileID = "thock"
        coordinator.isEnabled = false
        let reloaded = DDalGGakCoordinator(settingsStore: store, makeAudioEngine: { nil })

        // Then
        XCTAssertEqual(reloaded.selectedProfileID, "thock")
        XCTAssertFalse(reloaded.isEnabled)
        XCTAssertEqual(store.savedSettings.last, DDalGGakSettings(selectedProfileID: "thock", isEnabled: false))
    }

    func testGivenCorruptSettingsWhenCoordinatorLoadsThenUsesDefaultSettings() throws {
        // Given
        let store = RecordingSettingsStore(loadError: CocoaError(.fileReadCorruptFile))

        // When
        let coordinator = DDalGGakCoordinator(settingsStore: store, makeAudioEngine: { nil })

        // Then
        XCTAssertEqual(coordinator.selectedProfileID, "blue")
        XCTAssertTrue(coordinator.isEnabled)
        XCTAssertFalse(coordinator.isMonitoring)
    }

    func testGivenUnknownProfileInSettingsWhenCoordinatorLoadsThenUsesDefaultProfile() throws {
        // Given
        let store = RecordingSettingsStore(settings: DDalGGakSettings(selectedProfileID: "unknown", isEnabled: false))

        // When
        let coordinator = DDalGGakCoordinator(settingsStore: store, makeAudioEngine: { nil })

        // Then
        XCTAssertEqual(coordinator.selectedProfileID, "blue")
        XCTAssertEqual(coordinator.selectedProfile.id, "blue")
        XCTAssertFalse(coordinator.isEnabled)
    }

    func testGivenListenPressedWhenPermissionIsDeniedThenCoordinatorDoesNotPromptAgain() throws {
        // Given
        let permissionClient = RecordingPermissionClient(permission: .denied)
        let coordinator = DDalGGakCoordinator(
            settingsStore: RecordingSettingsStore(),
            makeAudioEngine: { nil },
            permissionClient: permissionClient
        )

        // When
        coordinator.startMonitoring()

        // Then
        XCTAssertEqual(permissionClient.promptRequests, [false])
        XCTAssertFalse(coordinator.isMonitoring)
    }

    func testGivenRefreshPermissionWhenPromptRequestedThenCoordinatorPromptsOnce() throws {
        // Given
        let permissionClient = RecordingPermissionClient(permission: .trusted)
        let coordinator = DDalGGakCoordinator(
            settingsStore: RecordingSettingsStore(),
            makeAudioEngine: { nil },
            permissionClient: permissionClient
        )

        // When
        coordinator.refreshPermission(promptIfNeeded: true)

        // Then
        XCTAssertEqual(permissionClient.promptRequests, [true])
        XCTAssertEqual(coordinator.keyboardPermission, .trusted)
    }
}

private final class RecordingSettingsStore: SettingsStoring, @unchecked Sendable {
    private var settings: DDalGGakSettings
    private let loadError: Error?
    private(set) var savedSettings: [DDalGGakSettings] = []

    init(settings: DDalGGakSettings = .defaultValue, loadError: Error? = nil) {
        self.settings = settings
        self.loadError = loadError
    }

    func load() throws -> DDalGGakSettings {
        if let loadError {
            throw loadError
        }
        return settings
    }

    func save(_ settings: DDalGGakSettings) throws {
        self.settings = settings
        savedSettings.append(settings)
    }
}

private final class RecordingPermissionClient: KeyboardPermissionChecking, @unchecked Sendable {
    private let permission: KeyboardMonitoringPermission
    private(set) var promptRequests: [Bool] = []

    init(permission: KeyboardMonitoringPermission) {
        self.permission = permission
    }

    func currentPermission(promptIfNeeded: Bool) -> KeyboardMonitoringPermission {
        promptRequests.append(promptIfNeeded)
        return permission
    }
}
