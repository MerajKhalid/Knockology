import SwiftUI

/// The day's five highest scores as bars.
struct TopMatchupsView: View {
    let viewModel: MatchupListViewModel
    
    var body: some View {
        let matchups = viewModel.topMatchups
        
        VStack(spacing: 0) {
            ScreenHeader(title: "Top 5")
            
            ScrollView {
                VStack(spacing: 0) {
                    MatchupNotices(viewModel: viewModel)
                    
                    VStack(spacing: 0) {
                        ForEach(matchups) { matchup in
                            NavigationLink(value: matchup) {
                                TopMatchupRow(matchup: matchup)
                            }
                            .buttonStyle(.dimming)
                        }
                    }
                    .padding(.vertical, 8)
                    
                    // Inside the scroll view so pulling to refresh works on the messages too.
                    if matchups.isEmpty {
                        MatchupListPlaceholder(viewModel: viewModel)
                            .containerRelativeFrame(.vertical) { height, _ in height * 0.8 }
                    }
                }
            }
            .scrollBounceBehavior(.always)
            .refreshable {
                await viewModel.dataManager.refresh()
            }
        }
        .background(.appBackground)
        // Hidden here, but the title still names the back button on the next screen.
        .navigationTitle("Top 5")
        .toolbarVisibility(.hidden, for: .navigationBar)
    }
}

#Preview("Sample data") {
    let viewModel = MatchupListViewModel(dataManager: DataManager(alwaysUseSampleData: true))
    viewModel.dataManager.loadIfNeeded()
    return NavigationStack {
        TopMatchupsView(viewModel: viewModel)
    }
}
