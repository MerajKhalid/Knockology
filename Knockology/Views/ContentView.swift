// Views/ContentView.swift
import SwiftUI

struct ContentView: View {
    @State private var viewModel: MatchupListViewModel
    
    init(dataManager: DataManager, settings: AppSettings) {
        _viewModel = State(initialValue: MatchupListViewModel(dataManager: dataManager, settings: settings))
    }
    
    var body: some View {
        NavigationStack {
            MatchupListView(viewModel: viewModel)
                .navigationDestination(for: Matchup.self) { matchup in
                    MatchupDetailView(matchup: matchup)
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
