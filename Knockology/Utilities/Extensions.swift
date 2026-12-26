// Utilities/Extensions.swift
import SwiftUI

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
