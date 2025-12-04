//
//  CreateMealView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct CreateMealView: View {
    @Environment(\.dismiss) var dismiss
    @Bindable var viewModel: NutritionViewModel
    
    @State private var mealName: String = ""
    @State private var selectedType: TypeOfMeal = .lunch
    @State private var selectedIngredients: [SelectedIngredient] = []
    @State private var showFoodPicker = false
    @State private var showError = false
    
    var body: some View {
        NavigationStack {
            Form {
                // Section Nom et Type
                Section {
                    TextField("Nom du repas", text: $mealName)
                        .textInputAutocapitalization(.sentences)
                    
                    Picker("Type de repas", selection: $selectedType) {
                        ForEach(TypeOfMeal.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.displayName)
                            }
                            .tag(type)
                        }
                    }
                } header: {
                    Text("Informations")
                }
                
                // Section Ingrédients
                Section {
                    Button {
                        showFoodPicker = true
                    } label: {
                        Label("Ajouter un aliment", systemImage: "plus.circle.fill")
                    }
                    
                    if !selectedIngredients.isEmpty {
                        ForEach(selectedIngredients) { ingredient in
                            IngredientRowEditor(
                                ingredient: ingredient,
                                onQuantityChange: { newQuantity in
                                    if let index = selectedIngredients.firstIndex(where: { $0.id == ingredient.id }) {
                                        selectedIngredients[index].quantity = newQuantity
                                    }
                                },
                                onDelete: {
                                    selectedIngredients.removeAll(where: { $0.id == ingredient.id })
                                }
                            )
                        }
                    }
                } header: {
                    Text("Ingrédients (\(selectedIngredients.count))")
                } footer: {
                    if !selectedIngredients.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Total estimé:")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("\(String(format: "%.0f", totalEstimatedCalories)) kcal")
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                    }
                }
                
                // Bouton créer un aliment
                Section {
                    Button {
                        viewModel.showCreateFood = true
                    } label: {
                        Label("Créer un nouvel aliment", systemImage: "plus.square.fill")
                            .foregroundStyle(.green)
                    }
                }
                
                // Bouton valider
                Section {
                    Button {
                        createMeal()
                    } label: {
                        if viewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Créer le repas")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(!isFormValid || viewModel.isLoading)
                }
            }

            .navigationTitle("Nouveau repas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showFoodPicker) {
                FoodPickerView(
                    foods: viewModel.availableFoods,
                    selectedIngredients: $selectedIngredients
                )
            }
            .sheet(isPresented: $viewModel.showCreateFood) {
                CreateFoodView(viewModel: viewModel)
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
    
    // MARK: - Computed Properties
    private var isFormValid: Bool {
        !mealName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !selectedIngredients.isEmpty &&
        selectedIngredients.allSatisfy { $0.quantity > 0 }
    }
    
    private var totalEstimatedCalories: Double {
        selectedIngredients.reduce(0) { total, ingredient in
            let factor = ingredient.food.calculationUnit == 100
                ? Double(ingredient.quantity) / 100.0
                : Double(ingredient.quantity)
            return total + (ingredient.food.foodCalories * factor)
        }
    }
    
    // MARK: - Create Meal
    private func createMeal() {
        let ingredients = selectedIngredients.map { ingredient in
            MealIngredientCreateDTO(
                foodID: ingredient.food.id!,
                quantity: ingredient.quantity
            )
        }
        
        Task {
            await viewModel.createMeal(
                name: mealName,
                type: selectedType,
                ingredients: ingredients
            )
        }
    }
}

// MARK: - Selected Ingredient Model
struct SelectedIngredient: Identifiable {
    let id = UUID()
    let food: AllFoodDTO
    var quantity: Int
}

// MARK: - Ingredient Row Editor
struct IngredientRowEditor: View {
    let ingredient: SelectedIngredient
    let onQuantityChange: (Int) -> Void
    let onDelete: () -> Void
    
    @State private var quantityText: String
    
    init(ingredient: SelectedIngredient, onQuantityChange: @escaping (Int) -> Void, onDelete: @escaping () -> Void) {
        self.ingredient = ingredient
        self.onQuantityChange = onQuantityChange
        self.onDelete = onDelete
        self._quantityText = State(initialValue: String(ingredient.quantity))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(ingredient.food.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                }
            }
            
            HStack {
                TextField("Quantité", text: $quantityText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 80)
                    .onChange(of: quantityText) { oldValue, newValue in
                        if let quantity = Int(newValue), quantity > 0 {
                            onQuantityChange(quantity)
                        }
                    }
                
                Text(ingredient.food.calculationUnit == 100 ? "g" : "unité(s)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                // Calories estimées
                VStack(alignment: .trailing, spacing: 2) {
                    let factor = ingredient.food.calculationUnit == 100
                        ? Double(ingredient.quantity) / 100.0
                        : Double(ingredient.quantity)
                    
                    Text(String(format: "%.0f kcal", ingredient.food.foodCalories * factor))
                        .font(.caption)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 4) {
                        Text("P: \(String(format: "%.1f", ingredient.food.foodProteins * factor))g")
                        Text("L: \(String(format: "%.1f", ingredient.food.foodLipid * factor))g")
                        Text("G: \(String(format: "%.1f", ingredient.food.carbohydrateFromFood * factor))g")
                    }
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
