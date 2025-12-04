//
//  HistoryDTOs.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 03/12/2025.
//

import Foundation

// MARK: - History Response

struct HistoryResponse: Codable {
    var activities: [AllActivityDTO]
    var meals: [AllMealDTO]
}

// MARK: - Totals Response

struct TotalsResponse: Codable {
    var totalCaloriesBurned: Int
    var totalActivities: Int
    var totalMeals: Int
    var totalCaloriesConsumed: Double
    var totalProteins: Double
    var totalLipids: Double
    var totalCarbs: Double
}

// MARK: - Stats Response

struct StatsResponse: Codable {
    var mostFrequentActivity: String?
    var mostFrequentActivityType: String?
    var mostFrequentMeal: String?
    var mostFrequentMealType: String?
}

// MARK: - Period Enum

enum ProgressPeriod: String, CaseIterable {
    case week = "week"
    case month = "month"
    
    var displayName: String {
        switch self {
        case .week: return "Hebdomadaire"
        case .month: return "Mensuel"
        }
    }
}

// MARK: - Filter Type Enum

enum ProgressFilterType: String, CaseIterable {
    case both = "both"
    case meal = "meal"
    case activity = "activity"
    
    var displayName: String {
        switch self {
        case .both: return "Tout"
        case .meal: return "Repas"
        case .activity: return "Activités"
        }
    }
    
    var icon: String {
        switch self {
        case .both: return "square.grid.2x2"
        case .meal: return "fork.knife"
        case .activity: return "figure.run"
        }
    }
}



// MARK: - Daily Summary (pour le récapitulatif jour par jour)

struct DailySummary: Identifiable {
    let id = UUID()
    let date: Date
    var activities: [AllActivityDTO]
    var meals: [AllMealDTO]
    
    var totalCaloriesBurned: Int {
        activities.compactMap { $0.caloriesBurned }.reduce(0, +)
    }
    
    var totalCaloriesConsumed: Double {
        meals.map { $0.totalcalories }.reduce(0, +)
    }
    
    var activityCount: Int {
        activities.count
    }
    
    var mealCount: Int {
        meals.count
    }
}
