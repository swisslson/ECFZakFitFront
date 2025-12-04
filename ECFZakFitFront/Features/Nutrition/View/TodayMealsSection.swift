//
//  TodayMealsSection.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct TodayMealsSection: View {
    @Bindable var viewModel: NutritionViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Repas du jour")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("\(viewModel.todayMeals.count) repas")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            if viewModel.isLoading {
                ProgressView()
                    .padding()
            } else if viewModel.todayMeals.isEmpty {
                EmptyMealsView(viewModel: viewModel)
            } else {
                ForEach(viewModel.todayMeals) { meal in
                    MealRowView(meal: meal)
                        .onTapGesture {
                            viewModel.selectedMealForDetail = meal
                        }
                }
            }
        }
    }
}

// MARK: - Empty Meals View
struct EmptyMealsView: View {
    @Bindable var viewModel: NutritionViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 60))
                .foregroundStyle(.gray)
            
            Text("Aucun repas enregistré")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text("Commencez par ajouter votre premier repas")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Button {
                viewModel.showCreateMeal = true
            } label: {
                Label("Créer un repas", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.green)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

// MARK: - Meal Row View
struct MealRowView: View {
    let meal: AllMealDTO
    
    var body: some View {
        VStack(spacing: 0) {
            // En-tête du repas
            HStack(spacing: 12) {
                // Icône du type de repas
                Image(systemName: meal.typeOfMeal.icon)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 50, height: 50)
                    .background(.green)
                    .cornerRadius(12)
                
                // Infos principales
                VStack(alignment: .leading, spacing: 4) {
                    Text(meal.nameOfMeal)
                        .font(.headline)
                    
                    Text(meal.typeOfMeal.displayName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                // Calories totales
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                        Text(String(format: "%.0f", meal.totalcalories))
                            .font(.headline)
                    }
                    Text("kcal")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            
            // Liste des ingrédients (aperçu)
            if !meal.ingredients.isEmpty {
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Ingrédients (\(meal.ingredients.count))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                        .padding(.top, 8)
                    
                    ForEach(meal.ingredients.prefix(3), id: \.foodID) { ingredient in
                        HStack {
                            Text("• \(ingredient.name)")
                                .font(.caption)
                            Spacer()
                            Text("\(ingredient.quantity) \(getUnit(from: meal, for: ingredient))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal)
                    }
                    
                    if meal.ingredients.count > 3 {
                        Text("... et \(meal.ingredients.count - 3) autre(s)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 2)
    }
    
    private func getUnit(from meal: AllMealDTO, for ingredient: MealIngredientDTO) -> String {
        // Fonction helper pour déterminer l'unité (g ou unité)
        // Vous pouvez enrichir cela en stockant l'info dans le DTO
        return "g"
    }
}
