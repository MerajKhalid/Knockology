// Views/Style/CondensedFont.swift
import SwiftUI

/// Heavy condensed system font for names and scores. Grows with the user's text size.
struct CondensedFont: ViewModifier {
    @ScaledMetric private var size: CGFloat
    
    init(size: CGFloat, relativeTo textStyle: Font.TextStyle) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: textStyle)
    }
    
    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: .heavy).width(.condensed))
    }
}

extension View {
    func condensedFont(size: CGFloat, relativeTo textStyle: Font.TextStyle = .title2) -> some View {
        modifier(CondensedFont(size: size, relativeTo: textStyle))
    }
}
