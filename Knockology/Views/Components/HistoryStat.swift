// Views/Components/HistoryStat.swift
import SwiftUI

/// The batter's average against the pitcher. Left uncolored, with a warning, when it rests on few at-bats.
struct HistoryStat: View {
    let history: HistoricalMatchup
    
    var body: some View {
        if history.atBats == 0 {
            Text("No history")
                .foregroundStyle(.secondaryText)
        } else {
            InlineStat(
                value: history.battingAverage.averageText,
                caption: history.atBatsCaption,
                score: history.hasFewAtBats ? nil : StatScore.averageVersusPitcher(history.battingAverage),
                showsWarning: history.hasFewAtBats
            )
        }
    }
}
