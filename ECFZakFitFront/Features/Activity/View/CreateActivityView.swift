//
//  CreateActivityView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct CreateActivityView: View {
    @Environment(\.dismiss) var dismiss
    @Bindable var viewModel: ActivityViewModel
    
    @State private var selectedType: TypeOfActivityDTO?
    @State private var activityName: String = ""
    @State private var duration: String = ""
    @State private var caloriesBurned: String = ""
    @State private var showError: Bool = false
    
    var body: some View {
        NavigationStack {
            Form {
                // Section Type
                Section {
                    Picker("Type d'activité", selection: $selectedType) {
                        Text("Sélectionner un type").tag(nil as TypeOfActivityDTO?)
                        ForEach(viewModel.availableTypes) { type in
                            HStack {
                                Image(systemName: type.name.icon)
                                Text(type.name.displayName)
                            }
                            .tag(type as TypeOfActivityDTO?)
                        }
                    }
                    .pickerStyle(.navigationLink)
                } header: {
                    Text("Type d'activité")
                }
                
                // Section Nom
                Section {
                    TextField("Nom de l'activité", text: $activityName)
                        .textInputAutocapitalization(.sentences)
                } header: {
                    Text("Nom")
                } footer: {
                    Text("Exemple: Course matinale, Séance yoga, etc.")
                }
                
                // Section Durée
                Section {
                    HStack {
                        TextField("0", text: $duration)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                        
                        Text("minutes")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Durée")
                }
                
                // Section Calories
                Section {
                    HStack {
                        TextField("0", text: $caloriesBurned)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                        
                        Text("kcal")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Calories brûlées")
                }
                
                // Section Estimation (optionnelle)
                if let selectedType = selectedType, !duration.isEmpty {
                    Section {
                        CalorieEstimationView(
                            activityType: selectedType.name,
                            duration: Int(duration) ?? 0
                        )
                    } header: {
                        Text("Estimation")
                    }
                }
                
                // Bouton Créer
                Section {
                    Button {
                        createActivity()
                    } label: {
                        if viewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Créer l'activité")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(!isFormValid || viewModel.isLoading)
                }
            }
            .navigationTitle("Nouvelle activité")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
            }
            .alert("Erreur", isPresented: $showError) {
                Button("OK") {
                    viewModel.clearMessages()
                }
            } message: {
                Text(viewModel.errorMessage ?? "Une erreur est survenue")
            }
            .task {
                await viewModel.loadAvailableTypes()
            }
            .onChange(of: viewModel.successMessage) { oldValue, newValue in
                if newValue != nil {
                    dismiss()
                }
            }
            .onChange(of: viewModel.errorMessage) { oldValue, newValue in
                if newValue != nil {
                    showError = true
                }
            }
        }
    }
    
    // MARK: - Form Validation
    private var isFormValid: Bool {
        guard selectedType != nil,
              !activityName.trimmingCharacters(in: .whitespaces).isEmpty,
              let durationValue = Int(duration), durationValue > 0,
              let caloriesValue = Int(caloriesBurned), caloriesValue > 0 else {
            return false
        }
        return true
    }
    
    // MARK: - Create Activity
    private func createActivity() {
        guard let selectedType = selectedType,
              let typeID = selectedType.id,
              let durationValue = Int(duration),
              let caloriesValue = Int(caloriesBurned) else {
            return
        }
        
        Task {
            await viewModel.createActivity(
                typeID: typeID,
                duration: durationValue,
                caloriesBurned: caloriesValue,
                name: activityName
            )
        }
    }
}

// MARK: - Calorie Estimation View
struct CalorieEstimationView: View {
    let activityType: NameOfActivity
    let duration: Int
    
    var estimatedCalories: Int {
        // Estimation approximative en kcal/min
        let caloriesPerMinute: Double = switch activityType {
        case .cardio: 10.0
        case .bodybuilding: 6.0
        case .yoga: 3.0
        }
        
        return Int(caloriesPerMinute * Double(duration))
    }
    
    var body: some View {
        HStack {
            Image(systemName: "info.circle")
                .foregroundStyle(.blue)
            
            Text("Estimation pour \(duration) min")
                .font(.subheadline)
            
            Spacer()
            
            Text("~\(estimatedCalories) kcal")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.blue)
        }
    }
}

// MARK: - Preview
#Preview {
    CreateActivityView(
        viewModel: ActivityViewModel(
            auth: AuthViewModel(),
            objectiveVM: ObjectiveViewModel(auth: AuthViewModel())
        )
    )
}
