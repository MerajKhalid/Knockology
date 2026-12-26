// Views/Components/RefreshFailedNotice.swift
import SwiftUI

/// Shown above matchups that stay on screen after a refresh fails, so old data isn't mistaken for new.
struct RefreshFailedNotice: View {
    let lastUpdated: Date?
    
    var body: some View {
        Label {
            if let lastUpdated {
                Text("Couldn't refresh. Showing matchups from \(lastUpdated, format: .dateTime.hour().minute()).")
            } else {
                Text("Couldn't refresh.")
            }
        } icon: {
            Image(systemName: "wifi.exclamationmark")
        }
        .font(.subheadline)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(.orange.opacity(0.2), in: .rect(cornerRadius: 12))
    }
}

#Preview {
    RefreshFailedNotice(lastUpdated: .now)
        .padding()
}
