// Utilities/StatFormatting.swift
import Foundation

extension Double? {
    /// The number with fixed decimals, or a dash when the stat is missing.
    func statText(decimals: Int = 2) -> String {
        self?.formatted(.number.precision(.fractionLength(decimals))) ?? "–"
    }
}
