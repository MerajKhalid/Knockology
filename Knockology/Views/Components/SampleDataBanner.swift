// Views/Components/SampleDataBanner.swift
import SwiftUI

/// Shown wherever sample matchups appear, so they are never mistaken for real games.
struct SampleDataBanner: View {
    var body: some View {
        Label("Sample data. These are not real games.", systemImage: "info.circle")
            .font(.subheadline)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(.orange.opacity(0.2), in: .rect(cornerRadius: 12))
    }
}

#Preview {
    SampleDataBanner()
        .padding()
}
