import XCTest
@testable import DDalGGakCore

final class SettingsStoreTests: XCTestCase {
    func testGivenMissingSettingsWhenLoadingThenReturnsDefaultBlueProfile() throws {
        // Given
        let store = JSONSettingsStore(fileURL: temporaryFileURL())

        // When
        let settings = try store.load()

        // Then
        XCTAssertEqual(settings.selectedProfileID, "blue")
        XCTAssertTrue(settings.isEnabled)
    }

    func testGivenCorruptedSettingsWhenLoadingThenReturnsDefaultBlueProfile() throws {
        // Given
        let fileURL = temporaryFileURL()
        try Data("not json".utf8).write(to: fileURL)
        let store = JSONSettingsStore(fileURL: fileURL)

        // When
        let settings = try store.load()

        // Then
        XCTAssertEqual(settings.selectedProfileID, "blue")
        XCTAssertTrue(settings.isEnabled)
    }

    func testGivenSettingsWhenSavingAndLoadingThenRoundTripsSelection() throws {
        // Given
        let store = JSONSettingsStore(fileURL: temporaryFileURL())
        let expected = DDalGGakSettings(selectedProfileID: "brown", isEnabled: false)

        // When
        try store.save(expected)
        let actual = try store.load()

        // Then
        XCTAssertEqual(actual, expected)
    }

    func testGivenSettingsFileWithoutNewerKeysWhenLoadingThenKeepsSavedChoicesAndDefaultsTheRest() throws {
        // Given
        let fileURL = temporaryFileURL()
        try Data(#"{"selectedProfileID":"thock","isEnabled":false}"#.utf8).write(to: fileURL)
        let store = JSONSettingsStore(fileURL: fileURL)

        // When
        let settings = try store.load()

        // Then
        XCTAssertEqual(settings.selectedProfileID, "thock")
        XCTAssertFalse(settings.isEnabled)
        XCTAssertEqual(settings.variationIntensity, DDalGGakSettings.defaultVariationIntensity)
        XCTAssertEqual(settings.volume, DDalGGakSettings.defaultVolume)
    }

    func testGivenOutOfRangeValuesWhenCreatingSettingsThenClampsToUnitRange() {
        let settings = DDalGGakSettings(selectedProfileID: "red", isEnabled: true, variationIntensity: 3, volume: -1)

        XCTAssertEqual(settings.variationIntensity, 1)
        XCTAssertEqual(settings.volume, 0)
    }

    func testGivenLegacySettingsWhenNewSettingsAreMissingThenMigratesLegacySelection() throws {
        // Given
        let newURL = temporaryFileURL()
        let legacyURL = temporaryFileURL()
        let legacySettings = DDalGGakSettings(selectedProfileID: "thock", isEnabled: false)
        try JSONSettingsStore(fileURL: legacyURL).save(legacySettings)
        let store = MigratingJSONSettingsStore(primaryURL: newURL, legacyURL: legacyURL)

        // When
        let actual = try store.load()

        // Then
        XCTAssertEqual(actual, legacySettings)
        XCTAssertEqual(try JSONSettingsStore(fileURL: newURL).load(), legacySettings)
    }

    func testGivenMigratingStoreWhenSavingThenWritesPrimarySettingsOnly() throws {
        // Given
        let newURL = temporaryFileURL()
        let legacyURL = temporaryFileURL()
        let store = MigratingJSONSettingsStore(primaryURL: newURL, legacyURL: legacyURL)
        let expected = DDalGGakSettings(selectedProfileID: "red", isEnabled: true)

        // When
        try store.save(expected)

        // Then
        XCTAssertEqual(try JSONSettingsStore(fileURL: newURL).load(), expected)
        XCTAssertFalse(FileManager.default.fileExists(atPath: legacyURL.path))
    }

    private func temporaryFileURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("json")
    }
}
