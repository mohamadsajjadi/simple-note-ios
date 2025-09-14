import SwiftUI
import Combine

// MARK: - SettingsView (Button + Logout)
struct SettingsView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var showChangePassword = false
    @State private var isLoadingProfile = false

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(.systemBackground), Color(.secondarySystemBackground)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Settings")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.primary)

                            Text("Manage your account and security")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)

                        // User Profile Section
                        VStack(spacing: 12) {
                            if isLoadingProfile {
                                HStack {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                    Text("Loading profile...")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(18)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(Color(.secondarySystemBackground))
                                )
                                .padding(.horizontal, 20)
                            } else if let user = authManager.currentUser {
                                HStack(spacing: 12) {
                                    ZStack {
                                        Circle().fill(.blue.opacity(0.15))
                                        Image(systemName: "person.fill")
                                            .foregroundStyle(.blue)
                                    }
                                    .frame(width: 40, height: 40)

                                    VStack(alignment: .leading, spacing: 4) {
                                        // Username
                                        HStack {
                                            Text("Username:")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                            Text(user.username)
                                                .font(.headline)
                                                .foregroundStyle(.primary)
                                        }
                                        
                                        // Email
                                        HStack {
                                            Text("Email:")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                            Text(user.email.isEmpty ? "—" : user.email)
                                                .font(.subheadline)
                                                .foregroundStyle(.primary)
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    Capsule()
                                        .fill(authManager.isAuthenticated ? .green.opacity(0.2) : .red.opacity(0.2))
                                        .overlay(
                                            Text(authManager.isAuthenticated ? "Signed in" : "Signed out")
                                                .font(.caption).fontWeight(.semibold)
                                                .foregroundStyle(authManager.isAuthenticated ? .green : .red)
                                                .padding(.horizontal, 10)
                                        )
                                        .frame(height: 26)
                                }
                                .padding(18)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(Color(.secondarySystemBackground))
                                )
                                .padding(.horizontal, 20)
                            } else {
                                // Profile not loaded yet
                                HStack {
                                    Image(systemName: "exclamationmark.triangle")
                                        .foregroundStyle(.orange)
                                    Text("Profile not loaded")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    Button("Retry") {
                                        loadUserProfile()
                                    }
                                    .font(.caption)
                                    .buttonStyle(.bordered)
                                }
                                .padding(18)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(Color(.secondarySystemBackground))
                                )
                                .padding(.horizontal, 20)
                            }
                        }

                        // Change Password Button
                        Button {
                            showChangePassword = true
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "lock.rotation")
                                    .foregroundColor(.white)
                                    .frame(width: 20)
                                
                                Text("Change Password")
                                    .font(.system(size: 16, weight: .semibold))
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.7))
                                    .font(.system(size: 14, weight: .medium))
                            }
                            .padding(.vertical, 16)
                            .padding(.horizontal, 20)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .padding(.horizontal, 20)

                        // Logout Button
                        Button(role: .destructive) {
                            Haptics.error()
                            authManager.logout()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .foregroundColor(.white)
                                    .frame(width: 20)
                                
                                Text("Log Out")
                                    .font(.system(size: 16, weight: .semibold))
                                
                                Spacer()
                            }
                            .padding(.vertical, 16)
                            .padding(.horizontal, 20)
                            .background(
                                LinearGradient(
                                    colors: [Color.red, Color.red.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: .red.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showChangePassword) {
                ChangePasswordView()
                    .environmentObject(authManager)
            }
            .onAppear {
                loadUserProfile()
            }
            .refreshable {
                loadUserProfile()
            }
        }
    }
    
    private func loadUserProfile() {
        // اگر اطلاعات کاربر قبلاً لود شده، نیازی نیست دوباره درخواست بفرستیم
        guard authManager.currentUser == nil else { return }
        
        isLoadingProfile = true
        authManager.loadUserProfile()
        
        // بعد از 2 ثانیه، loading را متوقف کنیم (در صورتی که هنوز loading باشد)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isLoadingProfile = false
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthenticationManager())
}

// MARK: - Change Password Sheet (inside same file)
struct ChangePasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authManager: AuthenticationManager

    @State private var oldPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""

    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var successMessage: String?

    // Set محلی برای نگه‌داری ساবسکریپشن‌ها (قابل‌تغییر برای View)
    @State private var bag = Set<AnyCancellable>()

    @FocusState private var focused: Field?
    enum Field { case old, new, confirm }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Change Password")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                        Text("Keep your account safe by updating your password")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Card
                    VStack(spacing: 16) {
                        PasswordField("Current Password", text: $oldPassword)
                            .focused($focused, equals: .old)

                        PasswordField("New Password", text: $newPassword)
                            .focused($focused, equals: .new)

                        PasswordField("Confirm New Password", text: $confirmPassword)
                            .focused($focused, equals: .confirm)

                        if let errorMessage {
                            Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                                .font(.subheadline)
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if let successMessage {
                            Label(successMessage, systemImage: "checkmark.seal.fill")
                                .font(.subheadline)
                                .foregroundStyle(.green)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        Button(action: changePassword) {
                            HStack {
                                if isLoading { ProgressView().tint(.white) }
                                else { Image(systemName: "arrow.right") }
                                Text(isLoading ? "Changing…" : "Change Password")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                        }
                        .buttonStyle(PrimaryGradientButtonStyle(disabled: isLoading || !isFormValid))
                        .disabled(isLoading || !isFormValid)
                    }
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 6)
                    )
                }
                .padding(20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { focused = .old }
            }
        }
    }

    private var isFormValid: Bool {
        !oldPassword.isEmpty && !newPassword.isEmpty && !confirmPassword.isEmpty
    }

    private func changePassword() {
        errorMessage = nil
        successMessage = nil

        guard newPassword.count >= 8 else {
            errorMessage = "Password must be at least 8 characters"
            Haptics.error(); return
        }
        guard newPassword == confirmPassword else {
            errorMessage = "New passwords do not match"
            Haptics.error(); return
        }

        focused = nil
        isLoading = true

        authManager.changePassword(oldPassword: oldPassword, newPassword: newPassword)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                isLoading = false
                if case .failure(let error) = completion {
                    errorMessage = error.localizedDescription
                    Haptics.error()
                }
            } receiveValue: { _ in
                successMessage = "Password updated successfully."
                Haptics.success()
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { dismiss() }
            }
            .store(in: &bag) // ✅ دیگر خطای inout نمی‌دهد
    }
}

// MARK: - PasswordField with eye toggle
private struct PasswordField: View {
    let title: String
    @Binding var text: String
    @State private var isSecure = true

    init(_ title: String, text: Binding<String>) {
        self.title = title
        self._text = text
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "lock.fill")
                .foregroundStyle(.secondary)

            Group {
                if isSecure {
                    SecureField(title, text: $text)
                } else {
                    TextField(title, text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                }
            }

            Button {
                withAnimation(.easeInOut(duration: 0.15)) { isSecure.toggle() }
            } label: {
                Image(systemName: isSecure ? "eye.slash" : "eye")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.tertiarySystemFill))
        )
    }
}

// MARK: - A light filled style for plain TextField (renamed to avoid clashes)
private struct SettingsFilledTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
    }
}

// MARK: - Gradient Button Style
private struct PrimaryGradientButtonStyle: ButtonStyle {
    var disabled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return configuration.label
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
            .background(
                LinearGradient(
                    colors: disabled
                        ? [Color.gray.opacity(0.5), Color.gray.opacity(0.4)]
                        : [Color.accentColor, Color.accentColor.opacity(0.8)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                .brightness(pressed ? -0.05 : 0)
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: .black.opacity(disabled ? 0.0 : 0.15), radius: 10, x: 0, y: 6)
            .scaleEffect(pressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.15), value: pressed)
    }
}

// MARK: - Haptics
private enum Haptics {
    static func success() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
    static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}
