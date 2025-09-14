import Foundation
import Combine
import SwiftUI

class SettingsViewModel: ObservableObject {
    @Published var userProfile: UserProfileResponse?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    private var cancellables = Set<AnyCancellable>()

    func fetchUserProfile() {
        isLoading = true
        errorMessage = nil
        APIService.shared.request(.getUserProfile, responseType: UserProfileResponse.self)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] profile in
                self?.userProfile = profile
            }
            .store(in: &cancellables)
    }
}
