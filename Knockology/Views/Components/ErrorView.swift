// Views/Components/ErrorView.swift
import SwiftUI

struct ErrorView: View {
    let error: Error
    let retry: () -> Void
    
    var body: some View {
        ContentUnavailableView {
            Label("Something went wrong", systemImage: "exclamationmark.triangle")
        } description: {
            Text(error.localizedDescription)
                .font(.callout)
                .foregroundStyle(.secondaryText)
        } actions: {
            Button("Try Again", action: retry)
                .buttonStyle(.primary)
        }
    }
}

#Preview {
    ErrorView(error: URLError(.notConnectedToInternet)) {}
}
