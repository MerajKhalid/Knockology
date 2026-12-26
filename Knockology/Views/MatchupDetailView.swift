// Views/MatchupDetailView.swift
import SwiftUI

struct MatchupDetailView: View {
    let matchup: Matchup
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header with players
                matchupHeader
                
                // Overall Score
                overallScoreSection
                
                // Historical Stats
                historicalStatsSection
                
                // Recent Performance
                recentPerformanceSection
                
                // Pitcher Analysis
                pitcherAnalysisSection
                
                // Bullpen Analysis
                bullpenAnalysisSection
                
                // Score Breakdown
                scoreBreakdownSection
            }
            .padding()
        }
        .navigationTitle("Matchup Analysis")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: matchup.shareText)
            }
        }
    }
    
    private var matchupHeader: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text(matchup.batter.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(matchup.batter.team)
                        .foregroundStyle(.secondary)
                    Text("Position: \(matchup.batter.position)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("Season AVG: \(matchup.batter.battingAverage, specifier: "%.3f")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                }
                
                Spacer()
                
                Text("VS")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text(matchup.pitcher.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(matchup.pitcher.team)
                        .foregroundStyle(.secondary)
                    Text("ERA: \(matchup.pitcher.era.statText())")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Divider()
        }
    }
    
    private var overallScoreSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Overall Matchup Score")
                .font(.headline)
            
            HStack {
                ScoreIndicatorView(
                    score: matchup.calculatedScore.overallScore,
                    favorability: matchup.calculatedScore.favorability
                )
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("\(matchup.calculatedScore.overallScore, specifier: "%.1f")/100")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(matchup.calculatedScore.favorability.rawValue)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color(matchup.calculatedScore.favorability.color))
                        .foregroundStyle(.white)
                        .clipShape(.capsule)
                }
            }
            
            if matchup.historicalStats.hasFewAtBats {
                FewAtBatsWarning(atBats: matchup.historicalStats.atBats, style: .detailed)
            }
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    private var historicalStatsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Historical Matchup")
                .font(.headline)
            
            let stats = matchup.historicalStats
            
            if stats.atBats > 0 {
                VStack(spacing: 8) {
                    HStack {
                        Text("At Bats:")
                        Spacer()
                        Text("\(stats.atBats)")
                            .fontWeight(.semibold)
                    }
                    
                    HStack {
                        Text("Hits:")
                        Spacer()
                        Text("\(stats.hits)")
                            .fontWeight(.semibold)
                    }
                    
                    HStack {
                        Text("Batting Average:")
                        Spacer()
                        Text("\(stats.battingAverage, specifier: "%.3f")")
                            .fontWeight(.semibold)
                            .foregroundStyle(stats.battingAverage > AppConstants.goodBattingAverage ? .green : .primary)
                    }
                    
                    HStack {
                        Text("Home Runs:")
                        Spacer()
                        Text("\(stats.homeRuns)")
                            .fontWeight(.semibold)
                    }
                    
                    HStack {
                        Text("Slugging %:")
                        Spacer()
                        Text("\(stats.sluggingPercentage, specifier: "%.3f")")
                            .fontWeight(.semibold)
                    }
                }
            } else {
                Text("No historical data available")
                    .foregroundStyle(.secondary)
                    .italic()
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    private var recentPerformanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Performance (Last \(matchup.recentPerformance.games) games)")
                .font(.headline)
            
            let recent = matchup.recentPerformance
            
            VStack(spacing: 8) {
                HStack {
                    Text("At Bats:")
                    Spacer()
                    Text("\(recent.atBats)")
                        .fontWeight(.semibold)
                }
                
                HStack {
                    Text("Hits:")
                    Spacer()
                    Text("\(recent.hits)")
                        .fontWeight(.semibold)
                }
                
                HStack {
                    Text("Average:")
                    Spacer()
                    Text("\(recent.average, specifier: "%.3f")")
                        .fontWeight(.semibold)
                        .foregroundStyle(recent.average > AppConstants.goodBattingAverage ? .green : .primary)
                }
                
                HStack {
                    Text("Games with Hits:")
                    Spacer()
                    let gamesWithHits = recent.gameLog?.filter { $0.hits > 0 }.count ?? 0
                    let totalGames = recent.gameLog?.count ?? 0
                    Text("\(gamesWithHits)/\(totalGames)")
                        .fontWeight(.semibold)
                        .foregroundStyle(totalGames > 0 && Double(gamesWithHits)/Double(totalGames) > 0.6 ? .green : .orange)
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    private var pitcherAnalysisSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pitcher Analysis")
                .font(.headline)
            
            let pitcher = matchup.pitcher
            
            VStack(spacing: 8) {
                HStack {
                    Text("ERA:")
                    Spacer()
                    Text(pitcher.era.statText())
                        .fontWeight(.semibold)
                        .foregroundStyle(eraColor(pitcher.era))
                }
                
                HStack {
                    Text("WHIP:")
                    Spacer()
                    Text(pitcher.whip.statText())
                        .fontWeight(.semibold)
                }
                
                HStack {
                    Text("Record:")
                    Spacer()
                    Text("\(pitcher.wins)-\(pitcher.losses)")
                        .fontWeight(.semibold)
                }
                
                HStack {
                    Text("Strikeouts:")
                    Spacer()
                    Text("\(pitcher.strikeouts)")
                        .fontWeight(.semibold)
                }
                
                HStack {
                    Text("Walks:")
                    Spacer()
                    Text("\(pitcher.walks)")
                        .fontWeight(.semibold)
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    /// Red marks a strong pitcher, which is bad for the batter.
    private func eraColor(_ era: Double?) -> Color {
        switch era {
        case nil: .secondary
        case let era? where era < 3.50: .red
        case let era? where era < 4.00: .orange
        default: .green
        }
    }
    
    private var bullpenAnalysisSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Opponent Bullpen Analysis")
                .font(.headline)
            
            if let bullpen = matchup.bullpenStats {
                VStack(spacing: 8) {
                    HStack {
                        Text("Team:")
                        Spacer()
                        Text(bullpen.teamName)
                            .fontWeight(.semibold)
                    }
                
                    HStack {
                        Text("MLB Rank:")
                        Spacer()
                        Text("#\(bullpen.rank) of 30")
                            .fontWeight(.semibold)
                            .foregroundStyle(bullpen.rank <= 10 ? .red : bullpen.rank <= 20 ? .orange : .green)
                    }
                
                    HStack {
                        Text("ERA:")
                        Spacer()
                        Text("\(bullpen.era, specifier: "%.2f")")
                            .fontWeight(.semibold)
                    }
                
                    HStack {
                        Text("Hits/9 Innings:")
                        Spacer()
                        Text("\(bullpen.hitsPerNineInnings, specifier: "%.1f")")
                            .fontWeight(.semibold)
                    }
                
                    HStack {
                        Text("WHIP:")
                        Spacer()
                        Text("\(bullpen.whip, specifier: "%.2f")")
                            .fontWeight(.semibold)
                    }
                }
            } else {
                Text("Bullpen stats unavailable")
                    .foregroundStyle(.secondary)
                    .italic()
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    private var scoreBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Score Breakdown")
                .font(.headline)
            
            let components = matchup.calculatedScore.components
            
            VStack(spacing: 8) {
                ScoreComponentRow(
                    title: "Historical Matchup",
                    score: components.historicalMatchupScore,
                    weight: AppConstants.ScoreWeight.historicalMatchup
                )
                
                ScoreComponentRow(
                    title: "Recent Performance",
                    score: components.recentPerformanceScore,
                    weight: AppConstants.ScoreWeight.recentPerformance
                )
                
                ScoreComponentRow(
                    title: "Season Batting Average",
                    score: components.seasonBattingScore,
                    weight: AppConstants.ScoreWeight.seasonBatting
                )
                
                ScoreComponentRow(
                    title: "Pitcher Performances",
                    score: components.pitcherEraScore,
                    weight: AppConstants.ScoreWeight.pitcherERA
                )
                
                ScoreComponentRow(
                    title: "Bullpen Weakness",
                    score: components.bullpenScore,
                    weight: AppConstants.ScoreWeight.bullpen
                )
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(.rect(cornerRadius: 12))
    }
}

#Preview("Sample data") {
    NavigationStack {
        MatchupDetailView(matchup: SampleData.matchups[0])
    }
}
