// Utilities/Extensions.swift
import Foundation
import SwiftUI

extension DateFormatter {
    static let apiDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    static let displayDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}

extension Color {
    init(_ favorabilityColor: String) {
        switch favorabilityColor {
        case "green":
            self = .green
        case "lightGreen":
            self = Color(red: 0.6, green: 0.8, blue: 0.4)
        case "yellow":
            self = .yellow
        case "orange":
            self = .orange
        case "red":
            self = .red
        default:
            self = .gray
        }
    }
}
