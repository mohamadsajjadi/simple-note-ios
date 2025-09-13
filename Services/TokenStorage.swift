import Foundation
import Combine

final class TokenStorage: ObservableObject {
    static let shared = TokenStorage()

    @Published private(set) var accessToken: String?
    @Published private(set) var refreshToken: String?
    @Published private(set) var isAuthenticated: Bool = false

    private init() {
        // اگر از Keychain/UserDefaults می‌خوانی، اینجا لود کن
        self.isAuthenticated = !(accessToken ?? "").isEmpty || !(refreshToken ?? "").isEmpty
    }

    // ذخیره هر دو توکن (بعد از لاگین)
    func saveTokens(access: String, refresh: String) {
        self.accessToken = access
        self.refreshToken = refresh
        self.isAuthenticated = true
        // در صورت نیاز: ذخیره در Keychain
    }

    // وقتی فقط access جدید می‌گیری (refresh)
    func saveAccess(_ access: String) {
        self.accessToken = access
        self.isAuthenticated = !(access.isEmpty) || !(refreshToken ?? "").isEmpty
    }

    // خروج از حساب
    func clearTokens() {
        accessToken = nil
        refreshToken = nil
        isAuthenticated = false
        // Keychain را هم پاک کن اگر استفاده می‌کنی
    }
}
