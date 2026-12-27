// Views/Components/RowButtonStyle.swift
import SwiftUI

/// A full-width list row with a hairline below that tints while pressed.
struct RowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(spacing: 0) {
            configuration.label
                .padding(.horizontal, AppStyle.margin)
                .padding(.vertical, AppStyle.rowPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
            Hairline()
        }
        .background(configuration.isPressed ? .rowPressed : .appBackground)
        .contentShape(.rect)
        .animation(AppStyle.press, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == RowButtonStyle {
    static var row: RowButtonStyle { RowButtonStyle() }
}
