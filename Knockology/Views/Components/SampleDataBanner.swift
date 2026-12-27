// Views/Components/SampleDataBanner.swift
import SwiftUI

/// Shown wherever sample matchups appear, so they are never mistaken for real games.
struct SampleDataBanner: View {
    var body: some View {
        Notice(message: Text("Sample data. These are not real games."), systemImage: "info.circle.fill")
    }
}

#Preview {
    SampleDataBanner()
        .padding()
}
