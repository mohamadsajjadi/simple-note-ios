

import SwiftUI

// MARK: - Onboarding View
struct OnboardingView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var currentPage = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Page indicator
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? Color.primary : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.top, 50)
                
                // Content
                TabView(selection: $currentPage) {
                    OnboardingPage(
                        title: "Welcome to Simple Note",
                        subtitle: "Capture your ideas and thoughts effortlessly",
                        imageName: "note.text",
                        color: Color(red: 1.0, green: 0.98, blue: 0.77) // Light Yellow
                    )
                    .tag(0)
                    
                    OnboardingPage(
                        title: "Organize Your Notes",
                        subtitle: "Keep your notes organized and easily searchable",
                        imageName: "folder.fill",
                        color: Color(red: 0.89, green: 0.96, blue: 1.0) // Light Blue
                    )
                    .tag(1)
                    
                    OnboardingPage(
                        title: "Access Anywhere",
                        subtitle: "Your notes are synced across all your devices",
                        imageName: "icloud.fill",
                        color: Color(red: 0.91, green: 0.96, blue: 0.91) // Light Green
                    )
                    .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                // Get Started Button
                NavigationLink(destination: LoginView()) {
                    Text("Get Started")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.primary)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct OnboardingPage: View {
    let title: String
    let subtitle: String
    let imageName: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon
            Image(systemName: imageName)
                .font(.system(size: 80))
                .foregroundColor(.primary)
                .frame(width: 120, height: 120)
                .background(color)
                .cornerRadius(60)
            
            // Text
            VStack(spacing: 16) {
                Text(title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AuthenticationManager())
}
