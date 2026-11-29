import XCTest
@testable import IbanTrick

final class IbanBuilderTests: XCTestCase {
    /// Expected demo IBAN whose last 23 characters are `digits` left-padded with zeros.
    private func iban(endingIn digits: String) -> String {
        "FR76" + String(repeating: "0", count: 23 - digits.count) + digits
    }

    func testDefaultBaseIsConsistentDemoValue() {
        XCTAssertEqual(IbanBuilder.defaultBase.count, 27)
        XCTAssertEqual(IbanBuilder.normalize(IbanBuilder.defaultBase), IbanBuilder.defaultBase)
    }

    func testReplacesLastDigits() {
        let result = IbanBuilder.make(base: IbanBuilder.defaultBase, secret: [4, 7, 2, 9], count: 4)
        XCTAssertEqual(result, iban(endingIn: "4729"))
        XCTAssertEqual(result.count, 27)
    }

    func testIncompleteSecretLeavesBaseUntouched() {
        let base = IbanBuilder.defaultBase
        XCTAssertEqual(IbanBuilder.make(base: base, secret: [4, 7], count: 4), base)
    }

    func testCountClamped() {
        let base = IbanBuilder.defaultBase

        // Counts above 6 clamp to 6.
        XCTAssertEqual(
            IbanBuilder.make(base: base, secret: [1, 2, 3, 4, 5, 6], count: 9),
            iban(endingIn: "123456")
        )
        // Counts below 2 clamp to 2.
        XCTAssertEqual(IbanBuilder.make(base: base, secret: [1, 2], count: 1), iban(endingIn: "12"))
        XCTAssertEqual(IbanBuilder.make(base: base, secret: [1, 2], count: 0), iban(endingIn: "12"))
        // The secret must match the clamped count, so a 4-digit secret with count 9 (clamped to 6) is ignored.
        XCTAssertEqual(IbanBuilder.make(base: base, secret: [1, 2, 3, 4], count: 9), base)
    }

    func testNormalizeStripsSpacesAndUppercases() {
        XCTAssertEqual(
            IbanBuilder.normalize("fr76 0000 0000 0000 0000 0000 000"),
            IbanBuilder.defaultBase
        )
        XCTAssertEqual(
            IbanBuilder.normalize(IbanBuilder.grouped(IbanBuilder.defaultBase)),
            IbanBuilder.defaultBase
        )
    }

    func testNormalizeRejectsTailWithLettersOrTooShort() {
        // Last six characters must all be digits.
        XCTAssertNil(IbanBuilder.normalize("FR76" + String(repeating: "0", count: 19) + "47A9"))
        // Fewer than 15 characters.
        XCTAssertNil(IbanBuilder.normalize("FR" + String(repeating: "0", count: 12)))
        // More than 34 characters.
        XCTAssertNil(IbanBuilder.normalize("FR" + String(repeating: "0", count: 33)))
        // First two characters must be letters.
        XCTAssertNil(IbanBuilder.normalize("12" + String(repeating: "0", count: 25)))
        // Only A-Z and 0-9 are allowed.
        XCTAssertNil(IbanBuilder.normalize("FR76-" + String(repeating: "0", count: 22)))
        // Boundaries 15 and 34 are accepted.
        XCTAssertNotNil(IbanBuilder.normalize("FR" + String(repeating: "0", count: 13)))
        XCTAssertNotNil(IbanBuilder.normalize("FR" + String(repeating: "0", count: 32)))
    }

    func testGroupedBlocksOfFour() {
        XCTAssertEqual(IbanBuilder.grouped("ABCDEFGHIJKL"), "ABCD EFGH IJKL")
        XCTAssertEqual(IbanBuilder.grouped("ABCDEFGHIJ"), "ABCD EFGH IJ")
        XCTAssertEqual(IbanBuilder.grouped(IbanBuilder.defaultBase), "FR76 0000 0000 0000 0000 0000 000")
    }
}
