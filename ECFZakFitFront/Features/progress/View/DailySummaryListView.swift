//
//  DailySummaryListView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 03/12/2025.
//

import SwiftUI

struct DailySummaryListView: View {
    @Bindable var viewModel: ProgressViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Récapitulatif")
                .font(.system(size: 20, weight: .bold))
                .padding(.horizontal, 0)
            
            if viewModel.dailySummaries.isEmpty {
                EmptyStateView(icon: "chart.line.uptrend.xyaxis",
                               title: "Aucune donnée disponible",
                               message: "Commencez à enregistrer vos activités et repas pour voir votre progression")
            } else {
                ForEach(viewModel.dailySummaries) { summary in
                    DailySummaryCard(
                        summary: summary,
                        onActivityTap: { activity in
                            viewModel.selectedActivity = activity
                        },
                        onMealTap: { meal in
                            viewModel.selectedMeal = meal
                        }
                    )
                }
            }
        }
    }
}

// MARK: - Daily Summary Card

struct DailySummaryCard: View {
    let summary: DailySummary
    let onActivityTap: (AllActivityDTO) -> Void
    let onMealTap: (AllMealDTO) -> Void
    
    @State private var isExpanded: Bool = false
    
    private var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: summary.date).capitalized
    }
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: summary.date)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // En-tête cliquable
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(dayName)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Text(dateString)
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    // Indicateurs rapides
                    HStack(spacing: 16) {
                        QuickIndicator(
                            icon: "figure.run",
                            value: "\(summary.activityCount)",
                            color: .blue
                        )
                        
                        QuickIndicator(
                            icon: "fork.knife",
                            value: "\(summary.mealCount)",
                            color: .orange
                        )
                        
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                    }
                }
                .padding(16)
            }
            
            // Contenu expansible
            if isExpanded {
                VStack(spacing: 16) {
                    Divider()
                    
                    // Résumé
                    HStack(spacing: 20) {
                        SummaryItem(
                            icon: "flame.fill",
                            iconColor: .orange,
                            label: "Brûlées",
                            value: "\(summary.totalCaloriesBurned) kcal"
                        )
                        
                        SummaryItem(
                            icon: "flame",
                            iconColor: .red,
                            label: "Consommées",
                            value: String(format: "%.0f kcal", summary.totalCaloriesConsumed)
                        )
                    }
                    .padding(.horizontal, 16)
                    
                    // Activités
                    if !summary.activities.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Activités")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.gray)
                                .padding(.horizontal, 16)
                            
                            ForEach(summary.activities, id: \.id) { activity in
                                ActivityMiniCard(activity: activity) {
                                    onActivityTap(activity)
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                    
                    // Repas
                    if !summary.meals.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Repas")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.gray)
                                .padding(.horizontal, 16)
                            
                            ForEach(summary.meals, id: \.id) { meal in
                                MealMiniCard(meal: meal) {
                                    onMealTap(meal)
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                    
                    if summary.activities.isEmpty && summary.meals.isEmpty {
                        Text("Aucune activité ou repas enregistré ce jour")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .italic()
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .background(Color.white)
        .cornerRadius(16)
    }
}

// MARK: - Quick Indicator

struct QuickIndicator: View {
    let icon: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.black)
        }
    }
}

// MARK: - Summary Item

struct SummaryItem: View {
    let icon: String
    let iconColor: Color
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(iconColor)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
                
                Text(value)
                    .font(.system(size: 14, weight: .semibold))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Activity Mini Card

struct ActivityMiniCard: View {
    let activity: AllActivityDTO
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: activity.type.name.icon)
                    .font(.system(size: 18))
                    .foregroundColor(.blue)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(activity.name ?? "Activité")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.black)
                    
                    HStack(spacing: 8) {
                        if let duration = activity.duration {
                            Text("\(duration) min")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                        
                        if let calories = activity.caloriesBurned {
                            Text("• \(calories) kcal")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding(12)
            .background(Color(UIColor.systemGray6))
            .cornerRadius(10)
        }
    }
}

// MARK: - Meal Mini Card

struct MealMiniCard: View {
    let meal: AllMealDTO
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: meal.typeOfMeal.icon)
                    .font(.system(size: 18))
                    .foregroundColor(.orange)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(meal.nameOfMeal)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.black)
                    
                    HStack(spacing: 8) {
                        Text(meal.typeOfMeal.displayName)
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                        
                        Text("• \(Int(meal.totalcalories)) kcal")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding(12)
            .background(Color(UIColor.systemGray6))
            .cornerRadius(10)
        }
    }
}



