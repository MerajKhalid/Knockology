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
                icon
                    .accessibilityHidden(true)
                Text(summary)
            }
            .font(.caption)
        case .detailed:
            Label {
                Text("\(summary) against this pitcher. History is half the score, so treat it with caution.")
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                icon
            }
            .font(.subheadline)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.orange.opacity(0.15), in: .rect(cornerRadius: 12))
        }
    }

    private var summary: String {
        atBats == 1 ? "Only 1 at-bat" : "Only \(atBats) at-bats"
    }

    private var icon: some View {
        Image(systemName: "exclamationmark.triangle.fill")
            .foregroundStyle(.orange)
    }
}

#Preview {
    VStack(spacing: 20) {
        FewAtBatsWarning(atBats: 1)
        FewAtBatsWarning(atBats: 6, style: .detailed)
    }
    .padding()
}
