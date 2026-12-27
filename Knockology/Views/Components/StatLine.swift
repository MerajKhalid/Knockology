// Views/Components/StatLine.swift
import SwiftUI

/// A stat's name and value on one line. The value is colored when it has a score.
struct StatLine: View {
    let title: LocalizedStringKey
    let value: String
    /// How good the stat is for the batter (see `StatScore`), or nil for no color.
    var score: Double?
    
    var body: some View {
        LabeledContent {
            Text(value)
                .bold()
                .monospacedDigit()
                .foregroundStyle(score.map { AnyShapeStyle(.scoreText($0)) } ?? AnyShapeStyle(.primary))
        } label: {
            Text(title)
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: 0) {
        StatLine(title: "ERA", value: "5.62", score: StatScore.era(5.62))
        StatLine(title: "WHIP", value: "0.91", score: StatScore.whip(0.91))
        StatLine(title: "Home runs", value: "4")
    }
    .padding()
}
