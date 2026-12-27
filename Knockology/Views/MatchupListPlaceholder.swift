// Views/MatchupListPlaceholder.swift
import SwiftUI

/// Fills the list when it has no rows: loading, failed, no games, or everything filtered out.
struct MatchupListPlaceholder: View {
    let viewModel: MatchupListViewModel
    /// Nil on screens without their own filters.
    var changeFilters: (() -> Void)?
    
    var body: some View {
        ZStack {
            // Centers short messages, while long ones at large text sizes can grow and scroll.
            Color.clear
                .containerRelativeFrame(.vertical) { height, _ in height * 0.8 }
            
            message
        }
    }
    
    @ViewBuilder private var message: some View {
        if viewModel.isWaitingForMatchups {
            ProgressView("Loading matchups")
        } else if let error = viewModel.error, viewModel.matchups.isEmpty {
            ErrorView(error: error, retry: viewModel.dataManager.loadTodaysMatchups)
        } else if viewModel.matchups.isEmpty {
            EmptyStateView(
                title: "No matchups today",
                message: "Matchups appear once today's starting pitchers are announced. Pull down to check again."
            )
        } else if let changeFilters {
            EmptyStateView(
                title: "Nothing fits your filters",
                message: "Try fewer at-bats or more matchup levels.",
                actionTitle: "Change filters",
                action: changeFilters
            )
        } else {
            EmptyStateView(
                title: "Not enough at-bats",
                message: "No batter has enough at-bats against today's pitcher. You can lower the minimum in Settings."
            )
        }
    }
}
