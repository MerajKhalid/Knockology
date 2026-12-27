import SwiftUI

/// A form section with the app's colors and an optional explanation below.
struct SettingsSection<Content: View>: View {
    let title: LocalizedStringKey
    var footer: LocalizedStringKey?
    @ViewBuilder var content: Content
    
    var body: some View {
        Section {
            content
                .listRowBackground(Color.rowPressed)
                .listRowSeparatorTint(.hairline)
        } header: {
            Text(title)
                .textCase(nil)
                .foregroundStyle(.secondaryText)
        } footer: {
            if let footer {
                Text(footer)
                    .foregroundStyle(.secondaryText)
            }
        }
    }
}
