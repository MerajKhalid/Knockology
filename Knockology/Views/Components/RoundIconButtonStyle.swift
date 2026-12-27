// Views/Components/RoundIconButtonStyle.swift
import SwiftUI

/// A round blue button that shows only its icon. The title is still read by VoiceOver.
struct RoundIconButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var diameter = 48.0
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(.iconOnly)
            .font(.system(size: diameter * 0.42, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: diameter, height: diameter)
            .background(configuration.isPressed ? .actionPressed : .action, in: .circle)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.92 : 1)
            .animation(AppStyle.press, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == RoundIconButtonStyle {
    static var roundIcon: RoundIconButtonStyle { RoundIconButtonStyle() }
}
