////
////  test2App.swift
////  test2
////
////  Created by Erfan on 9/13/25.
////
//
//import SwiftUI
//
//@main
//struct test2App: App {
//    var body: some Scene {
//        WindowGroup {
//            OnboardingView()
//        }
//    }
//}


import SwiftUI

@main
struct test2App: App {
    @StateObject private var authManager = AuthenticationManager()
    @StateObject private var homeVM = HomeViewModel()

    var body: some Scene {
        WindowGroup {
            Group {
                if authManager.isAuthenticated {
                    MainTabView()
                        .environmentObject(homeVM)
                        .environmentObject(authManager)
                } else {
                    OnboardingView()
                        .environmentObject(authManager)
                }
            }
        }
    }
}

