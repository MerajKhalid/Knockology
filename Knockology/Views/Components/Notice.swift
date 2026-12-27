// Views/Components/Notice.swift
import SwiftUI

/// A short message above content, closed off by a hairline.
struct Notice: View {
    let message: Text
    let systemImage: String
    
    var body: some View {
        VStack(spacing: 0) {
            Label {
                message
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: systemImage)
                    .foregroundStyle(.warning)
            }
            .font(.callout)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            Hairline()
        }
    }
}
