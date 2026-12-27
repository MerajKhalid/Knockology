// Views/Components/EmptyStateView.swift
import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        ContentUnavailableView {
            Label("No Matchups Found", systemImage: "baseball")
        } description: {
            Text("Try adjusting your filters or check back later for today's games.")
                .font(.callout)
                .foregroundStyle(.secondaryText)
        }
    }
}

#Preview {
    EmptyStateView()
}
