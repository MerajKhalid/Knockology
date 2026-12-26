// Views/StatsView.swift
import SwiftUI

struct StatsView: View {
    @State private var viewModel: MatchupListViewModel
    
    init(dataManager: DataManager, settings: AppSettings) {
        _viewModel = State(initialValue: MatchupListViewModel(dataManager: dataManager, settings: settings))
    }
    
    var body: some View {
        let matchups = viewModel.filteredMatchups
        
        NavigationStack {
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
                            value: "\(matchups.favorableCount)",
                            icon: "arrow.up.circle.fill",
                            color: .green
                        )
                    }
                    
                    HStack(spacing: 15) {
                        StatCard(
                            title: "Avg Score",
                            value: String(format: "%.1f", matchups.averageScore),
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
                            ForEach(topMatchups(in: matchups), id: \.id) { item in
                                TopMatchupRow(matchup: item.matchup, rank: item.rank)
                            }
                        }
                    }
                    .background(.regularMaterial)
                    .clipShape(.rect(cornerRadius: 12))
                }
                .padding()
            }
            .navigationTitle("Statistics")
            .refreshable {
                await viewModel.dataManager.refresh()
            }
        }
        .onAppear {
            viewModel.dataManager.loadIfNeeded()
        }
    }
    
    // MARK: - Computed Properties
    
    private var lastUpdatedText: String {
        if let lastUpdated = viewModel.lastUpdated {
            return lastUpdated.formatted(date: .omitted, time: .shortened)
        } else {
            return "Never"
        }
    }
    
    private func topMatchups(in matchups: [Matchup]) -> [TopMatchupItem] {
        Array(matchups.prefix(5).enumerated()).map { index, matchup in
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
