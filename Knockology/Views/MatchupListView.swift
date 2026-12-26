// Views/MatchupListView.swift
import SwiftUI

struct MatchupListView: View {
    let viewModel: MatchupListViewModel
    
    var body: some View {
        VStack {
            if viewModel.isShowingSampleData {
                SampleDataBanner()
                    .padding(.horizontal)
            }
            
            // Main content
            Group {
                let matchups = viewModel.filteredMatchups
                
                if viewModel.isLoading {
                    ProgressView("Loading matchups...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.error {
                    ErrorView(error: error) {
                        viewModel.dataManager.loadTodaysMatchups()
                    }
                } else if matchups.isEmpty {
                    EmptyStateView()
                } else {
                    list(of: matchups)
                }
            }
        }
    }
    
    private func list(of matchups: [Matchup]) -> some View {
        List(matchups) { matchup in
            NavigationLink(destination: MatchupDetailView(matchup: matchup)) {
                MatchupRowView(matchup: matchup)
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        }
        .listStyle(PlainListStyle())
        .refreshable {
            await viewModel.dataManager.refresh()
        }
    }
}

#Preview("Sample data") {
    let viewModel = MatchupListViewModel(dataManager: DataManager(alwaysUseSampleData: true))
    viewModel.dataManager.loadIfNeeded()
    return NavigationStack {
        MatchupListView(viewModel: viewModel)
    }
}
