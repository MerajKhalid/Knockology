// Services/DataManager.swift - NO ERA FALLBACKS, ENHANCED ERA DEBUGGING
import Foundation
import Combine

class DataManager: ObservableObject {
    @Published var matchups: [Matchup] = []
    @Published var isLoading = false
    @Published var error: Error?
    @Published var lastUpdated: Date?
    @Published var bullpenRankings: [TeamBullpenRanking] = []
    
    let apiService = MLBStatsAPI.shared
    private let scoreCalculator = ScoreCalculator()
    private var cancellables = Set<AnyCancellable>()
    let cacheManager = CacheManager()
    
    init() {
        loadBullpenRankings()
    }
    
    // MARK: - DEBUG API RESPONSES
    

    
    // MARK: - MAIN LOADING METHOD - NO ERA FALLBACKS
    
    func loadTodaysMatchups() {
        isLoading = true
        error = nil
        
        cacheManager.clearCache()
        
       let today = Date()
       let dateFormatter = DateFormatter()
       dateFormatter.dateFormat = "MM/dd/yyyy"
       let dateString = dateFormatter.string(from: today)
       //let dateString = "06/20/2025"  // Change this to whatever date you want

        
        let publisher = apiService.fetchTodaysGames()
            .flatMap { (scheduleResponse: MLBScheduleResponse) -> AnyPublisher<[Matchup], Error> in
                
                guard !scheduleResponse.dates.isEmpty else {
                    return Just<[Matchup]>([]).setFailureType(to: Error.self).eraseToAnyPublisher()
                }
                
                let games = scheduleResponse.dates.first?.games ?? []
                
                return self.processGamesWithNoERAFallbacks(games)
            }
            .receive(on: DispatchQueue.main)
        
        let cancellable = publisher.sink(
            receiveCompletion: { completion in
                self.isLoading = false
                switch completion {
                case .failure(let error):
                    self.error = error
                case .finished:
                    break
                }
            },
            receiveValue: { matchups in
                self.matchups = matchups
                self.lastUpdated = Date()
                
                // Log sample matchups with REAL ERA values
            }
        )
        
        cancellable.store(in: &cancellables)
    }
    
    // MARK: - NO ERA FALLBACKS Process Games Method
    
    private func processGamesWithNoERAFallbacks(_ games: [Game]) -> AnyPublisher<[Matchup], Error> {
        
        let validGames = games.filter { game in
            let validStatuses = ["S", "P", "I", "W", "F", "PW"]
            let hasPitchers = game.teams.away.probablePitcher != nil && game.teams.home.probablePitcher != nil
            let isValid = validStatuses.contains(game.status.statusCode) && hasPitchers
            return isValid
        }
        
        
        if validGames.isEmpty {
            return Just<[Matchup]>([]).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
        
        // Create publishers for each game's matchups with NO ERA FALLBACKS
        let gamePublishers = validGames.map { game -> AnyPublisher<[Matchup], Error> in
            guard let awayPitcher = game.teams.away.probablePitcher,
                  let homePitcher = game.teams.home.probablePitcher else {
                return Just<[Matchup]>([]).setFailureType(to: Error.self).eraseToAnyPublisher()
            }
            
            
            // CHANGED: NO FALLBACKS FOR PITCHER STATS - REAL ERA OR NOTHING
            let awayPitcherStatsPublisher = self.apiService.fetchPitcherStats(pitcherId: awayPitcher.id)
                .catch { error -> AnyPublisher<PitcherStatsResponse, Error> in
                    // Return empty response instead of trying other seasons
                    return Just(PitcherStatsResponse(people: nil))
                        .setFailureType(to: Error.self)
                        .eraseToAnyPublisher()
                }
            
            let homePitcherStatsPublisher = self.apiService.fetchPitcherStats(pitcherId: homePitcher.id)
                .catch { error -> AnyPublisher<PitcherStatsResponse, Error> in
                    return Just(PitcherStatsResponse(people: nil))
                        .setFailureType(to: Error.self)
                        .eraseToAnyPublisher()
                }
            
            return Publishers.Zip(awayPitcherStatsPublisher, homePitcherStatsPublisher)
                .flatMap { awayPitcherResponse, homePitcherResponse -> AnyPublisher<[Matchup], Error> in
                    
                    // CHANGED: Create pitcher objects with NO FALLBACKS
                    let realAwayPitcher = self.createPitcherWithRealERAOnly(
                        from: awayPitcherResponse,
                        originalPitcher: awayPitcher,
                        teamName: game.teams.away.team.name
                    )
                    let realHomePitcher = self.createPitcherWithRealERAOnly(
                        from: homePitcherResponse,
                        originalPitcher: homePitcher,
                        teamName: game.teams.home.team.name
                    )
                    
                    // Create matchups - keep fallbacks for historical data (that's fine)
                    let homeMatchupsPublisher = self.createMatchupsForTeam(
                        batterTeam: game.teams.home.team,
                        pitcher: realAwayPitcher
                    )
                    
                    let awayMatchupsPublisher = self.createMatchupsForTeam(
                        batterTeam: game.teams.away.team,
                        pitcher: realHomePitcher
                    )
                    
                    return Publishers.Zip(homeMatchupsPublisher, awayMatchupsPublisher)
                        .map { homeMatchups, awayMatchups in
                            return homeMatchups + awayMatchups
                        }
                        .eraseToAnyPublisher()
                }
                .eraseToAnyPublisher()
        }
        
        return Publishers.MergeMany(gamePublishers)
            .collect()
            .map { arrayOfMatchupArrays in
                let allMatchups = arrayOfMatchupArrays.flatMap { $0 }
                return allMatchups
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - REAL ERA ONLY Pitcher Creation
    
    private func createPitcherWithRealERAOnly(
        from response: PitcherStatsResponse,
        originalPitcher: ProbablePitcher,
        teamName: String
    ) -> Pitcher {
        
        
        guard let pitcherInfo = response.people?.first else {
            return createPitcherWithNoERA(originalPitcher: originalPitcher, teamName: teamName)
        }
        
        
        // Check if we have real stats
        if let stats = response.people?.first?.stats?.first?.splits.first?.stat {
            
            
            // CHANGED: Only use REAL ERA data, no defaults
            if stats.era > 0.0 {
                let pitcher = Pitcher(
                    id: pitcherInfo.id,
                    name: pitcherInfo.fullName,
                    team: pitcherInfo.currentTeam?.name ?? teamName,
                    era: stats.era,
                    wins: stats.wins,
                    losses: stats.losses,
                    strikeouts: stats.strikeOuts,
                    walks: stats.baseOnBalls,
                    innings: stats.inningsPitched,
                    whip: stats.whip
                )
                
                return pitcher
            } else {
                return createPitcherWithNoERA(originalPitcher: originalPitcher, teamName: teamName)
            }
            
        } else {
            return createPitcherWithNoERA(originalPitcher: originalPitcher, teamName: teamName)
        }
    }
    
    // CHANGED: No default ERA, use 0.0 to clearly indicate missing data
    private func createPitcherWithNoERA(originalPitcher: ProbablePitcher, teamName: String) -> Pitcher {
        return Pitcher(
            id: originalPitcher.id,
            name: originalPitcher.fullName,
            team: teamName,
            era: 0.0, // Use 0.0 to clearly indicate missing data - NO MORE 4.50 DEFAULTS
            wins: 0,
            losses: 0,
            strikeouts: 0,
            walks: 0,
            innings: 0,
            whip: 0.0
        )
    }
    
    // MARK: - Create Matchups Method (Keep fallbacks for historical data)
    
    private func createMatchupsForTeam(
        batterTeam: BasicTeam,
        pitcher: Pitcher
    ) -> AnyPublisher<[Matchup], Error> {
        
        
        return apiService.fetchTeamRoster(teamId: batterTeam.id)
            .flatMap { rosterResponse -> AnyPublisher<[Matchup], Error> in
    
                // Filter for position players only
                let batters = rosterResponse.roster.filter { player in
                    player.position.type != "Pitcher"
                }
                
                
                // Take top 4-6 batters to manage API load
                let topBatters = batters
                
                // Create publishers to fetch stats for each batter
                let batterPublishers = topBatters.map { rosterPlayer -> AnyPublisher<Matchup?, Error> in
                    return self.createSingleMatchup(
                        rosterPlayer: rosterPlayer,
                        batterTeam: batterTeam,
                        pitcher: pitcher
                    )
                }
                
                return Publishers.MergeMany(batterPublishers)
                    .collect()
                    .map { optionalMatchups in
                        let realMatchups = optionalMatchups.compactMap { $0 }
                        return realMatchups
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Create Single Matchup (Keep fallbacks for batter data)
    
    private func createSingleMatchup(
        rosterPlayer: RosterPlayer,
        batterTeam: BasicTeam,
        pitcher: Pitcher
    ) -> AnyPublisher<Matchup?, Error> {
        
        let batterId = rosterPlayer.person.id
        let batterName = rosterPlayer.person.fullName
        
        
        // Keep fallbacks for batter stats (this is fine)
        let batterStatsPublisher = apiService.fetchPlayerBattingStats(playerId: batterId)
            .catch { error -> AnyPublisher<PlayerStatsResponse, Error> in
                return Just(PlayerStatsResponse(people: nil))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        
        // Keep fallbacks for historical matchup data (this is fine)

        let vsStatsPublisher = apiService.fetchBatterVsPitcherStats(batterId: batterId, pitcherId: pitcher.id)
            .handleEvents(
                receiveOutput: { response in
                    print("🔍 API DEBUG: Batter \(batterId) vs Pitcher \(pitcher.id) (\(pitcher.name))")
                    print("🔍 API DEBUG: API URL would be: https://statsapi.mlb.com/api/v1/people/\(batterId)/stats?stats=vsPlayer&opposingPlayerId=\(pitcher.id)")
                }
            )
            .catch { error -> AnyPublisher<BatterVsPitcherResponse, Error> in
                print("🔍 HISTORICAL DEBUG: Error fetching vs stats: \(error)")
                return Just(BatterVsPitcherResponse(stats: nil))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        // Keep fallbacks for recent performance (this is fine)
        let gameLogPublisher = apiService.fetchPlayerGameLog(playerId: batterId, limit: 10)
            .catch { error -> AnyPublisher<GameLogResponse, Error> in
                return Just(GameLogResponse(stats: nil))
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        
        return Publishers.Zip3(batterStatsPublisher, vsStatsPublisher, gameLogPublisher)
            .map { batterResponse, vsResponse, gameLogResponse -> Matchup? in
                
                // Create player object
                guard let realPlayer = self.createPlayer(
                    from: batterResponse,
                    rosterPlayer: rosterPlayer,
                    batterTeam: batterTeam
                ) else {
                    return nil
                }
                
                // Create historical matchup (keep fallbacks)
                let realHistorical = self.createHistoricalMatchup(from: vsResponse, expectedBatterId: batterId, expectedPitcherId:pitcher.id)
                
                // Create recent performance (keep fallbacks)
                let realRecent = self.createRecentPerformance(from: gameLogResponse)
                
                // Get bullpen stats
                let bullpenStats = self.getBullpenStatsForTeam(pitcher.team)
                
                // Calculate score
                let calculatedScore = self.scoreCalculator.calculateMatchupScore(
                    historicalStats: realHistorical,
                    recentPerformance: realRecent,
                    seasonBattingAverage: realPlayer.battingAverage,  // New parameter
                    pitcher: pitcher,
                    bullpenStats: bullpenStats
                )
                
                let matchup = Matchup(
                    batter: realPlayer,
                    pitcher: pitcher,
                    historicalStats: realHistorical,
                    recentPerformance: realRecent,
                    bullpenStats: bullpenStats,
                    calculatedScore: calculatedScore
                )
                
                
                return matchup
            }
            .catch { error -> AnyPublisher<Matchup?, Error> in
                return Just<Matchup?>(nil).setFailureType(to: Error.self).eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Create Data Objects (Keep existing fallback logic for non-ERA data)
    
    private func createPlayer(
        from response: PlayerStatsResponse,
        rosterPlayer: RosterPlayer,
        batterTeam: BasicTeam
    ) -> Player? {
        
        guard let playerInfo = response.people?.first else {
            return nil
        }
        
        // Keep fallbacks for batter stats
        let stats = response.people?.first?.stats?.first?.splits.first?.stat ?? PlayerBattingStats.empty
        
        let player = Player(
            id: playerInfo.id,
            name: playerInfo.fullName,
            team: batterTeam.name,
            position: self.getPositionAbbreviation(rosterPlayer.position.type),
            battingAverage: stats.avg,
            homeRuns: stats.homeRuns,
            rbi: stats.rbi,
            hits: stats.hits,
            atBats: stats.atBats,
            games: stats.gamesPlayed
        )
        
        return player
    }
    
    private func createHistoricalMatchup(from response: BatterVsPitcherResponse, expectedBatterId: Int, expectedPitcherId: Int) -> HistoricalMatchup {
        guard let allStatGroups = response.stats, !allStatGroups.isEmpty else {
            print("🔍 HISTORICAL DEBUG: No stat groups found")
            
            return HistoricalMatchup(atBats: 0, hits: 0, homeRuns: 0, battingAverage: 0.0, sluggingPercentage: 0.0)
        }
        
        
        print("🔍 HISTORICAL DEBUG: Verifying data for batter \(expectedBatterId) vs pitcher \(expectedPitcherId)")
        
        // Look for the "vsPlayerTotal" group first (most reliable - avoids double counting)
        for (index, statGroup) in allStatGroups.enumerated() {
            print("🔍 HISTORICAL DEBUG: Group \(index) type: \(statGroup.type?.displayName ?? "unknown")")
            
            if statGroup.type?.displayName == "vsPlayerTotal",
               let firstSplit = statGroup.splits.first {
                
                // VERIFY the data belongs to the correct players
                let actualBatterId = firstSplit.batter?.id ?? -1
                let actualPitcherId = firstSplit.pitcher?.id ?? -1
                
                print("🔍 HISTORICAL DEBUG: Expected batter \(expectedBatterId), got \(actualBatterId)")
                print("🔍 HISTORICAL DEBUG: Expected pitcher \(expectedPitcherId), got \(actualPitcherId)")
                
                if actualBatterId == expectedBatterId && actualPitcherId == expectedPitcherId {
                    let stats = firstSplit.stat
                    print("🔍 HISTORICAL DEBUG: ✅ VERIFIED and using vsPlayerTotal: \(stats.atBats) AB, \(stats.hits) H")
                    
                    return HistoricalMatchup(
                        atBats: stats.atBats,
                        hits: stats.hits,
                        homeRuns: stats.homeRuns,
                        battingAverage: stats.avg,
                        sluggingPercentage: stats.slg
                    )
                } else {
                    print("🔍 HISTORICAL DEBUG: ❌ PLAYER MISMATCH! Data contamination detected!")
                    print("🔍 HISTORICAL DEBUG: This data belongs to batter \(actualBatterId), not \(expectedBatterId)")
                }
            }
        }
        
        print("🔍 HISTORICAL DEBUG: No verified vsPlayerTotal found, trying individual seasons...")
        
        // Fallback: sum individual years from "vsPlayer" group only (with verification)
        var totalAtBats = 0
        var totalHits = 0
        var totalHomeRuns = 0
        
        for statGroup in allStatGroups {
            if statGroup.type?.displayName == "vsPlayer" {
                for split in statGroup.splits {
                    // Verify each split belongs to correct players
                    let actualBatterId = split.batter?.id ?? -1
                    let actualPitcherId = split.pitcher?.id ?? -1
                    
                    if actualBatterId == expectedBatterId && actualPitcherId == expectedPitcherId {
                        totalAtBats += split.stat.atBats
                        totalHits += split.stat.hits
                        totalHomeRuns += split.stat.homeRuns
                        print("🔍 HISTORICAL DEBUG: Adding verified season: \(split.stat.atBats) AB, \(split.stat.hits) H")
                    } else {
                        print("🔍 HISTORICAL DEBUG: Skipping mismatched split: batter \(actualBatterId) vs pitcher \(actualPitcherId)")
                    }
                }
            }
        }
        
        let battingAverage = totalAtBats > 0 ? Double(totalHits) / Double(totalAtBats) : 0.0
        print("🔍 HISTORICAL DEBUG: Final verified aggregated: \(totalAtBats) AB, \(totalHits) H")
        
        return HistoricalMatchup(
            atBats: totalAtBats,
            hits: totalHits,
            homeRuns: totalHomeRuns,
            battingAverage: battingAverage,
            sluggingPercentage: battingAverage // Simplified
        )
    }
    
    private func createRecentPerformance(from response: GameLogResponse) -> RecentPerformance {
        guard let splits = response.stats?.first?.splits, !splits.isEmpty else {
            return RecentPerformance(
                games: 0,
                hits: 0,
                atBats: 0,
                average: 0.0,
                gameLog: []
            )
        }
        
        let recentGames = Array(splits.prefix(10)) // Last 10 games
        let totalAB = recentGames.reduce(0) { $0 + $1.stat.atBats }
        let totalHits = recentGames.reduce(0) { $0 + $1.stat.hits }
        let average = totalAB > 0 ? Double(totalHits) / Double(totalAB) : 0.0
        
        // Create game log for new scoring system
        let gameLog = recentGames.map { split in
            GamePerformance(atBats: split.stat.atBats, hits: split.stat.hits)
        }
        
        return RecentPerformance(
            games: recentGames.count,
            hits: totalHits,
            atBats: totalAB,
            average: average,
            gameLog: gameLog
        )
    }
    
    
    private func getBullpenStatsForTeam(_ teamName: String) -> BullpenStats {
        // Use cached bullpen rankings or create default
        let teamRanking = bullpenRankings.first { $0.teamName == teamName }
        
        return BullpenStats(
            teamName: teamName,
            hitsAllowed: Int(teamRanking?.stats.hits ?? 400),
            inningsPitched: teamRanking?.stats.inningsPitched ?? 500,
            era: teamRanking?.stats.era ?? 4.00,
            whip: teamRanking?.stats.whip ?? 1.30,
            rank: teamRanking?.rank ?? 15,
            hitsPerNineInnings: teamRanking?.stats.hitsPerNineInnings ?? 9.0
        )
    }
    
    // MARK: - Helper Methods
    
    private func getPositionAbbreviation(_ positionType: String) -> String {
        switch positionType {
        case "Infielder": return "IF"
        case "Outfielder": return "OF"
        case "Catcher": return "C"
        case "First Baseman": return "1B"
        case "Second Baseman": return "2B"
        case "Third Baseman": return "3B"
        case "Shortstop": return "SS"
        case "Left Fielder": return "LF"
        case "Center Fielder": return "CF"
        case "Right Fielder": return "RF"
        case "Designated Hitter": return "DH"
        default: return "POS"
        }
    }
    
    func testSimpleFlow() {
        print("🔍 SIMPLE TEST: Starting...")
        
        // Just test creating ONE matchup manually
        let testPlayer = Player(id: 1, name: "Test Batter", team: "Test Team", position: "OF", battingAverage: 0.300, homeRuns: 10, rbi: 30, hits: 50, atBats: 167, games: 50)
        
        let testPitcher = Pitcher(id: 2, name: "Test Pitcher", team: "Other Team", era: 3.50, wins: 5, losses: 3, strikeouts: 60, walks: 20, innings: 80, whip: 1.20)
        
        let testMatchup = Matchup(
            batter: testPlayer,
            pitcher: testPitcher,
            historicalStats: HistoricalMatchup(atBats: 10, hits: 3, homeRuns: 1, battingAverage: 0.300, sluggingPercentage: 0.500),
            recentPerformance: RecentPerformance(games: 10, hits: 12, atBats: 35, average: 0.343, gameLog: [
                GamePerformance(atBats: 4, hits: 2),
                GamePerformance(atBats: 3, hits: 1),
                GamePerformance(atBats: 4, hits: 1)
            ]),
            bullpenStats: BullpenStats(teamName: "Other Team", hitsAllowed: 400, inningsPitched: 500, era: 4.00, whip: 1.30, rank: 15, hitsPerNineInnings: 9.0),
            calculatedScore: MatchupScore(overallScore: 75, favorability: .favorable, components: ScoreComponents(historicalMatchupScore: 70, recentPerformanceScore: 80, seasonBattingScore: 75, pitcherEraScore: 75, bullpenScore: 70))
        )
        
        print("🔍 SIMPLE TEST: Created test matchup")
        DispatchQueue.main.async {
            self.matchups = [testMatchup]
            print("🔍 SIMPLE TEST: Set matchups array to 1 item")
        }
    }
    
    // MARK: - Test Data Method (keep for fallback)
    
    func loadTestMatchups() {
        print("🔍 DEBUG: Loading test matchups...")
        isLoading = true
        error = nil
        
        let testMatchups = createTestMatchups()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.matchups = testMatchups
            self.lastUpdated = Date()
            self.isLoading = false
        }
    }
    
    private func createTestMatchups() -> [Matchup] {
        // Keep existing test data creation for fallback
        let testPlayers = [
            Player(id: 1, name: "Aaron Judge", team: "New York Yankees", position: "RF", battingAverage: 0.311, homeRuns: 37, rbi: 101, hits: 144, atBats: 463, games: 133),
            Player(id: 2, name: "Mookie Betts", team: "Los Angeles Dodgers", position: "RF", battingAverage: 0.289, homeRuns: 19, rbi: 75, hits: 134, atBats: 464, games: 116)
        ]
        
        let testPitchers = [
            Pitcher(id: 101, name: "Gerrit Cole", team: "New York Yankees", era: 2.78, wins: 15, losses: 4, strikeouts: 204, walks: 34, innings: 168.2, whip: 1.14)
        ]
        
        var matchups: [Matchup] = []
        
        for player in testPlayers {
            for pitcher in testPitchers {
                let historical = HistoricalMatchup(
                    atBats: 15,
                    hits: 4,
                    homeRuns: 1,
                    battingAverage: 0.267,
                    sluggingPercentage: 0.467
                )
                
                let recent = RecentPerformance(
                    games: 10,
                    hits: 12,
                    atBats: 35,
                    average: 0.343,
                    gameLog: [
                        GamePerformance(atBats: 4, hits: 2),
                        GamePerformance(atBats: 3, hits: 1),
                        GamePerformance(atBats: 4, hits: 1),
                        // Add more test games as needed
                    ]
                )
                
                let bullpen = BullpenStats(
                    teamName: pitcher.team,
                    hitsAllowed: 380,
                    inningsPitched: 500,
                    era: 3.45,
                    whip: 1.25,
                    rank: 8,
                    hitsPerNineInnings: 8.5
                )
                
                let calculatedScore = scoreCalculator.calculateMatchupScore(
                    historicalStats: historical,
                    recentPerformance: recent,
                    seasonBattingAverage: player.battingAverage,
                    pitcher: pitcher,
                    bullpenStats: bullpen
                )
                
                matchups.append(Matchup(
                    batter: player,
                    pitcher: pitcher,
                    historicalStats: historical,
                    recentPerformance: recent,
                    bullpenStats: bullpen,
                    calculatedScore: calculatedScore
                ))
            }
        }
        
        return matchups
    }
    
    // MARK: - Bullpen Rankings (unchanged)
    
    private func loadBullpenRankings() {
        if let cached = cacheManager.getCachedBullpenRankings() {
            self.bullpenRankings = cached
        }
        
        let publisher = apiService.fetchAllTeamBullpenRankings()
            .receive(on: DispatchQueue.main)
        
        let cancellable = publisher.sink(
            receiveCompletion: { _ in },
            receiveValue: { rankings in
                self.bullpenRankings = rankings
                self.cacheManager.cacheBullpenRankings(rankings)
            }
        )
        
        cancellable.store(in: &cancellables)
    }
}
