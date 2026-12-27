import SwiftUI

/// One part of a matchup's score. Tapping it shows the stats behind it.
struct ScoreSection<Details: View>: View {
    let title: LocalizedStringKey
    let summary: String
    let score: Double
    /// Share of the total score, from 0 to 1.
    let weight: Double
    var showsWarning = false
    @ViewBuilder var details: Details
    
    @State private var isExpanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        VStack(spacing: 0) {
            Button(action: toggle) {
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.headline)
                        HStack(alignment: .firstTextBaseline, spacing: 5) {
                            if showsWarning {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(.warning)
                                    .accessibilityHidden(true)
                            }
                            Text(summary)
                                .foregroundStyle(.secondaryText)
                        }
                        .font(.callout)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(score, format: .number.precision(.fractionLength(0)))
                        .condensedFont(size: 24)
                        .foregroundStyle(.scoreText(score))
                        .accessibilityLabel("Score \(score, format: .number.precision(.fractionLength(0)))")
                    
                    Image(systemName: "chevron.right")
                        .font(.callout.bold())
                        .foregroundStyle(.secondaryText)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                        .accessibilityHidden(true)
                }
                .padding(.vertical, AppStyle.rowPadding)
                .contentShape(.rect)
            }
            .buttonStyle(.dimming)
            .accessibilityElement(children: .combine)
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
            
            if isExpanded {
                VStack(spacing: 0) {
                    details
                    StatLine(title: "Share of total score", value: weight.formatted(.percent))
                }
                .padding(.bottom, 16)
                .transition(.opacity)
            }
            
            Hairline()
        }
        .clipped()
    }
    
    private func toggle() {
        withAnimation(reduceMotion ? nil : AppStyle.smooth) {
            isExpanded.toggle()
        }
    }
}

extension ScoreSection where Details == EmptyView {
    init(title: LocalizedStringKey, summary: String, score: Double, weight: Double) {
        self.init(title: title, summary: summary, score: score, weight: weight) { EmptyView() }
    }
}

#Preview {
    ScoreSection(title: "Season average", summary: ".318 this season", score: 83, weight: 0.15)
        .padding()
}
