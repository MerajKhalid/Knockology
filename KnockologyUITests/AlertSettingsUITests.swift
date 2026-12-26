import XCTest

final class AlertSettingsUITests: XCTestCase {
    /// Needs a simulator where notifications are allowed or were never asked about.
    @MainActor
    func testAlertsSwitchAsksOnceAndSurvivesRelaunch() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launch()
        app.tabBars.buttons["Settings"].tap()

        let toggle = app.switches["Daily Matchup Alerts"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        if toggle.value as? String == "1" { toggle.switches.firstMatch.tap() }
        toggle.switches.firstMatch.tap()

        let allow = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.buttons["Allow"]
        if allow.waitForExistence(timeout: 3) { allow.tap() }
        if app.alerts["Notifications Are Off"].waitForExistence(timeout: 2) {
            app.alerts.buttons["Not Now"].tap()
            XCTAssertEqual(toggle.value as? String, "0")
            throw XCTSkip("Notifications were denied on this simulator earlier")
        }
        let threshold = app.staticTexts["High Score Alert Threshold"]
        XCTAssertTrue(threshold.waitForExistence(timeout: 5))

        app.terminate()
        app.launch()
        app.tabBars.buttons["Settings"].tap()
        XCTAssertTrue(threshold.waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "1")

        toggle.switches.firstMatch.tap()
        XCTAssertTrue(threshold.waitForNonExistence(timeout: 5))
    }
}
