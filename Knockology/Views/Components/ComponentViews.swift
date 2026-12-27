// Views/Components/ComponentViews.swift
import SwiftUI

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
                        .foregroundStyle(.secondary)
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
                    .foregroundStyle(.secondary)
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
                    .foregroundStyle(color)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial)
        .clipShape(.rect(cornerRadius: 12))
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
                .foregroundStyle(.secondary)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("\(matchup.batter.name) vs \(matchup.pitcher.name)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("\(matchup.batter.team) @ \(matchup.pitcher.team)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if matchup.historicalStats.hasFewAtBats {
                    FewAtBatsWarning(atBats: matchup.historicalStats.atBats)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text("\(matchup.calculatedScore.overallScore, specifier: "%.0f")")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(Color(matchup.calculatedScore.favorability.color))
                
                Text(matchup.calculatedScore.favorability.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
