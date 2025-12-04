//
//  LoginView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct LoginView: View {
    @Bindable var auth: AuthViewModel

    var body: some View {
        VStack(spacing: 20) {
                    Text("Connexion")
                        .font(.title)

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
                        Task { await auth.signIn() }
                    }) {
                        if auth.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Se connecter")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .disabled(auth.isLoading)

                    Button("Créer un compte") {
                        auth.showLogin = false
                        auth.showSignUp = true
                    }
                    .foregroundColor(.blue)
                }
                .padding()

    }
}

#Preview {
    LoginView(auth: AuthViewModel())
       
}
