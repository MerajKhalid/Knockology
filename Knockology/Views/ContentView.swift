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
                .tint(.accentColor)
                .navigationDestination(for: Matchup.self) { matchup in
                    MatchupDetailView(matchup: matchup)
                }
        }
        // Only the back button on the matchup screen, which sits on the bright score color.
        .tint(.onScore)
        .onAppear {
            viewModel.dataManager.loadIfNeeded()
        }
    }
}

#Preview {
    ContentView(dataManager: DataManager(alwaysUseSampleData: true), settings: AppSettings())
}
