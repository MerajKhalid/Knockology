import SwiftUI

/// Fades slightly while pressed, for rows without a background of their own.
struct DimmingButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.5 : 1)
            .animation(AppStyle.press, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == DimmingButtonStyle {
    static var dimming: DimmingButtonStyle { DimmingButtonStyle() }
}
