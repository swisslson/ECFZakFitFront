//
//  EditPreferencesView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct EditPreferencesView: View {
    @Bindable var viewModel: ProfileViewModel
    let user: UtilisateurDTO?
    
    @State private var preferredFoodType: UserTypePreferredPowerSupply?
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Type d'alimentation préféré", selection: $preferredFoodType) {
                        Text("Non défini").tag(nil as UserTypePreferredPowerSupply?)
                        ForEach(UserTypePreferredPowerSupply.allCases, id: \.self) { foodType in
                            Text(foodType.displayName).tag(foodType as UserTypePreferredPowerSupply?)
                        }
                    }
                    .pickerStyle(.inline)
                } header: {
                    Text("Préférences alimentaires")
                } footer: {
                    Text("Choisissez le type d'alimentation qui correspond le mieux à vos objectifs et préférences.")
                }
                
                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Préférences")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        Task {
                            await saveChanges()
                        }
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .onAppear {
                loadUserData()
            }
            .onDisappear {
                viewModel.clearMessages()
            }
            .overlay {
                if viewModel.isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    ProgressView()
                        .scaleEffect(1.5)
                }
            }
        }
    }
    
    private func loadUserData() {
        if let user = user {
            preferredFoodType = user.preferredFoodType
        }
    }
    
    private func saveChanges() async {
        viewModel.clearMessages()
        
        // Vérifier si des changements ont été faits
        let hasChanges = preferredFoodType != user?.preferredFoodType
        
        guard hasChanges else {
            dismiss()
            return
        }
        
        await viewModel.updatePreferences(preferredFoodType: preferredFoodType)
        
        if viewModel.errorMessage == nil {
            dismiss()
        }
    }
}

#Preview {
    EditPreferencesView(
        viewModel: ProfileViewModel(auth: AuthViewModel()),
        user: nil
    )
}
