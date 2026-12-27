// Views/MatchupListPlaceholder.swift
import SwiftUI

/// Fills the list when it has no rows: loading, failed, no games, or everything filtered out.
struct MatchupListPlaceholder: View {
    let viewModel: MatchupListViewModel
    let changeFilters: () -> Void
    
    var body: some View {
        if viewModel.isWaitingForMatchups {
            ProgressView("Loading matchups")
        } else if let error = viewModel.error, viewModel.matchups.isEmpty {
            ErrorView(error: error, retry: viewModel.dataManager.loadTodaysMatchups)
        } else if viewModel.matchups.isEmpty {
            EmptyStateView(
                title: "No matchups today",
                message: "Matchups appear once today's starting pitchers are announced. Pull down to check again."
            )
        } else {
            EmptyStateView(
                title: "Nothing fits your filters",
                message: "Try fewer at-bats or more matchup levels.",
                actionTitle: "Change filters",
                action: changeFilters
            )
        }
    }
}
