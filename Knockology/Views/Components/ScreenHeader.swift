// Views/Components/ScreenHeader.swift
import SwiftUI

/// Screen title with an optional line below, an optional control on the right, and two jersey stripes.
struct ScreenHeader<Accessory: View>: View {
    let title: LocalizedStringKey
    var subtitle: Text?
    @ViewBuilder var accessory: Accessory
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.screenTitle)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        // The font has one weight; hard shadows thicken it slightly.
                        .shadow(color: .primary, radius: 0, x: 0.6)
                        .shadow(color: .primary, radius: 0, y: 0.6)
                        .accessibilityAddTraits(.isHeader)
                    subtitle?
                        .font(.callout)
                        .foregroundStyle(.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                accessory
            }
            .padding(.horizontal, AppStyle.margin)
            .padding(.top, 4)
            .padding(.bottom, 16)
            
            VStack(spacing: 4) {
                Rectangle()
                    .fill(.stripe)
                    .frame(height: 4)
                Rectangle()
                    .fill(.stripeAccent)
                    .frame(height: 3)
            }
            .accessibilityHidden(true)
        }
        // The header stays on screen, so at the largest text sizes it must leave room for content.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

extension ScreenHeader where Accessory == EmptyView {
    init(title: LocalizedStringKey, subtitle: Text? = nil) {
        self.init(title: title, subtitle: subtitle) { EmptyView() }
    }
}

#Preview {
    ScreenHeader(title: "Matchups", subtitle: Text(Date.now, format: .dateTime.weekday(.wide).month(.wide).day())) {
        Button("Sort and filter", systemImage: "line.3.horizontal.decrease") {}
            .buttonStyle(.roundIcon)
    }
}
