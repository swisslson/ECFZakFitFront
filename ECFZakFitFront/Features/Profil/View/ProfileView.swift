//
//  ProfileView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct ProfileView: View {
    @Bindable var auth: AuthViewModel
    @State private var viewModel: ProfileViewModel
    @State private var objectiveViewModel: ObjectiveViewModel
    
    init(auth: AuthViewModel) {
        self.auth = auth
        self._viewModel = State(initialValue: ProfileViewModel(auth: auth))
        self._objectiveViewModel = State(initialValue: ObjectiveViewModel(auth: auth))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    if let user = auth.currentUser {
                        // En-tête utilisateur
                        ProfileHeaderView(user: user)
                        
                        // Informations personnelles
                        PersonalInfoSectionView(
                            user: user,
                            onEdit: { viewModel.showEditPersonalInfo = true }
                        )
                        
                        // Objectifs personnels
                        ObjectivesSectionView(
                            viewModel: objectiveViewModel,
                            onEdit: { objectiveViewModel.showEditObjectives = true }
                        )
                        
                        // Préférence alimentaire
                        FoodPreferenceSectionView(
                            user: user,
                            onEdit: { viewModel.showEditPreferences = true }
                        )
                        
                        // Apport quotidien
                        DailyIntakeSectionView(
                            user: user,
                            onEdit: { viewModel.showEditBMR = true }
                        )
                        
                        Spacer(minLength: 40)
                    }
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("profil")
                        .font(.system(size: 20, weight: .bold))
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        auth.signOut()
                    }) {
                        Image(systemName: "power")
                            .font(.system(size: 22))
                            .foregroundColor(.red)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.showEditBasicInfo = true
                    }) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 22))
                            .foregroundColor(.black)
                    }
                }
            }
            .task {
                if auth.currentUser == nil {
                    await auth.loadProfile()
                }
                if objectiveViewModel.currentObjectives.isEmpty {
                    await objectiveViewModel.loadCurrentObjectives()
                }
            }
            .sheet(isPresented: $viewModel.showEditBasicInfo) {
                EditBasicInfoView(viewModel: viewModel, user: auth.currentUser)
            }
            .sheet(isPresented: $viewModel.showEditPersonalInfo) {
                EditPersonalInfoView(viewModel: viewModel, user: auth.currentUser)
            }
            .sheet(isPresented: $viewModel.showEditPreferences) {
                EditPreferencesView(viewModel: viewModel, user: auth.currentUser)
            }
            .sheet(isPresented: $viewModel.showEditBMR) {
                EditBMRView(viewModel: viewModel, user: auth.currentUser)
            }
            .sheet(isPresented: $objectiveViewModel.showEditObjectives) {
                EditObjectivesView(viewModel: objectiveViewModel)
            }
        }
    }
}

#Preview {
    ProfileView(auth: AuthViewModel())
}
