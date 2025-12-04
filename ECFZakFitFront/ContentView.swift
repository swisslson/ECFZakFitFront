//
//  ContentView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct ContentView: View {
    @State var auth: AuthViewModel
    @State var objectiveVM: ObjectiveViewModel
    
    init() {
        let authVM = AuthViewModel()
        self._auth = State(initialValue: authVM)
        self._objectiveVM = State(initialValue: ObjectiveViewModel(auth: authVM))
    }

    var body: some View {
        Group {
            if auth.isAuthenticated {
                TabView {
                   
                    HomeView(auth: auth, objectiveVM: objectiveVM)
                        .tabItem { Label("Accueil", systemImage: "house.fill") }
                    
                    NutritionView(auth: auth)
                        .tabItem { Label("Nutrition", systemImage: "leaf") }
                    
                    ActivityHomeView(
                        viewModel: ActivityViewModel(auth: auth, objectiveVM: objectiveVM)
                    )
                        .tabItem { Label("Fitness", systemImage: "figure.run") }
                    
                    ProgressViewTab(auth: auth)
                        .tabItem { Label("Progression", systemImage: "chart.line.uptrend.xyaxis") }
                    
                    ProfileView(auth: auth)
                        .tabItem { Label("Profil", systemImage: "person") }
                }
            } else {
                AuthContainerView(auth: auth)
            }
        }
    }
}

#Preview {
    ContentView()
}
