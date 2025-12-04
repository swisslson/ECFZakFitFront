//
//  SignupView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct SignupView: View {
    @Bindable var auth: AuthViewModel
    var body: some View {
        VStack(spacing: 20) {
            Text("Inscription")
                .font(.title)
            
            TextField("Prénom", text: $auth.firstName)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
            
            TextField("Nom", text: $auth.lastName)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
            
            TextField("Email", text: $auth.email)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()
            
            SecureField("Mot de passe", text: $auth.password)
                .textFieldStyle(.roundedBorder)
            
            if let error = auth.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button(action: {
                Task { await auth.signUp() }
            }) {
                if auth.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("S'inscrire")
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            .disabled(auth.isLoading)
            
            Button("Déjà un compte ?") {
                auth.showSignUp = false
                auth.showLogin = true
            }
            .foregroundColor(.blue)
        }
        .padding()
    }
}

#Preview {
    SignupView(auth: AuthViewModel())
    
}
