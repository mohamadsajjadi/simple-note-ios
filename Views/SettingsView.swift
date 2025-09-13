import SwiftUI
import Combine

import SwiftUI
import Combine

struct SettingsView: View {
    @EnvironmentObject var authManager: AuthenticationManager

    @State private var oldPassword = ""
    @State private var newPassword = ""
    @State private var confirmNewPassword = ""

    @State private var isChanging = false
    @State private var errorMessage: String?
    @State private var successMessage: String?

    @State private var changeCancellable: AnyCancellable?

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Change Password")) {
                    SecureField("Current Password", text: $oldPassword)
                        .textContentType(.password)

                    SecureField("New Password", text: $newPassword)
                        .textContentType(.newPassword)

                    SecureField("Confirm New Password", text: $confirmNewPassword)
                        .textContentType(.newPassword)

                    if let errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                    if let successMessage {
                        Text(successMessage)
                            .foregroundColor(.green)
                            .font(.caption)
                    }

                    Button(action: submitChange) {
                        HStack {
                            Text(isChanging ? "Changing..." : "Change Password")
                                .foregroundColor(.white)
                            Spacer()
                            Image(systemName: "arrow.right")
                                .foregroundColor(.white)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.primary)
                        .cornerRadius(10)
                    }
                    .disabled(isChanging)
                }

                Section {
                    Button(role: .destructive) {
                        authManager.logout()
                    } label: {
                        Text("Log Out")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func submitChange() {
        errorMessage = nil
        successMessage = nil

        if let err = authManager.validateNewPassword(newPassword, confirm: confirmNewPassword) {
            errorMessage = err
            return
        }

        isChanging = true

        changeCancellable = authManager
            .changePassword(oldPassword: oldPassword, newPassword: newPassword)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                isChanging = false
                if case .failure(let err) = completion {
                    errorMessage = err.localizedDescription
                }
            } receiveValue: { _ in
                successMessage = "Password updated successfully."
                oldPassword = ""
                newPassword = ""
                confirmNewPassword = ""
            }
    }
}

#Preview {
    SettingsView().environmentObject(AuthenticationManager())
}

// MARK: - Change Password View
struct ChangePasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var oldPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var successMessage: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Current Password")
                            .font(.headline)
                        
                        SecureField("Enter current password", text: $oldPassword)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("New Password")
                            .font(.headline)
                        
                        SecureField("Enter new password", text: $newPassword)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Confirm New Password")
                            .font(.headline)
                        
                        SecureField("Confirm new password", text: $confirmPassword)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                    
                    Button(action: changePassword) {
                        HStack {
                            Text(isLoading ? "Changing..." : "Change Password")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Image(systemName: "arrow.right")
                                .foregroundColor(.white)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.primary)
                        .cornerRadius(12)
                    }
                    .disabled(isLoading || !isFormValid)
                    
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                    
                    if let successMessage = successMessage {
                        Text(successMessage)
                            .foregroundColor(.green)
                            .font(.caption)
                    }
                }
                .padding()
                
                Spacer()
            }
            .navigationTitle("Change Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !oldPassword.isEmpty &&
        !newPassword.isEmpty &&
        !confirmPassword.isEmpty &&
        newPassword == confirmPassword
    }
    
    private func changePassword() {
        guard newPassword == confirmPassword else {
            errorMessage = "Passwords do not match"
            return
        }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        var cancellables = Set<AnyCancellable>()
        authManager.changePassword(oldPassword: oldPassword, newPassword: newPassword)
            .sink(
                receiveCompletion: { completion in
                    isLoading = false
                    if case .failure(let error) = completion {
                        errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { success in
                    successMessage = "Password changed successfully!"
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        dismiss()
                    }
                }
            )
            .store(in: &cancellables)
    }
}

// MARK: - Forgot Password View
struct ForgotPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var email = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var successMessage: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 20) {
                    Text("Enter your email address and we'll send you a link to reset your password.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email")
                            .font(.headline)
                        
                        TextField("Enter your email", text: $email)
                            .textFieldStyle(CustomTextFieldStyle())
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                    
                    Button(action: sendResetEmail) {
                        HStack {
                            Text(isLoading ? "Sending..." : "Send Reset Email")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Image(systemName: "arrow.right")
                                .foregroundColor(.white)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.primary)
                        .cornerRadius(12)
                    }
                    .disabled(isLoading || email.isEmpty)
                    
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                    
                    if let successMessage = successMessage {
                        Text(successMessage)
                            .foregroundColor(.green)
                            .font(.caption)
                    }
                }
                .padding()
                
                Spacer()
            }
            .navigationTitle("Forgot Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func sendResetEmail() {
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        var cancellables = Set<AnyCancellable>()
//        authManager.forgotPassword(email: email)
//            .sink(
//                receiveCompletion: { completion in
//                    isLoading = false
//                    if case .failure(let error) = completion {
//                        errorMessage = error.localizedDescription
//                    }
//                },
//                receiveValue: { success in
//                    successMessage = "Reset email sent! Check your inbox."
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
//                        dismiss()
//                    }
//                }
//            )
//            .store(in: &cancellables)
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthenticationManager())
}
