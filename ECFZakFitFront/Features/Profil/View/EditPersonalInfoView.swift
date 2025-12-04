//
//  EditPersonalInfoView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct EditPersonalInfoView: View {
    @Bindable var viewModel: ProfileViewModel
    let user: UtilisateurDTO?
    
    @State private var yearOfBirth: String = ""
    @State private var size: String = ""
    @State private var weight: String = ""
    @State private var gender: UserGender?
    
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Informations physiques") {
                    Picker("Genre", selection: $gender) {
                        Text("Non défini").tag(nil as UserGender?)
                        ForEach(UserGender.allCases, id: \.self) { genderOption in
                            Text(genderOption.displayName).tag(genderOption as UserGender?)
                        }
                    }
                    
                    HStack {
                        Text("Année de naissance")
                        Spacer()
                        TextField("Ex: 1990", text: $yearOfBirth)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Taille (cm)")
                        Spacer()
                        TextField("Ex: 175", text: $size)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Poids (kg)")
                        Spacer()
                        TextField("Ex: 70", text: $weight)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                
                
                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Informations personnelles")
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
            if let year = user.yearOfBirth {
                yearOfBirth = String(year)
            }
            if let userSize = user.size {
                size = String(userSize)
            }
            if let userWeight = user.weight {
                weight = String(userWeight)
            }
            gender = user.gender
            
        }
    }
    
    private func saveChanges() async {
        viewModel.clearMessages()
        
        // Convertir les strings en Int
        let yearInt = Int(yearOfBirth)
        let sizeInt = Int(size)
        let weightInt = Int(weight)
        
        
        // Vérifier si des changements ont été faits
        let hasChanges = yearInt != user?.yearOfBirth ||
                        sizeInt != user?.size ||
                        weightInt != user?.weight ||
                        gender != user?.gender
                        
        guard hasChanges else {
            dismiss()
            return
        }
        
        await viewModel.updatePersonalInfo(
            yearOfBirth: yearInt,
            size: sizeInt,
            weight: weightInt,
            gender: gender,
            frequencyOfActivity: nil
        )
        
        if viewModel.errorMessage == nil {
            dismiss()
        }
    }
}

#Preview {
    EditPersonalInfoView(
        viewModel: ProfileViewModel(auth: AuthViewModel()),
        user: nil
    )
}
