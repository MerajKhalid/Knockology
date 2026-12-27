// Views/Components/FewAtBatsWarning.swift
import SwiftUI

/// Warns that a score leans on a small batter vs. pitcher history.
struct FewAtBatsWarning: View {
    enum Style {
        case compact, detailed
    }

    let atBats: Int
    var style = Style.compact

    var body: some View {
        switch style {
        case .compact:
            // Not a Label: inside a List it adds a wide icon column and moves the row divider.
            HStack(spacing: 4) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.warning)
                    .accessibilityHidden(true)
                Text(summary)
            }
            .font(.callout)
        case .detailed:
            Notice(
                message: Text("\(summary) against this pitcher. History is half the score, so treat it with caution."),
                systemImage: "exclamationmark.triangle.fill"
            )
        }
    }

    private var summary: String {
        atBats == 1 ? "Only 1 at-bat" : "Only \(atBats) at-bats"
    }
}

#Preview {
    VStack(spacing: 20) {
        FewAtBatsWarning(atBats: 1)
        FewAtBatsWarning(atBats: 6, style: .detailed)
    }
    .padding()
}
