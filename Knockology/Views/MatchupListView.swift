// Views/MatchupListView.swift
import SwiftUI

struct MatchupListView: View {
    @ObservedObject var viewModel: MatchupListViewModel
    
    var body: some View {
        VStack {
            // Debug info at the top
            VStack {
                Text("DEBUG INFO:")
                    .font(.headline)
                    .foregroundColor(.red)
                
                Text("Total matchups: \(viewModel.matchups.count)")
                Text("Filtered matchups: \(viewModel.filteredMatchups.count)")
                Text("Min at-bats: \(viewModel.minAtBats)")
                Text("Selected favorability: \(viewModel.selectedFavorability?.rawValue ?? "None")")
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            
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
                    VStack {
                        if !viewModel.matchups.isEmpty {
                            Text("FILTERED MATCHUPS IS EMPTY!")
                                .foregroundColor(.red)
                                .font(.headline)
                            Text("Raw matchups exist but filtered is empty - check filters!")
                                .foregroundColor(.orange)
                        }
                        EmptyStateView()
                    }
                } else {
                    matchupsList
                }
            }
        }
        .onAppear {
            print("🔍 DEBUG: MatchupListView appeared")
            print("🔍 DEBUG: Total matchups: \(viewModel.matchups.count)")
            print("🔍 DEBUG: Filtered matchups: \(viewModel.filteredMatchups.count)")
            print("🔍 DEBUG: Min at-bats: \(viewModel.minAtBats)")
            print("🔍 DEBUG: Selected favorability: \(viewModel.selectedFavorability?.rawValue ?? "None")")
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
