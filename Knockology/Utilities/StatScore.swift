// Utilities/StatScore.swift
import Foundation

/// How good a single stat is for the batter, from 0 to 100.
/// Used both to score matchups and to color stats, so the two always agree.
enum StatScore {
    /// Average against one pitcher. Goes up to 115 as a bonus for .500 and above.
    static func averageVersusPitcher(_ average: Double) -> Double {
        switch average {
        case ..<0.250: (average / 0.250) * 10
        case ..<0.280: 10 + ((average - 0.250) / 0.030) * 15
        case ..<0.500: 25 + ((average - 0.280) / 0.219) * 75
        default: 100 + min((average - 0.500) * 100, 15)
        }
    }
    
    static func slugging(_ slugging: Double) -> Double {
        min(slugging * 100, 100)
    }
    
    static func seasonAverage(_ average: Double) -> Double {
        switch average {
        case 0.350...: min(95 + ((average - 0.350) / 0.010) * 1, 100)
        case 0.333...: 90 + ((average - 0.333) / 0.017) * 5
        case 0.310...: 80 + ((average - 0.310) / 0.023) * 10
        case 0.290...: 70 + ((average - 0.290) / 0.020) * 10
        case 0.270...: 60 + ((average - 0.270) / 0.020) * 10
        case 0.250...: 50 + ((average - 0.250) / 0.020) * 10
        case 0.230...: 40 + ((average - 0.230) / 0.020) * 10
        case 0.210...: 30 + ((average - 0.210) / 0.020) * 10
        default: 20
        }
    }
    
    /// A high ERA is good for the batter: 1.00 scores 5 and 6.00 scores 100.
    static func era(_ era: Double) -> Double {
        switch era {
        case 6.0...: 100
        case ...1.0: 5
        default: 5 + ((era - 1.0) / 5.0) * 95
        }
    }
    
    /// A high WHIP is good for the batter: 0.80 scores 15 and 1.50 scores 100.
    static func whip(_ whip: Double) -> Double {
        switch whip {
        case 1.5...: 100
        case ...0.8: 15
        default: 15 + ((whip - 0.8) / 0.7) * 85
        }
    }
    
    /// The best bullpen (rank 1) scores 5 and the worst (rank 30) scores 100.
    static func bullpenRank(_ rank: Int) -> Double {
        5 + (Double(rank - 1) / 29.0) * 95
    }
    
    /// Only used for color: 6.5 hits scores 5 and 9.5 scores 95.
    static func hitsPerNineInnings(_ hits: Double) -> Double {
        5 + min(max((hits - 6.5) / 3, 0), 1) * 90
    }
}
