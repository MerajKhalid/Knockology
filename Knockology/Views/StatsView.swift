// Views/StatsView.swift
import SwiftUI

struct StatsView: View {
    @StateObject private var viewModel = MatchupListViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if viewModel.isShowingSampleData {
                        SampleDataBanner()
                    }
                    
                    // Summary Cards
                    HStack(spacing: 15) {
                        StatCard(
                            title: "Total Matchups",
                            value: "\(viewModel.matchups.count)",
                            icon: "list.number"
                        )
                        
                        StatCard(
                            title: "Favorable",
                            value: "\(viewModel.favorableMatchupsCount)",
                            icon: "arrow.up.circle.fill",
                            color: .green
                        )
                    }
                    
                    HStack(spacing: 15) {
                        StatCard(
                            title: "Avg Score",
                            value: String(format: "%.1f", viewModel.averageScore),
                            icon: "chart.line.uptrend.xyaxis"
                        )
                        
                        StatCard(
                            title: "Last Updated",
                            value: lastUpdatedText,
                            icon: "clock",
                            color: .blue
                        )
                    }
                    
                    // Top Matchups
                    VStack(alignment: .leading) {
                        Text("Top 5 Matchups")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        LazyVStack {
                            ForEach(topMatchups, id: \.id) { item in
                                TopMatchupRow(matchup: item.matchup, rank: item.rank)
                            }
                        }
                    }
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding()
            }
            .navigationTitle("Statistics")
            .refreshable {
                viewModel.refreshMatchups()
            }
        }
        .onAppear {
            viewModel.loadMatchups()
        }
    }
    
    // MARK: - Computed Properties
    
    private var lastUpdatedText: String {
        if let lastUpdated = viewModel.lastUpdated {
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            return formatter.string(from: lastUpdated)
        } else {
            return "Never"
        }
    }
    
    private var topMatchups: [TopMatchupItem] {
        Array(viewModel.filteredMatchups.prefix(5).enumerated()).map { index, matchup in
            TopMatchupItem(matchup: matchup, rank: index + 1)
        }
    }
}

// MARK: - Helper Struct
struct TopMatchupItem {
    let matchup: Matchup
    let rank: Int
    
    var id: String {
        matchup.id.uuidString
    }
}
