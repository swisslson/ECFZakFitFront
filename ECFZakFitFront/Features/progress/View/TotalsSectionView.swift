//
//  TotalsSectionView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 03/12/2025.
//

import SwiftUI

struct TotalsSectionView: View {
    let totals: TotalsResponse
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Totaux")
                .font(.system(size: 20, weight: .bold))
            
            // Grille 2x2
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    // Calories brûlées
                    TotalCard(
                        icon: "flame.fill",
                        iconColor: .orange,
                        value: "\(totals.totalCaloriesBurned)",
                        label: "Calories brûlées",
                        unit: "kcal"
                    )
                    
                    // Nombre d'entraînements
                    TotalCard(
                        icon: "figure.run",
                        iconColor: .blue,
                        value: "\(totals.totalActivities)",
                        label: "Entraînements",
                        unit: ""
                    )
                }
                
                HStack(spacing: 12) {
                    // Repas consommés
                    TotalCard(
                        icon: "fork.knife",
                        iconColor: .green,
                        value: "\(totals.totalMeals)",
                        label: "Repas",
                        unit: ""
                    )
                    
                    // Calories consommées
                    TotalCard(
                        icon: "flame",
                        iconColor: .red,
                        value: String(format: "%.0f", totals.totalCaloriesConsumed),
                        label: "Calories",
                        unit: "kcal"
                    )
                }
            }
            
            // Macronutriments en barre
            MacronutrientsBarView(
                proteins: totals.totalProteins,
                lipids: totals.totalLipids,
                carbs: totals.totalCarbs
            )
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
    }
}

// MARK: - Total Card Component

struct TotalCard: View {
    let icon: String
    let iconColor: Color
    let value: String
    let label: String
    let unit: String
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(iconColor)
            }
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 22, weight: .bold))
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
            }
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Macronutrients Bar View

struct MacronutrientsBarView: View {
    let proteins: Double
    let lipids: Double
    let carbs: Double
    
    private var total: Double {
        proteins + lipids + carbs
    }
    
    private var proteinPercent: Double {
        total > 0 ? (proteins / total) : 0
    }
    
    private var lipidPercent: Double {
        total > 0 ? (lipids / total) : 0
    }
    
    private var carbsPercent: Double {
        total > 0 ? (carbs / total) : 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Macronutriments totaux")
                .font(.system(size: 14, weight: .semibold))
            
            // Barre de progression
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    // Protéines
                    Rectangle()
                        .fill(Color.red)
                        .frame(width: geometry.size.width * proteinPercent)
                    
                    // Lipides
                    Rectangle()
                        .fill(Color.purple)
                        .frame(width: geometry.size.width * lipidPercent)
                    
                    // Glucides
                    Rectangle()
                        .fill(Color.yellow)
                        .frame(width: geometry.size.width * carbsPercent)
                }
            }
            .frame(height: 8)
            .cornerRadius(4)
            
            // Légende
            HStack(spacing: 20) {
                MacroLegendItem(
                    color: .red,
                    label: "Protéines",
                    value: proteins,
                    percent: proteinPercent
                )
                
                MacroLegendItem(
                    color: .purple,
                    label: "Lipides",
                    value: lipids,
                    percent: lipidPercent
                )
                
                MacroLegendItem(
                    color: .yellow,
                    label: "Glucides",
                    value: carbs,
                    percent: carbsPercent
                )
            }
        }
        .padding(.top, 8)
    }
}

// MARK: - Macro Legend Item

struct MacroLegendItem: View {
    let color: Color
    let label: String
    let value: Double
    let percent: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
                
                Text(label)
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            
            Text(String(format: "%.1fg", value))
                .font(.system(size: 13, weight: .semibold))
            
            Text(String(format: "%.0f%%", percent * 100))
                .font(.system(size: 11))
                .foregroundColor(.gray)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        TotalsSectionView(
            totals: TotalsResponse(
                totalCaloriesBurned: 450,
                totalActivities: 8,
                totalMeals: 12,
                totalCaloriesConsumed: 8500,
                totalProteins: 280,
                totalLipids: 150,
                totalCarbs: 950
            )
        )
    }
    .padding()
}
