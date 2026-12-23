// ios/PetHomepageTests/NotebookStyleTests.swift
import XCTest
@testable import PetHomepage

final class NotebookStyleTests: XCTestCase {
    /// `Font.dm` silently falls back to the system font, so a font missing from the bundle would
    /// otherwise ship unnoticed.
    func testBundledDMSansFacesRegister() {
        XCTAssertTrue(DMSans.isAvailable)
    }
}
