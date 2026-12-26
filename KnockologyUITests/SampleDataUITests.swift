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
