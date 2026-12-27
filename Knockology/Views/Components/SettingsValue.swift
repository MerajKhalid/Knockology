import SwiftUI

/// A title with its value on the right.
struct SettingsValue: View {
    let title: LocalizedStringKey
    let value: String
    
    var body: some View {
        LabeledContent(title) {
            Text(value)
                .foregroundStyle(.secondaryText)
        }
    }
}
