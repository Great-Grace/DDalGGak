import XCTest
@testable import DDalGGakMac

final class SampleSoundLibraryTests: XCTestCase {
    func testGivenWavSampleWhenResolvingProfileThenReturnsSampleURL() throws {
        // Given
        let directoryURL = temporaryDirectoryURL()
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let sampleURL = directoryURL.appendingPathComponent("blue.wav")
        try Data("sample".utf8).write(to: sampleURL)
        let library = SampleSoundLibrary(directoryURL: directoryURL)

        // When
        let actual = library.sampleURL(for: "blue")

        // Then
        XCTAssertEqual(actual, sampleURL)
    }

    func testGivenMissingSampleWhenResolvingProfileThenReturnsNil() throws {
        // Given
        let library = SampleSoundLibrary(directoryURL: temporaryDirectoryURL())

        // When
        let actual = library.sampleURL(for: "blue")

        // Then
        XCTAssertNil(actual)
    }

    func testBundledSamplesExistForBuiltInProfiles() throws {
        XCTAssertNotNil(SampleSoundLibrary.bundledSampleURL(for: "blue"))
        XCTAssertNotNil(SampleSoundLibrary.bundledSampleURL(for: "brown"))
        XCTAssertNotNil(SampleSoundLibrary.bundledSampleURL(for: "red"))
        XCTAssertNotNil(SampleSoundLibrary.bundledSampleURL(for: "thock"))
    }

    private func temporaryDirectoryURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
    }
}
