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
        app.tabBars.buttons["Matchups"].tap()
        XCTAssertTrue(banner.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Sample Marcus Bell"].firstMatch.exists)

        app.tabBars.buttons["Stats"].tap()
        XCTAssertTrue(banner.waitForExistence(timeout: 5))

        setSampleData(false, in: app)
        app.tabBars.buttons["Matchups"].tap()
        XCTAssertTrue(banner.waitForNonExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Sample Marcus Bell"].firstMatch.exists)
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

        XCTAssertTrue(app.staticTexts["Only 6 at-bats"].waitForExistence(timeout: 5))
        attachScreenshot(named: "list")
        app.staticTexts["Sample Faces Missing ERA"].firstMatch.tap()
        let detail = app.staticTexts["Only 6 at-bats against this pitcher. History is half the score, so treat it with caution."]
        XCTAssertTrue(detail.waitForExistence(timeout: 5))
        attachScreenshot(named: "detail")
        XCTAssertTrue(app.staticTexts["Weight: 50%"].exists)
        XCTAssertEqual(app.staticTexts.matching(identifier: "Weight: 15%").count, 3)
        XCTAssertTrue(app.staticTexts["Weight: 5%"].exists)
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

        app.buttons["Filters"].tap()
        // Sample data has 9 matchups; the default 5 at-bat minimum hides the 3 with less history.
        XCTAssertTrue(app.staticTexts["Matchups available, 9"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Matching your filters, 6"].exists)

        // Raising the minimum to 7 also hides the 6 at-bat matchup, while the total stays the same.
        let increment = app.steppers.firstMatch.buttons.element(boundBy: 1)
        increment.tap()
        increment.tap()
        XCTAssertTrue(app.staticTexts["Matching your filters, 5"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Matchups available, 9"].exists)
        attachScreenshot(named: "filters")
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
        app.tabBars.buttons["Settings"].tap()
        let toggle = app.switches["Use Sample Data"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        let wanted = isOn ? "1" : "0"
        if toggle.value as? String != wanted {
            toggle.switches.firstMatch.tap()
        }
        XCTAssertEqual(toggle.value as? String, wanted)
    }
}
