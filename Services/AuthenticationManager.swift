import Foundation
import Combine

final class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: UserProfileResponse?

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

    func login(username: String, password: String) -> AnyPublisher<Bool, Error> {
        let req = LoginRequest(username: username, password: password)
        return apiService.request(.login(req), responseType: AuthResponse.self)
            .map { [weak self] auth in
                self?.tokenStorage.saveTokens(access: auth.access, refresh: auth.refresh)
                return true
            }
            .eraseToAnyPublisher()
    }

    // Register -> سپس login (چون /auth/register/ معمولاً توکن نمی‌دهد)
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

    func changePassword(oldPassword: String, newPassword: String) -> AnyPublisher<Bool, Error> {
        let req = ChangePasswordRequest(old_password: oldPassword, new_password: newPassword)
        return apiService.request(.changePassword(req), responseType: BaseResponse.self)
            .map { _ in true }
            .eraseToAnyPublisher()
    }

    func loadUserProfile() {
        apiService.request(.getUserProfile, responseType: UserProfileResponse.self)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] user in self?.currentUser = user }
            )
            .store(in: &cancellables)
    }

    func logout() {
        tokenStorage.clearTokens()
        currentUser = nil
    }
}
