//
//  DailyNutritionComparisonView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct DailyNutritionComparisonView: View {
    @Bindable var viewModel: NutritionViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Apports du jour")
                .font(.title2)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                // Calories
                if let calorieGoal = viewModel.auth.currentUser?.calorieDaily {
                    NutrientProgressCard(
                        icon: "flame.fill",
                        title: "Calories",
                        current: viewModel.totalCaloriesToday,
                        target: calorieGoal,
                        unit: "kcal",
                        color: .orange,
                        progress: viewModel.caloriesProgress
                    )
                }
                
                // Protéines
                if let proteinGoal = viewModel.auth.currentUser?.proteinDaily {
                    NutrientProgressCard(
                        icon: "drop.fill",
                        title: "Protéines",
                        current: viewModel.totalProteinToday,
                        target: proteinGoal,
                        unit: "g",
                        color: .red,
                        progress: viewModel.proteinProgress
                    )
                }
                
                // Lipides
                if let lipidGoal = viewModel.auth.currentUser?.lipidDaily {
                    NutrientProgressCard(
                        icon: "drop.fill",
                        title: "Lipides",
                        current: viewModel.totalLipidToday,
                        target: lipidGoal,
                        unit: "g",
                        color: .purple,
                        progress: viewModel.lipidProgress
                    )
                }
                
                // Glucides
                if let carbohydrateGoal = viewModel.auth.currentUser?.carbohydrateDaily {
                    NutrientProgressCard(
                        icon: "circle.fill",
                        title: "Glucides",
                        current: viewModel.totalCarbohydrateToday,
                        target: carbohydrateGoal,
                        unit: "g",
                        color: .yellow,
                        progress: viewModel.carbohydrateProgress
                    )
                }
            }
        }
    }
}

// MARK: - Nutrient Progress Card
struct NutrientProgressCard: View {
    let icon: String
    let title: String
    let current: Double
    let target: Double
    let unit: String
    let color: Color
    let progress: Double
    
    var body: some View {
        HStack(spacing: 16) {
            // Icône
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 40)
            
            // Infos
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 4) {
                    Text(String(format: "%.1f", current))
                        .font(.title3)
                        .fontWeight(.bold)
                    Text("/ \(String(format: "%.1f", target)) \(unit)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            // Pourcentage
            Text("\(Int(progress * 100))%")
                .font(.headline)
                .foregroundStyle(color)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .overlay(
            GeometryReader { geo in
                Rectangle()
                    .fill(color.opacity(0.2))
                    .frame(width: geo.size.width * progress)
                    .cornerRadius(12)
            }
        )
    }
}
