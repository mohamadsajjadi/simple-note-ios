//import Foundation
//
//// MARK: - Network Result
//enum NetworkResult<T> {
//    case idle
//    case loading
//    case success(T)
//    case error(String)
//}
//
//extension NetworkResult: Equatable where T: Equatable {
//    static func == (lhs: NetworkResult<T>, rhs: NetworkResult<T>) -> Bool {
//        switch (lhs, rhs) {
//        case (.idle, .idle), (.loading, .loading):
//            return true
//        case (.success(let lhsValue), .success(let rhsValue)):
//            return lhsValue == rhsValue
//        case (.error(let lhsMessage), .error(let rhsMessage)):
//            return lhsMessage == rhsMessage
//        default:
//            return false
//        }
//    }
//}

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

