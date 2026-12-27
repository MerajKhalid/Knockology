// Views/Style/ScoreStyle.swift
import SwiftUI

/// Red to green color for a score from 0 to 100, blended so every score has its own shade.
struct ScoreStyle: ShapeStyle {
    enum Role {
        /// Bright background with `Color.onScore` text on top.
        case fill
        /// Text on the app background; darker in light mode to stay readable.
        case text
    }
    
    struct RGB: Equatable {
        let red, green, blue: Double
    }
    
    let score: Double
    let role: Role
    
    func resolve(in environment: EnvironmentValues) -> Color {
        let rgb = Self.rgb(score: score, role: role, colorScheme: environment.colorScheme)
        return Color(red: rgb.red / 255, green: rgb.green / 255, blue: rgb.blue / 255)
    }
    
    static func rgb(score: Double, role: Role, colorScheme: ColorScheme) -> RGB {
        let stops = role == .text && colorScheme == .light ? darkStops : brightStops
        let position = min(max(score, 0), 100) / 100 * Double(stops.count - 1)
        let index = min(Int(position), stops.count - 2)
        let (from, to, share) = (stops[index], stops[index + 1], position - Double(index))
        return RGB(
            red: from.red + (to.red - from.red) * share,
            green: from.green + (to.green - from.green) * share,
            blue: from.blue + (to.blue - from.blue) * share
        )
    }
    
    // Evenly spaced from score 0 to score 100.
    private static let brightStops = [
        RGB(red: 255, green: 81, blue: 71),
        RGB(red: 255, green: 138, blue: 61),
        RGB(red: 245, green: 200, blue: 59),
        RGB(red: 155, green: 216, blue: 74),
        RGB(red: 47, green: 214, blue: 115)
    ]
    private static let darkStops = [
        RGB(red: 184, green: 32, blue: 24),
        RGB(red: 158, green: 72, blue: 0),
        RGB(red: 122, green: 90, blue: 0),
        RGB(red: 66, green: 106, blue: 0),
        RGB(red: 8, green: 108, blue: 52)
    ]
}

extension ShapeStyle where Self == ScoreStyle {
    static func scoreFill(_ score: Double) -> ScoreStyle {
        ScoreStyle(score: score, role: .fill)
    }
    
    static func scoreText(_ score: Double) -> ScoreStyle {
        ScoreStyle(score: score, role: .text)
    }
}
