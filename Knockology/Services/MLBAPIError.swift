// Services/MLBAPIError.swift
import Foundation

/// Why a request to the MLB stats service failed.
enum MLBAPIError: LocalizedError {
    case network(URLError)
    case badStatus(Int)
    case unreadableResponse(DecodingError)
    
    var errorDescription: String? {
        switch self {
        case .network(let error):
            error.localizedDescription
        case .badStatus(let status):
            "The MLB stats service returned an error (\(status)). Please try again later."
        case .unreadableResponse:
            "The MLB stats service sent data this app couldn't read. Please try again later."
        }
    }
    
    /// Whether the same request could succeed if sent again right away.
    var isTemporary: Bool {
        switch self {
        case .network: true
        case .badStatus(let status): status == 429 || status >= 500
        case .unreadableResponse: false
        }
    }
}
