//import Foundation
//
//// MARK: - Authentication Models
//struct LoginRequest: Codable {
//    let username: String
//    let password: String
//}
//
//struct RegisterRequest: Codable {
//    let first_name: String
//    let last_name: String
//    let username: String
//    let email: String
//    let password: String
//}
//
//struct ForgotPasswordRequest: Codable {
//    let email: String
//}
//
//struct ResetPasswordRequest: Codable {
//    let token: String
//    let new_password: String
//}
//
//struct ChangePasswordRequest: Codable {
//    let old_password: String
//    let new_password: String
//}
//
//struct RefreshTokenRequest: Codable {
//    let refresh: String
//}
//
//struct AuthResponse: Codable {
//    let access: String
//    let refresh: String
//}
//
//struct BaseResponse: Codable {
//    let detail: String?
//}
//
//struct UserProfileResponse: Codable {
//    let id: String
//    let email: String
//    let username: String
//    let first_name: String
//    let last_name: String
//    let avatar: String?
//}


import Foundation

struct LoginRequest: Codable {
    let username: String
    let password: String
}

struct RegisterRequest: Codable {
    let first_name: String
    let last_name: String
    let username: String
    let email: String
    let password: String
}

struct ForgotPasswordRequest: Codable { let email: String }
struct ResetPasswordRequest: Codable { let token: String; let new_password: String }
struct ChangePasswordRequest: Codable { let old_password: String; let new_password: String }
struct RefreshTokenRequest: Codable { let refresh: String }

struct AuthResponse: Codable {
    let access: String
    let refresh: String
}

struct BaseResponse: Codable { let detail: String? }

struct UserProfileResponse: Codable {
    let id: String
    let email: String
    let username: String
    let first_name: String
    let last_name: String
    let avatar: String?
}
