import Foundation
import Testing
import UserNotifications
@testable import Knockology

@MainActor
private final class FakeScheduler: NotificationScheduler {
    var grantsPermission = true
    var whileAsking: () -> Void = {}
    var pending: [String: UNNotificationRequest] = [:]

    func requestPermission() async -> Bool {
        whileAsking()
        return grantsPermission
    }
    func add(_ request: UNNotificationRequest) { pending[request.identifier] = request }
    func pendingIdentifiers() async -> [String] { Array(pending.keys) }
    func removePending(_ identifier: String) { pending[identifier] = nil }

    var highScoreAlerts: [UNNotificationRequest] {
        pending.values.filter { $0.identifier != NotificationManager.dailyIdentifier }
    }
}

@MainActor
struct SettingsTests {
    /// A store of its own for each test, so nothing touches the app's settings.
    private let defaults: UserDefaults
    private let settings: AppSettings
    private let scheduler = FakeScheduler()
    private let notifications: NotificationManager

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "SettingsTests-\(UUID().uuidString)"))
        settings = AppSettings(userDefaults: defaults)
        notifications = NotificationManager(settings: settings, scheduler: scheduler)
    }

    private var hasDailyAlert: Bool { scheduler.pending[NotificationManager.dailyIdentifier] != nil }

    // MARK: - Saving

    @Test func startsWithDefaults() {
        #expect(!settings.alertsEnabled)
        #expect(settings.highScoreThreshold == 80)
        #expect(settings.defaultMinAtBats == 5)
    }

    @Test func choicesSurviveRelaunch() {
        settings.alertsEnabled = true
        settings.highScoreThreshold = 90
        settings.defaultMinAtBats = 0
        let relaunched = AppSettings(userDefaults: defaults)
        #expect(relaunched.alertsEnabled)
        #expect(relaunched.highScoreThreshold == 90)
        #expect(relaunched.defaultMinAtBats == 0)
    }

    @Test func listFollowsDefaultMinimumUntilTheUserPicksOne() {
        let viewModel = MatchupListViewModel(dataManager: DataManager(alwaysUseSampleData: true), settings: settings)
        settings.defaultMinAtBats = 12
        #expect(viewModel.minAtBats == 12)
        viewModel.minAtBats = 3
        settings.defaultMinAtBats = 8
        #expect(viewModel.minAtBats == 3)
        viewModel.resetFilters()
        #expect(viewModel.minAtBats == 8)
    }

    // MARK: - Daily alert

    @Test func turningAlertsOnSchedulesDailyAlertAtNine() async throws {
        settings.alertsEnabled = true
        await notifications.applyAlertsSetting()
        let request = try #require(scheduler.pending[NotificationManager.dailyIdentifier])
        let trigger = try #require(request.trigger as? UNCalendarNotificationTrigger)
        #expect(trigger.dateComponents.hour == 9)
        #expect(trigger.repeats)
    }

    @Test func turningAlertsOffCancelsDailyAlert() async {
        settings.alertsEnabled = true
        await notifications.applyAlertsSetting()
        #expect(hasDailyAlert)
        settings.alertsEnabled = false
        await notifications.applyAlertsSetting()
        #expect(!hasDailyAlert)
    }

    @Test func deniedPermissionTurnsAlertsBackOffAndExplains() async {
        scheduler.grantsPermission = false
        settings.alertsEnabled = true
        await notifications.applyAlertsSetting()
        #expect(!settings.alertsEnabled)
        #expect(!hasDailyAlert)
        #expect(notifications.isShowingPermissionDenied)
    }

    @Test func turningAlertsOffWhileAskingSchedulesNothing() async {
        settings.alertsEnabled = true
        var asked = false
        scheduler.whileAsking = { [settings] in
            asked = true
            settings.alertsEnabled = false
        }
        await notifications.applyAlertsSetting()
        #expect(asked)
        #expect(!hasDailyAlert)
    }

    /// Earlier versions scheduled the alert without saving the switch.
    @Test func dailyAlertFromEarlierVersionShowsAsOn() async {
        scheduler.add(UNNotificationRequest(identifier: NotificationManager.dailyIdentifier, content: UNNotificationContent(), trigger: nil))
        await notifications.keepExistingDailyAlert()
        #expect(settings.alertsEnabled)
    }

    @Test func existingDailyAlertGetsTheCurrentWording() async throws {
        settings.alertsEnabled = true
        scheduler.add(UNNotificationRequest(identifier: NotificationManager.dailyIdentifier, content: UNNotificationContent(), trigger: nil))
        await notifications.keepExistingDailyAlert()
        let request = try #require(scheduler.pending[NotificationManager.dailyIdentifier])
        #expect(request.content.title == "Today's matchups")
        #expect(request.trigger is UNCalendarNotificationTrigger)
    }

    // MARK: - High score alert

    private let matchups = [
        Fixtures.matchup(name: "Best", score: 92),
        Fixtures.matchup(name: "Good", score: 85),
        Fixtures.matchup(name: "Low", score: 84.9),
        Fixtures.matchup(name: "Too Few At-Bats", score: 99, historyAtBats: 2)
    ]

    @Test func highScoresAreAnnouncedOnceADay() throws {
        settings.alertsEnabled = true
        settings.highScoreThreshold = 85
        let morning = Date(timeIntervalSince1970: 1_780_000_000)
        notifications.announceHighScores(in: matchups, now: morning)
        let alert = try #require(scheduler.highScoreAlerts.first)
        #expect(alert.content.title.contains("2"))
        #expect(alert.content.body.contains("Best"))

        scheduler.pending = [:]
        notifications.announceHighScores(in: matchups, now: morning.addingTimeInterval(1))
        #expect(scheduler.highScoreAlerts.isEmpty)
        notifications.announceHighScores(in: matchups, now: morning.addingTimeInterval(86_400))
        #expect(scheduler.highScoreAlerts.count == 1)
    }

    @Test func noHighScoreAlertWhenOffOrBelowThreshold() {
        notifications.announceHighScores(in: matchups)
        #expect(scheduler.highScoreAlerts.isEmpty)

        settings.alertsEnabled = true
        settings.highScoreThreshold = 95
        notifications.announceHighScores(in: matchups)
        #expect(scheduler.highScoreAlerts.isEmpty)

        // Finding nothing must not use up the day's alert.
        settings.highScoreThreshold = 90
        notifications.announceHighScores(in: matchups)
        #expect(scheduler.highScoreAlerts.count == 1)
    }
}
