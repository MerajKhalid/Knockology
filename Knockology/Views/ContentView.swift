// Views/ContentView.swift - CURRENT VERSION
import SwiftUI

struct ContentView: View {
    @State private var viewModel: MatchupListViewModel
    @State private var showingFilters = false
    
    init(dataManager: DataManager) {
        _viewModel = State(initialValue: MatchupListViewModel(dataManager: dataManager))
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Main content
                MatchupListView(viewModel: viewModel)
            }
            .navigationTitle("Batting Matchups")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Filters") {
                        showingFilters = true
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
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
    ContentView(dataManager: DataManager(alwaysUseSampleData: true))
}
