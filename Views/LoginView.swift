import SwiftUI
import Combine

struct LoginView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var username = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showRegister = false

    // مهم: سابسکریپشن را نگه‌دار
    @State private var loginCancellable: AnyCancellable?

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 16) {
                    Text("Let's Login")
                        .font(.largeTitle).fontWeight(.bold)
                        .foregroundColor(Color(red: 0.09, green: 0.05, blue: 0.15))
                    Text("And notes your idea")
                        .font(.body).foregroundColor(.secondary)
                }
                .padding(.top, 60)
                .padding(.horizontal, 32)

                // Form
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Username")
                            .font(.headline)
                            .foregroundColor(Color(red: 0.09, green: 0.05, blue: 0.15))
                        TextField("Example: johndoe", text: $username)
                            .textFieldStyle(CustomTextFieldStyle())
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.headline)
                            .foregroundColor(Color(red: 0.09, green: 0.05, blue: 0.15))
                        SecureField("********", text: $password)
                            .textFieldStyle(CustomTextFieldStyle())
                    }

                    Button(action: login) {
                        HStack {
                            Text(isLoading ? "Logging in..." : "Login")
                                .font(.headline).foregroundColor(.white)
                            Spacer()
                            Image(systemName: "arrow.right").foregroundColor(.white)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.primary)
                        .cornerRadius(12)
                    }
                    .disabled(isLoading || username.isEmpty || password.isEmpty)

                    if let errorMessage {
                        Text(errorMessage).foregroundColor(.red).font(.caption)
                    }

                    // Divider
                    HStack {
                        Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 1)
                        Text("Or").foregroundColor(.gray).padding(.horizontal, 16)
                        Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 1)
                    }

                    Button { showRegister = true } label: {
                        Text("Don't have any account? Register here")
                            .foregroundColor(.primary).font(.body)
                    }
                }
                .padding(.horizontal, 32)
                .padding(.top, 40)

                Spacer()
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showRegister) {
            RegisterView()
                .environmentObject(authManager) // در صورت نیاز
        }
    }

    private func login() {
        isLoading = true
        errorMessage = nil

        loginCancellable = authManager.login(username: username, password: password)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { completion in
                    isLoading = false
                    if case .failure(let error) = completion {
                        errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { _ in
                    // موفق شد → روت اپ خودش به MainTabView سوییچ می‌کند
                }
            )
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
    }
}

#Preview {
    LoginView().environmentObject(AuthenticationManager())
}
