// APIService.swift
import Foundation
import Combine

/// برای دیکد کردن پاسخ‌های خالی 204
private struct EmptyOK: Decodable {}

final class APIService {
    static let shared = APIService()
    private init() {}

    private let baseURL = URL(string: "https://simple.darkube.app/api")!
    private let tokenStorage = TokenStorage.shared

    func request<T: Decodable>(_ endpoint: APIEndpoint, responseType: T.Type) -> AnyPublisher<T, Error> {
        let url = baseURL.appendingPathComponent(endpoint.path)
        var req = URLRequest(url: url)
        req.httpMethod = endpoint.method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")

        // Authorization اگر لازم است
        if endpoint.requiresAuth, let token = tokenStorage.accessToken, !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        // Body
        if let body = endpoint.bodyData {
            req.httpBody = body
        }

        // Logging
        if let body = req.httpBody, let s = String(data: body, encoding: .utf8) {
            print("➡️ \(req.httpMethod ?? "") \(url.absoluteString) body=\(s)")
        } else {
            print("➡️ \(req.httpMethod ?? "") \(url.absoluteString)")
        }

        return URLSession.shared.dataTaskPublisher(for: req)
            .tryMap { output -> Data in
                guard let http = output.response as? HTTPURLResponse else {
                    throw APIError.noData
                }
                let status = http.statusCode
                let text = String(data: output.data, encoding: .utf8) ?? "<empty>"
                print("⬅️ [\(status)] \(self.endpointName(endpoint)): \(text)")

                // موفقیت
                if (200..<300).contains(status) {
                    // 204: بدنه ندارد؛ برای دیکود کردن، یک JSON خالی بدهیم
                    return output.data.isEmpty ? Data("{}".utf8) : output.data
                }

                throw APIError.requestFailed(status)
            }
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { err -> Error in
                if case let DecodingError.dataCorrupted(ctx) = err {
                    print("🛑 DecodingError.dataCorrupted: \(ctx.debugDescription)")
                    return APIError.decodingFailed
                }
                if case let DecodingError.keyNotFound(key, _) = err {
                    print("🛑 DecodingError.keyNotFound: \(key.stringValue)")
                    return APIError.decodingFailed
                }
                if case let DecodingError.typeMismatch(_, ctx) = err {
                    print("🛑 DecodingError.typeMismatch: \(ctx.debugDescription)")
                    return APIError.decodingFailed
                }
                if case let DecodingError.valueNotFound(_, ctx) = err {
                    print("🛑 DecodingError.valueNotFound: \(ctx.debugDescription)")
                    return APIError.decodingFailed
                }
                return err
            }
            .eraseToAnyPublisher()
    }

    private func endpointName(_ e: APIEndpoint) -> String {
        switch e {
        case .login: return "login"
        case .register: return "register"
        case .refreshToken: return "refresh"
        case .changePassword: return "change-password"
        case .getUserProfile: return "userinfo"
        case .getNotes: return "notes"
        case .createNote: return "notes-create"
        case .updateNote: return "note-update"
        case .deleteNote: return "note-delete"
        }
    }
}


import Foundation

// همهٔ اندپوینت‌هایی که استفاده می‌کنیم
enum APIEndpoint {
    // Auth
    case login(LoginRequest)
    case register(RegisterRequest)
    case refreshToken(RefreshTokenRequest)
    case changePassword(ChangePasswordRequest)
    case getUserProfile

    // Notes
    case getNotes
    case createNote(NoteCreateRequest)
    case updateNote(String, NoteUpdateRequest)   // id به صورت String
    case deleteNote(String)
}

extension APIEndpoint {
    var method: String {
        switch self {
        case .login, .register, .refreshToken, .changePassword, .createNote:
            return "POST"
        case .getUserProfile, .getNotes:
            return "GET"
        case .updateNote:
            return "PATCH"
        case .deleteNote:
            return "DELETE"
        }
    }

    var path: String {
        switch self {
        // Auth
        case .login:                 return "/auth/token/"
        case .register:              return "/auth/register/"
        case .refreshToken:          return "/auth/token/refresh/"
        case .changePassword:        return "/auth/change-password/"
        case .getUserProfile:        return "/auth/userinfo/"

        // Notes
        case .getNotes:              return "/notes/"
        case .createNote:            return "/notes/"
        case .updateNote(let id, _): return "/notes/\(id)/"
        case .deleteNote(let id):    return "/notes/\(id)/"
        }
    }

    /// آیا این درخواست هدر Authorization لازم دارد؟
    var requiresAuth: Bool {
        switch self {
        case .login, .register, .refreshToken:
            return false
        default:
            return true
        }
    }

    /// بدنهٔ JSON (اگر داشته باشد)
    var bodyData: Data? {
        let enc = JSONEncoder()
        switch self {
        case .login(let b):           return try? enc.encode(b)
        case .register(let b):        return try? enc.encode(b)
        case .refreshToken(let b):    return try? enc.encode(b)
        case .changePassword(let b):  return try? enc.encode(b)
        case .createNote(let b):      return try? enc.encode(b)
        case .updateNote(_, let b):   return try? enc.encode(b)
        default:
            return nil
        }
    }
}


