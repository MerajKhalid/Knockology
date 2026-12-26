// Views/SettingsView.swift
import SwiftUI

struct SettingsView: View {
    let dataManager: DataManager
    @AppStorage(SampleData.enabledKey) private var useSampleData = false
    @Bindable var settings: AppSettings
    @Bindable var notifications: NotificationManager
    @Environment(\.openURL) private var openURL
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Daily Matchup Alerts", isOn: $settings.alertsEnabled)
                        .onChange(of: settings.alertsEnabled) {
                            Task { await notifications.applyAlertsSetting() }
                        }
                    
                    if settings.alertsEnabled {
                        VStack(alignment: .leading) {
                            Text("High Score Alert Threshold")
                            Slider(value: $settings.highScoreThreshold, in: 70...95, step: 5) {
                                Text("Min Score")
                            }
                            Text("Alert when score ≥ \(settings.highScoreThreshold, specifier: "%.0f")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("A reminder every day at 9 AM, plus one alert a day if high scores are found when you open the app.")
                }
                
                Section("Default Filters") {
                    Stepper("Default Min At-Bats: \(settings.defaultMinAtBats)", value: $settings.defaultMinAtBats, in: 0...25, step: 1)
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
                        dataManager.clearCache()
                    }
                    .foregroundStyle(.red)
                    
                    HStack {
                        Text("Cache Status")
                        Spacer()
                        if dataManager.hasCachedMatchups {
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
            .alert("Notifications Are Off", isPresented: $notifications.isShowingPermissionDenied) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                        openURL(url)
                    }
                }
                Button("Not Now", role: .cancel) {}
            } message: {
                Text("Allow notifications for Knockology in the Settings app to get matchup alerts.")
            }
        }
    }
}
