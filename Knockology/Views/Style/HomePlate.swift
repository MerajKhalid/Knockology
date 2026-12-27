// Views/Style/HomePlate.swift
import SwiftUI

/// A rectangle that ends in a point at the bottom, like home plate.
struct HomePlate: Shape {
    /// Height of the pointed part.
    var pointHeight: CGFloat
    
    nonisolated func path(in rect: CGRect) -> Path {
        let shoulder = rect.maxY - min(pointHeight, rect.height)
        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: shoulder))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: shoulder))
            path.closeSubpath()
        }
    }
}

#Preview {
    HomePlate(pointHeight: 52)
        .fill(.scoreFill(90))
        .frame(height: 240)
}
