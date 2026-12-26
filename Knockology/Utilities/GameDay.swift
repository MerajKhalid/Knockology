// Utilities/GameDay.swift
import Foundation

/// The day whose games are loaded.
enum GameDay {
    /// Launch argument that loads a past day in debug builds: `-gameDate 2026-07-04`.
    static let overrideKey = "gameDate"
    
    static var current: Date {
        #if DEBUG
        if let text = UserDefaults.standard.string(forKey: overrideKey), let date = date(from: text) {
            return date
        }
        #endif
        return Date()
    }
    
    /// Reads a date written like 2026-07-04, in the device's time zone.
    static func date(from text: String) -> Date? {
        try? Date(text, strategy: Date.ParseStrategy(
            format: "\(year: .defaultDigits)-\(month: .twoDigits)-\(day: .twoDigits)",
            locale: Locale(identifier: "en_US_POSIX"),
            timeZone: .current,
            calendar: Calendar(identifier: .gregorian)
        ))
    }
}
