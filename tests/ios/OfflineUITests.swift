import XCTest

final class OfflineUITests: XCTestCase {
    func testExportedGame() throws {
        continueAfterFailure = false
        let game = XCUIApplication(bundleIdentifier: "dev.jasper.rcgame")
        game.launch()
        let alert = game.alerts["Test Store Purchase"]
        XCTAssertTrue(alert.waitForExistence(timeout: 45))
        alert.buttons["Test valid purchase"].tap()
        XCTAssertTrue(game.staticTexts["offlineFinished"].waitForExistence(timeout: 50))
    }

    func testNativeBridge() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        let status = app.staticTexts["status"]
        XCTAssertTrue(status.waitForExistence(timeout: 10))
        let alert = app.alerts["Test Store Purchase"]
        for title in ["Test valid purchase", "Cancel", "Test failed purchase", "Test valid purchase",
                      "Test valid purchase", "Cancel", "Test failed purchase", "Test valid purchase"] {
            XCTAssertTrue(alert.waitForExistence(timeout: 25), status.label)
            alert.buttons[title].tap()
            XCTAssertTrue(alert.waitForNonExistence(timeout: 5))
        }
        let buy = app.buttons.matching(NSPredicate(format: "label ==[c] 'purchase' OR label ==[c] 'continue'")).firstMatch
        XCTAssertTrue(buy.waitForExistence(timeout: 12), status.label)
        buy.tap()
        XCTAssertTrue(alert.waitForExistence(timeout: 15), status.label)
        alert.buttons["Test valid purchase"].tap()
        XCTAssertTrue(alert.waitForNonExistence(timeout: 5))
        XCTAssertTrue(buy.waitForNonExistence(timeout: 15))
        XCTAssertTrue(buy.waitForExistence(timeout: 15))
        let close = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'close' OR label CONTAINS[c] 'dismiss'")).firstMatch
        XCTAssertTrue(close.waitForExistence(timeout: 12), status.label)
        close.tap()
        XCTAssertTrue(close.waitForNonExistence(timeout: 5))
        XCTAssertTrue(close.waitForExistence(timeout: 15), status.label)
        // SwiftUI can expose the Customer Center button during the transition,
        // before the navigation bar has finished loading its real content.
        let clickable = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "hittable == true AND enabled == true"), object: close)
        XCTAssertEqual(XCTWaiter.wait(for: [clickable], timeout: 8), .completed, status.label)
        let centerID = close.identifier
        close.tap()
        if !close.waitForNonExistence(timeout: 3), !centerID.isEmpty,
           close.identifier == centerID, close.isHittable {
            close.tap()
        }
        XCTAssertTrue(close.waitForNonExistence(timeout: 6), status.label)
        // The first two embedded views are mounted briefly for layout checks.
        // Only the custom view waits for an explicit purchase decision.
        let ready = app.buttons.matching(NSPredicate(format: "label ==[c] 'restore purchases'")).firstMatch
        let stable = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label ENDSWITH 'custom'"), object: status)
        XCTAssertEqual(XCTWaiter.wait(for: [stable], timeout: 40), .completed, status.label)
        XCTAssertTrue(buy.waitForExistence(timeout: 12))
        buy.tap()
        XCTAssertTrue(ready.waitForExistence(timeout: 12))
        let resolved = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label ENDSWITH 'resolvePaywallRequest'"), object: status)
        XCTAssertEqual(XCTWaiter.wait(for: [resolved], timeout: 15), .completed, status.label)
        let enabled = XCTNSPredicateExpectation(predicate: NSPredicate(format: "enabled == true"), object: ready)
        XCTAssertEqual(XCTWaiter.wait(for: [enabled], timeout: 15), .completed)
        ready.tap()
        let review = app.buttons.matching(NSPredicate(format: "label ==[c] 'review purchase'")).firstMatch
        for marker in ["Deny purchase", "Approve purchase"] {
            let gate = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label ENDSWITH %@", marker),
                                                object: status)
            XCTAssertEqual(XCTWaiter.wait(for: [gate], timeout: 20), .completed, status.label)
            XCTAssertFalse(alert.exists)
            XCTAssertTrue(review.waitForExistence(timeout: 12), status.label)
            review.tap()
        }
        XCTAssertTrue(alert.waitForExistence(timeout: 15), status.label)
        alert.buttons["Cancel"].tap()
        XCTAssertTrue(alert.waitForNonExistence(timeout: 5))
        let passed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == 'PASS'"), object: status)
        XCTAssertEqual(XCTWaiter.wait(for: [passed], timeout: 55), .completed, status.label)
    }
}
