//
//  StatsSectionView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 03/12/2025.
//

import SwiftUI

struct StatsSectionView: View {
    let stats: StatsResponse
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Activités & Repas préférés")
                .font(.system(size: 20, weight: .bold))
            
            VStack(spacing: 12) {
                // Activité la plus fréquente
                if let activityName = stats.mostFrequentActivity,
                   let activityType = stats.mostFrequentActivityType {
                    StatCard(
                        icon: iconForActivityType(activityType),
                        iconColor: .blue,
                        title: "Activité préférée",
                        value: activityName,
                        subtitle: displayNameForActivityType(activityType)
                    )
                } else {
                    EmptyStatCard(
                        icon: "figure.run",
                        iconColor: .blue,
                        title: "Activité préférée",
                        message: "Aucune activité enregistrée"
                    )
                }
                
                // Repas le plus fréquent
                if let mealName = stats.mostFrequentMeal,
                   let mealType = stats.mostFrequentMealType {
                    StatCard(
                        icon: iconForMealType(mealType),
                        iconColor: .orange,
                        title: "Repas préféré",
                        value: mealName,
                        subtitle: displayNameForMealType(mealType)
                    )
                } else {
                    EmptyStatCard(
                        icon: "fork.knife",
                        iconColor: .orange,
                        title: "Repas préféré",
                        message: "Aucun repas enregistré"
                    )
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
    }
    
    // MARK: - Helper Functions
    
    private func iconForActivityType(_ type: String) -> String {
        switch type.lowercased() {
        case "cardio":
            return "figure.run"
        case "bodybuilding":
            return "dumbbell.fill"
        case "yoga":
            return "figure.yoga"
        default:
            return "figure.run"
        }
    }
    
    private func displayNameForActivityType(_ type: String) -> String {
        switch type.lowercased() {
        case "cardio":
            return "Cardio"
        case "bodybuilding":
            return "Musculation"
        case "yoga":
            return "Yoga"
        default:
            return type.capitalized
        }
    }
    
    private func iconForMealType(_ type: String) -> String {
        switch type.lowercased() {
        case "breakfast":
            return "sunrise.fill"
        case "lunch":
            return "sun.max.fill"
        case "dinner":
            return "moon.stars.fill"
        case "snack":
            return "cup.and.saucer.fill"
        default:
            return "fork.knife"
        }
    }
    
    private func displayNameForMealType(_ type: String) -> String {
        switch type.lowercased() {
        case "breakfast":
            return "Petit-déjeuner"
        case "lunch":
            return "Déjeuner"
        case "dinner":
            return "Dîner"
        case "snack":
            return "Collation"
        default:
            return type.capitalized
        }
    }
}

// MARK: - Stat Card Component

struct StatCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 60, height: 60)
                
                Image(systemName: icon)
                    .font(.system(size: 26))
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                
                Text(value)
                    .font(.system(size: 18, weight: .semibold))
                    .lineLimit(1)
                
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Empty Stat Card Component

struct EmptyStatCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let message: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 60, height: 60)
                
                Image(systemName: icon)
                    .font(.system(size: 26))
                    .foregroundColor(iconColor.opacity(0.5))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                
                Text(message)
                    .font(.system(size: 15))
                    .foregroundColor(.gray)
                    .italic()
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    VStack(spacing: 20) {
        StatsSectionView(
            stats: StatsResponse(
                mostFrequentActivity: "Course matinale",
                mostFrequentActivityType: "cardio",
                mostFrequentMeal: "Salade César",
                mostFrequentMealType: "lunch"
            )
        )
        
        StatsSectionView(
            stats: StatsResponse(
                mostFrequentActivity: nil,
                mostFrequentActivityType: nil,
                mostFrequentMeal: nil,
                mostFrequentMealType: nil
            )
        )
    }
    .padding()
}
