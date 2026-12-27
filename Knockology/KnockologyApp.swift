// App.swift
import SwiftUI
import UserNotifications

@main
struct KnockologyApp: App {
    @State private var dataManager = DataManager()
    @State private var settings: AppSettings
    @State private var notifications: NotificationManager
    @Environment(\.scenePhase) private var scenePhase
    
    init() {
        CacheManager.removeOldCache()
        let settings = AppSettings()
        _settings = State(initialValue: settings)
        _notifications = State(initialValue: NotificationManager(settings: settings))
        UNUserNotificationCenter.current().delegate = ForegroundNotificationPresenter.shared
    }
    
    var body: some Scene {
        WindowGroup {
            MainTabView(dataManager: dataManager, settings: settings, notifications: notifications)
                .overlay {
                    SplashView()
                }
                .task {
                    await notifications.keepExistingDailyAlert()
                }
                .onChange(of: scenePhase, initial: true) {
                    if scenePhase == .active {
                        UNUserNotificationCenter.current().setBadgeCount(0)
                    }
                }
                .onChange(of: dataManager.lastUpdated) {
                    if !dataManager.isShowingSampleData {
                        notifications.announceHighScores(in: dataManager.matchups)
                    }
                }
        }
    }
}

struct MainTabView: View {
    let dataManager: DataManager
    let settings: AppSettings
    let notifications: NotificationManager
    
    var body: some View {
        TabView {
            Tab("Matchups", systemImage: "list.bullet") {
                ContentView(dataManager: dataManager, settings: settings)
            }
            
            Tab("Stats", systemImage: "chart.bar") {
                StatsView(dataManager: dataManager, settings: settings)
            }
            
            Tab("Settings", systemImage: "gear") {
                SettingsView(dataManager: dataManager, settings: settings, notifications: notifications)
            }
        }
    }
}
