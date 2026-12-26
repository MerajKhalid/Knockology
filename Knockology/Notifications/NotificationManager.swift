// Notifications/NotificationManager.swift
import Foundation
import Observation
import UserNotifications

@Observable
final class NotificationManager {
    static let shared = NotificationManager()
    
    var hasPermission = false
    
    private init() {
        checkPermission()
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.hasPermission = granted
            }
        }
    }
    
    private func checkPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.hasPermission = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func scheduleDailyMatchupNotification() {
        guard hasPermission else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Daily Batting Matchups"
        content.body = "Check out today's best betting opportunities!"
        content.sound = .default
        content.badge = 1
        
        // Schedule for 9 AM daily
        var dateComponents = DateComponents()
        dateComponents.hour = 9
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "daily-matchups", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func scheduleHighScoreAlert(for matchup: Matchup) {
        guard hasPermission, matchup.calculatedScore.overallScore >= AppConstants.highScoreThreshold else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "🔥 Hot Matchup Alert!"
        // Fix the string interpolation issue
        let scoreString = String(format: "%.0f", matchup.calculatedScore.overallScore)
        content.body = "\(matchup.batter.name) vs \(matchup.pitcher.name) - Score: \(scoreString)"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "high-score-\(matchup.id)", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
}
