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
        let bullpen = bullpenStats(forTeam: pitcher.team)
        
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
    
    /// An ERA of 0 means the pitcher has no stats for this season.
    private func pitcher(from data: MatchupData) -> Pitcher {
        guard let info = data.pitcherStats?.people?.first,
              let stats = info.stats?.first?.splits.first?.stat,
              stats.era > 0 else {
            return Pitcher(
                id: data.probablePitcher.id,
                name: data.probablePitcher.fullName,
                team: data.pitcherTeam.name,
                era: 0,
                wins: 0,
                losses: 0,
                strikeouts: 0,
                walks: 0,
                innings: 0,
                whip: 0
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
        let average = atBats > 0 ? Double(hits) / Double(atBats) : 0
        
        return HistoricalMatchup(
            atBats: atBats,
            hits: hits,
            homeRuns: seasons.reduce(0) { $0 + $1.stat.homeRuns },
            battingAverage: average,
            sluggingPercentage: average // Simplified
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
    
    private func bullpenStats(forTeam teamName: String) -> BullpenStats {
        let ranking = bullpenRankings.first { $0.teamName == teamName }
        
        return BullpenStats(
            teamName: teamName,
            hitsAllowed: Int(ranking?.stats.hits ?? 400),
            inningsPitched: ranking?.stats.inningsPitched ?? 500,
            era: ranking?.stats.era ?? 4.00,
            whip: ranking?.stats.whip ?? 1.30,
            rank: ranking?.rank ?? 15,
            hitsPerNineInnings: ranking?.stats.hitsPerNineInnings ?? 9.0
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
