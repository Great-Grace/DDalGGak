import XCTest
@testable import DDalGGakCore

final class SoundProfileCatalogTests: XCTestCase {
    func testGivenBuiltInCatalogWhenListingProfilesThenReturnsFourNamedProfiles() {
        // Given
        let catalog = SoundProfileCatalog.builtIn

        // When
        let names = catalog.map(\.displayName)

        // Then
        XCTAssertEqual(names, [
            "Kailh Box White",
            "Cherry MX Brown",
            "Cherry MX Red",
            "NovelKeys Cream"
        ])
    }

    func testGivenUnknownProfileIDWhenResolvingThenReturnsDefaultProfile() {
        // Given
        let catalog = SoundProfileCatalog.builtIn

        // When
        let profile = SoundProfileCatalog.resolve(id: "missing", in: catalog)

        // Then
        XCTAssertEqual(profile.id, "blue")
    }
}
