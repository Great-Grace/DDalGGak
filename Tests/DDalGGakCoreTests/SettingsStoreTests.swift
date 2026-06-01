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

    private func temporaryFileURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("json")
    }
}
