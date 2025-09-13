//import Foundation
//
//// MARK: - Token Storage
//class TokenStorage: ObservableObject {
//    static let shared = TokenStorage()
//    
//    private let accessTokenKey = "access_token"
//    private let refreshTokenKey = "refresh_token"
//    
//    @Published var isAuthenticated = false
//    
//    private init() {
//        checkAuthenticationStatus()
//    }
//    
//    func saveTokens(access: String, refresh: String) {
//        UserDefaults.standard.set(access, forKey: accessTokenKey)
//        UserDefaults.standard.set(refresh, forKey: refreshTokenKey)
//        isAuthenticated = true
//    }
//    
//    func getAccessToken() -> String? {
//        return UserDefaults.standard.string(forKey: accessTokenKey)
//    }
//    
//    func getRefreshToken() -> String? {
//        return UserDefaults.standard.string(forKey: refreshTokenKey)
//    }
//    
//    func clearTokens() {
//        UserDefaults.standard.removeObject(forKey: accessTokenKey)
//        UserDefaults.standard.removeObject(forKey: refreshTokenKey)
//        isAuthenticated = false
//    }
//    
//    private func checkAuthenticationStatus() {
//        isAuthenticated = getAccessToken() != nil
//    }
//}

import Foundation
import Combine

final class TokenStorage: ObservableObject {
    static let shared = TokenStorage()

    private let accessTokenKey = "access_token"
    private let refreshTokenKey = "refresh_token"

    @Published var isAuthenticated: Bool = false

    private init() {
        isAuthenticated = getAccessToken() != nil
    }

    func saveTokens(access: String, refresh: String) {
        UserDefaults.standard.set(access, forKey: accessTokenKey)
        UserDefaults.standard.set(refresh, forKey: refreshTokenKey)
        isAuthenticated = true
    }

    func getAccessToken() -> String? {
        UserDefaults.standard.string(forKey: accessTokenKey)
    }

    func getRefreshToken() -> String? {
        UserDefaults.standard.string(forKey: refreshTokenKey)
    }

    func clearTokens() {
        UserDefaults.standard.removeObject(forKey: accessTokenKey)
        UserDefaults.standard.removeObject(forKey: refreshTokenKey)
        isAuthenticated = false
    }
}
