// Services/MatchupBuilder.swift
import Foundation

/// Turns downloaded API data into scored matchups. Makes no requests.
struct MatchupBuilder {
    let bullpenRankings: [TeamBullpenRanking]
    private let scoreCalculator = ScoreCalculator()
    
    init(bullpenRankings: [TeamBullpenRanking]) {
        self.bullpenRankings = bullpenRankings
    }
    
    /// Returns nil when the API knows nothing about the batter.
    func matchup(from data: MatchupData) -> Matchup? {
        guard let batter = batter(from: data) else { return nil }
        
        let pitcher = pitcher(from: data)
        let history = history(from: data.history, batterId: data.rosterPlayer.person.id, pitcherId: pitcher.id)
        let recent = recentPerformance(from: data.gameLog)
        let bullpen = bullpenStats(for: data.pitcherTeam)
        
        return Matchup(
            batter: batter,
            pitcher: pitcher,
            historicalStats: history,
            recentPerformance: recent,
            bullpenStats: bullpen,
            calculatedScore: scoreCalculator.calculateMatchupScore(
                historicalStats: history,
                recentPerformance: recent,
                seasonBattingAverage: batter.battingAverage,
                pitcher: pitcher,
                bullpenStats: bullpen
            )
        )
    }
    
    private func batter(from data: MatchupData) -> Player? {
        guard let info = data.batterStats.people?.first else { return nil }
        let stats = info.stats?.first?.splits.first?.stat ?? .empty
        
        return Player(
            id: info.id,
            name: info.fullName,
            team: data.batterTeam.name,
            position: positionAbbreviation(data.rosterPlayer.position.type),
            battingAverage: stats.avg,
            homeRuns: stats.homeRuns,
            rbi: stats.rbi,
            hits: stats.hits,
            atBats: stats.atBats,
            games: stats.gamesPlayed
        )
    }
    
    private func pitcher(from data: MatchupData) -> Pitcher {
        guard let info = data.pitcherStats?.people?.first,
              let stats = info.stats?.first?.splits.first?.stat,
              stats.inningsPitched > 0 else {
            return Pitcher(
                id: data.probablePitcher.id,
                name: data.probablePitcher.fullName,
                team: data.pitcherTeam.name,
                era: nil,
                wins: 0,
                losses: 0,
                strikeouts: 0,
                walks: 0,
                innings: 0,
                whip: nil
            )
        }
        
        return Pitcher(
            id: info.id,
            name: info.fullName,
            team: info.currentTeam?.name ?? data.pitcherTeam.name,
            era: stats.era,
            wins: stats.wins,
            losses: stats.losses,
            strikeouts: stats.strikeOuts,
            walks: stats.baseOnBalls,
            innings: stats.inningsPitched,
            whip: stats.whip
        )
    }
    
    private func history(from response: BatterVsPitcherResponse?, batterId: Int, pitcherId: Int) -> HistoricalMatchup {
        let groups = response?.stats ?? []
        func isThisMatchup(_ split: VSStatSplit) -> Bool {
            split.batter?.id == batterId && split.pitcher?.id == pitcherId
        }
        
        // The career total, when present, avoids adding up seasons.
        for group in groups where group.type?.displayName == "vsPlayerTotal" {
            if let total = group.splits.first, isThisMatchup(total) {
                return HistoricalMatchup(
                    atBats: total.stat.atBats,
                    hits: total.stat.hits,
                    homeRuns: total.stat.homeRuns,
                    battingAverage: total.stat.avg,
                    sluggingPercentage: total.stat.slg
                )
            }
        }
        
        let seasons = groups
            .filter { $0.type?.displayName == "vsPlayer" }
            .flatMap(\.splits)
            .filter(isThisMatchup)
        let atBats = seasons.reduce(0) { $0 + $1.stat.atBats }
        let hits = seasons.reduce(0) { $0 + $1.stat.hits }
        let bases = seasons.reduce(0) { $0 + $1.stat.slg * Double($1.stat.atBats) }
        
        return HistoricalMatchup(
            atBats: atBats,
            hits: hits,
            homeRuns: seasons.reduce(0) { $0 + $1.stat.homeRuns },
            battingAverage: atBats > 0 ? Double(hits) / Double(atBats) : 0,
            sluggingPercentage: atBats > 0 ? bases / Double(atBats) : 0
        )
    }
    
    private func recentPerformance(from response: GameLogResponse?) -> RecentPerformance {
        let games = (response?.stats?.first?.splits ?? [])
            .prefix(AppConstants.recentGameCount)
            .map { GamePerformance(atBats: $0.stat.atBats, hits: $0.stat.hits) }
        let atBats = games.reduce(0) { $0 + $1.atBats }
        let hits = games.reduce(0) { $0 + $1.hits }
        
        return RecentPerformance(
            games: games.count,
            hits: hits,
            atBats: atBats,
            average: atBats > 0 ? Double(hits) / Double(atBats) : 0,
            gameLog: games
        )
    }
    
    private func bullpenStats(for team: BasicTeam) -> BullpenStats? {
        guard let ranking = bullpenRankings.first(where: { $0.teamId == team.id }) else { return nil }
        
        return BullpenStats(
            teamName: ranking.teamName,
            hitsAllowed: Int(ranking.stats.hits),
            inningsPitched: ranking.stats.inningsPitched,
            era: ranking.stats.era,
            whip: ranking.stats.whip,
            rank: ranking.rank,
            hitsPerNineInnings: ranking.stats.hitsPerNineInnings
        )
    }
    
    private func positionAbbreviation(_ type: String) -> String {
        switch type {
        case "Infielder": "IF"
        case "Outfielder": "OF"
        case "Catcher": "C"
        case "First Baseman": "1B"
        case "Second Baseman": "2B"
        case "Third Baseman": "3B"
        case "Shortstop": "SS"
        case "Left Fielder": "LF"
        case "Center Fielder": "CF"
        case "Right Fielder": "RF"
        case "Designated Hitter": "DH"
        default: "POS"
        }
    }
}
