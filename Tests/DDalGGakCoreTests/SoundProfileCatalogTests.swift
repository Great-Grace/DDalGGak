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
            "Blue Click",
            "Brown Tactile",
            "Red Linear",
            "Deep Thock"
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
