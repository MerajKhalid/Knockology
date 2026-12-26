// Views/SettingsView.swift
import SwiftUI

struct SettingsView: View {
    private let notificationManager = NotificationManager.shared
    @AppStorage(SampleData.enabledKey) private var useSampleData = false
    @State private var enablePushNotifications = false
    @State private var minScoreForAlerts = AppConstants.highScoreThreshold
    @State private var defaultMinAtBats = AppConstants.minimumAtBatsDefault
    @State private var showCacheOptions = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Notifications") {
                    Toggle("Daily Matchup Alerts", isOn: $enablePushNotifications)
                        .onChange(of: enablePushNotifications) {
                            if enablePushNotifications {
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
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                Section("Default Filters") {
                    Stepper("Default Min At-Bats: \(defaultMinAtBats)", value: $defaultMinAtBats, in: 0...25, step: 1)
                }
                
                Section {
                    Toggle("Use Sample Data", isOn: $useSampleData)
                } header: {
                    Text("Sample Data")
                } footer: {
                    Text("Shows made-up games so you can try the app when no games are scheduled.")
                }
                
                Section("Data & Cache") {
                    Button("Clear Cache") {
                        CacheManager().clearCache()
                    }
                    .foregroundStyle(.red)
                    
                    HStack {
                        Text("Cache Status")
                        Spacer()
                        if CacheManager().getCachedMatchups() != nil {
                            Text("✅ Cached")
                                .foregroundStyle(.green)
                        } else {
                            Text("❌ Empty")
                                .foregroundStyle(.red)
                        }
                    }
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("Data Source")
                        Spacer()
                        Text("MLB Stats API")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
