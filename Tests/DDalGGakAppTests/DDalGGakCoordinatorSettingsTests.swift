import XCTest
@testable import DDalGGakApp
import DDalGGakCore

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
