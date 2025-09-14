import Foundation
import Combine

final class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: UserProfileResponse?
    @Published var isLoadingProfile: Bool = false

    private let apiService = APIService.shared
    private let tokenStorage = TokenStorage.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        tokenStorage.$isAuthenticated
            .receive(on: DispatchQueue.main)
            .assign(to: \.isAuthenticated, on: self)
            .store(in: &cancellables)

        if tokenStorage.isAuthenticated {
            loadUserProfile()
        }
    }

    // MARK: - Login / Register
    func login(username: String, password: String) -> AnyPublisher<Bool, Error> {
        let req = LoginRequest(username: username, password: password)
        return apiService.request(.login(req), responseType: AuthResponse.self)
            .map { [weak self] auth in
                self?.tokenStorage.saveTokens(access: auth.access, refresh: auth.refresh)
                // بعد از لاگین موفق، اطلاعات کاربر را بارگذاری کنیم
                self?.loadUserProfile()
                return true
            }
            .eraseToAnyPublisher()
    }

    func register(firstName: String,
                  lastName: String,
                  username: String,
                  email: String,
                  password: String) -> AnyPublisher<Bool, Error> {
        let req = RegisterRequest(first_name: firstName,
                                  last_name: lastName,
                                  username: username,
                                  email: email,
                                  password: password)
        return apiService.request(.register(req), responseType: BaseResponse.self)
            .flatMap { [weak self] _ -> AnyPublisher<Bool, Error> in
                guard let self else {
                    return Just(false).setFailureType(to: Error.self).eraseToAnyPublisher()
                }
                return self.login(username: username, password: password)
            }
            .eraseToAnyPublisher()
    }

    // MARK: - Load User Profile
    func loadUserProfile() {
        // اگر در حال بارگذاری است، درخواست جدید نفرستیم
        guard !isLoadingProfile else { return }
        
        isLoadingProfile = true
        
        apiService.request(.getUserProfile, responseType: UserProfileResponse.self)
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                self?.isLoadingProfile = false
                if case .failure(let error) = completion {
                    print("❌ Failed to load user profile: \(error.localizedDescription)")
                    // در صورت خطا، currentUser را nil نکنیم تا اگر قبلاً داده‌ای داشتیم، نمایش داده شود
                }
            }, receiveValue: { [weak self] user in
                self?.currentUser = user
                print("✅ User profile loaded: \(user.username)")
            })
            .store(in: &cancellables)
    }

    func logout() {
        tokenStorage.clearTokens()
        currentUser = nil
        isLoadingProfile = false
    }

    // MARK: - Change Password

    /// اعتبارسنجی ساده‌ی رمز جدید
    func validateNewPassword(_ newPassword: String, confirm: String) -> String? {
        if newPassword.isEmpty || confirm.isEmpty { return "Fields cannot be empty" }
        if newPassword != confirm { return "New passwords do not match" }
        if newPassword.count < 8 { return "Password must be at least 8 characters" }
        return nil
    }

    /// تغییر رمز: از BaseResponse استفاده می‌کنیم تا نیاز به EmptyOK نباشد.
    /// اگر سرور 204 بدهد، APIService برای دیکود کردن یک `{}` برمی‌گرداند و اینجا با موفقیت map می‌کنیم.
    func changePassword(oldPassword: String, newPassword: String) -> AnyPublisher<Bool, Error> {
        let body = ChangePasswordRequest(old_password: oldPassword, new_password: newPassword)

        return apiService.request(.changePassword(body), responseType: BaseResponse.self)
            .map { _ in true }                  // صرف‌نظر از بدنه، موفقیت
            .eraseToAnyPublisher()
    }
}
