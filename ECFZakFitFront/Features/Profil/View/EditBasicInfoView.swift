//
//  EditBasicInfoView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct EditBasicInfoView: View {
    @Bindable var viewModel: ProfileViewModel
    let user: UtilisateurDTO?
    
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Section Informations personnelles
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Informations personnelles")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.gray)
                        
                        VStack(spacing: 12) {
                            CustomTextField(
                                icon: "person.fill",
                                iconColor: .blue,
                                placeholder: "Prénom",
                                text: $firstName
                            )
                            
                            CustomTextField(
                                icon: "person.fill",
                                iconColor: .blue,
                                placeholder: "Nom",
                                text: $lastName
                            )
                            
                            CustomTextField(
                                icon: "envelope.fill",
                                iconColor: .blue,
                                placeholder: "Email",
                                text: $email,
                                keyboardType: .emailAddress,
                                autocapitalization: .never
                            )
                        }
                    }
                    
                    // Section Mot de passe
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Changer le mot de passe (optionnel)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.gray)
                        
                        VStack(spacing: 12) {
                            CustomSecureField(
                                icon: "lock.fill",
                                iconColor: .orange,
                                placeholder: "Nouveau mot de passe",
                                text: $password
                            )
                            .textContentType(.newPassword)
                            
                            CustomSecureField(
                                icon: "lock.fill",
                                iconColor: .orange,
                                placeholder: "Confirmer le mot de passe",
                                text: $confirmPassword
                            )
                            .textContentType(.newPassword)
                            
                            // Validation mot de passe
                            if !password.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    // Longueur minimale
                                    HStack(spacing: 8) {
                                        Image(systemName: password.count >= 8 ? "checkmark.circle.fill" : "xmark.circle.fill")
                                            .font(.system(size: 14))
                                            .foregroundColor(password.count >= 8 ? .green : .red)
                                        
                                        Text("Au moins 8 caractères")
                                            .font(.system(size: 13))
                                            .foregroundColor(password.count >= 8 ? .green : .red)
                                    }
                                    
                                    // Correspondance
                                    if !confirmPassword.isEmpty {
                                        HStack(spacing: 8) {
                                            Image(systemName: password == confirmPassword ? "checkmark.circle.fill" : "xmark.circle.fill")
                                                .font(.system(size: 14))
                                                .foregroundColor(password == confirmPassword ? .green : .red)
                                            
                                            Text("Les mots de passe correspondent")
                                                .font(.system(size: 13))
                                                .foregroundColor(password == confirmPassword ? .green : .red)
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                    
                    // Messages d'erreur
                    if let errorMessage = viewModel.errorMessage {
                        HStack(spacing: 12) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.red)
                            
                            Text(errorMessage)
                                .font(.system(size: 14))
                                .foregroundColor(.red)
                            
                            Spacer()
                        }
                        .padding(16)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                    }
                    
                    // Messages de succès
                    if let successMessage = viewModel.successMessage {
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.green)
                            
                            Text(successMessage)
                                .font(.system(size: 14))
                                .foregroundColor(.green)
                            
                            Spacer()
                        }
                        .padding(16)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(12)
                    }
                    
                    // Bouton Enregistrer
                    Button(action: {
                        Task {
                            await saveChanges()
                        }
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.9)
                            } else {
                                Text("Enregistrer les modifications")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            isFormValid && !viewModel.isLoading
                                ? Color.blue
                                : Color.gray.opacity(0.5)
                        )
                        .cornerRadius(12)
                    }
                    .disabled(!isFormValid || viewModel.isLoading)
                    
                    Spacer(minLength: 40)
                }
                .padding(20)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Informations de base")
                        .font(.system(size: 18, weight: .semibold))
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                    }
                }
            }
            .onAppear {
                loadUserData()
            }
            .onDisappear {
                viewModel.clearMessages()
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var isFormValid: Bool {
        let basicInfoValid = !firstName.isEmpty &&
                            !lastName.isEmpty &&
                            !email.isEmpty
        
        let passwordValid = password.isEmpty ||
                           (password.count >= 8 && password == confirmPassword)
        
        return basicInfoValid && passwordValid
    }
    
    // MARK: - Methods
    
    private func loadUserData() {
        if let user = user {
            firstName = user.firstName
            lastName = user.lastName
            email = user.email
        }
    }
    
    private func saveChanges() async {
        viewModel.clearMessages()
        
        // Vérifier si des changements ont été faits
        let hasChanges = firstName != user?.firstName ||
                        lastName != user?.lastName ||
                        email != user?.email ||
                        !password.isEmpty
        
        guard hasChanges else {
            dismiss()
            return
        }
        
        await viewModel.updateBasicInfo(
            firstName: firstName != user?.firstName ? firstName : nil,
            lastName: lastName != user?.lastName ? lastName : nil,
            email: email != user?.email ? email : nil,
            password: !password.isEmpty ? password : nil
        )
        
        if viewModel.errorMessage == nil {
            dismiss()
        }
    }
}



// MARK: - Custom SecureField Component

struct CustomSecureField: View {
    let icon: String
    let iconColor: Color
    let placeholder: String
    @Binding var text: String
    
    @State private var isSecure: Bool = true
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.1))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(iconColor)
            }
            
            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                        .textContentType(.none)
                } else {
                    TextField(placeholder, text: $text)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .textContentType(.none)
                }
            }
            .font(.system(size: 16))
            
            Button(action: { isSecure.toggle() }) {
                Image(systemName: isSecure ? "eye.slash.fill" : "eye.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    EditBasicInfoView(
        viewModel: ProfileViewModel(auth: AuthViewModel()),
        user: UtilisateurDTO(
            id: UUID(),
            email: "sebastien.ledev@gmail.com",
            firstName: "Sebastien",
            lastName: "ledev",
            yearOfBirth: nil,
            size: nil,
            weight: nil,
            gender: nil,
            frequencyOfActivity: nil,
            preferredFoodType: nil,
            bmr: nil,
            typeOfDailyActivity: nil,
            calorieDaily: nil,
            proteinDaily: nil,
            lipidDaily: nil,
            carbohydrateDaily: nil,
            objectivePersonal: nil
        )
    )
}
