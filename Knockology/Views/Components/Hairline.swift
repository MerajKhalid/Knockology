// Views/Components/Hairline.swift
import SwiftUI

struct Hairline: View {
    var body: some View {
        Rectangle()
            .fill(.hairline)
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}
