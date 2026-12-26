// Views/Components/ComponentViews.swift
import SwiftUI

// MARK: - MatchupRowView
struct MatchupRowView: View {
    let matchup: Matchup
    
    var body: some View {
        HStack(spacing: 12) {
            // Score indicator
            ScoreIndicatorView(
                score: matchup.calculatedScore.overallScore,
                favorability: matchup.calculatedScore.favorability,
                size: .compact
            )
            
            VStack(alignment: .leading, spacing: 4) {
                // Batter info
                HStack {
                    Text(matchup.batter.name)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Text(matchup.batter.team)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Pitcher info
                HStack {
                    Text("vs \(matchup.pitcher.name)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Text("ERA: \(matchup.pitcher.era, specifier: "%.2f")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Historical stats
                HStack {
                    if matchup.historicalStats.atBats > 0 {
                        Text("\(matchup.historicalStats.hits)/\(matchup.historicalStats.atBats)")
                            .font(.caption)
                        
                        Text("(\(matchup.historicalStats.battingAverage, specifier: "%.3f"))")
                            .font(.caption)
                            .foregroundColor(matchup.historicalStats.battingAverage > AppConstants.goodBattingAverage ? .green : .primary)
                    } else {
                        Text("No historical data")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(matchup.calculatedScore.favorability.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color(matchup.calculatedScore.favorability.color))
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }
                
                if matchup.historicalStats.hasFewAtBats {
                    FewAtBatsWarning(atBats: matchup.historicalStats.atBats)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - ScoreIndicatorView
struct ScoreIndicatorView: View {
    let score: Double
    let favorability: MatchupScore.Favorability
    let size: Size
    
    enum Size {
        case compact, full
        
        var dimension: CGFloat {
            switch self {
            case .compact: return 50
            case .full: return 80
            }
        }
        
        var strokeWidth: CGFloat {
            switch self {
            case .compact: return 4
            case .full: return 6
            }
        }
        
        var fontSize: Font {
            switch self {
            case .compact: return .caption
            case .full: return .title3
            }
        }
    }
    
    init(score: Double, favorability: MatchupScore.Favorability, size: Size = .full) {
        self.score = score
        self.favorability = favorability
        self.size = size
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.3), lineWidth: size.strokeWidth)
            
            Circle()
                .trim(from: 0, to: score / 100)
                .stroke(Color(favorability.color), style: StrokeStyle(lineWidth: size.strokeWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1), value: score)
            
            VStack(spacing: 2) {
                Text("\(score, specifier: "%.0f")")
                    .font(size.fontSize)
                    .fontWeight(.bold)
                
                if size == .full {
                    Text("Score")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(width: size.dimension, height: size.dimension)
    }
}

// MARK: - ScoreComponentRow
struct ScoreComponentRow: View {
    let title: String
    let score: Double
    let weight: Double
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                Text("Weight: \(weight.formatted(.percent))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(score, specifier: "%.1f")")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                // Mini progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(height: 4)
                        
                        Rectangle()
                            .fill(scoreColor(score))
                            .frame(width: geometry.size.width * (score / 100), height: 4)
                    }
                }
                .frame(width: 60, height: 4)
            }
        }
    }
    
    private func scoreColor(_ score: Double) -> Color {
        switch score {
        case 80...: return .green
        case 60..<80: return .yellow
        case 40..<60: return .orange
        default: return .red
        }
    }
}

// MARK: - ErrorView
struct ErrorView: View {
    let error: Error
    let retry: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.orange)
            
            Text("Something went wrong")
                .font(.headline)
            
            Text(error.localizedDescription)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Try Again") {
                retry()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

// MARK: - EmptyStateView
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "baseball")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Matchups Found")
                .font(.headline)
            
            Text("Try adjusting your filters or check back later for today's games.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - StatCard
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    var color: Color = .primary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - TopMatchupRow
struct TopMatchupRow: View {
    let matchup: Matchup
    let rank: Int
    
    var body: some View {
        HStack {
            // Rank
            Text("#\(rank)")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.secondary)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("\(matchup.batter.name) vs \(matchup.pitcher.name)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("\(matchup.batter.team) @ \(matchup.pitcher.team)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if matchup.historicalStats.hasFewAtBats {
                    FewAtBatsWarning(atBats: matchup.historicalStats.atBats)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text("\(matchup.calculatedScore.overallScore, specifier: "%.0f")")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(Color(matchup.calculatedScore.favorability.color))
                
                Text(matchup.calculatedScore.favorability.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
