import SwiftUI
import Testing
import UIKit
@testable import Knockology

@MainActor
struct ScoreStyleTests {
    private let nearBlack = ScoreStyle.RGB(red: 0x10, green: 0x14, blue: 0x18)
    private let lightBackground = ScoreStyle.RGB(red: 255, green: 255, blue: 255)
    private let darkBackground = ScoreStyle.RGB(red: 0x0C, green: 0x14, blue: 0x24)

    /// WCAG contrast ratio.
    private func contrast(_ first: ScoreStyle.RGB, _ second: ScoreStyle.RGB) -> Double {
        func luminance(_ color: ScoreStyle.RGB) -> Double {
            func linear(_ value: Double) -> Double {
                let share = value / 255
                return share <= 0.04045 ? share / 12.92 : pow((share + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(color.red) + 0.7152 * linear(color.green) + 0.0722 * linear(color.blue)
        }
        let values = [luminance(first), luminance(second)].sorted()
        return (values[1] + 0.05) / (values[0] + 0.05)
    }

    @Test func everyScoreIsReadable() {
        for score in stride(from: 0.0, through: 100, by: 1) {
            let fill = ScoreStyle.rgb(score: score, role: .fill, colorScheme: .light)
            let lightText = ScoreStyle.rgb(score: score, role: .text, colorScheme: .light)
            let darkText = ScoreStyle.rgb(score: score, role: .text, colorScheme: .dark)
            #expect(contrast(fill, nearBlack) >= 4.5, "fill \(score)")
            #expect(contrast(lightText, lightBackground) >= 4.5, "light text \(score)")
            #expect(contrast(darkText, darkBackground) >= 4.5, "dark text \(score)")
        }
    }

    @Test func colorsRunFromRedToGreenAndStayInRange() {
        func fill(_ score: Double) -> ScoreStyle.RGB { ScoreStyle.rgb(score: score, role: .fill, colorScheme: .dark) }
        #expect(fill(0) == .init(red: 255, green: 81, blue: 71))
        #expect(fill(50) == .init(red: 245, green: 200, blue: 59))
        #expect(fill(100) == .init(red: 47, green: 214, blue: 115))
        #expect(fill(115) == fill(100))
        #expect(fill(-5) == fill(0))
    }

    @Test(arguments: [(5.0, 5.0), (6.5, 5.0), (8.0, 50.0), (9.5, 95.0), (12.0, 95.0)])
    func hitsPerNineInnings(hits: Double, expected: Double) {
        #expect(abs(StatScore.hitsPerNineInnings(hits) - expected) < 0.01)
    }

    @Test func titleFontIsBundled() {
        #expect(UIFont(name: "Graduate-Regular", size: 36) != nil)
    }
}
