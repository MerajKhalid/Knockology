// Notifications/ForegroundNotificationPresenter.swift
import UserNotifications

/// Shows alerts while the app is open. Without this, iOS drops them, and high score alerts are sent right after loading.
final class ForegroundNotificationPresenter: NSObject, UNUserNotificationCenterDelegate, Sendable {
    static let shared = ForegroundNotificationPresenter()
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
