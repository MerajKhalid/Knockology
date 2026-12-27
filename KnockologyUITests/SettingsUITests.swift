import XCTest

final class SettingsUITests: XCTestCase {
    @MainActor
    func testStartingFilterAndDetailsAreShown() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["-useSampleData", "YES", "-alertsEnabled", "YES", "-highScoreThreshold", "85", "-defaultMinAtBats", "0"]
        app.launch()
        // iPad shows the tabs at the top, outside a tab bar element.
        app.buttons["Settings"].firstMatch.tap()

        let slider = app.sliders["High score alert"]
        XCTAssertTrue(slider.waitForExistence(timeout: 5))
        XCTAssertEqual(slider.value as? String, "85 or higher")

        attachScreenshot(named: "settings-top")

        // Large text needs swipes to reach the later sections.
        let stepper = app.steppers.firstMatch
        let increment = stepper.buttons.element(boundBy: 1)
        for _ in 0..<8 where !increment.exists || !increment.isHittable { app.swipeUp(velocity: .slow) }
        XCTAssertEqual(stepper.label, "Any number of at-bats")
        increment.tap()
        XCTAssertEqual(stepper.label, "At least 1 at-bat")
        attachScreenshot(named: "settings-middle")

        // Settings save what is tapped, so put the default of 5 back for the other tests.
        for _ in 0..<4 { increment.tap() }
        XCTAssertEqual(stepper.label, "At least 5 at-bats")

        // Titles and values are read together.
        let source = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'MLB Stats API'")).firstMatch
        for _ in 0..<8 where !source.exists { app.swipeUp() }
        app.swipeUp()
        XCTAssertTrue(source.isHittable)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label ENDSWITH '1.0'")).firstMatch.exists)
        attachScreenshot(named: "settings-bottom")
    }

    @MainActor
    private func attachScreenshot(named name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
