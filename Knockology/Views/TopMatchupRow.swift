import SwiftUI

/// A matchup with its score as a bar. A score of 100 fills the row.
struct TopMatchupRow: View {
    let matchup: Matchup
    
    /// Keeps room for the number on very low scores.
    private static let shortestBar = 18.0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(matchup.batter.name)
                .condensedFont(size: 25)
            Text("vs \(matchup.pitcher.name)")
                .foregroundStyle(.secondaryText)
            if matchup.historicalStats.hasFewAtBats {
                FewAtBatsWarning(atBats: matchup.historicalStats.atBats)
            }
            
            Text(score, format: .number.precision(.fractionLength(0)))
                .condensedFont(size: 32)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(.onScore)
                .accessibilityLabel("Score \(score, format: .number.precision(.fractionLength(0)))")
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .containerRelativeFrame(.horizontal, alignment: .trailing) { width, _ in
                    (width - 2 * AppStyle.margin) * max(score, Self.shortestBar) / 100
                }
                .background(.scoreFill(score))
                .padding(.top, 6)
        }
        .font(.callout)
        .multilineTextAlignment(.leading)
        .padding(.horizontal, AppStyle.margin)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityValue(matchup.calculatedScore.favorability.label)
    }
    
    private var score: Double { matchup.calculatedScore.overallScore }
}

#Preview {
    ScrollView {
        ForEach(SampleData.matchups) { matchup in
            TopMatchupRow(matchup: matchup)
        }
    }
}
