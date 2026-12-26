// Views/MatchupListView.swift
import SwiftUI

struct MatchupListView: View {
    @ObservedObject var viewModel: MatchupListViewModel
    
    var body: some View {
        VStack {
            if viewModel.isShowingSampleData {
                SampleDataBanner()
                    .padding(.horizontal)
            }
            
            // Main content
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading matchups...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.error {
                    ErrorView(error: error) {
                        viewModel.loadMatchups()
                    }
                } else if viewModel.filteredMatchups.isEmpty {
                    EmptyStateView()
                } else {
                    matchupsList
                }
            }
        }
    }
    
    private var matchupsList: some View {
        List(viewModel.filteredMatchups) { matchup in
            NavigationLink(destination: MatchupDetailView(matchup: matchup)) {
                MatchupRowView(matchup: matchup)
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        }
        .listStyle(PlainListStyle())
        .refreshable {
            viewModel.loadMatchups()
        }
    }
}

#Preview("Sample data") {
    let viewModel = MatchupListViewModel(dataManager: DataManager(alwaysUseSampleData: true))
    viewModel.loadMatchups()
    return NavigationStack {
        MatchupListView(viewModel: viewModel)
    }
}
