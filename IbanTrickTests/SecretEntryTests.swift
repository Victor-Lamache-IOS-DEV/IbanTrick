import XCTest
@testable import IbanTrick

final class SecretEntryTests: XCTestCase {
    /// Presses `up` `digit` times, then `down`, and returns the outcome of `down`.
    private func enter(_ digit: Int, into entry: inout SecretEntry) -> EntryOutcome {
        for _ in 0..<digit {
            _ = entry.handle(.up)
        }
        return entry.handle(.down)
    }

    func testUpFourTimesThenDownEntersFour() {
        var entry = SecretEntry(length: 4)
        for _ in 0..<4 {
            let outcome = entry.handle(.up)
            XCTAssertEqual(outcome, .none)
        }
        let outcome = entry.handle(.down)
        XCTAssertEqual(outcome, .digitConfirmed(4))
        XCTAssertEqual(entry.digits, [4])
    }

    func testDownAloneEntersZero() {
        var entry = SecretEntry(length: 4)
        let outcome = entry.handle(.down)
        XCTAssertEqual(outcome, .digitConfirmed(0))
        XCTAssertEqual(entry.digits, [0])
    }

    func testCompletesAfterLength() {
        var entry = SecretEntry(length: 4)
        let first = enter(4, into: &entry)
        let second = enter(7, into: &entry)
        let third = enter(2, into: &entry)
        let fourth = enter(9, into: &entry)
        XCTAssertEqual(first, .digitConfirmed(4))
        XCTAssertEqual(second, .digitConfirmed(7))
        XCTAssertEqual(third, .digitConfirmed(2))
        XCTAssertEqual(fourth, .completed)
        XCTAssertEqual(entry.digits, [4, 7, 2, 9])
        XCTAssertTrue(entry.isComplete)
    }

    func testHoldDownClears() {
        var entry = SecretEntry(length: 4)
        _ = enter(4, into: &entry)
        _ = enter(7, into: &entry)
        _ = entry.handle(.up)
        let outcome = entry.handle(.holdDown)
        XCTAssertEqual(outcome, .cleared)
        XCTAssertEqual(entry.digits, [])
        XCTAssertFalse(entry.isComplete)
        // Pending ups were cleared too: the next down enters zero.
        XCTAssertEqual(entry.handle(.down), .digitConfirmed(0))
    }

    func testHoldDownClearsAfterComplete() {
        var entry = SecretEntry(length: 2)
        _ = enter(1, into: &entry)
        _ = enter(2, into: &entry)
        XCTAssertTrue(entry.isComplete)
        let outcome = entry.handle(.holdDown)
        XCTAssertEqual(outcome, .cleared)
        XCTAssertEqual(entry.digits, [])
        XCTAssertFalse(entry.isComplete)
    }

    func testTenUpsThenDownClears() {
        var entry = SecretEntry(length: 4)
        _ = enter(3, into: &entry)
        for _ in 0..<10 {
            _ = entry.handle(.up)
        }
        let outcome = entry.handle(.down)
        XCTAssertEqual(outcome, .cleared)
        XCTAssertEqual(entry.digits, [])
        // Pending was reset too, so the next down enters zero.
        XCTAssertEqual(entry.handle(.down), .digitConfirmed(0))
    }

    func testThousandsOfUpsThenDownClears() {
        var entry = SecretEntry(length: 4)
        for _ in 0..<5000 {
            _ = entry.handle(.up)
        }
        XCTAssertEqual(entry.handle(.down), .cleared)
        XCTAssertEqual(entry.digits, [])
    }

    func testPressesAfterCompleteAreIgnored() {
        var entry = SecretEntry(length: 2)
        _ = enter(1, into: &entry)
        let completed = enter(2, into: &entry)
        XCTAssertEqual(completed, .completed)
        XCTAssertEqual(entry.handle(.up), .none)
        XCTAssertEqual(entry.handle(.down), .none)
        XCTAssertEqual(entry.digits, [1, 2])
    }

    func testLengthIsClamped() {
        var long = SecretEntry(length: 9)
        for digit in 1...5 {
            let outcome = enter(digit, into: &long)
            XCTAssertEqual(outcome, .digitConfirmed(digit))
        }
        XCTAssertFalse(long.isComplete)
        let sixth = enter(6, into: &long)
        XCTAssertEqual(sixth, .completed)
        XCTAssertTrue(long.isComplete)

        var short = SecretEntry(length: 0)
        _ = enter(1, into: &short)
        let second = enter(2, into: &short)
        XCTAssertEqual(second, .completed)
        XCTAssertTrue(short.isComplete)
    }

    func testUpWithoutDownDoesNotChangeDigits() {
        var entry = SecretEntry(length: 4)
        for _ in 0..<3 {
            XCTAssertEqual(entry.handle(.up), .none)
        }
        XCTAssertEqual(entry.digits, [])
        // Pending Ups accumulate: three earlier Ups plus four more confirm 7.
        _ = enter(4, into: &entry)
        XCTAssertEqual(entry.digits, [7])
        // Trailing Ups without a Down leave confirmed digits unchanged.
        _ = entry.handle(.up)
        _ = entry.handle(.up)
        XCTAssertEqual(entry.digits, [7])
    }
}
