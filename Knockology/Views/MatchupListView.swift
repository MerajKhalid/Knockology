// Views/MatchupListView.swift
import SwiftUI

struct MatchupListView: View {
    let viewModel: MatchupListViewModel
    @State private var isShowingFilters = false
    
    var body: some View {
        let matchups = viewModel.filteredMatchups
        
        VStack(spacing: 0) {
            ScreenHeader(
                title: "Matchups",
                subtitle: Text(viewModel.day, format: .dateTime.weekday(.wide).month(.wide).day())
            ) {
                Button("Sort and filter", systemImage: "line.3.horizontal.decrease", action: showFilters)
                    .buttonStyle(.roundIcon)
            }
            
            ScrollView {
                LazyVStack(spacing: 0) {
                    if viewModel.isShowingSampleData {
                        SampleDataBanner()
                            .padding(.horizontal, AppStyle.margin)
                    }
                    
                    if viewModel.error != nil, !viewModel.matchups.isEmpty {
                        RefreshFailedNotice(lastUpdated: viewModel.lastUpdated)
                            .padding(.horizontal, AppStyle.margin)
                    }
                    
                    ForEach(matchups) { matchup in
                        NavigationLink(value: matchup) {
                            MatchupRow(matchup: matchup)
                        }
                        .buttonStyle(.row)
                    }
                    
                    // Inside the scroll view so pulling to refresh works on the messages too.
                    if matchups.isEmpty {
                        MatchupListPlaceholder(viewModel: viewModel, changeFilters: showFilters)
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
        .navigationTitle("Matchups")
        .toolbarVisibility(.hidden, for: .navigationBar)
        .sheet(isPresented: $isShowingFilters) {
            FilterView(viewModel: viewModel)
        }
    }
    
    private func showFilters() {
        isShowingFilters = true
    }
}

#Preview("Sample data") {
    let viewModel = MatchupListViewModel(dataManager: DataManager(alwaysUseSampleData: true))
    viewModel.dataManager.loadIfNeeded()
    return NavigationStack {
        MatchupListView(viewModel: viewModel)
    }
}
