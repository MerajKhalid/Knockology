// Views/Components/InlineStat.swift
import SwiftUI

/// A bold value followed by what it means, like "5.62 ERA".
struct InlineStat: View {
    let value: String
    let caption: String
    /// How good the stat is for the batter (see `StatScore`), or nil for no color.
    var score: Double?
    var showsWarning = false
    
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(value)
                .bold()
                .monospacedDigit()
                .foregroundStyle(score.map { AnyShapeStyle(.scoreText($0)) } ?? AnyShapeStyle(.primary))
            if showsWarning {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.warning)
                    .accessibilityHidden(true)
            }
            Text(caption)
                .foregroundStyle(showsWarning ? AnyShapeStyle(.primary) : AnyShapeStyle(.secondaryText))
        }
    }
}
