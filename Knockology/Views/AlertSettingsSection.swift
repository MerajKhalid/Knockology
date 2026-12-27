import SwiftUI

/// The alerts switch, with the score that triggers an alert while it's on.
struct AlertSettingsSection: View {
    @Bindable var settings: AppSettings
    @Bindable var notifications: NotificationManager
    @Environment(\.openURL) private var openURL
    
    var body: some View {
        SettingsSection(title: "Notifications", footer: "A reminder every day at 9 AM, plus one alert a day if high scores are found when you open the app.") {
            Toggle("Daily matchup alerts", isOn: $settings.alertsEnabled.animation(AppStyle.smooth))
                .onChange(of: settings.alertsEnabled) {
                    Task { await notifications.applyAlertsSetting() }
                }
                .alert("Notifications are off", isPresented: $notifications.isShowingPermissionDenied) {
                    Button("Open Settings", action: openNotificationSettings)
                    Button("Not now", role: .cancel) {}
                } message: {
                    Text("Allow notifications for Knockology in the Settings app to get matchup alerts.")
                }
            
            if settings.alertsEnabled {
                VStack(alignment: .leading) {
                    SettingsValue(title: "High score alert", value: thresholdText)
                        .accessibilityHidden(true)
                    Slider(value: $settings.highScoreThreshold, in: 70...95, step: 5) {
                        Text("High score alert")
                    }
                    .accessibilityValue(thresholdText)
                }
            }
        }
    }
    
    private var thresholdText: String {
        "\(settings.highScoreThreshold.formatted(.number.precision(.fractionLength(0)))) or higher"
    }
    
    private func openNotificationSettings() {
        if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
            openURL(url)
        }
    }
}
