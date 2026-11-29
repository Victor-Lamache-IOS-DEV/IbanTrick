import XCTest
@testable import IbanTrick

final class HoldDetectorTests: XCTestCase {
    func testShortPressIsDown() {
        var d = HoldDetector()
        d.downBegan(at: 10.0)
        XCTAssertEqual(d.downEnded(at: 10.1), .down)
    }

    func testExactThresholdIsHoldDown() {
        var d = HoldDetector()
        d.downBegan(at: 0.0)
        XCTAssertEqual(d.downEnded(at: 0.8), .holdDown)
    }

    func testJustUnderThresholdIsDown() {
        var d = HoldDetector()
        d.downBegan(at: 0.0)
        XCTAssertEqual(d.downEnded(at: 0.79), .down)
    }

    func testResetDiscardsPreviousBegin() {
        var d = HoldDetector()
        d.downBegan(at: 0.0)
        d.reset()
        XCTAssertEqual(d.downEnded(at: 5.0), .down)
        d.downBegan(at: 10.0)
        XCTAssertEqual(d.downEnded(at: 10.9), .holdDown)
    }

    func testEndedWithoutBeganIsDown() {
        var d = HoldDetector()
        XCTAssertEqual(d.downEnded(at: 100.0), .down)
    }
}
