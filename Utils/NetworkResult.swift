
import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case requestFailed(Int)
    case decodingFailed
    case noData
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .requestFailed(let code): return "Request failed with code \(code)"
        case .decodingFailed: return "Failed to decode response"
        case .noData: return "No data"
        case .unauthorized: return "Unauthorized"
        }
    }
}

enum NetworkResult<Value> {
    case idle
    case loading
    case success(Value)
    case error(String)
}

