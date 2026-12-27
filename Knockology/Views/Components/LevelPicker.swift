// Views/Components/LevelPicker.swift
import SwiftUI

/// Five colored buttons, worst to best, that each show or hide one matchup level.
struct LevelPicker: View {
    let selected: Set<MatchupScore.Favorability>
    let toggle: (MatchupScore.Favorability) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Matchup level")
            HStack(spacing: 4) {
                ForEach(MatchupScore.Favorability.allCases.reversed(), id: \.self) { level in
                    let isSelected = selected.contains(level)
                    Button {
                        toggle(level)
                    } label: {
                        Image(systemName: "checkmark")
                            .bold()
                            .foregroundStyle(.onScore)
                            .opacity(isSelected ? 1 : 0)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(.scoreFill(level.sampleScore).opacity(isSelected ? 1 : 0.35))
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(level.label)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .animation(AppStyle.press, value: selected)
            HStack {
                Text("Unfavorable")
                Spacer()
                Text("Favorable")
            }
            .accessibilityHidden(true)
        }
        .font(.callout)
        .foregroundStyle(.secondaryText)
    }
}

private extension MatchupScore.Favorability {
    /// A score near the middle of the level, for its color.
    var sampleScore: Double {
        switch self {
        case .veryUnfavorable: 10
        case .unfavorable: 27
        case .neutral: 50
        case .favorable: 72
        case .veryFavorable: 95
        }
    }
}

#Preview {
    LevelPicker(selected: [.favorable, .veryFavorable]) { _ in }
        .padding()
}
