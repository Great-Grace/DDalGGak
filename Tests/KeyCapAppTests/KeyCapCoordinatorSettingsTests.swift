import XCTest
@testable import KeyCapApp
import KeyCapCore

@MainActor
final class KeyCapCoordinatorSettingsTests: XCTestCase {
    func testGivenPersistedSettingsWhenCoordinatorInitializesThenRestoresThemWithoutStartingMonitor() throws {
        // Given
        let store = RecordingSettingsStore(settings: KeyCapSettings(selectedProfileID: "brown", isEnabled: false))

        // When
        let coordinator = KeyCapCoordinator(settingsStore: store, makeAudioEngine: { nil })

        // Then
        XCTAssertEqual(coordinator.selectedProfileID, "brown")
        XCTAssertFalse(coordinator.isEnabled)
        XCTAssertFalse(coordinator.isMonitoring)
    }

    func testGivenProfileAndEnabledChangesWhenCoordinatorSavesThenReloadedCoordinatorRestoresThem() throws {
        // Given
        let store = RecordingSettingsStore(settings: .defaultValue)
        let coordinator = KeyCapCoordinator(settingsStore: store, makeAudioEngine: { nil })

        // When
        coordinator.selectedProfileID = "thock"
        coordinator.isEnabled = false
        let reloaded = KeyCapCoordinator(settingsStore: store, makeAudioEngine: { nil })

        // Then
        XCTAssertEqual(reloaded.selectedProfileID, "thock")
        XCTAssertFalse(reloaded.isEnabled)
        XCTAssertEqual(store.savedSettings.last, KeyCapSettings(selectedProfileID: "thock", isEnabled: false))
    }

    func testGivenCorruptSettingsWhenCoordinatorLoadsThenUsesDefaultSettings() throws {
        // Given
        let store = RecordingSettingsStore(loadError: CocoaError(.fileReadCorruptFile))

        // When
        let coordinator = KeyCapCoordinator(settingsStore: store, makeAudioEngine: { nil })

        // Then
        XCTAssertEqual(coordinator.selectedProfileID, "blue")
        XCTAssertTrue(coordinator.isEnabled)
        XCTAssertFalse(coordinator.isMonitoring)
    }

    func testGivenUnknownProfileInSettingsWhenCoordinatorLoadsThenUsesDefaultProfile() throws {
        // Given
        let store = RecordingSettingsStore(settings: KeyCapSettings(selectedProfileID: "unknown", isEnabled: false))

        // When
        let coordinator = KeyCapCoordinator(settingsStore: store, makeAudioEngine: { nil })

        // Then
        XCTAssertEqual(coordinator.selectedProfileID, "blue")
        XCTAssertEqual(coordinator.selectedProfile.id, "blue")
        XCTAssertFalse(coordinator.isEnabled)
    }
}

private final class RecordingSettingsStore: SettingsStoring, @unchecked Sendable {
    private var settings: KeyCapSettings
    private let loadError: Error?
    private(set) var savedSettings: [KeyCapSettings] = []

    init(settings: KeyCapSettings = .defaultValue, loadError: Error? = nil) {
        self.settings = settings
        self.loadError = loadError
    }

    func load() throws -> KeyCapSettings {
        if let loadError {
            throw loadError
        }
        return settings
    }

    func save(_ settings: KeyCapSettings) throws {
        self.settings = settings
        savedSettings.append(settings)
    }
}
