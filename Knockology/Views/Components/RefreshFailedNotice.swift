// Views/Components/RefreshFailedNotice.swift
import SwiftUI

/// Shown above matchups that stay on screen after a refresh fails, so old data isn't mistaken for new.
struct RefreshFailedNotice: View {
    let lastUpdated: Date?
    
    var body: some View {
        Notice(message: message, systemImage: "wifi.exclamationmark")
    }
    
    private var message: Text {
        if let lastUpdated {
            Text("Couldn't refresh. Showing matchups from \(lastUpdated, format: .dateTime.hour().minute()).")
        } else {
            Text("Couldn't refresh.")
        }
    }
}

#Preview {
    RefreshFailedNotice(lastUpdated: .now)
        .padding()
}
