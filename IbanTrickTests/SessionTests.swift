import XCTest
@testable import IbanTrick

@MainActor
final class SessionTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "SessionTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    private func makeSession() -> (SettingsStore, Session) {
        let settings = SettingsStore(defaults: defaults)
        return (settings, Session(settings: settings))
    }

    /// Enters one digit: `digit` ups then a down.
    private func enter(_ digit: Int, into session: Session) {
        for _ in 0..<digit { _ = session.handle(.up) }
        _ = session.handle(.down)
    }

    func testDisplayIbanShowsSecretWhenComplete() {
        let (_, session) = makeSession()
        XCTAssertEqual(session.displayIban, "FR76 0000 0000 0000 0000 0000 000")
        for d in [1, 2, 3] { enter(d, into: session) }
        XCTAssertEqual(session.displayIban, "FR76 0000 0000 0000 0000 0000 000")
        enter(4, into: session)
        XCTAssertEqual(session.displayIban, "FR76 0000 0000 0000 0000 0001 234")
    }

    func testResetForBackgroundClearsPartialAndCompleteSecret() {
        let (settings, session) = makeSession()
        let base = IbanBuilder.grouped(settings.baseIban)

        for d in [1, 2] { enter(d, into: session) }
        session.resetForBackground()
        XCTAssertEqual(session.displayIban, base)
        XCTAssertTrue(session.entry.digits.isEmpty)

        for d in [1, 2, 3, 4] { enter(d, into: session) }
        XCTAssertNotEqual(session.displayIban, base)
        session.resetForBackground()
        XCTAssertEqual(session.displayIban, base)
    }

    func testResetLocksAndLeavesPocketMode() {
        let (_, session) = makeSession()
        session.isUnlocked = true
        session.isPocketMode = true
        session.resetForBackground()
        XCTAssertFalse(session.isUnlocked)
        XCTAssertFalse(session.isPocketMode)
    }

    func testSecretNeverPersisted() {
        let (_, session) = makeSession()
        let before = defaults.persistentDomain(forName: suiteName) as NSDictionary?
        for d in [7, 3, 9, 1] { enter(d, into: session) }
        XCTAssertTrue(session.entry.isComplete)
        let after = defaults.persistentDomain(forName: suiteName) as NSDictionary?
        XCTAssertEqual(before, after)
        for value in (after as? [String: Any] ?? [:]).values {
            if let s = value as? String { XCTAssertFalse(s.contains("7391")) }
        }
    }

    func testInvalidBaseIbanFallsBackToDefault() {
        let (settings, _) = makeSession()
        settings.baseIban = "not an iban"
        XCTAssertEqual(settings.baseIban, IbanBuilder.defaultBase)
        settings.baseIban = "gb29 nwbk 6016 1331 9268 19"
        XCTAssertEqual(settings.baseIban, "GB29NWBK60161331926819")
    }

    func testDigitCountChangeRebuildsEntry() {
        let (settings, session) = makeSession()
        enter(5, into: session)
        XCTAssertEqual(session.entry.digits, [5])
        settings.digitCount = 3
        XCTAssertTrue(session.entry.digits.isEmpty)
        for d in [1, 2, 3] { enter(d, into: session) }
        XCTAssertTrue(session.entry.isComplete)
        XCTAssertEqual(session.displayIban, "FR76 0000 0000 0000 0000 0000 123")
    }
}
