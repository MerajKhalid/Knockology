import SwiftUI

/// The top of the matchup screen: who is playing and the score, on a home plate in the score's color.
struct MatchupPlate: View {
    let matchup: Matchup
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private let pointHeight: CGFloat = 52
    
    var body: some View {
        // At the largest text sizes the score goes below the names, so both get the full width.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
            : AnyLayout(HStackLayout(alignment: .bottom, spacing: 12))
        let score = matchup.calculatedScore
        
        layout {
            VStack(alignment: .leading, spacing: 2) {
                Text(matchup.batter.name)
                    .condensedFont(size: 44, relativeTo: .largeTitle)
                    .lineLimit(3)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                Text("\(matchup.batter.position), \(matchup.batter.team)")
                Text("vs \(matchup.pitcher.name)")
                    .bold()
                Text(matchup.pitcher.team)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(alignment: dynamicTypeSize.isAccessibilitySize ? .leading : .trailing, spacing: 0) {
                Text(score.overallScore, format: .number.precision(.fractionLength(0)))
                    .condensedFont(size: 112, relativeTo: .largeTitle)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    // Trims the empty space the font leaves around such large digits.
                    .padding(.vertical, -14)
                    .accessibilityLabel("Score \(score.overallScore, format: .number.precision(.fractionLength(0)))")
                Text(score.favorability.label)
                    .bold()
            }
            .layoutPriority(1)
        }
        .font(.callout)
        .foregroundStyle(.onScore)
        .padding(.horizontal, AppStyle.margin)
        .padding(.top, 8)
        .padding(.bottom, pointHeight + 22)
        .background(.scoreFill(score.overallScore), in: HomePlate(pointHeight: pointHeight))
        // Keeps the color going above the plate when the screen is pulled down.
        .background(alignment: .top) {
            Rectangle()
                .fill(.scoreFill(score.overallScore))
                .frame(height: 1000)
                .offset(y: -999)
        }
    }
}

#Preview {
    ScrollView {
        ForEach(SampleData.matchups) { MatchupPlate(matchup: $0) }
    }
}
