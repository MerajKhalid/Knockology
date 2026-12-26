// Views/ContentView.swift - CURRENT VERSION
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = MatchupListViewModel()
    @State private var showingFilters = false

    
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
            viewModel.dataManager.loadTodaysMatchups()
        }
    }
}


#Preview {
    ContentView()
}
