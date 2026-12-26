// Views/SettingsView.swift
import SwiftUI

struct SettingsView: View {
    @ObservedObject private var notificationManager = NotificationManager.shared
    @AppStorage(SampleData.enabledKey) private var useSampleData = false
    @State private var enablePushNotifications = false
    @State private var minScoreForAlerts: Double = 80
    @State private var defaultMinAtBats: Int = 5
    @State private var showCacheOptions = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Notifications")) {
                    Toggle("Daily Matchup Alerts", isOn: $enablePushNotifications)
                        .onChange(of: enablePushNotifications) { value in
                            if value {
                                notificationManager.requestPermission()
                                notificationManager.scheduleDailyMatchupNotification()
                            }
                        }
                    
                    if enablePushNotifications {
                        VStack(alignment: .leading) {
                            Text("High Score Alert Threshold")
                            Slider(value: $minScoreForAlerts, in: 70...95, step: 5) {
                                Text("Min Score")
                            }
                            Text("Alert when score ≥ \(minScoreForAlerts, specifier: "%.0f")")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section(header: Text("Default Filters")) {
                    Stepper("Default Min At-Bats: \(defaultMinAtBats)", value: $defaultMinAtBats, in: 0...25, step: 1)
                }
                
                Section {
                    Toggle("Use Sample Data", isOn: $useSampleData)
                } header: {
                    Text("Sample Data")
                } footer: {
                    Text("Shows made-up games so you can try the app when no games are scheduled.")
                }
                
                Section(header: Text("Data & Cache")) {
                    Button("Clear Cache") {
                        CacheManager().clearCache()
                    }
                    .foregroundColor(.red)
                    
                    HStack {
                        Text("Cache Status")
                        Spacer()
                        if CacheManager().getCachedMatchups() != nil {
                            Text("✅ Cached")
                                .foregroundColor(.green)
                        } else {
                            Text("❌ Empty")
                                .foregroundColor(.red)
                        }
                    }
                }
                
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Data Source")
                        Spacer()
                        Text("MLB Stats API")
                            .foregroundColor(.secondary)
                    }
                    
                    Link("Privacy Policy", destination: URL(string: "https://your-app-website.com/privacy")!)
                    Link("Terms of Service", destination: URL(string: "https://your-app-website.com/terms")!)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
