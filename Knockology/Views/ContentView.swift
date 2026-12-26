// Views/ContentView.swift
import SwiftUI

struct ContentView: View {
    @State private var viewModel: MatchupListViewModel
    @State private var showingFilters = false
    
    init(dataManager: DataManager, settings: AppSettings) {
        _viewModel = State(initialValue: MatchupListViewModel(dataManager: dataManager, settings: settings))
    }
    
    var body: some View {
        NavigationStack {
            MatchupListView(viewModel: viewModel)
                .navigationDestination(for: Matchup.self) { matchup in
                    MatchupDetailView(matchup: matchup)
                }
                .navigationTitle("Batting Matchups")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Filters") {
                            showingFilters = true
                        }
                    }
                
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Refresh") {
                            viewModel.dataManager.loadTodaysMatchups()
                        }
                        .disabled(viewModel.isLoading)
                    }
                }
                .sheet(isPresented: $showingFilters) {
                    FilterView(viewModel: viewModel)
                }
        }
        .onAppear {
            viewModel.dataManager.loadIfNeeded()
        }
    }
}


#Preview {
    ContentView(dataManager: DataManager(alwaysUseSampleData: true), settings: AppSettings())
}
