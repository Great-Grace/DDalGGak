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
        XCTAssertEqual(actual?.resolvingSymlinksInPath(), sampleURL.resolvingSymlinksInPath())
    }

    func testGivenMultipleSamplesWhenResolvingProfileThenReturnsSortedURLs() throws {
        // Given
        let directoryURL = temporaryDirectoryURL()
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let secondSampleURL = directoryURL.appendingPathComponent("blue-02.wav")
        let firstSampleURL = directoryURL.appendingPathComponent("blue-01.wav")
        let ignoredSampleURL = directoryURL.appendingPathComponent("blue-fast.wav")
        try Data("second".utf8).write(to: secondSampleURL)
        try Data("first".utf8).write(to: firstSampleURL)
        try Data("ignored".utf8).write(to: ignoredSampleURL)
        let library = SampleSoundLibrary(directoryURL: directoryURL)

        // When
        let actual = library.sampleURLs(for: "blue")

        // Then
        XCTAssertEqual(
            actual.map { $0.resolvingSymlinksInPath() },
            [firstSampleURL, secondSampleURL].map { $0.resolvingSymlinksInPath() }
        )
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
