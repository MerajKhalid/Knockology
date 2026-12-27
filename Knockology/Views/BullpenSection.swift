import SwiftUI

struct BullpenSection: View {
    /// Nil when bullpen stats could not be loaded.
    let bullpen: BullpenStats?
    let score: Double
    
    var body: some View {
        ScoreSection(
            title: "Opponent bullpen",
            summary: bullpen.map { "Ranked \($0.rank) of 30" } ?? "Stats unavailable, counts as neutral",
            score: score,
            weight: AppConstants.ScoreWeight.bullpen
        ) {
            if let bullpen {
                StatLine(title: "Team", value: bullpen.teamName)
                StatLine(title: "ERA", value: Optional(bullpen.era).statText(), score: StatScore.era(bullpen.era))
                StatLine(title: "WHIP", value: Optional(bullpen.whip).statText(), score: StatScore.whip(bullpen.whip))
                StatLine(
                    title: "Hits per 9 innings",
                    value: Optional(bullpen.hitsPerNineInnings).statText(decimals: 1),
                    score: StatScore.hitsPerNineInnings(bullpen.hitsPerNineInnings)
                )
            }
        }
    }
}
