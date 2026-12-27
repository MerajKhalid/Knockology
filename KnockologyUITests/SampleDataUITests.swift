import XCTest

final class SampleDataUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSettingsSwitchTurnsSampleDataOnAndOff() throws {
        // The launch tests can leave the simulator in landscape.
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launch()

        // The notification prompt appears on first launch and blocks taps.
        let prompt = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        if prompt.waitForExistence(timeout: 3) {
            prompt.buttons.element(boundBy: 0).tap()
        }

        let banner = app.staticTexts["Sample data. These are not real games."]
        setSampleData(true, in: app)
        app.buttons["Matchups"].firstMatch.tap()
        XCTAssertTrue(banner.waitForExistence(timeout: 5))
        XCTAssertTrue(matchupRow("Sample Marcus Bell", in: app).exists)

        app.buttons["Stats"].firstMatch.tap()
        XCTAssertTrue(banner.waitForExistence(timeout: 5))

        setSampleData(false, in: app)
        app.buttons["Matchups"].firstMatch.tap()
        XCTAssertTrue(banner.waitForNonExistence(timeout: 5))
        XCTAssertFalse(matchupRow("Sample Marcus Bell", in: app).exists)
    }

    @MainActor
    func testFewAtBatsWarningAppearsInListAndDetail() throws {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["-useSampleData", "YES"]
        app.launch()

        let prompt = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        if prompt.waitForExistence(timeout: 3) {
            prompt.buttons.element(boundBy: 0).tap()
        }

        let row = matchupRow("Sample Faces Missing ERA", in: app)
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.label.contains("only 6 at-bats"), row.label)
        XCTAssertEqual(row.value as? String, "Neutral")
        attachScreenshot(named: "list")
        row.tap()
        let detail = app.staticTexts["Only 6 at-bats against this pitcher. History is half the score, so treat it with caution."]
        XCTAssertTrue(detail.waitForExistence(timeout: 5))
        attachScreenshot(named: "detail")
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Share'")).firstMatch.exists)
    }

    @MainActor
    func testDetailRowsExpandAndCollapse() throws {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["-useSampleData", "YES"]
        app.launch()

        let prompt = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        if prompt.waitForExistence(timeout: 3) {
            prompt.buttons.element(boundBy: 0).tap()
        }

        matchupRow("Sample Marcus Bell", in: app).tap()
        let shares = [
            ("Head to head", "50%"), ("Recent performance", "15%"), ("Season average", "15%"),
            ("Pitcher analysis", "15%"), ("Opponent bullpen", "5%")
        ]
        for (title, share) in shares {
            let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
            XCTAssertTrue(row.waitForExistence(timeout: 5), title)
            XCTAssertEqual(row.value as? String, "Collapsed", title)
            row.tap()
            let shareLine = app.staticTexts.matching(
                NSPredicate(format: "label CONTAINS 'Share of total score' AND label CONTAINS %@", share)
            ).firstMatch
            XCTAssertTrue(shareLine.waitForExistence(timeout: 5), title)
            XCTAssertEqual(row.value as? String, "Expanded", title)
            attachScreenshot(named: "detail-\(title)")
            row.tap()
            XCTAssertTrue(shareLine.waitForNonExistence(timeout: 5), title)
        }
    }

    @MainActor
    func testStatsBarsOpenTheMatchup() throws {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["-useSampleData", "YES"]
        app.launch()

        let prompt = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        if prompt.waitForExistence(timeout: 3) {
            prompt.buttons.element(boundBy: 0).tap()
        }

        app.buttons["Stats"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Top 5"].waitForExistence(timeout: 5))
        let bars = app.scrollViews.buttons.matching(NSPredicate(format: "label CONTAINS 'Score '"))
        XCTAssertEqual(bars.count, 5)
        let best = bars.firstMatch
        XCTAssertTrue(best.label.contains("Sample Marcus Bell"), best.label)
        XCTAssertEqual(best.value as? String, "Very favorable")
        attachScreenshot(named: "stats")
        best.tap()
        let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Head to head'")).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        attachScreenshot(named: "stats-detail")
        app.navigationBars.buttons["Top 5"].tap()
        XCTAssertTrue(best.waitForExistence(timeout: 5))
    }

    @MainActor
    func testFiltersShowAvailableAndMatchingCounts() throws {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["-useSampleData", "YES"]
        app.launch()

        let prompt = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        if prompt.waitForExistence(timeout: 3) {
            prompt.buttons.element(boundBy: 0).tap()
        }

        app.buttons["Sort and filter"].tap()
        // Sample data has 9 matchups; the default 5 at-bat minimum hides the 3 with less history.
        XCTAssertTrue(app.buttons["Show 6 of 9 matchups"].waitForExistence(timeout: 5))
        attachScreenshot(named: "filters")

        // Raising the minimum to 7 also hides the 6 at-bat matchup, while the total stays the same.
        let increment = app.steppers.firstMatch.buttons.element(boundBy: 1)
        increment.tap()
        increment.tap()
        XCTAssertTrue(app.buttons["Show 5 of 9 matchups"].waitForExistence(timeout: 5))

        // Hiding every level leaves nothing, and the empty list leads back to the filters.
        for level in ["Very unfavorable", "Unfavorable", "Neutral", "Favorable", "Very favorable"] {
            app.buttons[level].tap()
        }
        attachScreenshot(named: "filters-none")
        app.buttons["Show 0 of 9 matchups"].tap()
        XCTAssertTrue(app.staticTexts["Nothing fits your filters"].waitForExistence(timeout: 5))
        attachScreenshot(named: "empty")
        app.buttons["Change filters"].tap()
        app.buttons["Reset"].tap()
        app.buttons["Show 6 of 9 matchups"].tap()
        XCTAssertTrue(matchupRow("Sample Marcus Bell", in: app).waitForExistence(timeout: 5))
    }

    @MainActor
    private func matchupRow(_ batter: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", batter)).firstMatch
    }

    @MainActor
    private func attachScreenshot(named name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    private func setSampleData(_ isOn: Bool, in app: XCUIApplication) {
        app.buttons["Settings"].firstMatch.tap()
        let toggle = app.switches["Use sample data"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        let wanted = isOn ? "1" : "0"
        if toggle.value as? String != wanted {
            toggle.switches.firstMatch.tap()
        }
        XCTAssertEqual(toggle.value as? String, wanted)
    }
}
