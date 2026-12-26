// Utilities/AppConstants.swift
import Foundation

struct AppConstants {
    static let minimumAtBatsDefault = 5
    static let cacheExpirationInterval: TimeInterval = 300 // 5 minutes
    static let highScoreThreshold: Double = 80.0
    static let veryHighScoreThreshold: Double = 90.0
    static let refreshInterval: TimeInterval = 900 // 15 minutes
    
    struct API {
        static let baseURL = "https://statsapi.mlb.com/api/v1"
        static let timeout: TimeInterval = 30.0
        static let retryAttempts = 3
    }
    
    struct UI {
        static let animationDuration: Double = 0.3
        static let cornerRadius: CGFloat = 12.0
        static let standardPadding: CGFloat = 16.0
    }
}
