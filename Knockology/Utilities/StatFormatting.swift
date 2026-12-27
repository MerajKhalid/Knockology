// Utilities/StatFormatting.swift
import Foundation

extension Double? {
    /// The number with fixed decimals, or a dash when the stat is missing.
    func statText(decimals: Int = 2) -> String {
        self?.formatted(.number.precision(.fractionLength(decimals))) ?? "–"
    }
}

extension Double {
    /// A batting average or slugging percentage the way baseball writes it: .318, or 1.040 from 1 up.
    var averageText: String {
        let text = formatted(.number.precision(.fractionLength(3)))
        return text.hasPrefix("0") ? String(text.dropFirst()) : text
    }
}
