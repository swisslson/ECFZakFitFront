//
//  Userservice.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import Foundation

final class UserService {
    static let shared = UserService()
    private let api = APIService.shared
    
    private init() {}
    
    // MARK: - Authentication
    func login(email: String, password: String) async throws -> String {
        let body = LoginRequest(email: email, password: password)
        let response: LoginResponse = try await api.post("/users/login", body: body)
        return response.token
    }
    
    func signUp(firstName: String, lastName: String, email: String, password: String) async throws -> UtilisateurDTO {
        let body = UserCreateDTO(
            email: email,
            password: password,
            firstName: firstName,
            lastName: lastName
        )
        return try await api.post("/users", body: body)
    }
    
    // MARK: - Profile
    func getProfile(token: String) async throws -> UtilisateurDTO {
        try await api.get("/users/profile", token: token)
    }
    
    // MARK: - Updates
    func updateBasicProfile(_ dto: UpdateBasicUserDTO, token: String) async throws -> UtilisateurDTO {
        try await api.patch("/users/profile", body: dto, token: token)
    }
    
    func updatePersonalProfile(_ dto: UpdatePersonalUserDTO, token: String) async throws -> UtilisateurDTO {
        try await api.patch("/users/profile/personal", body: dto, token: token)
    }
    
    func updatePreferences(_ dto: UpdatePreferencesDTO, token: String) async throws -> UtilisateurDTO {
        try await api.patch("/users/profile/preferedFoodType", body: dto, token: token)
    }
    
    func updateBMR(_ dto: UpdateBmrDTO, token: String) async throws -> UtilisateurDTO {
        try await api.patch("/users/profile/bmr", body: dto, token: token)
    }
}
