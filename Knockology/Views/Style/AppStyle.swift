// Views/Style/AppStyle.swift
import SwiftUI

/// Spacing and motion shared by all screens. Colors are in the asset catalog.
enum AppStyle {
    static let margin: CGFloat = 16
    static let rowPadding: CGFloat = 18
    /// Smooth, without a bounce, for opening rows and sheets.
    static let smooth = Animation.timingCurve(0.22, 0.8, 0.25, 1, duration: 0.38)
    static let press = Animation.easeOut(duration: 0.15)
}

extension Font {
    /// Varsity lettering for screen titles.
    static let screenTitle = Font.custom("Graduate-Regular", size: 36, relativeTo: .largeTitle)
}
