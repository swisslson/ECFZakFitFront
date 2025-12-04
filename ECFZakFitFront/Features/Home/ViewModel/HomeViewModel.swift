//
//  HomeViewModel.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 03/12/2025.
//

import Foundation
import SwiftUI
import Observation

@Observable
class HomeViewModel {
    var auth: AuthViewModel
    var objectiveVM: ObjectiveViewModel
    
    var isLoading = false
    var errorMessage: String?
    
    // Données du jour
    var todayActivities: [AllActivityDTO] = []
    var todayMeals: [AllMealDTO] = []
    
    init(auth: AuthViewModel, objectiveVM: ObjectiveViewModel) {
        self.auth = auth
        self.objectiveVM = objectiveVM
    }
    
    // MARK: - Computed Properties
    
    /// Total des calories brûlées aujourd'hui
    var totalCaloriesBurned: Int {
        todayActivities.reduce(0) { $0 + ($1.caloriesBurned ?? 0) }
    }
    
    /// Total des minutes d'activité aujourd'hui
    var totalActivityMinutes: Int {
        todayActivities.reduce(0) { $0 + ($1.duration ?? 0) }
    }
    
    /// Total des calories consommées aujourd'hui
    var totalCaloriesConsumed: Double {
        todayMeals.reduce(0) { $0 + $1.totalcalories }
    }
    
    /// Progression calories brûlées (0.0 à 1.0)
    var caloriesBurnedProgress: Double {
        guard let objective = objectiveVM.getObjectiveValue(for: .caloric), objective > 0 else {
            return 0
        }
        return min(Double(totalCaloriesBurned) / Double(objective), 1.0)
    }
    
    /// Progression activité (0.0 à 1.0)
    var activityProgress: Double {
        guard let objective = objectiveVM.getObjectiveValue(for: .activity), objective > 0 else {
            return 0
        }
        return min(Double(totalActivityMinutes) / Double(objective), 1.0)
    }
    
    // MARK: - Load Today Data
    @MainActor
    func loadTodayData() async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Charger les activités et repas en parallèle
            async let activitiesTask = ActivityService.shared.getTodayActivities(token: token)
            async let mealsTask = MealService.shared.getTodayMeals(token: token)
            
            let (activities, meals) = try await (activitiesTask, mealsTask)
            
            todayActivities = activities
            todayMeals = meals
            
          
        } catch {
            errorMessage = parseError(error)
           
        }
        
        isLoading = false
    }
    
    // MARK: - Error Parsing
    private func parseError(_ error: Error) -> String {
        ErrorHandler.parse(error)
    }
    // MARK: - Clear Error
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Get Greeting
    func getGreeting() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 5..<12:
            return "Bonjour"
        case 12..<18:
            return "Bon après-midi"
        default:
            return "Bonsoir"
        }
    }
    
    // MARK: - Get Current Date Formatted
    func getCurrentDateFormatted() -> String {
        DateFormatter.frenchDate.string(from: Date()).capitalized
    }
}
