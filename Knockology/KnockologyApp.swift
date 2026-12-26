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
            ContentView(dataManager: dataManager)
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Matchups")
                }
            
            StatsView(dataManager: dataManager)
                .tabItem {
                    Image(systemName: "chart.bar")
                    Text("Stats")
                }
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
        }
    }
}
