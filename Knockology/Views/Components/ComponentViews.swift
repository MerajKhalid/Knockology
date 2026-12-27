// Views/Components/ComponentViews.swift
import SwiftUI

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
