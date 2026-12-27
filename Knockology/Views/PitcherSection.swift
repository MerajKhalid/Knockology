import SwiftUI

struct PitcherSection: View {
    let pitcher: Pitcher
    let score: Double
    
    var body: some View {
        ScoreSection(
            title: "Pitcher analysis",
            summary: pitcher.era.map { "\(Optional($0).statText()) ERA" } ?? "No stats yet, counts as neutral",
            score: score,
            weight: AppConstants.ScoreWeight.pitcherERA
        ) {
            StatLine(title: "ERA", value: pitcher.era.statText(), score: pitcher.era.map(StatScore.era))
            StatLine(title: "WHIP", value: pitcher.whip.statText(), score: pitcher.whip.map(StatScore.whip))
            StatLine(title: "Record", value: "\(pitcher.wins)-\(pitcher.losses)")
            StatLine(title: "Strikeouts", value: pitcher.strikeouts.formatted())
            StatLine(title: "Walks", value: pitcher.walks.formatted())
        }
    }
}
