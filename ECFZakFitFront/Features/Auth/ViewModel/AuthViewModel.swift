//
//  AuthViewModel.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//
import Foundation
import SwiftUI
import Observation

@Observable
class AuthViewModel {
    // MARK: - Properties
    
    var isAuthenticated = false
    var currentUser: UtilisateurDTO?
    
    var token: String? {
        didSet {
            if let token = token {
                UserDefaults.standard.set(token, forKey: "authToken")
            } else {
                UserDefaults.standard.removeObject(forKey: "authToken")
            }
        }
    }
    
    var showLanding: Bool = true
    var showSignUp: Bool = false
    var showLogin: Bool = false
    
    var firstName = ""
    var lastName = ""
    var email = ""
    var password = ""
    
    var errorMessage: String?
    var isLoading = false
    
    // MARK: - Initialization
    
    init() {
        if let savedToken = UserDefaults.standard.string(forKey: "authToken") {
            self.token = savedToken
            Task {
                await loadProfile()
            }
        }
    }
    
    // MARK: - Authentication
    
    @MainActor
    func signIn() async {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Veuillez remplir tous les champs"
            return
        }
        
        guard isValidEmail(email) else {
            errorMessage = "Email invalide"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let token = try await UserService.shared.login(email: email, password: password)
            self.token = token
            await loadProfile()
            
            if isAuthenticated {
                resetForm()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    @MainActor
    func signUp() async {
        guard !firstName.isEmpty, !lastName.isEmpty, !email.isEmpty, !password.isEmpty else {
            errorMessage = "Veuillez remplir tous les champs"
            return
        }
        
        guard isValidEmail(email) else {
            errorMessage = "Veuillez entrer un email valide"
            return
        }
        
        guard password.count >= 8 else {
            errorMessage = "Le mot de passe doit contenir au moins 8 caractères"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            _ = try await UserService.shared.signUp(
                firstName: firstName,
                lastName: lastName,
                email: email,
                password: password
            )
            
            await signIn()
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
    
    @MainActor
    func loadProfile() async {
        guard let token = token else {
            isAuthenticated = false
            return
        }
        
        do {
            let user = try await UserService.shared.getProfile(token: token)
            currentUser = user
            isAuthenticated = true
        } catch {
            signOut()
            errorMessage = "Session expirée, veuillez vous reconnecter"
        }
    }
    
    @MainActor
    func signOut() {
        token = nil
        currentUser = nil
        isAuthenticated = false
        resetForm()
        showLanding = true
        showLogin = false
        showSignUp = false
    }
    
    // MARK: - Helpers
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegEx).evaluate(with: email)
    }
    
    private func resetForm() {
        email = ""
        password = ""
        firstName = ""
        lastName = ""
        errorMessage = nil
    }
}
