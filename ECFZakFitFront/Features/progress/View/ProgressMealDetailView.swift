//
//  ProgressMealDetailView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 03/12/2025.
//

import SwiftUI

struct ProgressMealDetailView: View {
    let meal: AllMealDTO
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // En-tête avec type de repas
                    ProgressMealDetailHeader(meal: meal)
                    
                    // Macros totales
                    ProgressMacrosDetailSection(meal: meal)
                    
                    // Liste détaillée des ingrédients
                    ProgressIngredientsDetailSection(meal: meal)
                }
                .padding()
            }
            .navigationTitle(meal.nameOfMeal)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Progress Meal Detail Header
struct ProgressMealDetailHeader: View {
    let meal: AllMealDTO
    
    var body: some View {
        HStack {
            Image(systemName: meal.typeOfMeal.icon)
                .font(.system(size: 40))
                .foregroundStyle(.green)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(meal.typeOfMeal.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Text(String(format: "%.0f kcal", meal.totalcalories))
                        .font(.title2)
                        .fontWeight(.bold)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Progress Macros Detail Section
struct ProgressMacrosDetailSection: View {
    let meal: AllMealDTO
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Valeurs nutritionnelles")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                ProgressMacroDetailRow(
                    icon: "drop.fill",
                    label: "Protéines",
                    value: meal.totalProtein,
                    unit: "g",
                    color: .red
                )
                
                ProgressMacroDetailRow(
                    icon: "drop.fill",
                    label: "Lipides",
                    value: meal.totalLipid,
                    unit: "g",
                    color: .purple
                )
                
                ProgressMacroDetailRow(
                    icon: "circle.fill",
                    label: "Glucides",
                    value: meal.totalCarbohydrate,
                    unit: "g",
                    color: .yellow
                )
            }
        }
    }
}

// MARK: - Progress Macro Detail Row
struct ProgressMacroDetailRow: View {
    let icon: String
    let label: String
    let value: Double
    let unit: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 30)
            
            Text(label)
                .font(.subheadline)
            
            Spacer()
            
            Text(String(format: "%.1f %@", value, unit))
                .font(.headline)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// MARK: - Progress Ingredients Detail Section
struct ProgressIngredientsDetailSection: View {
    let meal: AllMealDTO
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Ingrédients (\(meal.ingredients.count))")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ForEach(meal.ingredients, id: \.foodID) { ingredient in
                ProgressIngredientDetailRow(ingredient: ingredient)
            }
        }
    }
}

// MARK: - Progress Ingredient Detail Row
struct ProgressIngredientDetailRow: View {
    let ingredient: MealIngredientDTO
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(ingredient.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("\(ingredient.quantity) g")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

#Preview {
    ProgressMealDetailView(
        meal: AllMealDTO(
            id: UUID(),
            nameOfMeal: "Salade César",
            typeOfMeal: .lunch,
            ingredients: [
                MealIngredientDTO(
                    foodID: UUID(),
                    name: "Poulet grillé",
                    quantity: 150
                ),
                MealIngredientDTO(
                    foodID: UUID(),
                    name: "Laitue romaine",
                    quantity: 100
                ),
                MealIngredientDTO(
                    foodID: UUID(),
                    name: "Parmesan",
                    quantity: 30
                )
            ],
            totalcalories: 450,
            totalProtein: 35.5,
            totalLipid: 18.2,
            totalCarbohydrate: 28.3, date: Date()
        )
    )
}
