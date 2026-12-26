// App.swift
import SwiftUI

@main
struct KnockologyApp: App {
    @State private var dataManager = DataManager()
    
    var body: some Scene {
        WindowGroup {
            MainTabView(dataManager: dataManager)
                .onAppear {
                    NotificationManager.shared.requestPermission()
                }
        }
    }
}

struct MainTabView: View {
    let dataManager: DataManager
    
    var body: some View {
        TabView {
            Tab("Matchups", systemImage: "list.bullet") {
                ContentView(dataManager: dataManager)
            }
            
            Tab("Stats", systemImage: "chart.bar") {
                StatsView(dataManager: dataManager)
            }
            
            Tab("Settings", systemImage: "gear") {
                SettingsView()
            }
        }
    }
}
