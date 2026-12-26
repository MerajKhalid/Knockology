// Notifications/NotificationScheduler.swift
import UserNotifications

/// The parts of the system notification center the app uses, so tests can stand in for it.
@MainActor
protocol NotificationScheduler {
    func requestPermission() async -> Bool
    func add(_ request: UNNotificationRequest)
    func pendingIdentifiers() async -> [String]
    func removePending(_ identifier: String)
}

struct SystemNotificationScheduler: NotificationScheduler {
    private var center: UNUserNotificationCenter { .current() }
    
    func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .badge, .sound])) ?? false
    }
    
    func add(_ request: UNNotificationRequest) {
        center.add(request)
    }
    
    func pendingIdentifiers() async -> [String] {
        await center.pendingNotificationRequests().map(\.identifier)
    }
    
    func removePending(_ identifier: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
