//
//  AuthContainerView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct AuthContainerView: View {
    @Bindable var auth: AuthViewModel

    var body: some View {
        VStack {
                    if auth.showLanding {
                        LandingView(auth: auth)
                    } else if auth.showLogin {
                        LoginView(auth: auth)
                    } else if auth.showSignUp {
                        SignupView(auth: auth)
                    }
                }
    }
}

#Preview {
    AuthContainerView(auth: AuthViewModel())
}
