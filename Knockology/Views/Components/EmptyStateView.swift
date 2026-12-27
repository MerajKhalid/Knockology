// Views/Components/EmptyStateView.swift
import SwiftUI

struct EmptyStateView: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    var actionTitle: LocalizedStringKey?
    var action: () -> Void = {}
    
    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: "baseball")
        } description: {
            Text(message)
                .font(.callout)
                .foregroundStyle(.secondaryText)
        } actions: {
            if let actionTitle {
                Button(actionTitle, action: action)
                    .buttonStyle(.primary)
            }
        }
    }
}

#Preview {
    EmptyStateView(title: "Nothing fits your filters", message: "Try fewer at-bats.", actionTitle: "Change filters")
}
