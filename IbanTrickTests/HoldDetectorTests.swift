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
        d.downBegan(at: 5.0)
        XCTAssertEqual(d.downEnded(at: 5.8), .holdDown)
    }

    func testJustUnderThresholdIsDown() {
        var d = HoldDetector()
        d.downBegan(at: 5.0)
        XCTAssertEqual(d.downEnded(at: 5.79), .down)
    }
}
