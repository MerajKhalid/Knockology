import Foundation
import Testing
@testable import Knockology

struct MatchupBuilderTests {
    /// The API lists a season's games oldest first.
    @Test func recentPerformanceUsesTheLatestGames() throws {
        let hitsPerGame = [0, 0, 1, 2, 0, 1, 1, 3, 0, 1, 2, 1]
        let splits = hitsPerGame.map { #"{"stat":{"atBats":4,"hits":\#($0)}}"# }.joined(separator: ",")
        let json = #"{"id":1,"fullName":"Batter","stats":[{"type":{"displayName":"gameLog"},"splits":[\#(splits)]}]}"#
        let player = #"{"person":{"id":1,"fullName":"Batter"},"position":{"type":"Infielder"}}"#
        let decoder = JSONDecoder()
        
        let matchup = MatchupBuilder(bullpenRankings: []).matchup(from: MatchupData(
            rosterPlayer: try decoder.decode(RosterPlayer.self, from: Data(player.utf8)),
            batterTeam: BasicTeam(id: 10, name: "Away"),
            batter: try decoder.decode(BatterInfo.self, from: Data(json.utf8)),
            probablePitcher: ProbablePitcher(id: 2, fullName: "Pitcher"),
            pitcherTeam: BasicTeam(id: 20, name: "Home"),
            pitcher: nil
        ))
        
        #expect(matchup.recentPerformance.gameLog?.map(\.hits) == [1, 2, 0, 1, 1, 3, 0, 1, 2, 1])
        #expect(matchup.recentPerformance.hits == 12)
        #expect(matchup.calculatedScore.components.recentPerformanceScore == 80)
    }
}
