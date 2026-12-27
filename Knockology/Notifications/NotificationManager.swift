// Notifications/NotificationManager.swift
import Foundation
import Observation
import UserNotifications

/// Schedules matchup alerts to match the user's settings.
@Observable
@MainActor
final class NotificationManager {
    static let dailyIdentifier = "daily-matchups"
    
    /// True after alerts were switched on but iOS doesn't allow notifications.
    var isShowingPermissionDenied = false
    
    private let settings: AppSettings
    private let scheduler: any NotificationScheduler
    
    init(settings: AppSettings, scheduler: any NotificationScheduler = SystemNotificationScheduler()) {
        self.settings = settings
        self.scheduler = scheduler
    }
    
    /// Earlier versions scheduled the daily alert without saving the switch. Shows it as on, so it can be turned off.
    /// Also schedules it again, because a repeating alert keeps the wording it was created with.
    func keepExistingDailyAlert() async {
        guard await scheduler.pendingIdentifiers().contains(Self.dailyIdentifier) else { return }
        if !settings.hasChosenAlerts {
            settings.alertsEnabled = true
        }
        guard settings.alertsEnabled else { return }
        scheduleDailyAlert()
    }
    
    /// Call after the alerts switch changes. Asks for permission when it's turned on.
    func applyAlertsSetting() async {
        guard settings.alertsEnabled else {
            scheduler.removePending(Self.dailyIdentifier)
            return
        }
        guard await scheduler.requestPermission() else {
            settings.alertsEnabled = false
            isShowingPermissionDenied = true
            return
        }
        // The switch may have been turned off while the permission prompt was showing.
        guard settings.alertsEnabled else { return }
        scheduleDailyAlert()
    }
    
    /// Sends one alert a day about matchups that reach the user's score threshold.
    func announceHighScores(in matchups: [Matchup], now: Date = Date()) {
        guard settings.alertsEnabled else { return }
        if let last = settings.lastHighScoreAlert, Calendar.current.isDate(last, inSameDayAs: now) { return }
        
        let highScores = matchups.filter {
            $0.calculatedScore.overallScore >= settings.highScoreThreshold
                && $0.historicalStats.atBats >= settings.defaultMinAtBats
        }
        guard let best = highScores.max(by: { $0.calculatedScore.overallScore < $1.calculatedScore.overallScore }) else { return }
        
        let content = UNMutableNotificationContent()
        content.title = highScores.count == 1 ? "1 high-scoring matchup today" : "\(highScores.count) high-scoring matchups today"
        let score = best.calculatedScore.overallScore.formatted(.number.precision(.fractionLength(0)))
        content.body = "Best: \(best.batter.name) vs \(best.pitcher.name), score \(score)"
        content.sound = .default
        
        scheduler.add(UNNotificationRequest(
            identifier: "high-scores",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        ))
        settings.lastHighScoreAlert = now
    }
    
    private func scheduleDailyAlert() {
        let content = UNMutableNotificationContent()
        content.title = "Today's matchups"
        content.body = "See which batters have the best matchups today."
        content.sound = .default
        content.badge = 1
        
        scheduler.add(UNNotificationRequest(
            identifier: Self.dailyIdentifier,
            content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: 9, minute: 0), repeats: true)
        ))
    }
}
