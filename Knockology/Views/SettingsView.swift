// Views/SettingsView.swift
import SwiftUI

struct SettingsView: View {
    let dataManager: DataManager
    @AppStorage(SampleData.enabledKey) private var useSampleData = false
    @Bindable var settings: AppSettings
    let notifications: NotificationManager
    
    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "Settings")
            
            Form {
                AlertSettingsSection(settings: settings, notifications: notifications)
                
                SettingsSection(title: "Starting filter", footer: "Matchups with less history are hidden. Change it any time in Sort and filter.") {
                    Stepper(settings.defaultMinAtBats.atBatsMinimumText, value: $settings.defaultMinAtBats, in: 0...25)
                }
                
                SettingsSection(title: "Sample data", footer: "Shows made-up games so you can try the app when no games are scheduled.") {
                    Toggle("Use sample data", isOn: $useSampleData)
                }
                
                SettingsSection(title: "Storage", footer: "Saved matchups let the app open faster. They download again when needed.") {
                    SettingsValue(title: "Saved matchups", value: dataManager.hasCachedMatchups ? "On this device" : "None")
                    
                    if dataManager.hasCachedMatchups {
                        Button("Delete saved matchups", role: .destructive, action: dataManager.clearCache)
                            .foregroundStyle(.destructive)
                    }
                }
                
                SettingsSection(title: "About") {
                    SettingsValue(title: "Version", value: Bundle.main.appVersion)
                    SettingsValue(title: "Data source", value: "MLB Stats API")
                }
            }
            .scrollContentBackground(.hidden)
        }
        .background(.appBackground)
        .tint(.accentColor)
    }
}

#Preview {
    let settings = AppSettings()
    SettingsView(
        dataManager: DataManager(alwaysUseSampleData: true),
        settings: settings,
        notifications: NotificationManager(settings: settings)
    )
}
