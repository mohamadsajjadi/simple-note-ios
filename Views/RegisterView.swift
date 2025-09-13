import SwiftUI
import Combine

struct RegisterView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authManager: AuthenticationManager

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var successMessage: String?

    @State private var registerCancellable: AnyCancellable?

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        Text("Create Account")
                            .font(.largeTitle).fontWeight(.bold)
                            .foregroundColor(Color(red: 0.09, green: 0.05, blue: 0.15))
                        Text("Join us and start taking notes")
                            .font(.body).foregroundColor(.secondary)
                    }.padding(.top, 20)

                    // Form
                    VStack(spacing: 20) {
                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("First Name").font(.headline)
                                TextField("John", text: $firstName)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Last Name").font(.headline)
                                TextField("Doe", text: $lastName)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Username").font(.headline)
                            TextField("johndoe", text: $username)
                                .textFieldStyle(CustomTextFieldStyle())
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email").font(.headline)
                            TextField("john@example.com", text: $email)
                                .textFieldStyle(CustomTextFieldStyle())
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password").font(.headline)
                            SecureField("********", text: $password)
                                .textFieldStyle(CustomTextFieldStyle())
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Confirm Password").font(.headline)
                            SecureField("********", text: $confirmPassword)
                                .textFieldStyle(CustomTextFieldStyle())
                        }

                        Button(action: register) {
                            HStack {
                                Text(isLoading ? "Creating Account..." : "Register")
                                    .font(.headline).foregroundColor(.white)
                                Spacer()
                                Image(systemName: "arrow.right").foregroundColor(.white)
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.primary)
                            .cornerRadius(12)
                        }
                        .disabled(isLoading || !isFormValid)

                        if let errorMessage { Text(errorMessage).foregroundColor(.red).font(.caption) }
                        if let successMessage { Text(successMessage).foregroundColor(.green).font(.caption) }
                    }
                    .padding(.horizontal, 32)
                }
            }
            .navigationTitle("Register")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
    }

    private var isFormValid: Bool {
        !firstName.isEmpty && !lastName.isEmpty &&
        !username.isEmpty && !email.isEmpty &&
        !password.isEmpty && password == confirmPassword
    }

    private func register() {
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"; return
        }
        isLoading = true
        errorMessage = nil
        successMessage = nil

        registerCancellable = authManager.register(
            firstName: firstName, lastName: lastName,
            username: username, email: email, password: password
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { completion in
                isLoading = false
                if case .failure(let error) = completion {
                    errorMessage = error.localizedDescription
                }
            },
            receiveValue: { _ in
                successMessage = "Account created successfully!"
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { dismiss() }
            }
        )
    }
}

#Preview {
    RegisterView().environmentObject(AuthenticationManager())
}
