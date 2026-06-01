import XCTest
@testable import DDalGGakApp

final class ReleaseUpdaterTests: XCTestCase {
    func testGivenReleaseBaseURLWhenBuildingAssetURLsThenUsesLatestDownloads() throws {
        // Given
        let baseURL = URL(string: "https://github.com/Great-Grace/DDalGGak/releases/latest/download/")!

        // When
        let endpoints = ReleaseUpdateEndpoints(baseURL: baseURL)

        // Then
        XCTAssertEqual(endpoints.archiveURL.absoluteString, "https://github.com/Great-Grace/DDalGGak/releases/latest/download/DDalGGak.zip")
        XCTAssertEqual(endpoints.checksumURL.absoluteString, "https://github.com/Great-Grace/DDalGGak/releases/latest/download/SHA256SUMS")
    }

    func testGivenChecksumFileWhenParsingThenReturnsDDalGGakZipHash() throws {
        // Given
        let checksumFile = """
        1111111111111111111111111111111111111111111111111111111111111111  other.zip
        abcdefabcdefabcdefabcdefabcdefabcdefabcdefabcdefabcdefabcdefabcd  DDalGGak.zip
        """

        // When
        let checksum = try ReleaseChecksum.parseDDalGGakZipChecksum(from: checksumFile)

        // Then
        XCTAssertEqual(checksum, "abcdefabcdefabcdefabcdefabcdefabcdefabcdefabcdefabcdefabcdefabcd")
    }

    func testGivenInvalidChecksumFileWhenParsingThenThrows() throws {
        // Given
        let checksumFile = "abc  DDalGGak.zip"

        XCTAssertThrowsError(try ReleaseChecksum.parseDDalGGakZipChecksum(from: checksumFile))
    }

    func testDonationLinkUsesDDalGGakBrandSlug() throws {
        XCTAssertEqual(DDalGGakLinks.donation.absoluteString, "https://buymeacoffee.com/ddalggak")
    }
}
