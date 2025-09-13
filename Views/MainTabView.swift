//import SwiftUI
//
//// MARK: - Main Tab View
//struct MainTabView: View {
//    @StateObject private var homeViewModel = HomeViewModel()
//    @EnvironmentObject var authManager: AuthenticationManager
//    
//    var body: some View {
//        TabView {
//            HomeView()
//                .environmentObject(homeViewModel)
//                .tabItem {
//                    Image(systemName: "house.fill")
//                    Text("Home")
//                }
//            
//            SettingsView()
//                .environmentObject(authManager)
//                .tabItem {
//                    Image(systemName: "gear")
//                    Text("Settings")
//                }
//        }
//        .accentColor(.primary)
//    }
//}
//
//#Preview {
//    HomeView().environmentObject(HomeViewModel())
//}

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var homeViewModel: HomeViewModel

    var body: some View {
        TabView {
            HomeView()
                .environmentObject(homeViewModel)
                .tabItem { Label("Home", systemImage: "house") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthenticationManager())
        .environmentObject(HomeViewModel())
}
