// Utilities/AppSettings.swift
import Foundation
import Observation

/// The user's choices from the Settings tab, saved as they change.
@Observable
@MainActor
final class AppSettings {
    private enum Key {
        static let alertsEnabled = "alertsEnabled"
        static let highScoreThreshold = "highScoreThreshold"
        static let defaultMinAtBats = "defaultMinAtBats"
        static let lastHighScoreAlert = "lastHighScoreAlert"
    }
    
    @ObservationIgnored private let userDefaults: UserDefaults
    
    var alertsEnabled: Bool {
        didSet { userDefaults.set(alertsEnabled, forKey: Key.alertsEnabled) }
    }
    
    var highScoreThreshold: Double {
        didSet { userDefaults.set(highScoreThreshold, forKey: Key.highScoreThreshold) }
    }
    
    /// Used by the matchup list until the user picks another minimum in Filters.
    var defaultMinAtBats: Int {
        didSet { userDefaults.set(defaultMinAtBats, forKey: Key.defaultMinAtBats) }
    }
    
    var lastHighScoreAlert: Date? {
        get { userDefaults.object(forKey: Key.lastHighScoreAlert) as? Date }
        set { userDefaults.set(newValue, forKey: Key.lastHighScoreAlert) }
    }
    
    /// False until alerts have been switched on or off at least once.
    var hasChosenAlerts: Bool {
        userDefaults.object(forKey: Key.alertsEnabled) != nil
    }
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        userDefaults.register(defaults: [
            Key.highScoreThreshold: AppConstants.highScoreThreshold,
            Key.defaultMinAtBats: AppConstants.minimumAtBatsDefault
        ])
        alertsEnabled = userDefaults.bool(forKey: Key.alertsEnabled)
        highScoreThreshold = userDefaults.double(forKey: Key.highScoreThreshold)
        defaultMinAtBats = userDefaults.integer(forKey: Key.defaultMinAtBats)
    }
}
