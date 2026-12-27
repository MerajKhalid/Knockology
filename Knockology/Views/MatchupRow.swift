// Views/MatchupRow.swift
import SwiftUI

struct MatchupRow: View {
    let matchup: Matchup
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        // At the largest text sizes the score goes above the names, so they get the full width.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        
        layout {
            ScoreTile(score: matchup.calculatedScore.overallScore)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(matchup.batter.name)
                    .condensedFont(size: 25)
                Text("vs \(matchup.pitcher.name)")
                    .foregroundStyle(.secondaryText)
                
                // Side by side when it fits, stacked for large text.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 24) { stats }
                    VStack(alignment: .leading, spacing: 4) { stats }
                }
                .padding(.top, 6)
            }
            .font(.callout)
            .multilineTextAlignment(.leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(matchup.calculatedScore.favorability.label)
    }
    
    @ViewBuilder private var stats: some View {
        InlineStat(
            value: matchup.pitcher.era.statText(),
            caption: "ERA",
            score: matchup.pitcher.era.map(StatScore.era)
        )
        HistoryStat(history: matchup.historicalStats)
    }
}

#Preview {
    VStack(spacing: 0) {
        ForEach(SampleData.matchups.prefix(5)) { matchup in
            Button {} label: { MatchupRow(matchup: matchup) }
                .buttonStyle(.row)
        }
    }
}
