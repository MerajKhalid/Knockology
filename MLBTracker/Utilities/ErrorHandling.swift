// Utilities/ErrorHandling.swift
import Foundation

enum APIError: LocalizedError {
    case networkError(Error)
    case decodingError(Error)
    case noData
    case invalidURL
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Data parsing error: \(error.localizedDescription)"
        case .noData:
            return "No data received from server"
        case .invalidURL:
            return "Invalid URL"
        case .unknown:
            return "An unknown error occurred"
        }
    }
}
