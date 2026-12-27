// Views/Components/ScoreTile.swift
import SwiftUI

/// A matchup's score on a small home plate, colored by how favorable it is.
struct ScoreTile: View {
    let score: Double
    // Scales a real size: a multiplier of 1 gets rounded to thirds.
    @ScaledMetric(relativeTo: .title2) private var width = 56.0
    
    var body: some View {
        Text(score, format: .number.precision(.fractionLength(0)))
            .condensedFont(size: 31)
            .foregroundStyle(.onScore)
            .padding(.bottom, width * 0.21)
            .frame(width: width, height: width * 1.11)
            .background(.scoreFill(score), in: HomePlate(pointHeight: width * 0.36))
            .accessibilityLabel("Score \(score, format: .number.precision(.fractionLength(0)))")
    }
}

#Preview {
    HStack {
        ForEach([5.0, 27, 50, 72, 100], id: \.self) { score in
            ScoreTile(score: score)
        }
    }
}
