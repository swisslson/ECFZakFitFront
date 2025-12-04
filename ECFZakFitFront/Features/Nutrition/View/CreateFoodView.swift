//
//  CreateFoodView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct CreateFoodView: View {
    @Environment(\.dismiss) var dismiss
    @Bindable var viewModel: NutritionViewModel
    
    @State private var foodName: String = ""
    @State private var selectedCategory: CategoryFood = .vegetable
    @State private var selectedPreference: UserTypePreferredPowerSupply = .pescatarian
    @State private var calculationUnit: Int = 100
    @State private var calories: String = ""
    @State private var proteins: String = ""
    @State private var carbohydrates: String = ""
    @State private var lipids: String = ""
    @State private var showError = false
    
    var body: some View {
        NavigationStack {
            Form {
                // Section Informations de base
                Section("Informations de base") {
                    TextField("Nom de l'aliment", text: $foodName)
                        .textInputAutocapitalization(.sentences)
                    
                    Picker("Catégorie", selection: $selectedCategory) {
                        ForEach(CategoryFood.allCases, id: \.self) { category in
                            Text("\(category.icon) \(category.displayName)")
                                .tag(category)
                        }
                    }
                    
                    Picker("Préférence alimentaire", selection: $selectedPreference) {
                        ForEach(UserTypePreferredPowerSupply.allCases, id: \.self) { preference in
                            Text(preference.displayName).tag(preference)
                        }
                    }
                }
                
                // Section Unité de calcul
                Section {
                    Picker("Unité de calcul", selection: $calculationUnit) {
                        Text("Par unité").tag(1)
                        Text("Pour 100g").tag(100)
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Unité de calcul")
                } footer: {
                    Text(calculationUnit == 100
                         ? "Les valeurs nutritionnelles seront calculées pour 100 grammes"
                         : "Les valeurs nutritionnelles seront calculées par unité")
                }
                
                // Section Valeurs nutritionnelles
                Section {
                    HStack {
                        Image(systemName: "flame.fill")
                            .foregroundStyle(.orange)
                            .frame(width: 30)
                        Text("Calories")
                            .frame(width: 80, alignment: .leading)
                        Spacer()
                        TextField("0", text: $calories)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("kcal")
                            .foregroundStyle(.secondary)
                            .frame(width: 40, alignment: .leading)
                    }
                    
                    HStack {
                        Image(systemName: "drop.fill")
                            .foregroundStyle(.red)
                            .frame(width: 30)
                        Text("Protéines")
                            .frame(width: 80, alignment: .leading)
                        Spacer()
                        TextField("0", text: $proteins)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("g")
                            .foregroundStyle(.secondary)
                            .frame(width: 40, alignment: .leading)
                    }
                    
                    HStack {
                        Image(systemName: "drop.fill")
                            .foregroundStyle(.purple)
                            .frame(width: 30)
                        Text("Lipides")
                            .frame(width: 80, alignment: .leading)
                        Spacer()
                        TextField("0", text: $lipids)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("g")
                            .foregroundStyle(.secondary)
                            .frame(width: 40, alignment: .leading)
                    }
                    
                    HStack {
                        Image(systemName: "circle.fill")
                            .foregroundStyle(.yellow)
                            .frame(width: 30)
                        Text("Glucides")
                            .frame(width: 80, alignment: .leading)
                        Spacer()
                        TextField("0", text: $carbohydrates)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("g")
                            .foregroundStyle(.secondary)
                            .frame(width: 40, alignment: .leading)
                    }
                } header: {
                    Text("Valeurs nutritionnelles")
                } footer: {
                    Text("Pour \(calculationUnit == 100 ? "100 grammes" : "1 unité")")
                }
                
                // Bouton Valider
                Section {
                    Button {
                        createFood()
                    } label: {
                        if viewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Créer l'aliment")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(!isFormValid || viewModel.isLoading)
                }
            }
            .navigationTitle("Nouvel aliment")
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
        guard !foodName.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        
        guard let caloriesValue = Double(calories), caloriesValue >= 0 else { return false }
        guard let proteinsValue = Double(proteins), proteinsValue >= 0 else { return false }
        guard let lipidsValue = Double(lipids), lipidsValue >= 0 else { return false }
        guard let carbohydratesValue = Double(carbohydrates), carbohydratesValue >= 0 else { return false }
        
        return true
    }
    
    // MARK: - Create Food
    private func createFood() {
        guard let caloriesValue = Double(calories),
              let proteinsValue = Double(proteins),
              let lipidsValue = Double(lipids),
              let carbohydratesValue = Double(carbohydrates) else {
            return
        }
        
        Task {
            await viewModel.createFood(
                name: foodName,
                category: selectedCategory,
                categoryPreference: selectedPreference,
                calories: caloriesValue,
                proteins: proteinsValue,
                carbohydrates: carbohydratesValue,
                lipids: lipidsValue,
                calculationUnit: calculationUnit
            )
        }
    }
    
}
