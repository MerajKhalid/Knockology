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
                caption: caption,
                score: history.hasFewAtBats ? nil : StatScore.averageVersusPitcher(history.battingAverage),
                showsWarning: history.hasFewAtBats
            )
        }
    }
    
    private var caption: String {
        let atBats = history.atBats == 1 ? "1 at-bat" : "\(history.atBats) at-bats"
        return history.hasFewAtBats ? "only \(atBats)" : "in \(atBats)"
    }
}
