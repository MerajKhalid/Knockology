import XCTest

/// Runs Apple's accessibility audit on each screen.
final class AccessibilityUITests: XCTestCase {
    @MainActor
    func testScreensPassTheAccessibilityAudit() throws {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["-useSampleData", "YES"]
        app.launch()

        let firstMatchup = app.scrollViews.buttons.firstMatch
        XCTAssertTrue(firstMatchup.waitForExistence(timeout: 5))
        try audit(app, screen: "Matchups")

        app.buttons["Sort and filter"].tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Show '")).firstMatch.waitForExistence(timeout: 5))
        try audit(app, screen: "Sort and filter")
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Show '")).firstMatch.tap()

        app.buttons["Stats"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Top 5"].waitForExistence(timeout: 5))
        try audit(app, screen: "Stats")

        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(app.switches.firstMatch.waitForExistence(timeout: 5))
        try audit(app, screen: "Settings")

        app.buttons["Matchups"].firstMatch.tap()
        firstMatchup.tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "value == 'Collapsed'")).firstMatch.waitForExistence(timeout: 5))
        try audit(app, screen: "Matchup detail")
    }

    /// Contrast and text size are checked by eye: the audit reports text behind the tab bar
    /// and text that does scale.
    @MainActor
    private func audit(_ app: XCUIApplication, screen: String) throws {
        try app.performAccessibilityAudit(for: [.hitRegion, .sufficientElementDescription, .trait]) { issue in
            XCTFail("\(screen): \(issue.compactDescription), \(issue.element?.label ?? "no element")")
            return true
        }
    }
}
