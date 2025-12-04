//
//  MealDetailView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct MealDetailView: View {
    let meal: AllMealDTO
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // En-tête avec type de repas
                    MealDetailHeader(meal: meal)
                    
                    // Macros totales
                    MacrosDetailSection(meal: meal)
                    
                    // Liste détaillée des ingrédients
                    IngredientsDetailSection(meal: meal)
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

// MARK: - Meal Detail Header
struct MealDetailHeader: View {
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

// MARK: - Macros Detail Section
struct MacrosDetailSection: View {
    let meal: AllMealDTO
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Valeurs nutritionnelles")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                MacroDetailRow(
                    icon: "drop.fill",
                    label: "Protéines",
                    value: meal.totalProtein,
                    unit: "g",
                    color: .red
                )
                
                MacroDetailRow(
                    icon: "drop.fill",
                    label: "Lipides",
                    value: meal.totalLipid,
                    unit: "g",
                    color: .purple
                )
                
                MacroDetailRow(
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

// MARK: - Macro Detail Row
struct MacroDetailRow: View {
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

// MARK: - Ingredients Detail Section
struct IngredientsDetailSection: View {
    let meal: AllMealDTO
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Ingrédients (\(meal.ingredients.count))")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ForEach(meal.ingredients, id: \.foodID) { ingredient in
                IngredientDetailRow(ingredient: ingredient)
            }
        }
    }
}

// MARK: - Ingredient Detail Row
struct IngredientDetailRow: View {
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
