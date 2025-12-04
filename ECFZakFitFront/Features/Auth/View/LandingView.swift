//
//  LandingView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct LandingView: View {
    @Bindable var auth: AuthViewModel
    var body: some View {
        VStack(spacing: 20) {
                    Text("Bienvenue")
                        .font(.largeTitle)

                    Button("Se connecter") {
                        auth.showLanding = false
                        auth.showLogin = true
                    }

                    Button("Créer un compte") {
                        auth.showLanding = false
                        auth.showSignUp = true
                    }
                }
                .padding()
    }
}

#Preview {
    LandingView(auth: AuthViewModel())
}
