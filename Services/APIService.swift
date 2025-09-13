// APIService.swift
import Foundation
import Combine
import os

/// لاگر ساخت‌یافته برای شبکه
private let netLog = Logger(subsystem: "com.your.bundle", category: "network")

final class APIService: ObservableObject {
    static let shared = APIService()
    private init() {}

    // TODO: اگر مسیر پایه فرق دارد، این را عوض کن
    private let baseURL = "https://simple.darkube.app/api"
    private let session = URLSession.shared

    /// متد عمومی برای همه‌ی درخواست‌ها + لاگ کامل
    func request<T: Decodable>(_ endpoint: APIEndpoint, responseType: T.Type) -> AnyPublisher<T, Error> {
        guard let url = URL(string: baseURL + endpoint.path) else {
            return Fail(error: APIError.invalidURL).eraseToAnyPublisher()
        }

        var req = URLRequest(url: url)
        req.httpMethod = endpoint.method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if endpoint.requiresAuth, let token = TokenStorage.shared.getAccessToken() {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body = endpoint.bodyData {
            req.httpBody = body
        }

        // ⬅️ قبل از ارسال: URL/متد/هدرها/بادی
        if let body = req.httpBody, let bodyStr = String(data: body, encoding: .utf8), !bodyStr.isEmpty {
            netLog.debug("➡️ \(req.httpMethod ?? "?") \(req.url!.absoluteString) body=\(bodyStr, privacy: .public)")
        } else {
            netLog.debug("➡️ \(req.httpMethod ?? "?") \(req.url!.absoluteString)")
        }

        let decoder = JSONDecoder()
        // اگر تاریخ‌ها ISO8601 هستند، این خط را باز کن:
        // decoder.dateDecodingStrategy = .iso8601

        return session.dataTaskPublisher(for: req)
            // لاگ پاسخ خام + کد وضعیت
            .handleEvents(receiveOutput: { output in
                let code = (output.response as? HTTPURLResponse)?.statusCode ?? -1
                if let s = String(data: output.data, encoding: .utf8), !s.isEmpty {
                    netLog.debug("⬅️ [\(code)] \(req.url!.lastPathComponent): \(s, privacy: .public)")
                } else {
                    netLog.debug("⬅️ [\(code)] \(req.url!.lastPathComponent): <no body>")
                }
            })
            // نگاشت خطاهای HTTP
            .tryMap { output in
                guard let resp = output.response as? HTTPURLResponse else {
                    throw APIError.noData
                }
                guard 200..<300 ~= resp.statusCode else {
                    throw APIError.requestFailed(resp.statusCode)
                }
                return output.data
            }
            // تحملِ بدنه‌ی خالی برای بعضی ریسپانس‌ها (مثل 201 بدون JSON)
            .tryMap { data -> Data in
                if data.isEmpty {
                    // اگر مدلِ مقصد T بدنه نمی‌خواهد، می‌شود یک JSON خالی ایمن ساخت.
                    // برای مثال BaseResponse: {"detail":null}
                    if T.self == BaseResponse.self {
                        let stub = try JSONEncoder().encode(BaseResponse(detail: nil))
                        return stub
                    }
                }
                return data
            }
            .decode(type: T.self, decoder: decoder)
            .eraseToAnyPublisher()
    }
}

enum APIEndpoint {
    case login(LoginRequest)                    // POST /auth/token/
    case register(RegisterRequest)              // POST /auth/register/
    case changePassword(ChangePasswordRequest)  // POST /auth/change-password/
    case refreshToken(RefreshTokenRequest)      // POST /auth/token/refresh/
    case getUserProfile                         // GET  /auth/userinfo/

    case getNotes                               // GET  /notes/
    case createNote(NoteCreateRequest)          // POST /notes/
    case updateNote(String, NoteUpdateRequest)  // PATCH /notes/{id}/
    case deleteNote(String)                     // DELETE /notes/{id}/

    var path: String {
        switch self {
        case .login:                 return "/auth/token/"
        case .register:              return "/auth/register/"
        case .changePassword:        return "/auth/change-password/"
        case .refreshToken:          return "/auth/token/refresh/"
        case .getUserProfile:        return "/auth/userinfo/"
        case .getNotes:              return "/notes/"
        case .createNote:            return "/notes/"
        case .updateNote(let id, _): return "/notes/\(id)/"
        case .deleteNote(let id):    return "/notes/\(id)/"
        }
    }

    var method: String {
        switch self {
        case .login, .register, .changePassword, .refreshToken, .createNote:
            return "POST"
        case .getUserProfile, .getNotes:
            return "GET"
        case .updateNote:
            return "PATCH"
        case .deleteNote:
            return "DELETE"
        }
    }

    var requiresAuth: Bool {
        switch self {
        case .getUserProfile, .getNotes, .createNote, .updateNote, .deleteNote, .changePassword:
            return true
        default:
            return false
        }
    }

    var bodyData: Data? {
        let encoder = JSONEncoder()
        switch self {
        case .login(let body):            return try? encoder.encode(body)
        case .register(let body):         return try? encoder.encode(body)
        case .changePassword(let body):   return try? encoder.encode(body)
        case .refreshToken(let body):     return try? encoder.encode(body)
        case .createNote(let body):       return try? encoder.encode(body)
        case .updateNote(_, let body):    return try? encoder.encode(body)
        default:                          return nil
        }
    }
}


