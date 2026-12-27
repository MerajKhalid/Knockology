import SwiftUI

/// One bar per game, with the number of hits below it.
struct HitsChart: View {
    let hitsPerGame: [Int]
    
    private let barAreaHeight: CGFloat = 72
    
    var body: some View {
        // Three hits fill the chart; a bigger game shrinks the other bars instead of overflowing.
        let tallest = max(3, hitsPerGame.max() ?? 0)
        
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(hitsPerGame.indices, id: \.self) { index in
                let hits = hitsPerGame[index]
                VStack(spacing: 4) {
                    Rectangle()
                        .fill(.scoreFill(Self.score(hits: hits)))
                        .frame(height: hits == 0 ? 3 : barAreaHeight * CGFloat(hits) / CGFloat(tallest))
                    Text(hits, format: .number)
                        .font(.callout)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Hits in each game")
        .accessibilityValue(hitsPerGame.map { $0.formatted() }.joined(separator: ", "))
    }
    
    /// Color of a bar: any hit is good, and more hits are greener.
    static func score(hits: Int) -> Double {
        switch hits {
        case ..<1: 5
        case 1: 70
        case 2: 88
        default: 100
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        HitsChart(hitsPerGame: [2, 1, 3, 1, 0, 2, 1, 1, 2, 1])
        HitsChart(hitsPerGame: [0, 5, 1])
    }
    .padding()
}
